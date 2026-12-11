param([int]$Port = 8123, [switch]$NoOpen)

$ErrorActionPreference = 'SilentlyContinue'
[Console]::Title = 'Stardust Christmas Tree - close this window to stop'
$root = Split-Path -Parent $MyInvocation.MyCommand.Path

$mime = @{
  '.html' = 'text/html; charset=utf-8'
  '.htm'  = 'text/html; charset=utf-8'
  '.js'   = 'text/javascript; charset=utf-8'
  '.mjs'  = 'text/javascript; charset=utf-8'
  '.wasm' = 'application/wasm'
  '.task' = 'application/octet-stream'
  '.json' = 'application/json; charset=utf-8'
  '.png'  = 'image/png'
  '.jpg'  = 'image/jpeg'
  '.txt'  = 'text/plain; charset=utf-8'
}

try {
  $listener = New-Object System.Net.Sockets.TcpListener([System.Net.IPAddress]::Loopback, $Port)
  $listener.Start()
} catch {
  Write-Host ''
  Write-Host 'Port ' $Port ' is busy. Close the old window first, or restart the computer.' -ForegroundColor Yellow
  Write-Host ''
  Read-Host 'Press Enter to exit'
  exit 1
}

Write-Host ''
Write-Host '  Stardust Christmas Tree - offline preview' -ForegroundColor Cyan
Write-Host '  http://127.0.0.1:' $Port '/' -ForegroundColor Green
Write-Host '  Local only. Nothing is sent to the internet.' -ForegroundColor DarkGray
Write-Host '  Close this window to stop the server.' -ForegroundColor DarkGray
Write-Host ''

if (-not $NoOpen) { Start-Process ("http://127.0.0.1:" + $Port + "/") }

while ($true) {
  $client = $listener.AcceptTcpClient()
  try {
    $stream = $client.GetStream()
    $stream.ReadTimeout = 5000
    $reader = New-Object System.IO.StreamReader($stream, [System.Text.Encoding]::ASCII, $false, 8192, $true)

    $requestLine = $reader.ReadLine()
    while ($true) {
      $h = $reader.ReadLine()
      if ([string]::IsNullOrEmpty($h)) { break }
    }

    $method = 'GET'
    $rawPath = '/'
    if ($requestLine) {
      $parts = $requestLine.Split(' ')
      if ($parts.Length -ge 2) { $method = $parts[0]; $rawPath = $parts[1] }
    }

    $rawPath = $rawPath.Split('?')[0]
    $rawPath = [System.Uri]::UnescapeDataString($rawPath)
    if ($rawPath -eq '/' -or $rawPath -eq '') { $rawPath = '/index.html' }

    $rel = $rawPath.TrimStart('/').Replace('/', '\')
    $file = Join-Path $root $rel

    if ($rel -notmatch '\.\.' -and (Test-Path -LiteralPath $file -PathType Leaf)) {
      $bytes = [System.IO.File]::ReadAllBytes($file)
      $ext = [System.IO.Path]::GetExtension($file).ToLower()
      $ct = $mime[$ext]
      if (-not $ct) { $ct = 'application/octet-stream' }

      $head = 'HTTP/1.1 200 OK' + "`r`n" +
              'Content-Type: ' + $ct + "`r`n" +
              'Content-Length: ' + $bytes.Length + "`r`n" +
              'Cache-Control: no-cache' + "`r`n" +
              'Connection: close' + "`r`n`r`n"
      $hb = [System.Text.Encoding]::ASCII.GetBytes($head)
      $stream.Write($hb, 0, $hb.Length)
      if ($method -ne 'HEAD') { $stream.Write($bytes, 0, $bytes.Length) }
      $stream.Flush()
    } else {
      $body = [System.Text.Encoding]::ASCII.GetBytes('not found')
      $head = 'HTTP/1.1 404 Not Found' + "`r`n" +
              'Content-Type: text/plain' + "`r`n" +
              'Content-Length: ' + $body.Length + "`r`n" +
              'Connection: close' + "`r`n`r`n"
      $hb = [System.Text.Encoding]::ASCII.GetBytes($head)
      $stream.Write($hb, 0, $hb.Length)
      if ($method -ne 'HEAD') { $stream.Write($body, 0, $body.Length) }
      $stream.Flush()
    }
  } catch { }
  $client.Close()
}