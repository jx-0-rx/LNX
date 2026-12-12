param(
    [string]$Out = "C:\Users\naira\Downloads\LNX\build\qemu-screen.png",
    [int]$Port = 4444
)

$deadline = (Get-Date).AddSeconds(30)
$client = $null
while ((Get-Date) -lt $deadline -and -not $client) {
    try { $client = New-Object System.Net.Sockets.TcpClient('127.0.0.1', $Port) } catch { Start-Sleep -Milliseconds 500 }
}
if (-not $client) { Write-Error "No se pudo conectar al QMP"; exit 1 }

$stream = $client.GetStream()
$reader = New-Object System.IO.StreamReader($stream)
$writer = New-Object System.IO.StreamWriter($stream)
$writer.AutoFlush = $true

Start-Sleep -Milliseconds 400
Write-Output ("GREETING: " + $reader.ReadLine())

$writer.WriteLine('{"execute":"qmp_capabilities"}')
Start-Sleep -Milliseconds 300
while ($stream.DataAvailable) { $reader.ReadLine() | Out-Null }

$path = $Out -replace '\\','/'
$json = '{"execute":"screendump","arguments":{"filename":"' + $path + '","format":"png"}}'
$writer.WriteLine($json)
Start-Sleep -Seconds 2
while ($stream.DataAvailable) { Write-Output ("QMP: " + $reader.ReadLine()) }

$client.Close()

if (Test-Path $Out) {
    Get-Item $Out | ForEach-Object { "Captura: {0} ({1:N0} KB)" -f $_.FullName, ($_.Length/1KB) }
} else {
    Write-Output "No se genero la captura"
}
