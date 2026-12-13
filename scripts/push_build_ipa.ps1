$ErrorActionPreference = 'Stop'
Set-Location (Split-Path -Parent $PSScriptRoot)

Write-Host "=====================================================" -ForegroundColor Green
Write-Host "  Offline Music - Pembuat Otomatis File iOS (.ipa)   " -ForegroundColor Green
Write-Host "=====================================================" -ForegroundColor Green
Write-Host ""

if (-not (Get-Command git -ErrorAction SilentlyContinue)) {
    Write-Host "[ERROR] Git belum terpasang di Windows ini. Pasang dari https://git-scm.com/" -ForegroundColor Red
    exit 1
}

if (-not (Test-Path ".git")) {
    Write-Host "-> Menginisialisasi repositori Git..." -ForegroundColor Cyan
    git init -b main
}

git add -A
$status = git status --porcelain
if ($status) {
    Write-Host "-> Menyimpan perubahan kode..." -ForegroundColor Cyan
    git commit -m "Siapkan aplikasi Offline Music & workflow build iOS IPA"
}

$existingRemote = ""
try {
    $existingRemote = (git remote get-url origin 2>$null)
} catch {}

if ([string]::IsNullOrWhiteSpace($existingRemote)) {
    Write-Host ""
    Write-Host "Buat repositori baru (boleh Private) di: https://github.com/new" -ForegroundColor Yellow
    $repoUrl = Read-Host "Tempel URL repo GitHub kamu (contoh: https://github.com/username/musicplayer.git)"
    if ([string]::IsNullOrWhiteSpace($repoUrl)) {
        Write-Host "URL kosong, dibatalkan." -ForegroundColor Red
        exit 1
    }
    git remote add origin $repoUrl.Trim()
    $existingRemote = $repoUrl.Trim()
} else {
    Write-Host "-> Menggunakan remote origin: $existingRemote" -ForegroundColor Cyan
}

git branch -M main
Write-Host "-> Mengunggah kode ke GitHub agar server macOS merakit OfflineMusic-iOS.ipa..." -ForegroundColor Cyan
git push -u origin main

$webUrl = $existingRemote -replace '\.git$', ''
$actionsUrl = "$webUrl/actions"

Write-Host ""
Write-Host "=====================================================" -ForegroundColor Green
Write-Host " BERHASIL DIUNGGAH!" -ForegroundColor Green
Write-Host " 1. Buka halaman Actions berikut (otomatis dibuka di browser):"
Write-Host "    $actionsUrl" -ForegroundColor Yellow
Write-Host " 2. Tunggu ~4 menit hingga 'Build iOS IPA (Offline Music)' centang hijau."
Write-Host " 3. Unduh 'OfflineMusic-iOS-IPA', ekstrak file OfflineMusic-iOS.ipa,"
Write-Host "    lalu tarik ke Sideloadly untuk langsung terpasang di iPhone!"
Write-Host "=====================================================" -ForegroundColor Green

try {
    Start-Process $actionsUrl
} catch {}
