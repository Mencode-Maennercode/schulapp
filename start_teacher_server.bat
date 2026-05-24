@echo off
echo Starting Teacher Dashboard Server on port 3000...
cd build\web
python -m http.server 3000
echo Teacher Dashboard running on: http://localhost:3000
