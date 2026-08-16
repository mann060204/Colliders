@echo off
title COLLIDERS Launcher
color 0B

echo.
echo  ============================================================
echo   COLLIDERS - Space Debris Tracking and Collision Avoidance
echo  ============================================================
echo.

cd /d "%~dp0"

REM ========== CREDENTIALS ==========
set SPACETRACK_USER=mannmonpara27@gmail.com
set SPACETRACK_PASS=ZU4.w!XwN6ra.d3
set PYTHONIOENCODING=utf-8

REM ========== STEP 1: Virtual Environment ==========
echo [1/5] Checking Python virtual environment...
if not exist "spaceenv\Scripts\activate.bat" (
    echo      Creating virtual environment...
    python -m venv spaceenv
    if errorlevel 1 (
        echo      ERROR: Python not found. Install Python 3.10+ first.
        pause
        exit /b 1
    )
)
call spaceenv\Scripts\activate.bat
echo      OK - Virtual environment ready.

REM ========== STEP 2: Python Packages ==========
echo.
echo [2/5] Installing Python packages...
pip install -r requirements.txt -q --disable-pip-version-check
echo      OK - Python packages ready.

REM ========== STEP 3: Frontend Packages ==========
echo.
echo [3/5] Checking frontend packages...
if not exist "frontend\node_modules" (
    echo      Running npm install, please wait...
    pushd frontend
    npm install
    popd
)
echo      OK - Frontend packages ready.

REM ========== STEP 4: Directories ==========
echo.
echo [4/5] Creating directories...
if not exist "data"           mkdir data
if not exist "output"         mkdir output
if not exist "data\tle_cache" mkdir data\tle_cache
echo      OK - Directories ready.

REM ========== STEP 5: Start Services ==========
echo.
echo [5/5] Starting services...

REM Kill anything on port 5000
for /f "tokens=5" %%P in ('netstat -aon 2^>nul ^| findstr " :5000 "') do taskkill /PID %%P /F >nul 2>&1

REM Kill anything on port 5173
for /f "tokens=5" %%P in ('netstat -aon 2^>nul ^| findstr " :5173 "') do taskkill /PID %%P /F >nul 2>&1

REM Write the backend launcher script
(
    echo @echo off
    echo cd /d "%~dp0"
    echo set SPACETRACK_USER=mannmonpara27@gmail.com
    echo set SPACETRACK_PASS=ZU4.w!XwN6ra.d3
    echo set PYTHONIOENCODING=utf-8
    echo call spaceenv\Scripts\activate.bat
    echo python api.py
    echo pause
) > "%~dp0_run_backend.bat"

REM Write the frontend launcher script
(
    echo @echo off
    echo cd /d "%~dp0frontend"
    echo npm run dev
    echo pause
) > "%~dp0_run_frontend.bat"

REM Start Backend in new window
echo      Starting Backend API on http://localhost:5000 ...
start "COLLIDERS Backend" "%~dp0_run_backend.bat"

REM Wait 8 seconds for Flask to start
echo      Waiting for backend (8 sec)...
ping -n 9 127.0.0.1 >nul

REM Seed the satellite database
echo      Seeding satellite database...
python "%~dp0_seed.py"

REM Start Frontend in new window
echo      Starting Frontend on http://localhost:5173 ...
start "COLLIDERS Frontend" "%~dp0_run_frontend.bat"

REM Wait 15 seconds for Vite to compile
echo      Waiting for frontend to compile (15 sec)...
ping -n 16 127.0.0.1 >nul

REM Open browser
echo      Opening browser...
start "" http://localhost:5173

echo.
echo  ============================================================
echo   COLLIDERS is running!
echo.
echo   Website  -  http://localhost:5173
echo   API      -  http://localhost:5000
echo   Docs     -  http://localhost:5000/api/docs
echo.
echo   Close the Backend and Frontend windows to stop the app.
echo  ============================================================
echo.
pause
