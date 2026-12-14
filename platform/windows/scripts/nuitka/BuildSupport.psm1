Set-StrictMode -Version Latest

function Resolve-ProjectPath {
    param([string]$ProjectRoot, [string]$Path)
    if ([IO.Path]::IsPathRooted($Path)) { return [IO.Path]::GetFullPath($Path) }
    return [IO.Path]::GetFullPath((Join-Path $ProjectRoot $Path))
}

function Get-BuildConfiguration {
    param([string]$ProjectRoot, [string]$PythonExecutable, [string]$OutputDirectory,
          [string]$OutputFilename, [string]$Variant)
    $pythonPath = Resolve-ProjectPath $ProjectRoot $PythonExecutable
    if (-not (Test-Path -LiteralPath $pythonPath -PathType Leaf)) {
        throw "Build interpreter does not exist: $pythonPath"
    }
    $metadata = & $pythonPath -X utf8 -c 'import json,pathlib,sys,tomllib; print(json.dumps(tomllib.loads(pathlib.Path(sys.argv[1]).read_text())))' (Join-Path $ProjectRoot 'pyproject.toml')
    if ($LASTEXITCODE -ne 0) { throw 'Cannot read project metadata.' }
    $metadata = $metadata | ConvertFrom-Json
    $product = $metadata.tool.plain_text_fin_calc
    if (-not $OutputFilename) { $OutputFilename = "$($product.'product-name').exe" }
    if ([IO.Path]::GetFileName($OutputFilename) -ne $OutputFilename -or
        [IO.Path]::GetExtension($OutputFilename) -ne '.exe') {
        throw 'OutputFilename must be a filename ending in .exe, without directories.'
    }
    if (-not $OutputDirectory) { $OutputDirectory = "build/$Variant" }
    $outputPath = Resolve-ProjectPath $ProjectRoot $OutputDirectory
    $repositoryRoot = [IO.Path]::GetFullPath((Join-Path $ProjectRoot '../..'))
    $icon = Join-Path $ProjectRoot 'assets/icon.ico'
    if (-not (Test-Path -LiteralPath $icon -PathType Leaf)) { throw "Missing icon: $icon" }
    [PSCustomObject]@{
        Python = $pythonPath; Output = $outputPath; Filename = $OutputFilename
        Title = $product.'product-name'; Version = $metadata.project.version
        Description = $metadata.project.description; Company = $product.'company-name'
        Copyright = $product.copyright; AppDataName = $product.'app-data-dir'
        Icon = $icon; RepositoryRoot = $repositoryRoot
    }
}

function Get-NuitkaProtectionPlugin {
    param($Configuration)
    # Nuitka Commercial lists data-hiding up to 4.3. From 4.4.2 that plug-in is
    # gone and its options belong to protection. Match the name at the start of
    # a line: "(commercial, protection)" ends other plug-ins' lines.
    $plugins = & $Configuration.Python -m nuitka --plugin-list 2>&1
    if ($LASTEXITCODE -ne 0) { throw 'Could not query Nuitka plugins in the selected interpreter.' }
    $pluginText = $plugins -join "`n"
    foreach ($name in 'data-hiding', 'protection') {
        if ($pluginText -match ('(?m)^\s*{0}(?:\s|$)' -f $name)) { return $name }
    }
    throw '-Commercial needs Nuitka Commercial, but its data-hiding or protection plug-in is not installed in the selected interpreter.'
}

function Get-DataHidingSalt {
    $salt = $env:NUITKA_DATA_HIDING_SALT
    if (-not $salt) { $salt = [Environment]::GetEnvironmentVariable('NUITKA_DATA_HIDING_SALT', 'User') }
    if ($salt -and $salt -notmatch '^[0-9A-Za-z]{16,}$') {
        throw 'NUITKA_DATA_HIDING_SALT must be at least 16 letters and digits.'
    }
    return $salt
}

