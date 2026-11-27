$ErrorActionPreference = 'Stop'
$arenaProject = Join-Path $PSScriptRoot 'push-arena'
$arenaUrl = 'http://localhost:4173'

function Test-ArenaServer {
    try {
        $arenaResponse = Invoke-WebRequest -Uri $arenaUrl -UseBasicParsing -TimeoutSec 2
        return $arenaResponse.StatusCode -eq 200 -and $arenaResponse.Content.Contains('Push Arena')
    } catch {
        return $false
    }
}

try {
    if (-not (Test-ArenaServer)) {
        $arenaNode = (Get-Command node -ErrorAction Stop).Source
        $arenaProcess = Start-Process -FilePath $arenaNode -ArgumentList 'server.mjs' -WorkingDirectory $arenaProject -WindowStyle Hidden -PassThru -RedirectStandardOutput (Join-Path $arenaProject 'local-server.log') -RedirectStandardError (Join-Path $arenaProject 'local-server-error.log')
        $arenaReady = $false
        for ($arenaAttempt = 0; $arenaAttempt -lt 20; $arenaAttempt++) {
            Start-Sleep -Milliseconds 300
            if (Test-ArenaServer) { $arenaReady = $true; break }
            if ($arenaProcess.HasExited) { break }
        }
        if (-not $arenaReady) {
            throw 'Server ishga tushmadi. push-arena/local-server-error.log faylini tekshiring.'
        }
    }
    Write-Host "Push Arena tayyor: $arenaUrl" -ForegroundColor Green
    Start-Process -FilePath $arenaUrl
} catch {
    Write-Host "Xatolik: $($_.Exception.Message)" -ForegroundColor Red
    Write-Host 'React kerak emas. Kompyuterda Node.js mavjudligini tekshiring.'
    exit 1
}
