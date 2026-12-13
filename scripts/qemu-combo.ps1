param(
    [string]$Keys = "alt,f4",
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
$arr = ($Keys.Split(',') | ForEach-Object { '{"type":"qcode","data":"' + $_.Trim() + '"}' }) -join ','
$json = '{"execute":"send-key","arguments":{"keys":[' + $arr + ']}}'
$w.WriteLine($json)
Start-Sleep -Milliseconds 400
$c.Close()
Write-Output "Combo enviado: $Keys"
