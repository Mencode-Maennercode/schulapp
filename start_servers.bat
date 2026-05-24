@echo off
echo Starting School Reward System Servers...

echo.
echo 1. Starting Teacher Dashboard on port 3000...
start "Teacher Dashboard" cmd /k "cd build\web && python -m http.server 3000"

echo.
echo 2. Starting Public Leaderboard on port 3001...
start "Public Leaderboard" cmd /k "cd build\public && python -m http.server 3001"

echo.
echo Both servers started!
echo.
echo Teacher Dashboard: http://localhost:3000
echo Public Leaderboard: http://localhost:3001
echo.
pause
