param(
    [Parameter(Mandatory=$true)][string]$Text,
    [int]$Port = 4444,
    [int]$DelayMs = 35
)

$map = @{
    ' ' = 'spc'; '.' = 'dot'; '/' = 'slash'; '-' = 'minus'; '=' = 'equal';
    ',' = 'comma'; ';' = 'semicolon'; "'" = 'apostrophe'; '\' = 'backslash';
    '_' = @('shift','minus'); ':' = @('shift','semicolon'); '!' = @('shift','1');
    '?' = @('shift','slash'); '@' = @('shift','2'); '#' = @('shift','3');
    '$' = @('shift','4'); '%' = @('shift','5'); '^' = @('shift','6');
    '&' = @('shift','7'); '*' = @('shift','8'); '(' = @('shift','9');
    ')' = @('shift','0'); '+' = @('shift','equal'); '"' = @('shift','apostrophe');
    '<' = @('shift','comma'); '>' = @('shift','dot'); '|' = @('shift','backslash');
    '~' = @('shift','grave'); '`' = 'grave'
}

function Key-Event([string]$Key, [bool]$Down) {
    $ev = '{"type":"key","data":{"down":' + $Down.ToString().ToLower() + ',"key":{"type":"qcode","data":"' + $Key + '"}}}'
    return $ev
}

$c = New-Object System.Net.Sockets.TcpClient('127.0.0.1', $Port)
$s = $c.GetStream()
$r = New-Object System.IO.StreamReader($s)
$w = New-Object System.IO.StreamWriter($s)
$w.AutoFlush = $true
Start-Sleep -Milliseconds 250
$null = $r.ReadLine()
$w.WriteLine('{"execute":"qmp_capabilities"}')
Start-Sleep -Milliseconds 150
while ($s.DataAvailable) { $null = $r.ReadLine() }

foreach ($ch in $Text.ToCharArray()) {
    $cch = [string]$ch
    $keys = @()
    if ($map.ContainsKey($cch)) {
        $m = $map[$cch]
        if ($m -is [array]) { $keys = $m } else { $keys = @($m) }
    } elseif ($cch -match '^[a-z0-9]$') {
        $keys = @($cch)
    } elseif ($cch -match '^[A-Z]$') {
        $keys = @('shift', $cch.ToLower())
    } else {
        continue
    }
    $events = @()
    for ($i = 0; $i -lt $keys.Count; $i++) {
        $events += Key-Event $keys[$i] $true
    }
    for ($i = $keys.Count - 1; $i -ge 0; $i--) {
        $events += Key-Event $keys[$i] $false
    }
    $json = '{"execute":"input-send-event","arguments":{"events":[' + ($events -join ',') + ']}}'
    $w.WriteLine($json)
    Start-Sleep -Milliseconds $DelayMs
}
$c.Close()
Write-Output "Texto enviado: $Text"
