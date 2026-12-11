<#
.SYNOPSIS
    將 MySkills 的自訂 Skills 與共用協作規範（及可選的 Orca 協作策略 Skill、全域規範與 Codex Subagent）安全安裝／同步至 Codex 與 Antigravity。
.DESCRIPTION
    - Codex 安裝：shared/skills + codex/skills（同名以 codex 優先）+ shared/rules -> .codex/references/。
    - Antigravity 安裝：shared/skills + antigravity/skills（同名以 antigravity 優先）+ shared/rules -> .gemini/config/skills/_shared/。
    - 加上 -IncludeOrca 時，額外將 orca/skills/（如 orca-collaboration）選擇性安裝至 Antigravity（預設 Coordinator 平台）；不強制安裝至 Codex。
    - 預設採用安全實體複製（Copy），避免 Windows Junction 在 Codex 掃描與跨磁碟沙盒的潛在問題；可選 -Mode Junction（套用於 Skill 目錄）。
    - 絕不覆寫或刪除無關的第三方 Skills、個人檔案、default.rules 或 config.toml，亦不自動安裝 Orca、agy 或其他外部工具。
    - 預設不覆寫既有全域規範檔（AGENTS.md / GEMINI.md）與 Codex Subagent，須明確傳入開關才比對並先備份後更新。
.EXAMPLE
    .\install.ps1 -Target all -DryRun
.EXAMPLE
    .\install.ps1 -Target all -IncludeOrca -DryRun
.EXAMPLE
    .\install.ps1 -Target antigravity -IncludeOrca -IncludeGlobalRules
#>
[CmdletBinding()]
param(
    [Parameter(Mandatory = $true)]
    [ValidateSet('codex', 'antigravity', 'all')]
    [string]$Target,

    [Parameter()]
    [ValidateSet('Copy', 'Junction')]
    [string]$Mode = 'Copy',

    [Parameter()]
    [switch]$DryRun,

    [Parameter()]
    [switch]$IncludeOrca,

    [Parameter()]
    [switch]$IncludeGlobalRules,

    [Parameter()]
    [switch]$IncludeCodexAgents,

    [Parameter()]
    [switch]$RemoveLegacyStartRefactor,

    [Parameter()]
    [string]$TargetRoot,

    [Parameter()]
    [switch]$Force
)

Set-StrictMode -Version Latest
$ErrorActionPreference = 'Stop'

$utf8NoBom = New-Object System.Text.UTF8Encoding($false)
[Console]::OutputEncoding = $utf8NoBom
$OutputEncoding = $utf8NoBom

$repoRoot = $PSScriptRoot
$effectiveHome = if ([string]::IsNullOrWhiteSpace($TargetRoot)) { $env:USERPROFILE } else { $TargetRoot }

if ([string]::IsNullOrWhiteSpace($effectiveHome)) {
    throw '無法決定目標家目錄路徑，請確認 USERPROFILE 環境變數或傳入 -TargetRoot。'
}

$records = New-Object System.Collections.Generic.List[object]

function Add-Record {
    param(
        [string]$Platform,
        [string]$Kind,
        [string]$Name,
        [string]$Action,
        [string]$Detail
    )
    $records.Add([PSCustomObject]@{
        Platform = $Platform
        Kind     = $Kind
        Name     = $Name
        Action   = $Action
        Detail   = $Detail
    }) | Out-Null
}

function Test-IsReparsePoint {
    param([string]$Path)
    if (-not (Test-Path -LiteralPath $Path)) { return $false }
    $item = Get-Item -LiteralPath $Path -Force
    return (($item.Attributes -band [System.IO.FileAttributes]::ReparsePoint) -ne 0)
}

