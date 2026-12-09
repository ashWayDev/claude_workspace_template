# env-keys (Windows PowerShell): .env에서 필요한 키만 꺼내 환경변수로 세팅한다.
#
# 사용법 (작업공간 안 어느 폴더에서든, 반드시 dot-source로 부른다):
#   . packages\env-keys\load-env.ps1 KEY [KEY ...]; if ($?) { <키를 쓰는 명령> }
#   . packages\env-keys\load-env.ps1 -Check KEY [KEY ...]
#
# 동작 규칙은 load-env.sh와 같다. 키 값은 출력하지 않는다.
# 실패하면 $LASTEXITCODE를 1(키 없음) 또는 2(경로 오류)로 둔다.

param(
  [switch]$Check,
  [Parameter(ValueFromRemainingArguments = $true)][string[]]$Keys
)

& {
  if (-not $Keys -or $Keys.Count -eq 0) {
    Write-Warning "[env-keys] 사용법: . packages\env-keys\load-env.ps1 [-Check] KEY [KEY ...]"
    $global:LASTEXITCODE = 2; return
  }

  $root = $env:ENV_KEYS_ROOT
  if (-not $root) {
    $dir = (Get-Location).Path
    while ($dir) {
      if (Test-Path (Join-Path $dir '.env.example')) { $root = $dir; break }
      $parent = Split-Path $dir -Parent
      if ($parent -eq $dir) { break }
      $dir = $parent
    }
  }
  if (-not $root -or -not (Test-Path (Join-Path $root '.env.example'))) {
    Write-Warning "[env-keys] .env.example을 찾지 못했다. 작업공간 안에서 실행하거나 ENV_KEYS_ROOT를 지정한다."
    $global:LASTEXITCODE = 2; return
  }
  $example = Join-Path $root '.env.example'
  $envFile = Join-Path $root '.env'

  $status = 0
  foreach ($key in $Keys) {
    if ($key -notmatch '^[A-Za-z_][A-Za-z0-9_]*$') {
      Write-Warning "[env-keys] '$key': 키 이름 형식이 아니다 (영문, 숫자, _ 만)"
      $status = 1; continue
    }
    $pattern = "^\s*(export\s+)?$key\s*="
    if (-not (Select-String -Path $example -Pattern $pattern -Quiet)) {
      Write-Warning "[env-keys] ${key}: .env.example 목록에 없음 → 사용자가 .env.example에 추가해야 함"
      $status = 1; continue
    }

    $val = ''
    if (Test-Path $envFile) {
      $line = Select-String -Path $envFile -Pattern $pattern | Select-Object -Last 1
      if ($line) {
        $val = ($line.Line -replace '^[^=]*=', '').Trim()
        if ($val.Length -ge 2 -and (($val[0] -eq '"' -and $val[-1] -eq '"') -or ($val[0] -eq "'" -and $val[-1] -eq "'"))) {
          $val = $val.Substring(1, $val.Length - 2)
        }
      }
    }

    if (-not $val) {
      if (Test-Path $envFile) {
        Write-Warning "[env-keys] ${key}: .env에 값이 없음 → 사용자가 .env에 값을 적어야 함"
      } else {
        Write-Warning "[env-keys] ${key}: .env 파일이 없음 → 사용자가 .env.example을 복사해 .env를 만들고 값을 적어야 함"
      }
      $status = 1; continue
    }

    if ($Check) {
      [Console]::Error.WriteLine("[env-keys] ${key}: .env에 값 있음")
    } else {
      Set-Item -Path "Env:$key" -Value $val
      [Console]::Error.WriteLine("[env-keys] ${key}: 환경변수로 세팅함")
    }
  }
  $global:LASTEXITCODE = $status
}
