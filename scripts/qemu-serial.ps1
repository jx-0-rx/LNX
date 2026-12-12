param(
    [string]$Command = "",
    [string]$CommandFile = "",
    [int]$Port = 5555,
    [int]$WaitSeconds = 4
)

if ($CommandFile -ne "") {
    $Command = (Get-Content $CommandFile -Raw).TrimEnd("`r", "`n")
}

$client = New-Object System.Net.Sockets.TcpClient('127.0.0.1', $Port)
$stream = $client.GetStream()
$writer = New-Object System.IO.StreamWriter($stream)
$writer.AutoFlush = $true
Start-Sleep -Milliseconds 300

$buffer = New-Object byte[] 65536
$out = ""

# Drenar salida inicial
$deadline = (Get-Date).AddSeconds(2)
while ((Get-Date) -lt $deadline) {
    if ($stream.DataAvailable) {
        $n = $stream.Read($buffer, 0, $buffer.Length)
        $out += [Text.Encoding]::UTF8.GetString($buffer, 0, $n)
    } else {
        Start-Sleep -Milliseconds 100
    }
}

if ($Command -ne "") {
    $writer.WriteLine($Command)
    $deadline = (Get-Date).AddSeconds($WaitSeconds)
    while ((Get-Date) -lt $deadline) {
        if ($stream.DataAvailable) {
            $n = $stream.Read($buffer, 0, $buffer.Length)
            $out += [Text.Encoding]::UTF8.GetString($buffer, 0, $n)
        } else {
            Start-Sleep -Milliseconds 100
        }
    }
}

$client.Close()
$out
