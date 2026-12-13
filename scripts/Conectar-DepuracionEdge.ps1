[CmdletBinding()]
param()

$ErrorActionPreference = 'Stop'
. (Join-Path $PSScriptRoot 'cdp.ps1')
$Configuracion = Get-CdpConfiguration
$Niveles = $Configuracion.NivelesConsola
$Filtro = [System.Management.Automation.WildcardPattern]::new(
    $Configuracion.FiltroPestana, [System.Management.Automation.WildcardOptions]::IgnoreCase
)
Assert-CdpConsoleLevels $Niveles
Write-Host 'CDP: preparando conexion'

$Endpoint = 'http://127.0.0.1:9222/json'
function Get-EdgeBrowserSocket {
    try {
        $Version = Invoke-RestMethod -Uri "$Endpoint/version" -TimeoutSec 5
        $Destinos = Invoke-RestMethod -Uri "$Endpoint/list" -TimeoutSec 5
    } catch [System.Net.WebException] {
        if ($_.Exception.Status -notin 'ConnectFailure', 'Timeout', 'RequestCanceled') { throw }
        return
    }
    $SocketNavegador = [uri]$Version.webSocketDebuggerUrl
    if ($SocketNavegador.Scheme -ne 'ws' -or !$SocketNavegador.IsLoopback -or $SocketNavegador.Port -ne 9222) {
        throw 'Edge no devolvio un WebSocket local en el puerto 9222.'
    }
    if ($Destinos | Where-Object { $_.type -eq 'page' -and $Filtro.IsMatch([string]$_.url) }) {
        $SocketNavegador
    }
}

$DestinoEdge = Get-EdgeBrowserSocket
if (!$DestinoEdge) {
    & (Join-Path $PSScriptRoot 'Start-DebugModeMicrosoftEdge.ps1')
    $DestinoEdge = Get-EdgeBrowserSocket
    if (!$DestinoEdge) { throw 'No se pudo encontrar la pestana solicitada para F5.' }
}

$PowerShellAssembly = [System.Management.Automation.WildcardPattern].Assembly.Location
Add-Type -ReferencedAssemblies 'System.Web.Extensions', $PowerShellAssembly -TypeDefinition @'
using System;
using System.Collections.Generic;
using System.IO;
using System.Net;
using System.Net.WebSockets;
using System.Management.Automation;
using System.Text;
using System.Threading;
using System.Threading.Tasks;
using System.Web.Script.Serialization;

public static class EdgeDebugConnection {
    private static string GetConsoleLevel(Dictionary<string, object> message) {
        object method;
        if (!message.TryGetValue("method", out method)) return null;
        switch (method as string) {
            case "Runtime.consoleAPICalled":
                var console = (Dictionary<string, object>)message["params"];
                switch ((string)console["type"]) {
                    case "error":
                    case "assert":
                        return "error";
                    case "warning":
                        return "warning";
                    case "debug":
                        return "verbose";
                    case "log":
                    case "info":
                    case "dir":
                    case "dirxml":
                    case "table":
                    case "trace":
                    case "count":
                    case "timeEnd":
                        return "info";
                    default:
                        // Conserva eventos de control de la consola, como abrir y cerrar grupos.
                        return null;
                }
            case "Runtime.exceptionThrown":
                return "error";
            case "Log.entryAdded":
                var parameters = (Dictionary<string, object>)message["params"];
                var entry = (Dictionary<string, object>)parameters["entry"];
                return (string)entry["level"];
            default:
                return null;
        }
    }

    private static bool IsExcludedPage(Dictionary<string, object> target, WildcardPattern filter) {
        object type;
        object url;
        return target.TryGetValue("type", out type) && (string)type == "page" &&
            (!target.TryGetValue("url", out url) || !filter.IsMatch((string)url ?? ""));
    }

    private static bool IsExcludedDiscovery(Dictionary<string, object> message, WildcardPattern filter,
        Dictionary<string, string> pageSessions) {
        object method;
        if (!message.TryGetValue("method", out method)) return false;

        switch (method as string) {
            case "Target.attachedToTarget":
                var attached = (Dictionary<string, object>)message["params"];
                var attachedTarget = (Dictionary<string, object>)attached["targetInfo"];
                if ((string)attachedTarget["type"] == "page") {
                    pageSessions[(string)attached["sessionId"]] = (string)attachedTarget["targetId"];
                }
                return false;
            case "Target.detachedFromTarget":
                var detached = (Dictionary<string, object>)message["params"];
                pageSessions.Remove((string)detached["sessionId"]);
                return false;
            case "Target.targetCreated":
            case "Target.targetInfoChanged":
                var parameters = (Dictionary<string, object>)message["params"];
                var target = (Dictionary<string, object>)parameters["targetInfo"];
                // Una pestaña ya conectada conserva su sesión aunque navegue a otra URL.
                return IsExcludedPage(target, filter) && !pageSessions.ContainsValue((string)target["targetId"]);
            default:
                return false;
        }
    }

