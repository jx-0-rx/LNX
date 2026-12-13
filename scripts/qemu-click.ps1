param(
    [int]$X = 537,
    [int]$Y = 608,
    [int]$Width = 1280,
    [int]$Height = 800,
    [int]$Port = 4444,
    [int]$HoldMs = 120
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
$qx = [int]($X / $Width * 32767)
$qy = [int]($Y / $Height * 32767)
$move = '[{"type":"abs","data":{"axis":"x","value":' + $qx + '}},{"type":"abs","data":{"axis":"y","value":' + $qy + '}}]'
$w.WriteLine('{"execute":"input-send-event","arguments":{"events":' + $move + '}}')
Start-Sleep -Milliseconds 120
$w.WriteLine('{"execute":"input-send-event","arguments":{"events":[{"type":"btn","data":{"down":true,"button":"left"}}]}}')
Start-Sleep -Milliseconds $HoldMs
$w.WriteLine('{"execute":"input-send-event","arguments":{"events":[{"type":"btn","data":{"down":false,"button":"left"}}]}}')
Start-Sleep -Milliseconds 200
$c.Close()
Write-Output "Clic en $X,$Y (hold ${HoldMs}ms)"
