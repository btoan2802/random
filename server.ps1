param(
    [int]$Port = 8000
)

$ErrorActionPreference = 'Stop'
Set-Location -Path $PSScriptRoot

$mimeTypes = @{
    '.html'  = 'text/html; charset=utf-8'
    '.htm'   = 'text/html; charset=utf-8'
    '.js'    = 'application/javascript; charset=utf-8'
    '.mjs'   = 'application/javascript; charset=utf-8'
    '.css'   = 'text/css; charset=utf-8'
    '.json'  = 'application/json; charset=utf-8'
    '.png'   = 'image/png'
    '.jpg'   = 'image/jpeg'
    '.jpeg'  = 'image/jpeg'
    '.gif'   = 'image/gif'
    '.svg'   = 'image/svg+xml'
    '.ico'   = 'image/x-icon'
    '.woff2' = 'font/woff2'
    '.woff'  = 'font/woff'
    '.ttf'   = 'font/ttf'
    '.mp3'   = 'audio/mpeg'
    '.wav'   = 'audio/wav'
}

$listener = New-Object System.Net.HttpListener
$prefix = "http://localhost:$Port/"

try {
    $listener.Prefixes.Add($prefix)
    $listener.Start()
} catch {
    Write-Host "Cong $Port da bi chiem, dang thu cong 8080..." -ForegroundColor Yellow
    $Port = 8080
    $prefix = "http://localhost:$Port/"
    $listener = New-Object System.Net.HttpListener
    $listener.Prefixes.Add($prefix)
    $listener.Start()
}

Write-Host "========================================================" -ForegroundColor Cyan
Write-Host "  SERVER WHEEL OF NAMES DANG CHAY TAI: $prefix" -ForegroundColor Green
Write-Host "  (Khong can cai Python hay Node.js!)" -ForegroundColor Gray
Write-Host "  De dung server, hay dong cua so nay." -ForegroundColor Yellow
Write-Host "========================================================" -ForegroundColor Cyan

Start-Process $prefix

while ($listener.IsListening) {
    try {
        $context = $listener.GetContext()
        $request = $context.Request
        $response = $context.Response

        $urlPath = $request.Url.LocalPath.TrimStart('/')
        if ([string]::IsNullOrEmpty($urlPath) -or $urlPath -eq 'index.html') {
            $urlPath = 'index.html'
        }

        # URL decode
        $localPath = [System.Uri]::UnescapeDataString($urlPath).Replace('/', '\')
        $fullPath = [System.IO.Path]::Combine($PSScriptRoot, $localPath)

        if ((Test-Path -Path $fullPath -PathType Leaf)) {
            $ext = [System.IO.Path]::GetExtension($fullPath).ToLower()
            $mime = $mimeTypes[$ext]
            if (-not $mime) { $mime = 'application/octet-stream' }

            $response.ContentType = $mime
            $response.StatusCode = 200

            # CORS headers
            $response.AddHeader("Access-Control-Allow-Origin", "*")

            $bytes = [System.IO.File]::ReadAllBytes($fullPath)
            $response.ContentLength64 = $bytes.Length
            $response.OutputStream.Write($bytes, 0, $bytes.Length)
        } else {
            # Fallback to index.html for SPA router
            $indexPath = [System.IO.Path]::Combine($PSScriptRoot, 'index.html')
            if (Test-Path $indexPath) {
                $response.ContentType = 'text/html; charset=utf-8'
                $response.StatusCode = 200
                $bytes = [System.IO.File]::ReadAllBytes($indexPath)
                $response.ContentLength64 = $bytes.Length
                $response.OutputStream.Write($bytes, 0, $bytes.Length)
            } else {
                $response.StatusCode = 404
                $buf = [System.Text.Encoding]::UTF8.GetBytes("404 Not Found")
                $response.OutputStream.Write($buf, 0, $buf.Length)
            }
        }
        $response.Close()
    } catch {
        # ignore client disconnects
    }
}