    private static bool FilterTargetList(Dictionary<string, object> message, WildcardPattern filter) {
        object payload;
        if (!message.TryGetValue("result", out payload)) return false;
        var result = payload as Dictionary<string, object>;
        object targets;
        if (result == null || !result.TryGetValue("targetInfos", out targets)) return false;

        // js-debug construye el selector con Target.getTargets y luego observa el descubrimiento.
        var visible = new List<object>();
        bool removed = false;
        foreach (Dictionary<string, object> target in (System.Collections.IEnumerable)targets) {
            if (IsExcludedPage(target, filter)) {
                removed = true;
            } else {
                visible.Add(target);
            }
        }
        if (removed) result["targetInfos"] = visible;
        return removed;
    }

    private static async Task Relay(WebSocket source, WebSocket destination, bool outbound, HashSet<string> levels, WildcardPattern filter) {
        var pageSessions = new Dictionary<string, string>();
        var buffer = new byte[65536];
        var json = new JavaScriptSerializer { MaxJsonLength = int.MaxValue };
        while (source.State == WebSocketState.Open && destination.State == WebSocketState.Open) {
            using (var message = new MemoryStream()) {
                WebSocketReceiveResult part;
                do {
                    part = await source.ReceiveAsync(new ArraySegment<byte>(buffer), CancellationToken.None);
                    if (part.MessageType == WebSocketMessageType.Close) return;
                    message.Write(buffer, 0, part.Count);
                } while (!part.EndOfMessage);

                byte[] bytes = message.ToArray();
                if (!outbound && part.MessageType == WebSocketMessageType.Text) {
                    var incoming = json.Deserialize<Dictionary<string, object>>(Encoding.UTF8.GetString(bytes));
                    if (IsExcludedDiscovery(incoming, filter, pageSessions)) continue;
                    if (levels != null) {
                        string level = GetConsoleLevel(incoming);
                        if (level != null && !levels.Contains(level)) continue;
                    }
                    if (FilterTargetList(incoming, filter)) {
                        bytes = Encoding.UTF8.GetBytes(json.Serialize(incoming));
                    }
                }
                if (outbound && part.MessageType == WebSocketMessageType.Text) {
                    var command = json.Deserialize<Dictionary<string, object>>(Encoding.UTF8.GetString(bytes));
                    object method;
                    if (command.TryGetValue("method", out method) && (string)method == "Target.setAutoAttach") {
                        // Deja que Edge ejecute los workers sin que VS Code intente depurarlos.
                        var parameters = (Dictionary<string, object>)command["params"];
                        var targetTypes = new List<object> {
                            new { type = "worker", exclude = true },
                            new { type = "shared_worker", exclude = true },
                            new { type = "service_worker", exclude = true }
                        };
                        object existing;
                        if (parameters.TryGetValue("filter", out existing)) {
                            foreach (var entry in (System.Collections.IEnumerable)existing) targetTypes.Add(entry);
                        } else {
                            targetTypes.Add(new { type = "browser", exclude = true });
                            targetTypes.Add(new { type = "tab", exclude = true });
                            targetTypes.Add(new object());
                        }
                        parameters["filter"] = targetTypes;
                        bytes = Encoding.UTF8.GetBytes(json.Serialize(command));
                    }
                }
                await destination.SendAsync(new ArraySegment<byte>(bytes), part.MessageType, true, CancellationToken.None);
            }
        }
    }

    public static async Task Connect(HttpListener listener, Uri edge, string[] levels, WildcardPattern filter) {
        var selected = levels == null ? null : new HashSet<string>(levels, StringComparer.Ordinal);
        var deadline = Task.Delay(30000);
        HttpListenerContext request;
        while (true) {
            var accept = listener.GetContextAsync();
            if (await Task.WhenAny(deadline, accept) != accept) {
                throw new TimeoutException("VS Code no abrio la conexion CDP.");
            }
            request = await accept;
            if (request.Request.IsLocal && request.Request.IsWebSocketRequest && request.Request.Url.AbsolutePath == edge.AbsolutePath) {
                break;
            }
            request.Response.StatusCode = 404;
            request.Response.Close();
        }
        using (var browser = new ClientWebSocket()) {
            using (var timeout = new CancellationTokenSource(5000)) {
                await browser.ConnectAsync(edge, timeout.Token);
            }
            var context = await request.AcceptWebSocketAsync(null);
            using (var editor = context.WebSocket) {
                await await Task.WhenAny(Relay(editor, browser, true, null, filter), Relay(browser, editor, false, selected, filter));
            }
        }
    }
}
'@

$Escucha = [Net.HttpListener]::new()
$Escucha.Prefixes.Add('http://127.0.0.1:9223/')
try {
    $Escucha.Start()
    Write-Host 'CDP: conexion lista'
    [EdgeDebugConnection]::Connect($Escucha, $DestinoEdge, $Niveles, $Filtro).GetAwaiter().GetResult()
} finally {
    $Escucha.Close()
}