function Get-NuitkaArguments {
    # SigningArguments comes from Get-ReleaseSigningArguments in
    # ReleaseSigning.psm1 and is empty for an unsigned build.
    param($Configuration, [string]$ConsoleMode, [switch]$Commercial, [string[]]$SigningArguments)
    @('-m', 'nuitka', '--enable-plugin=pyside6', "--windows-console-mode=$ConsoleMode",
      '--msvc=latest', '--assume-yes-for-downloads',
      '--include-package=tzdata', '--include-package-data=tzdata',
      # Typer needs pydantic, and Nuitka's pydantic rules add its mypy plug-ins,
      # which would bring mypy, librt, and ast_serialize into the build.
      '--nofollow-import-to=pydantic.mypy', '--nofollow-import-to=pydantic.v1.mypy',
      "--output-filename=$($Configuration.Filename)", "--output-dir=$($Configuration.Output)",
      "--windows-icon-from-ico=$($Configuration.Icon)",
      "--include-data-files=$($Configuration.Icon)=assets/icon.ico",
      "--product-name=$($Configuration.Title)", "--file-version=$($Configuration.Version)",
      "--product-version=$($Configuration.Version)", "--file-description=$($Configuration.Description)",
      "--company-name=$($Configuration.Company)", "--copyright=$($Configuration.Copyright)")
    if ($Commercial) {
        $plugin = Get-NuitkaProtectionPlugin $Configuration
        "--enable-plugin=$plugin"
        # The protection plug-in also encrypts tracebacks unless told not to.
        if ($plugin -eq 'protection') { '--no-encrypt-tracebacks' }
        $salt = Get-DataHidingSalt
        if ($salt) { "--data-hiding-salt-value=$salt" }
        elseif ($SigningArguments) {
            throw '-Sign needs NUITKA_DATA_HIDING_SALT, your own salt for constant protection. See scripts/nuitka/README.md.'
        }
        else { Write-Warning "NUITKA_DATA_HIDING_SALT is not set: constants are protected with Nuitka's default salt." }
    }
    if ($SigningArguments) { $SigningArguments }
}

function Show-PersistedData {
    param($Configuration, [switch]$ResetRuntimeDefaults)
    $localRoot = $env:LOCALAPPDATA
    if (-not $localRoot) { $localRoot = Join-Path ([Environment]::GetFolderPath('UserProfile')) 'AppData/Local' }
    $paths = @(Join-Path $localRoot $Configuration.AppDataName)
    if ($Configuration.AppDataName -ne 'fin-calc') {
        throw 'Unexpected application data folder; review reset targets before building.'
    }
    foreach ($path in $paths) {
        $absolutePath = [IO.Path]::GetFullPath($path)
        if (Test-Path -LiteralPath $absolutePath) {
            if (-not $ResetRuntimeDefaults) {
                Write-Warning "Persisted data at $absolutePath may affect smoke tests. Existing data is preserved."
                continue
            }
            $target = Get-Item -LiteralPath $absolutePath -Force
            $resolved = [IO.Path]::GetFullPath($target.FullName)
            $allowed = @('fin-calc', 'fin-calc-data')
            if ($resolved -ne $absolutePath -or $target.Name -notin $allowed -or -not $target.PSIsContainer) {
                throw "Refusing unexpected reset target: $resolved"
            }
            $entries = @($target) + @(Get-ChildItem -LiteralPath $resolved -Recurse -Force)
            if ($entries | Where-Object { $_.Attributes -band [IO.FileAttributes]::ReparsePoint }) {
                throw "Refusing to reset linked application data: $resolved"
            }
            try { Remove-Item -LiteralPath $resolved -Recurse -Force -ErrorAction Stop }
            catch { throw "Cannot reset $resolved. Close running instances of PlainTextFinCalc and retry. $_" }
        }
    }
}

function Invoke-PrivacyScan {
    param($Configuration, [string]$ProjectRoot, [string]$DistPath, [switch]$Commercial)
    $hits = & $Configuration.Python (Join-Path $PSScriptRoot 'privacy_scan.py') $DistPath $ProjectRoot $Configuration.RepositoryRoot
    if ($LASTEXITCODE -ne 0) { throw 'Privacy scan could not inspect the build output.' }
    foreach ($hit in ($hits | ConvertFrom-Json)) {
        Write-Warning "Privacy scan found '$($hit.term)' in $($hit.file)"
    }
    if (-not $Commercial) { Write-Warning 'Program constants are not encrypted without -Commercial.' }
}

Export-ModuleMember -Function Resolve-ProjectPath, Get-BuildConfiguration, Get-NuitkaArguments, Get-DataHidingSalt, Show-PersistedData, Invoke-PrivacyScan
