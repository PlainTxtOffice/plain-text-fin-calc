[CmdletBinding()]
param(
    [string]$PythonExecutable = '.venv/Scripts/python.exe',
    [string]$OutputDirectory,
    [string]$OutputFilename,
    [switch]$Commercial,
    [switch]$UseCurrentDefaultPaths,
    [switch]$ResetRuntimeDefaults,
    [switch]$Console,
    [switch]$Sign
)
$ErrorActionPreference = 'Stop'
$projectRoot = [IO.Path]::GetFullPath((Join-Path $PSScriptRoot '../..'))
Import-Module (Join-Path $PSScriptRoot 'BuildSupport.psm1') -Force
$variant = if ($Console) { 'standalone-console' } else { 'standalone' }
$config = Get-BuildConfiguration $projectRoot $PythonExecutable $OutputDirectory $OutputFilename $variant
$pythonPath = $config.Python
Write-Host "Building $($config.Title): $variant"
if ($UseCurrentDefaultPaths) {
    throw 'PlainTextFinCalc has no configurable default-path file. UseCurrentDefaultPaths is unsupported; live settings are never bundled.'
}
Show-PersistedData $config -ResetRuntimeDefaults:$ResetRuntimeDefaults
$consoleMode = if ($Console) { 'force' } else { 'disable' }
# Signing is opt-in and uses Microsoft Artifact Signing. The module warns
# about an unsigned build and checks the tools and the Azure sign-in before
# the compile; see dev-docs/build_instructions/code_signing/SETUP.md.
$signingArguments = $null
if ($Console) {
    if ($Sign) { throw 'Debug builds are never signed. Run standalone.ps1 -Sign without -Console.' }
}
else {
    if ($Sign -and -not $Commercial) { throw '-Sign needs -Commercial: a signed build is a protected distribution build.' }
    Import-Module (Join-Path $PSScriptRoot 'ReleaseSigning.psm1') -ErrorAction Stop
    $signingArguments = Get-ReleaseSigningArguments -PythonExecutable $pythonPath -Sign:$Sign
}
$nuitkaArguments = @(Get-NuitkaArguments $config $consoleMode -Commercial:$Commercial -SigningArguments $signingArguments)
$nuitkaArguments += @('--standalone', 'main.py')
$null = New-Item -ItemType Directory -Path $config.Output -Force
Push-Location $projectRoot
try {
    Write-Host "Output directory: $($config.Output)"
    $salt = if ($Commercial) { Get-DataHidingSalt } else { $null }
    if ($salt) {
        # Nuitka prints its options, so keep the salt out of the build output.
        & $pythonPath @nuitkaArguments 2>&1 | ForEach-Object { "$_".Replace($salt, '***') }
    }
    else { & $pythonPath @nuitkaArguments }
    if ($LASTEXITCODE -ne 0) { throw "Nuitka failed with exit code $LASTEXITCODE" }
    $distPath = Join-Path $config.Output 'main.dist'
    if ($signingArguments) { Assert-ReleaseSignature -Path (Join-Path $distPath $config.Filename) }
    Invoke-PrivacyScan $config $projectRoot $distPath -Commercial:$Commercial
    $validateScript = Join-Path $PSScriptRoot 'validate_release.ps1'
    & $validateScript -DistPath $distPath
    if ($LASTEXITCODE -ne 0) { throw 'Release validation failed.' }
} finally { Pop-Location }
