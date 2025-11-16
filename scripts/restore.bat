@echo off
REM CAutoD MySQL Restore Script for Windows
REM Load environment configuration
if exist ".\.env.prod" (
    for /f "usebackq delims=" %%a in (".\.env.prod") do (
        for /f "tokens=1,2 delims==" %%b in ("%%a") do (
            if not "%%c"=="" (
                set "%%b=%%c"
            )
        )
    )
    echo Using production environment configuration: .\.env.prod
) else if exist ".\.env.dev" (
    for /f "usebackq delims=" %%a in (".\.env.dev") do (
        for /f "tokens=1,2 delims==" %%b in ("%%a") do (
            if not "%%c"=="" (
                set "%%b=%%c"
            )
        )
    )
    echo Using development environment configuration: .\.env.dev
) else (
    echo Warning: No environment file found, using defaults
)

REM Set defaults if not in environment file
if not defined DB_USER set DB_USER=lwx
if not defined DB_PASS set DB_PASS=i4AIi4AI
if not defined DB_HOST set DB_HOST=localhost
if not defined DB_PORT set DB_PORT=3306
if not defined DB_NAME set DB_NAME=CAutoD
if not defined CONTAINER_NAME set CONTAINER_NAME=mysql-dev
if not defined BACKUP_ROOT set BACKUP_ROOT=./backups
if not defined LOG_DIR set LOG_DIR=./logs/restore

set TEMP_DIR=.\temp_restore

REM Initialize Environment
:init_environment
    set TIMESTAMP=%date:~0,4%%date:~5,2%%date:~8,2%_%time:~0,2%%time:~3,2%%time:~6,2%
    set TIMESTAMP=%TIMESTAMP: =0%
    set LOG_FILE=%LOG_DIR%\restore_%TIMESTAMP%.log
    
    REM Create directory structure
    if not exist "%LOG_DIR%" mkdir "%LOG_DIR%" >nul 2>&1
    if not exist "%TEMP_DIR%" mkdir "%TEMP_DIR%" >nul 2>&1
    if not exist "%BACKUP_ROOT%" mkdir "%BACKUP_ROOT%" >nul 2>&1
    
    REM Create log file and redirect output
    echo ============ MySQL Incremental Restore Tool ============ > "%LOG_FILE%"
    echo Log file: %LOG_FILE% >> "%LOG_FILE%"
    echo Timestamp: %TIMESTAMP% >> "%LOG_FILE%"
    echo Backup directory: %BACKUP_ROOT% >> "%LOG_FILE%"
    echo. >> "%LOG_FILE%"
    echo ============ MySQL Incremental Restore Tool ============
    echo Log file: %LOG_FILE%
    echo Timestamp: %TIMESTAMP%
    echo Backup directory: %BACKUP_ROOT%
    echo.
    goto :eof

REM Select Backup File
:select_backup_file
    echo ==== Available Backup List ====
    echo Searching in: %BACKUP_ROOT%
    
    REM Find backup files
    set /a COUNT=0
    echo.
    for /r "%BACKUP_ROOT%" %%f in (*.sql *.sql.gz) do (
        set /a COUNT+=1
        set FILE!COUNT!=%%f
        echo [!COUNT!] %%~tf - %%f
    )
    
    if %COUNT%==0 (
        echo.
        echo WARNING: No backup files found in %BACKUP_ROOT%
        echo Please ensure backup files exist in the backup directory
        pause
        exit /b 1
    )
    
    echo.
    echo Found %COUNT% backup file(s)
    set /p CHOICE=Please select backup number to restore (1-%COUNT%): 
    
    REM Validate input
    if "%CHOICE%"=="" goto invalid_choice
    if %CHOICE% LSS 1 goto invalid_choice
    if %CHOICE% GTR %COUNT% goto invalid_choice
    
    REM Set selected file
    call set SELECTED_FILE=%%FILE%CHOICE%%%
    echo.
    echo Selected backup file: %SELECTED_FILE%
    goto :eof

:invalid_choice
    echo Invalid selection!
    pause
    exit /b 1

