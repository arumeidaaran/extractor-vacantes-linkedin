[CmdletBinding()]
param()

$ErrorActionPreference = 'Stop'
. (Join-Path $PSScriptRoot 'cdp.ps1')
$Niveles = (Get-CdpConfiguration).NivelesConsola
if ($null -ne $Niveles) {
    if ($Niveles -isnot [array]) {
        throw 'edgeCdp.nivelesConsola debe ser una lista.'
    }
    foreach ($Nivel in $Niveles) {
        if ($Nivel -cnotin 'verbose', 'info', 'warning', 'error') {
            throw "Nivel de consola no valido: '$Nivel'. Usa verbose, info, warning o error."
        }
    }
}
Write-Host 'CDP: preparando conexion'
& (Join-Path $PSScriptRoot 'Start-DebugModeMicrosoftEdge.ps1')

Add-Type -ReferencedAssemblies 'System.Web.Extensions' -TypeDefinition @'
using System;
using System.Collections.Generic;
using System.IO;
using System.Net;
using System.Net.WebSockets;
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
            case "Log.entryAdded":
                var parameters = (Dictionary<string, object>)message["params"];
                var entry = (Dictionary<string, object>)parameters["entry"];
                return (string)entry["level"];
            default:
                return null;
        }
    }

    private static async Task Relay(WebSocket source, WebSocket destination, bool outbound, HashSet<string> levels) {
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
                if (!outbound && levels != null && part.MessageType == WebSocketMessageType.Text) {
                    var incoming = json.Deserialize<Dictionary<string, object>>(Encoding.UTF8.GetString(bytes));
                    string level = GetConsoleLevel(incoming);
                    if (level != null && !levels.Contains(level)) continue;
                }
                if (outbound && part.MessageType == WebSocketMessageType.Text) {
                    var command = json.Deserialize<Dictionary<string, object>>(Encoding.UTF8.GetString(bytes));
                    object method;
                    if (command.TryGetValue("method", out method) && (string)method == "Target.setAutoAttach") {
                        // Deja que Edge ejecute los workers sin que VS Code intente depurarlos.
                        var parameters = (Dictionary<string, object>)command["params"];
                        var filter = new List<object> {
                            new { type = "worker", exclude = true },
                            new { type = "shared_worker", exclude = true },
                            new { type = "service_worker", exclude = true }
                        };
                        object existing;
                        if (parameters.TryGetValue("filter", out existing)) {
                            foreach (var entry in (System.Collections.IEnumerable)existing) filter.Add(entry);
                        } else {
                            filter.Add(new { type = "browser", exclude = true });
                            filter.Add(new { type = "tab", exclude = true });
                            filter.Add(new object());
                        }
                        parameters["filter"] = filter;
                        bytes = Encoding.UTF8.GetBytes(json.Serialize(command));
                    }
                }
                await destination.SendAsync(new ArraySegment<byte>(bytes), part.MessageType, true, CancellationToken.None);
            }
        }
    }

    public static async Task Connect(HttpListener listener, Uri edge, string[] levels) {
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
                await await Task.WhenAny(Relay(editor, browser, true, null), Relay(browser, editor, false, selected));
            }
        }
    }
}
'@

$Version = Invoke-RestMethod -Uri 'http://127.0.0.1:9222/json/version' -TimeoutSec 5
$DestinoEdge = [uri]$Version.webSocketDebuggerUrl
if ($DestinoEdge.Scheme -ne 'ws' -or !$DestinoEdge.IsLoopback -or $DestinoEdge.Port -ne 9222) {
    throw 'Edge no devolvio un WebSocket local en el puerto 9222.'
}
$Escucha = [Net.HttpListener]::new()
$Escucha.Prefixes.Add('http://127.0.0.1:9223/')
try {
    $Escucha.Start()
    Write-Host 'CDP: conexion lista'
    [EdgeDebugConnection]::Connect($Escucha, $DestinoEdge, $Niveles).GetAwaiter().GetResult()
} finally {
    $Escucha.Close()
}
