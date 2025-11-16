@echo off
setlocal enabledelayedexpansion

set ENV_DEV=.env.dev
set ENV_PROD=.env.prod
set COMPOSE_DEV=docker-compose.dev.yml
set COMPOSE_PROD=docker-compose.prod.yml

if "%1"=="help" goto show_help
if "%1"=="" goto show_help
if "%1"=="-h" goto show_help
if "%1"=="--help" goto show_help

if "%1"=="dev-start" goto dev_start
if "%1"=="dev-stop" goto dev_stop
if "%1"=="dev-logs" goto dev_logs
if "%1"=="dev-health" goto dev_health
if "%1"=="dev-clean" goto dev_clean
if "%1"=="prod-start" goto prod_start
if "%1"=="prod-stop" goto prod_stop
if "%1"=="prod-logs" goto prod_logs
if "%1"=="prod-health" goto prod_health
if "%1"=="prod-clean" goto prod_clean
if "%1"=="backup" goto backup
if "%1"=="restore" goto restore
if "%1"=="test-config" goto test_config


echo Unknown command: %1
echo Run 'make.bat help' to see available commands
exit /b 1

:show_help
echo.
echo CAutoD MySQL Docker Management Script (Windows)
echo.
echo Development Commands:
echo   make.bat dev-start       Start development environment
echo   make.bat dev-stop        Stop development environment  
echo   make.bat dev-logs        View development logs
echo   make.bat dev-health      Check development health
echo   make.bat dev-clean       Clean development data
echo.
echo Production Commands:
echo   make.bat prod-start      Start production environment
echo   make.bat prod-stop       Stop production environment
echo   make.bat prod-logs       View production logs
echo   make.bat prod-health     Check production health
echo   make.bat prod-clean      Clean production data
echo.

echo Utility Commands:
echo   make.bat backup          Create database backup
echo   make.bat restore         Restore database from backup
echo   make.bat test-config     Test configuration files
echo   make.bat help            Show this help
echo.
echo Environment Variables (configured in .env files):
echo   Check your .env.dev or .env.prod files for port configurations
echo.
goto :eof

:dev_start
echo Starting MySQL development environment...
if not exist "%ENV_DEV%" (
    echo Creating development config file...
    copy .env.example "%ENV_DEV%" >nul 2>&1
)
docker compose --env-file "%ENV_DEV%" -f "%COMPOSE_DEV%" up -d
echo Development environment started!
echo Adminer: http://localhost:%ADMINER_PORT%
echo MySQL: localhost:%MYSQL_PORT%
goto :eof

:dev_stop
echo Stopping MySQL development environment...
docker compose --env-file "%ENV_DEV%" -f "%COMPOSE_DEV%" down
echo Development environment stopped!
goto :eof

:dev_logs
echo Viewing development logs...
docker compose --env-file "%ENV_DEV%" -f "%COMPOSE_DEV%" logs -f mysql
goto :eof

:dev_health
echo Checking development health...
docker compose --env-file "%ENV_DEV%" -f "%COMPOSE_DEV%" exec mysql mysqladmin ping -h localhost
if errorlevel 1 (
    echo Health check failed
) else (
    echo Health check passed
)
docker compose --env-file "%ENV_DEV%" -f "%COMPOSE_DEV%" ps
goto :eof

:dev_clean
echo Cleaning development environment...
echo WARNING: This will delete all development data!
set /p confirm=Continue? (y/N): 
if /i not "%confirm%"=="y" (
    echo Cancelled
    goto :eof
)
docker compose --env-file "%ENV_DEV%" -f "%COMPOSE_DEV%" down -v --remove-orphans
docker volume prune -f
echo Development environment cleaned!
goto :eof

:prod_start
echo Starting MySQL production environment...
if not exist "%ENV_PROD%" (
    echo Please edit %ENV_PROD% with production passwords
    copy .env.example "%ENV_PROD%" >nul 2>&1
)
docker compose --env-file "%ENV_PROD%" -f "%COMPOSE_PROD%" up -d
echo Production environment started!
goto :eof

:prod_stop
echo Stopping MySQL production environment...
docker compose --env-file "%ENV_PROD%" -f "%COMPOSE_PROD%" down
echo Production environment stopped!
goto :eof

:prod_logs
echo Viewing production logs...
docker compose --env-file "%ENV_PROD%" -f "%COMPOSE_PROD%" logs -f mysql
goto :eof

:prod_health
echo Checking production health...
docker compose --env-file "%ENV_PROD%" -f "%COMPOSE_PROD%" exec mysql mysqladmin ping -h localhost
if errorlevel 1 (
    echo Health check failed
) else (
    echo Health check passed
)
docker compose --env-file "%ENV_PROD%" -f "%COMPOSE_PROD%" ps
goto :eof

:prod_clean
echo Cleaning production environment...
echo WARNING: This will delete all production data!
set /p confirm=Continue? (y/N): 
if /i not "%confirm%"=="y" (
    echo Cancelled
    goto :eof
)
docker compose --env-file "%ENV_PROD%" -f "%COMPOSE_PROD%" down -v --remove-orphans
docker volume prune -f
echo Production environment cleaned!
goto :eof

:backup
echo Creating database backup...
if not exist "backups" mkdir backups
if exist "scripts\backup.bat" (
    call scripts\backup.bat
) else (
    echo Backup script not found!
    exit /b 1
)
goto :eof

:restore
echo Starting database restore...
if exist "scripts\restore.bat" (
    call scripts\restore.bat
) else (
    echo Restore script not found!
    exit /b 1
)
goto :eof

:test_config
echo Testing Docker Compose configurations...
docker compose --env-file "%ENV_DEV%" -f "%COMPOSE_DEV%" config >nul
if errorlevel 1 (
    echo Development config: INVALID
) else (
    echo Development config: VALID
)
docker compose --env-file "%ENV_PROD%" -f "%COMPOSE_PROD%" config >nul
if errorlevel 1 (
    echo Production config: INVALID
) else (
    echo Production config: VALID
)
goto :eof

:restore
echo Starting database restore...
if exist "scripts\restore.bat" (
    call scripts\restore.bat
) else (
    echo Restore script not found!
    exit /b 1
)
goto :eof