# Build and Deploy Script for School Reward System
# This script builds the Flutter web app and copies the mega-admin dashboard

Write-Host "🚀 Building School Reward System..." -ForegroundColor Cyan

# Step 1: Build Flutter Web App
Write-Host "`n📦 Step 1: Building Flutter Web App..." -ForegroundColor Yellow
flutter build web --release

if ($LASTEXITCODE -ne 0) {
    Write-Host "❌ Flutter build failed!" -ForegroundColor Red
    exit 1
}

Write-Host "✅ Flutter build successful!" -ForegroundColor Green

# Step 2: Copy Mega-Admin Dashboard to build folder
Write-Host "`n📋 Step 2: Copying Mega-Admin Dashboard..." -ForegroundColor Yellow

$megaAdminSource = "mega-admin"
$megaAdminDest = "build/web/mega-admin"

# Remove old mega-admin folder if exists
if (Test-Path $megaAdminDest) {
    Remove-Item -Path $megaAdminDest -Recurse -Force
}

# Copy mega-admin folder
Copy-Item -Path $megaAdminSource -Destination $megaAdminDest -Recurse

Write-Host "✅ Mega-Admin Dashboard copied!" -ForegroundColor Green

# Step 3: Deploy to Firebase Hosting (optional)
Write-Host "`n🔥 Step 3: Deploy to Firebase?" -ForegroundColor Yellow
$deploy = Read-Host "Deploy to Firebase Hosting? (y/n)"

if ($deploy -eq "y" -or $deploy -eq "Y") {
    Write-Host "`n🚀 Deploying to Firebase Hosting..." -ForegroundColor Cyan
    firebase deploy --only hosting
    
    if ($LASTEXITCODE -eq 0) {
        Write-Host "`n✅ Deployment successful!" -ForegroundColor Green
        Write-Host "`n📱 Your apps are now live:" -ForegroundColor Cyan
        Write-Host "   Main App: https://schulen-8a266.web.app" -ForegroundColor White
        Write-Host "   Mega Admin: https://schulen-8a266.web.app/mega-admin/" -ForegroundColor White
    } else {
        Write-Host "`n❌ Deployment failed!" -ForegroundColor Red
    }
} else {
    Write-Host "`n✅ Build complete! Files ready in build/web/" -ForegroundColor Green
    Write-Host "`nTo deploy later, run: firebase deploy --only hosting" -ForegroundColor Yellow
}

Write-Host "`n✨ Done!" -ForegroundColor Cyan
