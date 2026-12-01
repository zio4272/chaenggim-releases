# 챙김이 한 줄 설치 (윈도우 PowerShell)
#   irm https://chaenggim.doroha.co.kr/i.ps1 | iex   (→ GitHub zio4272/chaenggim-releases 최신 install.ps1)
$ErrorActionPreference = 'Stop'
$base = if ($env:CHAENGGIM_DOWNLOAD_BASE) { $env:CHAENGGIM_DOWNLOAD_BASE } else { 'https://github.com/zio4272/chaenggim-releases/releases/latest/download' }
$dir = Join-Path $HOME '.chaenggim\bin'
$bin = Join-Path $dir 'chaenggim.exe'
New-Item -ItemType Directory -Force -Path $dir | Out-Null
Write-Host '챙김이 받는 중 (windows-x64)…'
$file = 'chaenggim-windows-x64.exe'
$tmp = Join-Path $dir ".download-$PID.exe"
Invoke-WebRequest -UseBasicParsing "$base/$file" -OutFile $tmp
# 받은 파일이 올린 것과 같은지. 목록을 못 받았거나 이 파일이 없으면 설치하지 않는다 (보안 점검 A3)
try { $sums = (Invoke-WebRequest -UseBasicParsing "$base/SHA256SUMS").Content } catch { $sums = '' }
if ($sums -is [byte[]]) { $sums = [Text.Encoding]::UTF8.GetString($sums) }
$want = ($sums -split "`n" | ForEach-Object { $p = $_.Trim() -split '\s+'; if ($p.Count -ge 2 -and $p[1] -eq $file) { $p[0] } } | Select-Object -First 1)
if (-not $want) { Remove-Item -Force $tmp; throw '챙김이: 확인용 체크섬을 못 받았어. 인터넷 확인하고 다시 해 줘' }
$got = (Get-FileHash -Algorithm SHA256 $tmp).Hash
if ($got.ToLower() -ne $want.ToLower()) { Remove-Item -Force $tmp; throw '챙김이: 받은 파일이 깨졌어. 다시 해 줘' }
Move-Item -Force $tmp $bin
$userPath = [Environment]::GetEnvironmentVariable('Path', 'User')
if (-not ($userPath -split ';' | Where-Object { $_ -eq $dir })) {
  [Environment]::SetEnvironmentVariable('Path', "$userPath;$dir", 'User')
}
Write-Host "✓ 챙김이 설치 끝: $bin"
# 이어서 연결 코드(6자리)를 찍고 바로 끝낸다. 기다리기 · AI 훅 걸기는 뒤에서. 이미 연결된 기기면 건너뛴다
& $bin login --if-new --detach