function Get-LinkTargetNormalized {
    param([string]$Path)
    $item = Get-Item -LiteralPath $Path -Force
    $rawTarget = $item.Target
    if ($rawTarget -is [System.Array]) { $rawTarget = $rawTarget | Select-Object -First 1 }
    if ([string]::IsNullOrWhiteSpace([string]$rawTarget)) { return $null }
    $clean = ([string]$rawTarget).TrimEnd('\')
    if ($clean.StartsWith('\??\')) { $clean = $clean.Substring(4) }
    return $clean.ToLowerInvariant()
}

function Get-DirectorySignature {
    param([string]$DirPath)
    $resolvedRoot = (Resolve-Path -LiteralPath $DirPath).Path.TrimEnd('\')
    $files = Get-ChildItem -LiteralPath $resolvedRoot -Recurse -File -Force |
        Sort-Object -Property FullName
    $entries = foreach ($f in $files) {
        $rel = $f.FullName.Substring($resolvedRoot.Length + 1).Replace('\', '/')
        $hash = (Get-FileHash -LiteralPath $f.FullName -Algorithm SHA256).Hash
        "$rel=$hash"
    }
    return ($entries -join "`n")
}

function Get-PlatformSkillMap {
    param([string]$PlatformName)

    $map = [ordered]@{}
    $sharedDir = Join-Path $repoRoot 'shared\skills'
    $platformDir = Join-Path $repoRoot "$PlatformName\skills"

    if (Test-Path -LiteralPath $sharedDir -PathType Container) {
        foreach ($d in (Get-ChildItem -LiteralPath $sharedDir -Directory | Sort-Object Name)) {
            if (Test-Path -LiteralPath (Join-Path $d.FullName 'SKILL.md') -PathType Leaf) {
                $map[$d.Name] = @{
                    Source = $d.FullName
                    Layer  = 'shared'
                }
            }
        }
    }

    if (Test-Path -LiteralPath $platformDir -PathType Container) {
        foreach ($d in (Get-ChildItem -LiteralPath $platformDir -Directory | Sort-Object Name)) {
            if (Test-Path -LiteralPath (Join-Path $d.FullName 'SKILL.md') -PathType Leaf) {
                $map[$d.Name] = @{
                    Source = $d.FullName
                    Layer  = $PlatformName
                }
            }
        }
    }

    if ($PlatformName -eq 'antigravity' -and $IncludeOrca) {
        $orcaSkillsDir = Join-Path $repoRoot 'orca\skills'
        if (Test-Path -LiteralPath $orcaSkillsDir -PathType Container) {
            foreach ($d in (Get-ChildItem -LiteralPath $orcaSkillsDir -Directory | Sort-Object Name)) {
                if (Test-Path -LiteralPath (Join-Path $d.FullName 'SKILL.md') -PathType Leaf) {
                    $map[$d.Name] = @{
                        Source = $d.FullName
                        Layer  = 'orca'
                    }
                }
            }
        }
    }

    return $map
}

function Remove-DirectoryOrLinkSafe {
    param([string]$Path)
    if (-not (Test-Path -LiteralPath $Path)) { return }
    if (Test-IsReparsePoint -Path $Path) {
        # Junction / Directory Symlink 必須以 [System.IO.Directory]::Delete 僅移除連結本身，絕不遞迴刪除來源
        [System.IO.Directory]::Delete($Path, $false)
    } else {
        Remove-Item -LiteralPath $Path -Recurse -Force
    }
}

function Copy-SkillDirectory {
    param(
        [string]$SourceDir,
        [string]$DestDir
    )
    if (Test-Path -LiteralPath $DestDir) {
        Remove-DirectoryOrLinkSafe -Path $DestDir
    }
    New-Item -ItemType Directory -Path $DestDir -Force | Out-Null
    Copy-Item -Path (Join-Path $SourceDir '*') -Destination $DestDir -Recurse -Force
}

function Sync-Skill {
    param(
        [string]$PlatformName,
        [string]$SkillName,
        [string]$SourceDir,
        [string]$Layer,
        [string]$DestSkillsRoot
    )

    $destDir = Join-Path $DestSkillsRoot $SkillName
    $exists = Test-Path -LiteralPath $destDir
    $isLink = if ($exists) { Test-IsReparsePoint -Path $destDir } else { $false }
    $normSource = (Resolve-Path -LiteralPath $SourceDir).Path.TrimEnd('\').ToLowerInvariant()

    if ($Mode -eq 'Copy') {
        if (-not $exists) {
            if (-not $DryRun) {
                New-Item -ItemType Directory -Path $DestSkillsRoot -Force | Out-Null
                Copy-SkillDirectory -SourceDir $SourceDir -DestDir $destDir
            }
            Add-Record -Platform $PlatformName -Kind 'Skill' -Name $SkillName -Action 'ADD' -Detail "[$Layer] Copy -> $destDir"
            return
        }

        if ($isLink) {
            if (-not $Force) {
                Add-Record -Platform $PlatformName -Kind 'Skill' -Name $SkillName -Action 'CONFLICT' -Detail "目標為連結目錄，切換 Copy 請加 -Force（$destDir）"
                return
            }
            if (-not $DryRun) {
                Copy-SkillDirectory -SourceDir $SourceDir -DestDir $destDir
            }
            Add-Record -Platform $PlatformName -Kind 'Skill' -Name $SkillName -Action 'UPDATE' -Detail "[$Layer] 以實體複製取代既有連結 -> $destDir"
            return
        }

        $srcSig = Get-DirectorySignature -DirPath $SourceDir
        $dstSig = Get-DirectorySignature -DirPath $destDir
        if ($srcSig -eq $dstSig) {
            Add-Record -Platform $PlatformName -Kind 'Skill' -Name $SkillName -Action 'SKIP' -Detail "[$Layer] 內容已是最新"
            return
        }

        if (-not $DryRun) {
            Copy-SkillDirectory -SourceDir $SourceDir -DestDir $destDir
        }
        Add-Record -Platform $PlatformName -Kind 'Skill' -Name $SkillName -Action 'UPDATE' -Detail "[$Layer] 更新受管 Skill 內容 -> $destDir"
        return
    }

    # Mode == Junction
    if (-not $exists) {
        if (-not $DryRun) {
            New-Item -ItemType Directory -Path $DestSkillsRoot -Force | Out-Null
            New-Item -ItemType Junction -Path $destDir -Target $SourceDir | Out-Null
        }
        Add-Record -Platform $PlatformName -Kind 'Skill' -Name $SkillName -Action 'ADD' -Detail "[$Layer] Junction -> $SourceDir"
        return
    }

    if ($isLink) {
        $existingTarget = Get-LinkTargetNormalized -Path $destDir
        if ($existingTarget -eq $normSource) {
            Add-Record -Platform $PlatformName -Kind 'Skill' -Name $SkillName -Action 'SKIP' -Detail "[$Layer] Junction 已指向正確來源"
            return
        }
        if (-not $Force) {
            Add-Record -Platform $PlatformName -Kind 'Skill' -Name $SkillName -Action 'CONFLICT' -Detail "既有連結指向其他位置，覆寫請加 -Force（$destDir）"
            return
        }
        if (-not $DryRun) {
            Remove-DirectoryOrLinkSafe -Path $destDir
            New-Item -ItemType Junction -Path $destDir -Target $SourceDir | Out-Null
        }
        Add-Record -Platform $PlatformName -Kind 'Skill' -Name $SkillName -Action 'UPDATE' -Detail "[$Layer] 更新 Junction -> $SourceDir"
        return
    }

    if (-not $Force) {
        Add-Record -Platform $PlatformName -Kind 'Skill' -Name $SkillName -Action 'CONFLICT' -Detail "目標為實體目錄，改用 Junction 請加 -Force（$destDir）"
        return
    }
    if (-not $DryRun) {
        Remove-DirectoryOrLinkSafe -Path $destDir
        New-Item -ItemType Junction -Path $destDir -Target $SourceDir | Out-Null
    }
    Add-Record -Platform $PlatformName -Kind 'Skill' -Name $SkillName -Action 'UPDATE' -Detail "[$Layer] 以 Junction 取代實體目錄 -> $SourceDir"
}

function Sync-ManagedFile {
    param(
        [string]$PlatformName,
        [string]$Kind,
        [string]$DisplayName,
        [string]$SourceFile,
        [string]$DestFile,
        [bool]$AllowWrite,
        [string]$OptInFlagName
    )

    if (-not (Test-Path -LiteralPath $SourceFile -PathType Leaf)) {
        return
    }

    $destExists = Test-Path -LiteralPath $DestFile -PathType Leaf
    if ($destExists) {
        $srcHash = (Get-FileHash -LiteralPath $SourceFile -Algorithm SHA256).Hash
        $dstHash = (Get-FileHash -LiteralPath $DestFile -Algorithm SHA256).Hash
        if ($srcHash -eq $dstHash) {
            Add-Record -Platform $PlatformName -Kind $Kind -Name $DisplayName -Action 'SKIP' -Detail '內容已是最新'
            return
        }
        if (-not $AllowWrite) {
            Add-Record -Platform $PlatformName -Kind $Kind -Name $DisplayName -Action 'SKIP' -Detail "存在差異但預設保護不覆寫（需加 $OptInFlagName 才會備份並更新）"
            return
        }
        $stamp = Get-Date -Format 'yyyyMMdd-HHmmss'
        $backupPath = "$DestFile.bak.$stamp"
        if (-not $DryRun) {
            Copy-Item -LiteralPath $DestFile -Destination $backupPath -Force
            Copy-Item -LiteralPath $SourceFile -Destination $DestFile -Force
        }
        Add-Record -Platform $PlatformName -Kind $Kind -Name $DisplayName -Action 'UPDATE' -Detail "備份至 $backupPath 並更新 -> $DestFile"
        return
    }

    if (-not $AllowWrite) {
        Add-Record -Platform $PlatformName -Kind $Kind -Name $DisplayName -Action 'SKIP' -Detail "目標尚未建立（預設不寫入，需加 $OptInFlagName）"
        return
    }
    if (-not $DryRun) {
        $parent = Split-Path -Parent $DestFile
        if (-not (Test-Path -LiteralPath $parent)) {
            New-Item -ItemType Directory -Path $parent -Force | Out-Null
        }
        Copy-Item -LiteralPath $SourceFile -Destination $DestFile -Force
    }
    Add-Record -Platform $PlatformName -Kind $Kind -Name $DisplayName -Action 'ADD' -Detail "建立 -> $DestFile"
}

function Sync-SharedRules {
    param(
        [string]$PlatformName,
        [string]$DestReferencesRoot
    )

    $sharedRulesDir = Join-Path $repoRoot 'shared\rules'
    if (-not (Test-Path -LiteralPath $sharedRulesDir -PathType Container)) {
        return
    }

    $ruleFiles = Get-ChildItem -LiteralPath $sharedRulesDir -File -Filter '*.md' | Sort-Object Name
    foreach ($file in $ruleFiles) {
        $destFile = Join-Path $DestReferencesRoot $file.Name
        if (Test-Path -LiteralPath $destFile -PathType Leaf) {
            $srcHash = (Get-FileHash -LiteralPath $file.FullName -Algorithm SHA256).Hash
            $dstHash = (Get-FileHash -LiteralPath $destFile -Algorithm SHA256).Hash
            if ($srcHash -eq $dstHash) {
                Add-Record -Platform $PlatformName -Kind 'SharedRule' -Name $file.Name -Action 'SKIP' -Detail '內容已是最新'
                continue
            }
            if (-not $DryRun) {
                Copy-Item -LiteralPath $file.FullName -Destination $destFile -Force
            }
            Add-Record -Platform $PlatformName -Kind 'SharedRule' -Name $file.Name -Action 'UPDATE' -Detail "[shared/rules] 更新 -> $destFile"
        } else {
            if (-not $DryRun) {
                if (-not (Test-Path -LiteralPath $DestReferencesRoot)) {
                    New-Item -ItemType Directory -Path $DestReferencesRoot -Force | Out-Null
                }
                Copy-Item -LiteralPath $file.FullName -Destination $destFile -Force
            }
            Add-Record -Platform $PlatformName -Kind 'SharedRule' -Name $file.Name -Action 'ADD' -Detail "[shared/rules] Copy -> $destFile"
        }
    }
}

function Install-Platform {
    param([string]$PlatformName)

    $skillMap = Get-PlatformSkillMap -PlatformName $PlatformName
    $destSkillsRoot = if ($PlatformName -eq 'codex') {
        Join-Path $effectiveHome '.codex\skills'
    } else {
        Join-Path $effectiveHome '.gemini\config\skills'
    }
    $destReferencesRoot = if ($PlatformName -eq 'codex') {
        Join-Path $effectiveHome '.codex\references'
    } else {
        Join-Path $effectiveHome '.gemini\config\skills\_shared'
    }

    foreach ($skillName in $skillMap.Keys) {
        $entry = $skillMap[$skillName]
        Sync-Skill -PlatformName $PlatformName -SkillName $skillName -SourceDir $entry.Source -Layer $entry.Layer -DestSkillsRoot $destSkillsRoot
    }

    Sync-SharedRules -PlatformName $PlatformName -DestReferencesRoot $destReferencesRoot

    # 保護檢查：盤點既有非受管（第三方／個人）Skills，明確標示保留
    if (Test-Path -LiteralPath $destSkillsRoot -PathType Container) {
        $unmanaged = Get-ChildItem -LiteralPath $destSkillsRoot -Directory -Force |
            Where-Object { -not $skillMap.Contains($_.Name) -and -not ($PlatformName -eq 'antigravity' -and $_.Name -eq '_shared') } |
            Sort-Object Name

        foreach ($dir in $unmanaged) {
            if ($PlatformName -eq 'antigravity' -and $dir.Name -eq 'start-refactor' -and $RemoveLegacyStartRefactor) {
                $legacySkillFile = Join-Path $dir.FullName 'SKILL.md'
                if (Test-Path -LiteralPath $legacySkillFile -PathType Leaf) {
                    if (-not $DryRun) {
                        Remove-DirectoryOrLinkSafe -Path $dir.FullName
                    }
                    Add-Record -Platform $PlatformName -Kind 'Legacy' -Name 'start-refactor' -Action 'REMOVE' -Detail "依明確授權移除殘留舊版 Skill（$($dir.FullName)）"
                    continue
                }
            }
            Add-Record -Platform $PlatformName -Kind 'ThirdParty' -Name $dir.Name -Action 'PRESERVE' -Detail '非 MySkills 管轄項目，保留不動'
        }
    }

    # 全域規範與 Codex Subagent（預設保護，帶開關才備份並更新）
    if ($PlatformName -eq 'codex') {
        Sync-ManagedFile -PlatformName 'codex' -Kind 'GlobalRule' -DisplayName 'AGENTS.md' `
            -SourceFile (Join-Path $repoRoot 'codex\AGENTS.md') `
            -DestFile (Join-Path $effectiveHome '.codex\AGENTS.md') `
            -AllowWrite $IncludeGlobalRules.IsPresent -OptInFlagName '-IncludeGlobalRules'

        Sync-ManagedFile -PlatformName 'codex' -Kind 'Subagent' -DisplayName 'luna-worker.toml' `
            -SourceFile (Join-Path $repoRoot 'codex\agents\luna-worker.toml') `
            -DestFile (Join-Path $effectiveHome '.codex\agents\luna-worker.toml') `
            -AllowWrite $IncludeCodexAgents.IsPresent -OptInFlagName '-IncludeCodexAgents'
    } else {
        Sync-ManagedFile -PlatformName 'antigravity' -Kind 'GlobalRule' -DisplayName 'GEMINI.md' `
            -SourceFile (Join-Path $repoRoot 'antigravity\GEMINI.md') `
            -DestFile (Join-Path $effectiveHome '.gemini\GEMINI.md') `
            -AllowWrite $IncludeGlobalRules.IsPresent -OptInFlagName '-IncludeGlobalRules'
    }
}

$targetsToRun = if ($Target -eq 'all') { @('codex', 'antigravity') } else { @($Target) }

Write-Output ("=== MySkills 安裝同步{0} ===" -f $(if ($DryRun) { '（Dry Run 預覽，不寫入任何檔案）' } else { '' }))
Write-Output ("來源儲存庫：$repoRoot")
Write-Output ("目標根目錄：$effectiveHome")
Write-Output ("目標平台：$($targetsToRun -join ', ') | 模式：$Mode | Orca 協作 Skill：$(if ($IncludeOrca) { '啟用（Antigravity）' } else { '未選用' })")
if ($IncludeOrca -and $Target -eq 'codex') {
    Write-Output '提示：orca-collaboration 僅安裝於預設 Coordinator 平台（Antigravity），不會安裝至 Codex。'
}
Write-Output ''

foreach ($t in $targetsToRun) {
    Install-Platform -PlatformName $t
}

$records | Format-Table -AutoSize Platform, Kind, Name, Action, Detail

$summary = $records | Group-Object Action | Sort-Object Name | ForEach-Object { "$($_.Name)=$($_.Count)" }
Write-Output ("摘要：{0}" -f ($summary -join ', '))

$conflictCount = @($records | Where-Object { $_.Action -eq 'CONFLICT' }).Count
if ($conflictCount -gt 0) {
    Write-Output "注意：偵測到 $conflictCount 項衝突已安全略過，請檢視上方 Detail 欄位。"
    exit 1
}
exit 0
