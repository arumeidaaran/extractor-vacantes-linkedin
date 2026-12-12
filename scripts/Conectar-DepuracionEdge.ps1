[CmdletBinding()]
param()

$ErrorActionPreference = 'Stop'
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
    private static async Task Relay(WebSocket source, WebSocket destination, bool outbound) {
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

    public static async Task Connect(HttpListener listener, Uri edge) {
        var accept = listener.GetContextAsync();
        if (await Task.WhenAny(accept, Task.Delay(30000)) != accept) {
            throw new TimeoutException("VS Code no abrio la conexion CDP.");
        }
        var request = await accept;
        if (!request.Request.IsLocal || !request.Request.IsWebSocketRequest || request.Request.Url.AbsolutePath != edge.AbsolutePath) {
            request.Response.StatusCode = 404;
            request.Response.Close();
            return;
        }
        using (var browser = new ClientWebSocket()) {
            using (var timeout = new CancellationTokenSource(5000)) {
                await browser.ConnectAsync(edge, timeout.Token);
            }
            var context = await request.AcceptWebSocketAsync(null);
            using (var editor = context.WebSocket) {
                await await Task.WhenAny(Relay(editor, browser, true), Relay(browser, editor, false));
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
    [EdgeDebugConnection]::Connect($Escucha, $DestinoEdge).GetAwaiter().GetResult()
} finally {
    $Escucha.Close()
}
