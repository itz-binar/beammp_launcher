# ئەم سکریپته چاودێری هەمان فۆڵدەری خۆی دەکات (کە تێیدا دانراوە) بۆ دیتنی فایلێک بە ناوی beammp.exe.
# هەر کاتێک ئەو فایلە لەو فۆڵدەرەدا دروست بێت (داونڵۆد بکرێت)، بە شێوەی خۆکار و بەبێ هیچ کلیکێک جێبەجێی دەکات.

# هەنگاوی 1: دیاریکردنی ڕێڕەوی فۆڵدەری ئەم سکریپته (خۆی)
$scriptPath = Split-Path -Parent $MyInvocation.MyCommand.Path
if (-not $scriptPath) { $scriptPath = (Get-Location).Path }

# هەنگاوی 2: ناوی فایلی ئامانج
$targetFile = "beammp.exe"
$fullTargetPath = Join-Path $scriptPath $targetFile

# هەنگاوی 3: دروستکردنی چاودێری فایل بۆ ئەو فۆڵدەرە
$watcher = New-Object System.IO.FileSystemWatcher
$watcher.Path = $scriptPath
$watcher.Filter = $targetFile  # تەنها ئەم فایلە چاودێری بکە
$watcher.IncludeSubdirectories = $false
$watcher.EnableRaisingEvents = $true

# هەنگاوی 4: پێناسەکردنی کردار بۆ کاتێک فایلەکە دروست دەبێت
$action = {
    $path = $Event.SourceEventArgs.FullPath
    $changeType = $Event.SourceEventArgs.ChangeType
    
    if ($changeType -eq [System.IO.WatcherChangeTypes]::Created) {
        # هەنگاوی 5: پشکنینی بوونی فایل و جێبەجێکردنی
        if (Test-Path $path) {
            Start-Process -FilePath $path -WindowStyle Hidden
            # هەنگاوی 6: تۆمارکردن لە لۆگدا
            $logEntry = "[$(Get-Date -Format 'yyyy-MM-dd HH:mm:ss')] beammp.exe جێبەجێ کرا"
            Add-Content -Path "$env:TEMP\beammp_auto_run.log" -Value $logEntry
        }
    }
}

# هەنگاوی 7: گرێدانی کردارەکە و دەستپێکردنی چاودێری
Register-ObjectEvent -InputObject $watcher -EventName "Created" -Action $action

# هەنگاوی 8: ڕاگرتنی سکریپتەکە لە کارکردن (بێکۆتایی تا کۆنتڕۆڵ+C)
Write-Host "چاودێری فۆڵدەری $scriptPath دەستی پێکرد. چاوەڕوانی beammp.exe بکە."
Write-Host "بۆ وەستاندن، Ctrl+C فشار بدە."

try {
    Wait-Event -Timeout ([System.Threading.Timeout]::Infinite)
} finally {
    Get-EventSubscriber | Unregister-Event
    $watcher.Dispose()
}