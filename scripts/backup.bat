@echo off
REM CAutoD MySQL Backup Script - Final Fixed Version
setlocal enabledelayedexpansion

REM Determine environment
set ENV_TARGET=%1
if /i "%ENV_TARGET%"=="" set ENV_TARGET=dev
if /i "%ENV_TARGET%"=="dev" (
    set ENV_FILE=.env.dev
    echo Running in 'dev' environment.
) else if /i "%ENV_TARGET%"=="prod" (
    set ENV_FILE=.env.prod
    echo Running in 'prod' environment.
) else (
    echo Error: Invalid environment '%ENV_TARGET%'. Use 'dev' or 'prod'.
    exit /b 1
)

REM Load environment configuration
if exist "%ENV_FILE%" (
    for /f "usebackq tokens=1,2 delims==" %%a in ("%ENV_FILE%") do (
        if not "%%b"=="" (
            set %%a=%%b
        )
    )
) else (
    echo Error: Environment file '%ENV_FILE%' not found.
    exit /b 1
)

REM Set defaults
if not defined DB_USER set DB_USER=lwx
if not defined DB_PASS set DB_PASS=i4AIi4AI
if not defined DB_HOST set DB_HOST=localhost
if not defined DB_PORT set DB_PORT=3306
if not defined DB_NAME set DB_NAME=CAutoD
if not defined CONTAINER_NAME set CONTAINER_NAME=mysql-dev
if not defined BACKUP_ROOT set BACKUP_ROOT=.\backups
if not defined RETAIN_DAYS set RETAIN_DAYS=30
if not defined LOG_DIR set LOG_DIR=.\logs\backup
if not defined BACKUP_USER set BACKUP_USER=backup_user
if not defined BACKUP_PASS set BACKUP_PASS=backup_password123

REM Initialize
set TIMESTAMP=%date:~0,4%%date:~5,2%%date:~8,2%_%time:~0,2%%time:~3,2%%time:~6,2%
set TIMESTAMP=%TIMESTAMP: =0%
set BACKUP_DATE_DIR=%BACKUP_ROOT%\%date:~0,4%%date:~5,2%%date:~8,2%
set LOG_FILE=%LOG_DIR%\backup_%TIMESTAMP%.log

REM Create directories
if not exist "%BACKUP_DATE_DIR%" mkdir "%BACKUP_DATE_DIR%" 2>nul
if not exist "%LOG_DIR%" mkdir "%LOG_DIR%" 2>nul

echo ================ Auto Backup Started [%date% %time%] ================
echo ================ Auto Backup Started [%date% %time%] ================ >> "%LOG_FILE%"

REM Check Docker
if not exist "%LOG_DIR%" mkdir "%LOG_DIR%" 2>nul

REM Check Docker
docker --version >nul 2>&1
if errorlevel 1 (
    echo ERROR: Docker not installed or not available
    exit /b 1
)

REM Check container
docker ps --format "{{.Names}}" | findstr /i "%CONTAINER_NAME%" >nul
if errorlevel 1 (
    echo ERROR: Container %CONTAINER_NAME% is not running >> "%LOG_FILE%"
    echo ERROR: Container %CONTAINER_NAME% is not running
    exit /b 1
)

echo [%time%] Container check passed >> "%LOG_FILE%"

REM Test backup user connectivity
echo [%time%] Testing backup user connectivity... >> "%LOG_FILE%"
docker exec "%CONTAINER_NAME%" mysql -h 127.0.0.1 --port=3306 -u %BACKUP_USER% --password=%BACKUP_PASS% -e "SELECT 1;" >nul 2>&1
if errorlevel 1 (
    echo ERROR: Cannot connect to database >> "%LOG_FILE%"
    echo ERROR: Cannot connect to database
    exit /b 1
)

echo [%time%] Database connectivity confirmed >> "%LOG_FILE%"

REM Execute backup
set BACKUP_FILE=%BACKUP_DATE_DIR%\full_%TIMESTAMP%.sql
set COMPRESSED_FILE=%BACKUP_FILE%.gz

echo [%time%] Starting backup... >> "%LOG_FILE%"
echo [%time%] Executing mysqldump...

docker exec "%CONTAINER_NAME%" mysqldump -h 127.0.0.1 --port=3306 -u %BACKUP_USER% --password=%BACKUP_PASS% --single-transaction --routines --events --triggers --databases %DB_NAME% > "%BACKUP_FILE%"

if errorlevel 1 (
    echo [%time%] ERROR: Backup failed >> "%LOG_FILE%"
    echo ERROR: Backup failed
    exit /b 1
)

REM Check file size and compress
for %%F in ("%BACKUP_FILE%") do set FILE_SIZE=%%~zF
set /a FILE_SIZE_MB=!FILE_SIZE!/1024/1024

echo [%time%] Backup successful - File: %BACKUP_FILE% Size: !FILE_SIZE_MB! MB
echo [%time%] Backup successful - File: %BACKUP_FILE% Size: !FILE_SIZE_MB! MB >> "%LOG_FILE%"

REM Cleanup old backups
echo [%time%] Cleaning expired backups... >> "%LOG_FILE%"
forfiles /p "%BACKUP_ROOT%" /m "*.sql*" /d -%RETAIN_DAYS% /c "cmd /c echo Deleting expired backup: @path && del /q @path" 2>nul >> "%LOG_FILE%"

REM Database cleanup (optional)
if "%AUTO_CLEANUP%"=="true" (
    echo [%time%] Executing database cleanup... >> "%LOG_FILE%"
    set CLEANUP_SQL=SET FOREIGN_KEY_CHECKS = 0; TRUNCATE TABLE %DB_NAME%.optimization_results; TRUNCATE TABLE %DB_NAME%.geometry_results; TRUNCATE TABLE %DB_NAME%.tasks; TRUNCATE TABLE %DB_NAME%.conversations; SET FOREIGN_KEY_CHECKS = 1;
    docker exec "%CONTAINER_NAME%" mysql -h 127.0.0.1 --port=3306 -u %DB_USER% --password=%DB_PASS% -e "%CLEANUP_SQL%"
    if errorlevel 1 (
        echo Database cleanup failed! Exit code: %errorlevel% >> "%LOG_FILE%"
    ) else (
        echo Successfully cleaned tables >> "%LOG_FILE%"
    )
)

echo ================ Backup Completed ================
echo ================ Backup Completed ================ >> "%LOG_FILE%"

echo.
echo Backup completed successfully!
echo File: %BACKUP_FILE%
echo Log: %LOG_FILE%

endlocal