REM Extract Backup File
:extract_backup_file
    echo.
    echo [%time%] Extracting backup file...
    
    REM Check if it's a compressed file
    echo %SELECTED_FILE% | findstr /i "\.gz$" >nul
    if not errorlevel 1 (
        REM It's a compressed file, need to extract
        for %%f in ("%SELECTED_FILE%") do set FILENAME=%%~nf
        set EXTRACT_PATH=%TEMP_DIR%\%FILENAME%
        
        REM Use 7-Zip to extract or PowerShell
        where 7z >nul 2>&1
        if not errorlevel 1 (
            7z e -y -o"%TEMP_DIR%" "%SELECTED_FILE%" >nul
            if errorlevel 1 (
                echo Extraction failed!
                pause
                exit /b 1
            )
        ) else (
            REM Use PowerShell to extract gzip
            powershell -command "& { $in = New-Object System.IO.FileStream('%SELECTED_FILE%', [IO.FileMode]::Open); $out = New-Object System.IO.FileStream('%EXTRACT_PATH%', [IO.FileMode]::Create); $gzip = New-Object System.IO.Compression.GzipStream($in, [IO.Compression.CompressionMode]::Decompress); $gzip.CopyTo($out); $gzip.Close(); $out.Close(); $in.Close() }"
        )
        echo Backup extracted to: %EXTRACT_PATH%
    ) else (
        REM Not a compressed file, use directly
        set EXTRACT_PATH=%SELECTED_FILE%
        echo Using original SQL file: %EXTRACT_PATH%
    )
    goto :eof

REM Restore Data
:restore_data
    echo.
    echo [%time%] Starting incremental restore...
    
    REM Check if container is running
    docker ps --format "{{.Names}}" | findstr /i "%CONTAINER_NAME%" >nul
    if errorlevel 1 (
        echo ERROR: Container %CONTAINER_NAME% is not running
        pause
        exit /b 1
    )
    
    REM Create temporary database
    set TEMP_DB=restore_temp_%TIMESTAMP%
    echo Creating temporary database: %TEMP_DB%
    
    docker exec %CONTAINER_NAME% mysql -h 127.0.0.1 --port=3306 -u %DB_USER% --password=%DB_PASS% -e "CREATE DATABASE %TEMP_DB%"
    if errorlevel 1 (
        echo Creating temporary database failed!
        pause
        exit /b 1
    )
    
    REM Import backup to temporary database
    echo Importing backup to temporary database...
    docker exec -i %CONTAINER_NAME% mysql -h 127.0.0.1 --port=3306 -u %DB_USER% --password=%DB_PASS% %TEMP_DB% < "%EXTRACT_PATH%"
    if errorlevel 1 (
        echo Importing backup failed!
        call :cleanup_temp_db %TEMP_DB%
        pause
        exit /b 1
    )
    
    REM Incremental restore tables (in dependency order)
    echo Executing incremental restore...
    
    set TABLES=users Role PermissionRegistry conversations tasks geometry_results optimization_results
    for %%t in (%TABLES%) do (
        echo Restoring table: %%t
        docker exec %CONTAINER_NAME% mysql -h 127.0.0.1 --port=3306 -u %DB_USER% --password=%DB_PASS% -e "INSERT IGNORE INTO %DB_NAME%.%%t SELECT * FROM %TEMP_DB%.%%t;"
        if errorlevel 1 (
            echo Failed to restore table %%t!
            call :cleanup_temp_db %TEMP_DB%
            pause
            exit /b 1
        )
    )
    
    REM Clean up temporary database
    call :cleanup_temp_db %TEMP_DB%
    
    echo.
    echo [%time%] Incremental restore completed!
    goto :eof

REM Clean up Temporary Database
:cleanup_temp_db
    if not "%1"=="" (
        echo Cleaning up temporary database: %1
        docker exec %CONTAINER_NAME% mysql -h 127.0.0.1 --port=3306 -u %DB_USER% --password=%DB_PASS% -e "DROP DATABASE IF EXISTS %1" >nul 2>&1
    )
    goto :eof

REM Clean up Temporary Files  
:cleanup_temp_files
    echo.
    echo [%time%] Cleaning up temporary files...
    if exist "%TEMP_DIR%\*" del /q "%TEMP_DIR%\*" >nul 2>&1
    goto :eof

REM Main Process
:main
    setlocal enabledelayedexpansion
    
    call :init_environment
    
    REM Step 1: Select backup file
    call :select_backup_file
    if errorlevel 1 exit /b 1
    
    REM Step 2: Extract backup
    call :extract_backup_file
    if errorlevel 1 exit /b 1
    
    REM Step 3: Confirm restore
    echo.
    set /p CONFIRM=Confirm incremental restore? (y/n): 
    if /i not "%CONFIRM%"=="y" (
        echo Restore operation cancelled
        call :cleanup_temp_files
        pause
        exit /b 0
    )
    
    REM Step 4: Execute incremental restore
    call :restore_data
    if errorlevel 1 exit /b 1
    
    REM Step 5: Clean up temporary files
    call :cleanup_temp_files
    
    echo.
    echo ============ Restore Completed ============
    echo Log file: %LOG_FILE%
    
    goto :eof

REM Script Entry Point
REM Check if Docker is available
docker --version >nul 2>&1
if errorlevel 1 (
    echo ERROR: Docker not installed or not available
    pause
    exit /b 1
)

call :main
pause