@echo off
chcp 65001 >nul
setlocal enabledelayedexpansion

REM Конфигурация
set "APP_NAME=ФОРИК"
set "APP_EXE=ComplaintApp.exe"
set "VERSION_URL=https://ваш-сайт.netlify.app/api/version.json"
set "DOWNLOAD_URL=https://github.com/yourusername/forik/releases/latest/download/ComplaintApp.exe"
set "APP_DIR=%LOCALAPPDATA%\ФОРИК"
set "TEMP_DIR=%TEMP%\ФОРИК"

REM Создаем директории
if not exist "%APP_DIR%" mkdir "%APP_DIR%"
if not exist "%TEMP_DIR%" mkdir "%TEMP_DIR%"

echo.
echo ==================================================
echo   %APP_NAME% Лаунчер v1.0.0
echo ==================================================
echo.

REM Проверка интернета
powershell -Command "Test-NetConnection -ComputerName google.com -Port 80 -InformationLevel Quiet" >nul 2>&1
if errorlevel 1 (
    echo ⚠️  Нет подключения к интернету. Запускаю локальную версию...
    goto :launch
)

REM Получение версии
echo ℹ️  Проверяю обновления...
for /f "tokens=*" %%i in ('powershell -Command "try { (Invoke-RestMethod -Uri '%VERSION_URL%' -TimeoutSec 5).version } catch { '' }"') do set "LATEST_VERSION=%%i"

if "!LATEST_VERSION!"=="" (
    echo ⚠️  Не удалось проверить обновления. Запускаю локальную версию...
    goto :launch
)

REM Получение локальной версии
set "LOCAL_VERSION="
if exist "%APP_DIR%\version.txt" (
    set /p LOCAL_VERSION=<"%APP_DIR%\version.txt"
)

echo ℹ️  Последняя версия: !LATEST_VERSION!
if not "!LOCAL_VERSION!"=="" (
    echo ℹ️  Локальная версия: !LOCAL_VERSION!
)

REM Проверка обновления
if not "!LOCAL_VERSION!"=="!LATEST_VERSION!" (
    echo ⚠️  Обнаружена новая версия!
    set /p "UPDATE=Скачать и обновить? (y/n): "
    if /i "!UPDATE!"=="y" (
        echo ⬇️  Начинаю скачивание...
        powershell -Command "Invoke-WebRequest -Uri '%DOWNLOAD_URL%' -OutFile '%APP_DIR%\%APP_EXE%'"
        if errorlevel 1 (
            echo ❌ Ошибка при скачивании. Запускаю текущую версию...
        ) else (
            echo !LATEST_VERSION! > "%APP_DIR%\version.txt"
            echo ✅ Обновление завершено!
        )
    ) else (
        echo ℹ️  Обновление пропущено.
    )
) else (
    echo ✅ У вас установлена последняя версия!
)

:launch
echo.
echo ℹ️  Запускаю приложение...
if exist "%APP_DIR%\%APP_EXE%" (
    start "" "%APP_DIR%\%APP_EXE%"
    echo.
    echo ✅ Приложение запущено!
) else (
    echo ❌ Приложение не найдено!
    echo.
    echo Скачайте приложение с сайта и запустите лаунчер снова.
)

echo.
pause

