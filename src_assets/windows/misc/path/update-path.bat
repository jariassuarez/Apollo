@echo off
setlocal

rem Check if parameter is provided
if "%~1"=="" (
    echo Usage: %0 [add^|remove]
    echo   add    - Adds Apollo directories to system PATH
    echo   remove - Removes Apollo directories from system PATH
    exit /b 1
)

if /i not "%~1"=="add" if /i not "%~1"=="remove" (
    echo Unknown parameter: %~1
    echo Usage: %0 [add^|remove]
    exit /b 1
)

rem Get Apollo root directory
for %%I in ("%~dp0\..") do set "ROOT_DIR=%%~fI"
echo Apollo root directory: %ROOT_DIR%

set "ACTION=%~1"

powershell -NoProfile -Command "$action = $env:ACTION.ToLowerInvariant(); $root = $env:ROOT_DIR.TrimEnd('\'); $targets = @($root, (Join-Path $root 'tools')); $current = [Environment]::GetEnvironmentVariable('Path', 'Machine'); $parts = @(); if (-not [string]::IsNullOrEmpty($current)) { $parts = @($current.Split(';') | Where-Object { $_ -ne '' }) }; $changed = $false; if ($action -eq 'add') { foreach ($dir in $targets) { $exists = $false; foreach ($p in $parts) { if ($p.TrimEnd('\').Equals($dir.TrimEnd('\'), [System.StringComparison]::OrdinalIgnoreCase)) { $exists = $true; break } }; if ($exists) { Write-Host ($dir + ' already in path') } else { Write-Host ('Adding to path: ' + $dir); $parts += $dir; $changed = $true } } } elseif ($action -eq 'remove') { foreach ($dir in $targets) { $filtered = @($parts | Where-Object { -not $_.TrimEnd('\').Equals($dir.TrimEnd('\'), [System.StringComparison]::OrdinalIgnoreCase) }); if ($filtered.Count -lt $parts.Count) { Write-Host ('Removing from path: ' + $dir); $parts = $filtered; $changed = $true } else { Write-Host ($dir + ' not found in path') } } }; if ($changed) { try { [Environment]::SetEnvironmentVariable('Path', ($parts -join ';'), 'Machine'); $msg = if ($action -eq 'add') { 'Successfully added Apollo directories to PATH' } else { 'Successfully removed Apollo directories from PATH' }; Write-Host $msg } catch { Write-Host ('Failed to update PATH: ' + $_.Exception.Message); exit 1 } } else { Write-Host 'No changes needed to PATH' }"
exit /b %ERRORLEVEL%
