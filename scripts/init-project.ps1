<#
.SYNOPSIS
    Bootstraps a target project repository with agent-vault templates and modular skills.
.EXAMPLE
    .\init-project.ps1 -TargetPath "C:\projects\my-api" -Profile backend -InstallExternal
#>

[CmdletBinding()]
param (
    [Parameter(Mandatory = $true)]
    [string]$TargetPath,

    [ValidateSet("core", "backend", "fullstack", "science", "research", "all")]
    [string]$Profile = "core",

    [switch]$InstallExternal,

    [switch]$Force
)

$ErrorActionPreference = "Stop"

$VaultRoot = Split-Path -Parent $PSScriptRoot
$TemplatesDir = Join-Path $VaultRoot "templates"
$SkillsDir = Join-Path $VaultRoot "skills"
$ExternalRegistry = Join-Path $PSScriptRoot "external-skills.txt"

if (-not (Test-Path -Path $TargetPath)) {
    New-Item -ItemType Directory -Path $TargetPath -Force | Out-Null
}
$ResolvedTarget = (Resolve-Path -Path $TargetPath).Path

Write-Host "[agent-vault] Target: $ResolvedTarget | Profile: $Profile" -ForegroundColor Cyan

# 1. Copy Root Markdown Templates
$RootTemplates = @("AGENTS.md", "ARCHITECTURE.md", "CONVENTIONS.md", "SECURITY.md")
foreach ($File in $RootTemplates) {
    $SourceFile = Join-Path $TemplatesDir $File
    $DestFile = Join-Path $ResolvedTarget $File

    if ((Test-Path -Path $DestFile) -and (-not $Force)) {
        Write-Host "  [SKIP] $File already exists (use -Force to overwrite)" -ForegroundColor Yellow
    }
    else {
        Copy-Item -Path $SourceFile -Destination $DestFile -Force
        Write-Host "  [OK]   Copied $File" -ForegroundColor Green
    }
}

# 2. Create Multi-Agent Bridges (Single Source of Truth -> AGENTS.md)
foreach ($BridgeFile in @("CLAUDE.md", "GEMINI.md")) {
    $BridgePath = Join-Path $ResolvedTarget $BridgeFile
    if (-not (Test-Path -Path $BridgePath)) {
        Set-Content -Path $BridgePath -Value "@AGENTS.md`n" -Encoding UTF8
        Write-Host "  [OK]   Created bridge $BridgeFile -> @AGENTS.md" -ForegroundColor Green
    }
}

# 3. Copy Local Vault Skills Based on Profile
$SelectedLocalSkills = [System.Collections.Generic.List[string]]@(
    "project-bootstrapper",
    "strict-scope-guard",
    "verification-gate"
)

switch ($Profile) {
    "backend" {
        $SelectedLocalSkills.Add("python-ai-backend")
    }
    "fullstack" {
        $SelectedLocalSkills.Add("python-ai-backend")
        $SelectedLocalSkills.Add("fullstack-web-app")
    }
    "science" {
        $SelectedLocalSkills.Add("python-ai-backend")
    }
    "all" {
        $SelectedLocalSkills.Add("python-ai-backend")
        $SelectedLocalSkills.Add("fullstack-web-app")
    }
}

$TargetSkillsRoot = Join-Path $ResolvedTarget ".agents\skills"
New-Item -ItemType Directory -Path $TargetSkillsRoot -Force | Out-Null

foreach ($SkillName in $SelectedLocalSkills) {
    $SkillSource = Join-Path $SkillsDir $SkillName
    $SkillDest = Join-Path $TargetSkillsRoot $SkillName

    if (Test-Path -Path $SkillSource) {
        Copy-Item -Path $SkillSource -Destination $SkillDest -Recurse -Force
        Write-Host "  [OK]   Installed local skill: $SkillName" -ForegroundColor Green
    }
}

# 4. Optional External Community Skills Installation via npx skills
if ($InstallExternal) {
    if (-not (Get-Command "npx" -ErrorAction SilentlyContinue)) {
        Write-Host "  [WARN] 'npx' not found in PATH. Skipping external skills installation." -ForegroundColor Yellow
    }
    elseif (Test-Path -Path $ExternalRegistry) {
        Write-Host "[agent-vault] Installing external skills for profile '$Profile'..." -ForegroundColor Cyan
        Push-Location $ResolvedTarget
        try {
            Get-Content -Path $ExternalRegistry | ForEach-Object {
                $Line = $_.Trim()
                if ($Line -and (-not $Line.StartsWith("#"))) {
                    $Parts = $Line -split "\|"
                    if ($Parts.Count -ge 3) {
                        $SkillProfile = $Parts[0].Trim()
                        $Repo = $Parts[1].Trim()
                        $ExtSkillName = $Parts[2].Trim()

                        if ($Profile -eq "all" -or $SkillProfile -eq "core" -or $SkillProfile -eq $Profile) {
                            if ($ExtSkillName -eq "*") {
                                Write-Host "  [RUN]  npx skills add $Repo -y" -ForegroundColor Gray
                                npx skills add $Repo -y
                            }
                            else {
                                Write-Host "  [RUN]  npx skills add $Repo --skill $ExtSkillName -y" -ForegroundColor Gray
                                npx skills add $Repo --skill $ExtSkillName -y
                            }
                        }
                    }
                }
            }
        }
        finally {
            Pop-Location
        }
    }
}

Write-Host "`n[agent-vault] Initialization complete." -ForegroundColor Cyan
Write-Host "Next step: Open the target project in your coding agent and run:" -ForegroundColor White
Write-Host "  'Use the project-bootstrapper skill to scan this repo and populate AGENTS.md and ARCHITECTURE.md.'" -ForegroundColor Gray
