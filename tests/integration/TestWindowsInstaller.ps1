param(
    [Parameter(Mandatory)] [string] $OldInstaller,
    [Parameter(Mandatory)] [string] $Installer,
    [Parameter(Mandatory)] [string] $ExpectedVersion
)
$ErrorActionPreference = 'Stop'
$installDir = Join-Path $env:RUNNER_TEMP 'Calculator installer test with spaces'
$sentinel = Join-Path $installDir 'user-file.txt'
$registry = 'HKCU:\Software\Microsoft\Windows\CurrentVersion\Uninstall\io.github.Franek2009.OpenCalculator_is1'
$shortcut = Join-Path ([Environment]::GetFolderPath('Programs')) 'Open Calculator.lnk'
if ((Test-Path $installDir) -or (Test-Path $registry) -or (Test-Path $shortcut)) {
    throw 'Test destination or installation already exists; refusing to overwrite it.'
}
function Invoke-Setup([string] $file, [string[]] $setupArgs) {
    $p = Start-Process -FilePath $file -ArgumentList $setupArgs -Wait -PassThru
    if ($p.ExitCode -ne 0) { throw "$file returned exit code $($p.ExitCode)" }
}
try {
    $installArgs = @('/VERYSILENT', '/SUPPRESSMSGBOXES', '/NORESTART', "/DIR=`"$installDir`"")
    Invoke-Setup $OldInstaller $installArgs
    if ((Get-ItemProperty $registry).DisplayVersion -ne '1.0.0') { throw 'Old installation missing' }
    Invoke-Setup $Installer $installArgs
    if ((Get-ItemProperty $registry).DisplayVersion -ne $ExpectedVersion) { throw 'Upgrade failed' }
    foreach ($relative in @('bin\OpenCalculator.exe', 'bin\Qt6Core.dll', 'plugins\platforms\qwindows.dll', 'licenses\THIRD-PARTY-NOTICES.md', 'licenses\SolarIcons\NOTICE.md', 'licenses\SolarIcons\CC-BY-4.0.txt', 'docs\SHORTCUTS.md', 'LICENSE')) {
        if (-not (Test-Path (Join-Path $installDir $relative) -PathType Leaf)) { throw "Missing $relative" }
    }
    if (-not (Test-Path $shortcut)) { throw 'Start menu shortcut missing' }
    $link = (New-Object -ComObject WScript.Shell).CreateShortcut($shortcut)
    if ($link.TargetPath -ne (Join-Path $installDir 'bin\OpenCalculator.exe')) { throw 'Incorrect shortcut target' }
    $savedPath = $env:PATH
    try {
        $env:PATH = "$env:SystemRoot\System32;$env:SystemRoot"
        $app = Start-Process -FilePath (Join-Path $installDir 'bin\OpenCalculator.exe') -PassThru
        Start-Sleep -Seconds 3
        if ($app.HasExited) { throw 'Installed application did not stay running with isolated PATH' }
        # Restart Manager should close the running application during reinstall.
        Invoke-Setup $Installer ($installArgs + @('/CLOSEAPPLICATIONS'))
        $app.Refresh()
        if (-not $app.HasExited) { throw 'Installer did not close the application holding its executable' }
    } finally {
        $env:PATH = $savedPath
        if ($app -and -not $app.HasExited) { Stop-Process -Id $app.Id -Force }
    }
    $installedFiles = @(Get-ChildItem $installDir -File -Recurse | Where-Object { $_.Name -notmatch '^unins[0-9]+\.(exe|dat|msg)$' } | ForEach-Object { $_.FullName })
    Set-Content -Path $sentinel -Value 'keep'
    $uninstaller = Join-Path $installDir 'unins000.exe'
    Invoke-Setup $uninstaller @('/VERYSILENT', '/SUPPRESSMSGBOXES', '/NORESTART')
    if ((Test-Path $registry) -or (Test-Path $shortcut) -or (Test-Path (Join-Path $installDir 'bin\OpenCalculator.exe'))) { throw 'Uninstall left registered application files' }
    foreach ($file in $installedFiles) { if (Test-Path $file) { throw "Uninstall left installed file: $file" } }
    if (-not (Test-Path $sentinel)) { throw 'Uninstall removed user data' }
} finally {
    $uninstaller = Join-Path $installDir 'unins000.exe'
    if (Test-Path $uninstaller) { Invoke-Setup $uninstaller @('/VERYSILENT', '/SUPPRESSMSGBOXES', '/NORESTART') }
    if (Test-Path $sentinel) { Remove-Item $sentinel }
    if (Test-Path $installDir) { Remove-Item $installDir -Recurse -Force }
}
