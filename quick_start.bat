@echo off
echo Killing all servers...
taskkill /f /im python.exe >nul 2>&1
timeout /t 2 >nul

echo Starting servers...
start "Teacher App" cmd /k "cd build\web && python -m http.server 3000"
start "Public Leaderboard" cmd /k "cd build\public && python -m http.server 3001"

timeout /t 3 >nul
echo.
echo ========================================
echo SYSTEM READY - Links:
echo Teacher App: http://localhost:3000
echo Public Leaderboard: http://localhost:3001/#/view/DgpPqzQGDK3ulNXFVBAY
echo ========================================
echo.
echo Press any key to open both apps...
pause >nul

start http://localhost:3000
timeout /t 2 >nul
start http://localhost:3001/#/view/DgpPqzQGDK3ulNXFVBAY

echo Apps opened in browser!
pause
