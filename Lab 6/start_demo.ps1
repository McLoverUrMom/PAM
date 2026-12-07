param(
    [switch]$PrepareOnly
)

$ErrorActionPreference = 'Stop'
$lab = Split-Path -Parent $MyInvocation.MyCommand.Path
$server = Join-Path $lab 'server'
$app = Join-Path $lab 'eventhub'
$flutter = 'D:\VScode\FlutterSDK\flutter\bin\flutter.bat'
$dart = 'D:\VScode\FlutterSDK\flutter\bin\cache\dart-sdk\bin\dart.exe'
$baseUrl = 'http://127.0.0.1:8096'

if (-not (Test-Path -LiteralPath $flutter) -or -not (Test-Path -LiteralPath $dart)) {
    throw 'Flutter SDK не найден. Укажите пути $flutter и $dart в start_demo.ps1.'
}

try {
    Invoke-RestMethod "$baseUrl/health" -TimeoutSec 1 | Out-Null
    throw 'Порт 8096 уже занят. Закройте предыдущий сервер и повторите запуск.'
} catch [System.Net.WebException] {
    # Порт свободен: сервер будет запущен ниже.
}

$env:PORT = '8096'
$serverProcess = Start-Process -FilePath $dart -ArgumentList 'run', 'bin/server.dart' -WorkingDirectory $server -WindowStyle Hidden -PassThru

try {
    $ready = $false
    for ($attempt = 0; $attempt -lt 40; $attempt++) {
        if ($serverProcess.HasExited) {
            throw 'Backend завершился до запуска. Проверьте зависимости сервера.'
        }
        try {
            $health = Invoke-RestMethod "$baseUrl/health" -TimeoutSec 1
            if ($health.status -eq 'ok') {
                $ready = $true
                break
            }
        } catch {
            Start-Sleep -Milliseconds 500
        }
    }
    if (-not $ready) { throw 'Backend не ответил на /health за 20 секунд.' }

    Push-Location $server
    try {
        & $dart run bin/seed_demo.dart $baseUrl
        if ($LASTEXITCODE -ne 0) { throw 'Не удалось подготовить демонстрационные данные.' }
    } finally {
        Pop-Location
    }

    if (-not $PrepareOnly) {
        $env:GIT_CONFIG_COUNT = '1'
        $env:GIT_CONFIG_KEY_0 = 'safe.directory'
        $env:GIT_CONFIG_VALUE_0 = 'D:/VScode/FlutterSDK/flutter'
        Push-Location $app
        try {
            Write-Host 'Откройте http://127.0.0.1:8097 в Chrome или Edge, когда Flutter сообщит, что сервер запущен.'
            Write-Host 'Для завершения нажмите q в этом окне.'
            & $flutter run -d web-server --web-hostname=127.0.0.1 --web-port=8097 --no-pub --dart-define="API_BASE_URL=$baseUrl"
        } finally {
            Pop-Location
        }
    }
} finally {
    if (-not $serverProcess.HasExited) {
        Stop-Process -Id $serverProcess.Id
    }
}
