@echo off
echo Starting Public Leaderboard Server on port 3001...
cd build\public
python -m http.server 3001
echo Public Leaderboard running on: http://localhost:3001
