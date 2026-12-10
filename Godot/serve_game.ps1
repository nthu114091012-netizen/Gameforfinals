$ErrorActionPreference = 'Stop'
$root = [System.IO.Path]::GetFullPath((Join-Path $PSScriptRoot 'dist'))
$rootPrefix = $root + [System.IO.Path]::DirectorySeparatorChar
$listener = [System.Net.Sockets.TcpListener]::new([System.Net.IPAddress]::Loopback, 8788)
$listener.Start()
$types = @{ '.html'='text/html; charset=utf-8'; '.js'='text/javascript; charset=utf-8'; '.wasm'='application/wasm'; '.pck'='application/octet-stream'; '.png'='image/png'; '.svg'='image/svg+xml' }
while ($true) {
    $client = $listener.AcceptTcpClient()
    $stream = $null
    try {
        $stream = $client.GetStream()
        $requestBytes = [System.Collections.Generic.List[byte]]::new()
        while ($true) {
            $value = $stream.ReadByte()
            if ($value -lt 0) { break }
            $requestBytes.Add([byte]$value)
            $n = $requestBytes.Count
            if ($n -ge 4 -and $requestBytes[$n-4] -eq 13 -and $requestBytes[$n-3] -eq 10 -and $requestBytes[$n-2] -eq 13 -and $requestBytes[$n-1] -eq 10) { break }
            if ($n -gt 16384) { break }
        }
        $request = [System.Text.Encoding]::ASCII.GetString($requestBytes.ToArray())
        $parts = (($request -split "`r`n",2)[0]) -split ' ',3
        $method = $parts[0]
        $relative = if ($parts.Count -gt 1) { [Uri]::UnescapeDataString(([Uri]::new('http://127.0.0.1' + $parts[1])).AbsolutePath.TrimStart('/')) } else { 'index.html' }
        if ([string]::IsNullOrWhiteSpace($relative)) { $relative = 'index.html' }
        $candidate = [System.IO.Path]::GetFullPath((Join-Path $root $relative))
        $status = '200 OK'; $body = [byte[]]::new(0); $type = 'application/octet-stream'
        if (-not $candidate.StartsWith($rootPrefix,[System.StringComparison]::OrdinalIgnoreCase)) { $status='403 Forbidden'; $body=[System.Text.Encoding]::UTF8.GetBytes('Forbidden'); $type='text/plain; charset=utf-8' }
        elseif (-not (Test-Path -LiteralPath $candidate -PathType Leaf)) { $status='404 Not Found'; $body=[System.Text.Encoding]::UTF8.GetBytes('Not found'); $type='text/plain; charset=utf-8' }
        else { $body=[System.IO.File]::ReadAllBytes($candidate); $ext=[System.IO.Path]::GetExtension($candidate).ToLowerInvariant(); if ($types.ContainsKey($ext)) { $type=$types[$ext] } }
        $header = "HTTP/1.1 $status`r`nContent-Type: $type`r`nContent-Length: $($body.Length)`r`nCache-Control: no-cache`r`nConnection: close`r`n`r`n"
        $headerBytes = [System.Text.Encoding]::ASCII.GetBytes($header)
        $stream.Write($headerBytes,0,$headerBytes.Length)
        if ($method -ne 'HEAD' -and $body.Length -gt 0) { $stream.Write($body,0,$body.Length) }
        $stream.Flush()
    } catch {
        # Ignore a client disconnect and continue serving the next request.
    } finally {
        if ($null -ne $stream) { $stream.Dispose() }
        $client.Dispose()
    }
}
