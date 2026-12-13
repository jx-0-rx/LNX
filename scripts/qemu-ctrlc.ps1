$c = New-Object System.Net.Sockets.TcpClient('127.0.0.1', 5555)
$s = $c.GetStream()
$s.Write([byte[]](3), 0, 1)
Start-Sleep -Milliseconds 500
$s.Write([byte[]](3), 0, 1)
Start-Sleep -Milliseconds 500
$c.Close()
Write-Output "Ctrl+C enviado"
