@echo off
cd /d "D:\COLLIDERS-GEMINI-main\Colliders\"
set SPACETRACK_USER=mannmonpara27@gmail.com
set SPACETRACK_PASS=ZU4.w!XwN6ra.d3
set PYTHONIOENCODING=utf-8
call spaceenv\Scripts\activate.bat
python api.py
pause
