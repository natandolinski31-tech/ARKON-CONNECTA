$ErrorActionPreference = "Stop"
$Root = Split-Path -Parent $MyInvocation.MyCommand.Path
$BinDir = Join-Path $Root "bin"
$Exe = Join-Path $BinDir "nethernet-proxy.exe"
New-Item -ItemType Directory -Force -Path $BinDir | Out-Null
if (-not (Test-Path $Exe)) {
  $release = Invoke-RestMethod -Uri "https://api.github.com/repos/FlowLabsWorks/NetherNetProxy/releases/latest" -Headers @{"User-Agent"="ARKON-CONNECTA"}
  $asset = $release.assets | Where-Object { $_.name -match "windows.*amd64.*\.zip$" } | Select-Object -First 1
  $sums = $release.assets | Where-Object { $_.name -eq "SHA256SUMS" } | Select-Object -First 1
  if (-not $asset -or -not $sums) { throw "Nie znaleziono archiwum Windows AMD64 lub SHA256SUMS." }
  $archive = Join-Path $BinDir $asset.name
  $sumFile = Join-Path $BinDir "SHA256SUMS"
  Invoke-WebRequest $asset.browser_download_url -OutFile $archive
  Invoke-WebRequest $sums.browser_download_url -OutFile $sumFile
  $line = Get-Content $sumFile | Where-Object { $_ -match [regex]::Escape($asset.name) } | Select-Object -First 1
  if (-not $line) { throw "Brak sumy kontrolnej." }
  $expected = ($line -split '\s+')[0].Trim().ToLowerInvariant()
  $actual = (Get-FileHash $archive -Algorithm SHA256).Hash.ToLowerInvariant()
  if ($actual -ne $expected) { Remove-Item $archive -Force; throw "Suma SHA256 nie pasuje." }
  Expand-Archive -Path $archive -DestinationPath $BinDir -Force
  Remove-Item $archive,$sumFile -Force
  $found = Get-ChildItem $BinDir -Filter "nethernet-proxy.exe" -Recurse | Select-Object -First 1
  if ($found -and $found.FullName -ne $Exe) { Copy-Item $found.FullName $Exe -Force }
}
if (-not (Test-Path $Exe)) { throw "Nie znaleziono nethernet-proxy.exe." }
Write-Host "NetherNetProxy gotowy: $Exe" -ForegroundColor Green
