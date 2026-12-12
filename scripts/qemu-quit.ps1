$c = New-Object System.Net.Sockets.TcpClient('127.0.0.1', 4444)
$s = $c.GetStream()
$r = New-Object System.IO.StreamReader($s)
$w = New-Object System.IO.StreamWriter($s)
$w.AutoFlush = $true
Start-Sleep -Milliseconds 300
$null = $r.ReadLine()
$w.WriteLine('{"execute":"qmp_capabilities"}')
Start-Sleep -Milliseconds 300
while ($s.DataAvailable) { $null = $r.ReadLine() }
$w.WriteLine('{"execute":"quit"}')
Start-Sleep -Milliseconds 500
$c.Close()
Write-Output "QEMU detenido"
