@echo off
echo Building Public Leaderboard App...
flutter build web --web-renderer canvaskit -t lib/main_public.dart --base-href "/public/" --output-dir build/public
echo Public leaderboard built successfully!
echo Location: build/public/
echo URL: http://localhost:3000/public/
pause
