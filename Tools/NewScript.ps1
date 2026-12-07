param(
	[Parameter(Mandatory = $true, Position = 0)]
	[string]$Name,

	[string]$Folder = '',

	[string[]]$With = @(),

	[switch]$HeaderOnly,

	[string]$Project = '',

	[string]$GameProjectDir = ''
)

$ErrorActionPreference = 'Stop'

$toolsDir = Split-Path -Parent $MyInvocation.MyCommand.Path
if (-not $Project)
{
	$Project = Join-Path $toolsDir '..\Game\Game.vcxproj'
}

if ($Name -notmatch '^[A-Za-z_][A-Za-z0-9_]*$')
{
	throw "'$Name' is not a valid C++ class name."
}

$lifecycleOrder = @('Awake', 'OnEnable', 'Start', 'Update', 'LateUpdate', 'OnDisable', 'OnDestroy')
$With = @($With | ForEach-Object { $_ -split ',' } | ForEach-Object { $_.Trim() } | Where-Object { $_ })
foreach ($function in $With)
{
	if ($lifecycleOrder -notcontains $function)
	{
		throw "'$function' is not a ScriptComponent function. Use: $($lifecycleOrder -join ', ')"
	}
}

if ($Folder -and ($Folder -notmatch '^[A-Za-z0-9_]+([\\/][A-Za-z0-9_]+)*$'))
{
	throw "'$Folder' is not a valid folder name."
}

$requested = @('Awake', 'Start', 'Update') + $With
$functions = $lifecycleOrder | Where-Object { $requested -contains $_ }

$projectPath = (Resolve-Path $Project).Path
$msbuildCommand = Get-Command MSBuild.exe -ErrorAction SilentlyContinue
if ($msbuildCommand)
{
	$msbuildPath = $msbuildCommand.Source
}
else
{
	$vswherePath = Join-Path ${env:ProgramFiles(x86)} 'Microsoft Visual Studio\Installer\vswhere.exe'
	if (-not (Test-Path -LiteralPath $vswherePath))
	{
		throw 'MSBuild.exe was not found. Run this script from a Visual Studio Developer PowerShell.'
	}
	$msbuildPath = & $vswherePath -latest -products '*' -requires Microsoft.Component.MSBuild -find 'MSBuild\Current\Bin\MSBuild.exe' | Select-Object -First 1
	if (-not $msbuildPath)
	{
		throw 'MSBuild.exe was not found in Visual Studio.'
	}
}

$evaluationArguments = @($projectPath, '-nologo', '-getProperty:GameProjectPath', '-p:Configuration=Debug', '-p:Platform=x64')
if ($GameProjectDir)
{
	$evaluationArguments += "-p:GameProjectDir=$GameProjectDir"
}
$evaluatedPath = & $msbuildPath @evaluationArguments
if ($LASTEXITCODE -ne 0)
{
	throw 'Failed to resolve GameProjectDir from the build configuration.'
}
$projectDir = ($evaluatedPath -join "`n").Trim()
if (-not $projectDir -or -not (Test-Path -LiteralPath (Join-Path $projectDir 'Source\Project.cpp')))
{
	throw 'The selected game project must contain Source\Project.cpp.'
}

$relativeFolder = 'Source\Scripts'
if ($Folder)
{
	$relativeFolder = Join-Path $relativeFolder ($Folder -replace '/', '\')
}
$includeFolder = ($relativeFolder -replace '^Source\\', '') -replace '\\', '/'

$targetDir = Join-Path $projectDir $relativeFolder
$headerRelative = Join-Path $relativeFolder "$Name.h"
$sourceRelative = Join-Path $relativeFolder "$Name.cpp"
$headerPath = Join-Path $projectDir $headerRelative
$sourcePath = Join-Path $projectDir $sourceRelative

if ((Test-Path $headerPath) -or (Test-Path $sourcePath))
{
	throw "$Name already exists in $relativeFolder."
}

$newline = "`r`n"
$indent = '    '

$header = New-Object System.Text.StringBuilder
[void]$header.Append("#pragma once$newline$newline")
[void]$header.Append("#include <Engine.h>$newline$newline")
[void]$header.Append("class $Name final : public Canape::ScriptComponent$newline")
[void]$header.Append("{$newline")
[void]$header.Append("protected:$newline")
foreach ($function in $functions)
{
	if ($HeaderOnly)
	{
		[void]$header.Append("$indent" + "void $function() override$newline")
		[void]$header.Append("$indent{$newline")
		[void]$header.Append("$indent}$newline")
		if ($function -ne $functions[-1])
		{
			[void]$header.Append($newline)
		}
	}
	else
	{
		[void]$header.Append("$indent" + "void $function() override;$newline")
	}
}
[void]$header.Append("};$newline")

$encoding = New-Object System.Text.UTF8Encoding $true
New-Item -ItemType Directory -Force $targetDir | Out-Null
[System.IO.File]::WriteAllText($headerPath, $header.ToString(), $encoding)

if (-not $HeaderOnly)
{
	$source = New-Object System.Text.StringBuilder
	[void]$source.Append("#include `"$includeFolder/$Name.h`"$newline")
	foreach ($function in $functions)
	{
		[void]$source.Append($newline)
		[void]$source.Append("void ${Name}::${function}()$newline")
		[void]$source.Append("{$newline")
		[void]$source.Append("}$newline")
	}
	[System.IO.File]::WriteAllText($sourcePath, $source.ToString(), $encoding)
}

& (Join-Path $toolsDir 'GenerateFilters.ps1') $projectPath | Out-Null

Write-Host "Created $headerRelative"
if (-not $HeaderOnly)
{
	Write-Host "Created $sourceRelative"
}
Write-Host "Included automatically from $projectDir"
