# Switchboard (github.com/doctly/switchboard) 최신 릴리스를 윈도우에 설치한다.
# 릴리스의 latest.yml에 적힌 sha512로 내려받은 설치 파일을 검증한 뒤 실행한다.
$ErrorActionPreference = 'Stop'

$Repo = 'doctly/switchboard'
$Base = "https://github.com/$Repo/releases/latest/download"
$Work = Join-Path $env:TEMP ("switchboard-" + [guid]::NewGuid())
New-Item -ItemType Directory -Path $Work | Out-Null

try {
    Write-Host '릴리스 정보 확인 중...'
    $Manifest = (Invoke-WebRequest -UseBasicParsing "$Base/latest.yml").Content
    $Version  = [regex]::Match($Manifest, '(?m)^version:\s*(\S+)').Groups[1].Value
    $Expected = [regex]::Match($Manifest, '(?m)^sha512:\s*(\S+)').Groups[1].Value
    if (-not $Expected) { throw 'manifest에서 해시를 찾지 못했다' }

    # 실제 첨부 파일 이름은 manifest의 이름과 다를 수 있어 API에서 .exe를 찾는다
    $Release = Invoke-RestMethod "https://api.github.com/repos/$Repo/releases/latest"
    $Asset = $Release.assets | Where-Object { $_.name -like '*.exe' } | Select-Object -First 1
    if (-not $Asset) { throw '릴리스에서 .exe 설치 파일을 찾지 못했다' }

    $Exe = Join-Path $Work $Asset.name
    Write-Host "Switchboard $Version 내려받는 중..."
    Invoke-WebRequest -UseBasicParsing $Asset.browser_download_url -OutFile $Exe

    $Sha = [System.Security.Cryptography.SHA512]::Create()
    $Stream = [System.IO.File]::OpenRead($Exe)
    try { $Actual = [Convert]::ToBase64String($Sha.ComputeHash($Stream)) } finally { $Stream.Dispose() }
    if ($Actual -ne $Expected) { throw '해시가 맞지 않는다. 설치를 중단한다.' }
    Write-Host '해시 확인 완료'

    Write-Host '설치 프로그램 실행 중...'
    Start-Process -FilePath $Exe -Wait
    Write-Host '설치 완료. 시작 메뉴에서 Switchboard를 실행한다.'
}
finally {
    Remove-Item -Recurse -Force $Work -ErrorAction SilentlyContinue
}
