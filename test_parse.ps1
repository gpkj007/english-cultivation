$content = Get-Content "D:\AI_CODING\EnglishLearn\setup_flutter.ps1" -Raw
try {
    $null = [ScriptBlock]::Create($content)
    Write-Host "Syntax OK"
} catch {
    Write-Host "FAIL: $($_.Exception.Message)"
}
