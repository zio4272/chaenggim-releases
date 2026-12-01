# 챙김이 한 줄 설치 (윈도우 PowerShell)
#   irm https://chaenggim.doroha.co.kr/i.ps1 | iex   (→ GitHub zio4272/chaenggim-releases 최신 install.ps1)
$ErrorActionPreference = 'Stop'
$base = if ($env:CHAENGGIM_DOWNLOAD_BASE) { $env:CHAENGGIM_DOWNLOAD_BASE } else { 'https://github.com/zio4272/chaenggim-releases/releases/latest/download' }
$dir = Join-Path $HOME '.chaenggim\bin'
$bin = Join-Path $dir 'chaenggim.exe'
New-Item -ItemType Directory -Force -Path $dir | Out-Null
Write-Host '챙김이 받는 중 (windows-x64)…'
Invoke-WebRequest -UseBasicParsing "$base/chaenggim-windows-x64.exe" -OutFile $bin
$userPath = [Environment]::GetEnvironmentVariable('Path', 'User')
if (-not ($userPath -split ';' | Where-Object { $_ -eq $dir })) {
  [Environment]::SetEnvironmentVariable('Path', "$userPath;$dir", 'User')
}
Write-Host "✓ 챙김이 설치 끝: $bin"
# 이어서 연결 코드(6자리)를 찍고 바로 끝낸다. 기다리기 · AI 훅 걸기는 뒤에서. 이미 연결된 기기면 건너뛴다
& $bin login --if-new --detach
