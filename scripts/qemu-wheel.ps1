param(
    [int]$Clicks = 6,
    [int]$Port = 4444
)
$c = New-Object System.Net.Sockets.TcpClient('127.0.0.1', $Port)
$s = $c.GetStream()
$r = New-Object System.IO.StreamReader($s)
$w = New-Object System.IO.StreamWriter($s)
$w.AutoFlush = $true
Start-Sleep -Milliseconds 300
$null = $r.ReadLine()
$w.WriteLine('{"execute":"qmp_capabilities"}')
Start-Sleep -Milliseconds 200
while ($s.DataAvailable) { $null = $r.ReadLine() }
for ($i = 0; $i -lt $Clicks; $i++) {
    $json = '{"execute":"input-send-event","arguments":{"events":[{"type":"btn","data":{"down":true,"button":"wheel-down"}},{"type":"btn","data":{"down":false,"button":"wheel-down"}}]}}'
    $w.WriteLine($json)
    Start-Sleep -Milliseconds 120
}
$c.Close()
Write-Output "Rueda hacia abajo: $Clicks"
