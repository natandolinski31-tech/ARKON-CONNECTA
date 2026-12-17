param(
    [Parameter(Mandatory=$true)][string]$Server,
    [Parameter(Mandatory=$true)][int]$Port
)
$ErrorActionPreference = "Stop"
$Root = Split-Path -Parent $MyInvocation.MyCommand.Path
$BinDir = Join-Path $Root "bin"
$Exe = Join-Path $BinDir "nethernet-proxy.exe"
New-Item -ItemType Directory -Force -Path $BinDir | Out-Null

if (-not (Test-Path $Exe)) {
    Write-Host "Pobieram oficjalny NetherNetProxy..." -ForegroundColor Cyan
    $release = Invoke-RestMethod -Uri "https://api.github.com/repos/FlowLabsWorks/NetherNetProxy/releases/latest" -Headers @{"User-Agent"="ARKON-CONNECTA"}
    $asset = $release.assets | Where-Object { $_.name -match "windows-amd64.*\.zip$" -or $_.name -match "windows.*amd64.*\.zip$" } | Select-Object -First 1
    $sums = $release.assets | Where-Object { $_.name -eq "SHA256SUMS" } | Select-Object -First 1
    if (-not $asset -or -not $sums) { throw "Nie znaleziono archiwum Windows AMD64 lub SHA256SUMS w najnowszym wydaniu." }
    $archive = Join-Path $BinDir $asset.name
    $sumFile = Join-Path $BinDir "SHA256SUMS"
    Invoke-WebRequest -Uri $asset.browser_download_url -OutFile $archive
    Invoke-WebRequest -Uri $sums.browser_download_url -OutFile $sumFile
    $expectedLine = Get-Content $sumFile | Where-Object { $_ -match [regex]::Escape($asset.name) } | Select-Object -First 1
    if (-not $expectedLine) { throw "Brak sumy kontrolnej dla $($asset.name)." }
    $expected = ($expectedLine -split '\s+')[0].Trim()
    $actual = (Get-FileHash -Algorithm SHA256 $archive).Hash.ToLowerInvariant()
    if ($actual -ne $expected.ToLowerInvariant()) { Remove-Item $archive -Force; throw "Suma SHA256 nie pasuje. Przerwano." }
    Expand-Archive -Path $archive -DestinationPath $BinDir -Force
    Remove-Item $archive,$sumFile -Force
}
if (-not (Test-Path $Exe)) {
    $found = Get-ChildItem -Path $BinDir -Filter "nethernet-proxy.exe" -Recurse | Select-Object -First 1
    if ($found) { Copy-Item $found.FullName $Exe -Force }
}
if (-not (Test-Path $Exe)) { throw "Nie znaleziono nethernet-proxy.exe po rozpakowaniu." }

$target = "{0}:{1}" -f $Server,$Port
Write-Host "Sprawdzam serwer $target..." -ForegroundColor Cyan
& $Exe -check -server $target
if ($LASTEXITCODE -ne 0) {
    Write-Host "Serwer nie przeszedl testu NetherNet. Proxy nie zostalo uruchomione." -ForegroundColor Red
    exit $LASTEXITCODE
}
Write-Host "Uruchamiam ARKON CONNECTA. Zatrzymanie: Ctrl+C." -ForegroundColor Green
& $Exe -v -server $target
exit $LASTEXITCODE
