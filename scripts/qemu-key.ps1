param(
    [string]$Key = "esc",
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
$json = '{"execute":"send-key","arguments":{"keys":[{"type":"qcode","data":"' + $Key + '"}]}}'
$w.WriteLine($json)
Start-Sleep -Milliseconds 300
$c.Close()
Write-Output "Tecla enviada: $Key"
