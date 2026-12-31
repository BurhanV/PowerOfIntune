<#
.SYNOPSIS
    Collects Microsoft Intune One Data Collector (ODC) diagnostic logs on a managed
    endpoint and stages them to a central folder for remote retrieval.

.DESCRIPTION
    Designed to run unattended in the SYSTEM security context (e.g. as an Intune
    remediation or Win32 app). The script:
      1. Downloads the Intune One Data Collector (IntuneODCStandAlone.ps1) and its
         companion Intune.xml configuration from Microsoft's aka.ms short links into a
         dedicated working folder.
      2. Launches the collector hidden and suppresses the "System Information" (msinfo32)
         window it spawns by hiding the window without killing the process, so the .nfo
         export still completes. Under SYSTEM (session 0) the window is not visible to the
         end user at all; this suppression is belt-and-suspenders for interactive runs.
      3. Tracks the collector to completion, or to a configurable timeout, then locates the
         resulting .zip the tool produces in the working folder.
      4. Copies the collected archive to the destination folder as
         ODC_<ComputerName>_<Timestamp>.zip.
      5. Applies a retention policy (default 20 days) to its own outputs, terminates any
         lingering collector/msinfo32 processes, and deletes its working folder so no
         remnants remain.
    A timestamped run log is written alongside the archive and includes detailed DIAG
    entries (environment, watched paths, per-minute heartbeats, collector output, file
    inventory) to make remote troubleshooting possible without accessing the device.

.PARAMETER DestFolder
    Folder where the collected log archive and the run log are stored.
    Default: C:\ProgramData\bvwmdm\AppLogs

.PARAMETER WorkDir
    Temporary working folder for the downloaded collector and its output.
    Fully removed during teardown. Default: C:\ProgramData\bvwmdm\_odcwork

.PARAMETER OdcTimeoutMin
    Maximum minutes to wait for the collector to finish and produce its archive.
    ODC collection commonly takes 20-30 minutes. Default: 60

.PARAMETER RetentionDays
    Age in days beyond which this script's own ODC outputs are purged. Default: 20

.OUTPUTS
    ODC_<ComputerName>_<Timestamp>.zip               - the collected Intune ODC logs
    ODC_LogCollector_<ComputerName>_<Timestamp>.log  - per-run diagnostic log
    Both written to DestFolder.

.NOTES
    Tool:           Intune ODC Log Collector
    Owner:          Burhan Vejalpurwala
    Version:        1.0
    Source:         Based on the Intune One Data Collector (github.com/markstan/IntuneOneDataCollector).

    Disclaimer:
        This script is provided "as is", without express or implied warranties.
        Use it at your own discretion and risk. Review the code, test it in a
        controlled environment before deployment, and protect the diagnostic
        data you collect. To the fullest extent permitted by applicable law,
        the author is not liable for any loss or damage arising from use of
        this script, including data loss, system damage, or service disruption.

    Execution context:
      - Must run elevated and is intended for the SYSTEM context.
      - Save the .ps1 as UTF-8 before uploading to Intune. ASCII-only content is used
        deliberately to avoid encoding-related parser errors in the Intune agent.
      - ODC collection is slow (20-30 min is normal). If a device approaches the Intune
        remediation per-script time limit, deploy this as a Win32 app or scheduled task
        instead, which gives the collection more headroom than a remediation.
      - The collector spawns a "System Information" (msinfo32) window; the script hides it
        without aborting the export. In SYSTEM/session 0 it is never shown to the user.

.EXAMPLE
    .\LogCollector-ODC-V1.ps1
    Runs with all defaults. Intended invocation for an Intune remediation/Win32 deployment.
#>

[CmdletBinding()]
param(
    [string]$DestFolder    = "C:\ProgramData\bvwmdm\AppLogs",
    [string]$WorkDir       = "C:\ProgramData\bvwmdm\_odcwork",
    [int]   $OdcTimeoutMin = 60,
    [int]   $RetentionDays = 20
)

# ---- environment hardening (silent, no UI, modern TLS) ----
$ErrorActionPreference = 'Continue'
$ProgressPreference    = 'SilentlyContinue'
try { [Net.ServicePointManager]::SecurityProtocol = [Net.SecurityProtocolType]::Tls12 } catch {}

New-Item -ItemType Directory -Force -Path $DestFolder, $WorkDir | Out-Null
$stamp   = Get-Date -Format 'yyyy-MM-dd_HH-mm-ss'
$comp    = $env:COMPUTERNAME
$LogFile = Join-Path $DestFolder "ODC_LogCollector_${comp}_$stamp.log"

function Write-Log {
    param([string]$Msg)
    $line = "{0}  {1}" -f (Get-Date -Format 'yyyy-MM-dd HH:mm:ss'), $Msg
    Add-Content -Path $LogFile -Value $line -ErrorAction SilentlyContinue
}

# ---- helper: hide any System Information (msinfo32) window the ODC tool spawns ----
# Hides the window without killing the process, so the .nfo export still completes.
try {
Add-Type -Namespace Win -Name Native -MemberDefinition @"
[System.Runtime.InteropServices.DllImport("user32.dll")]
public static extern bool ShowWindow(System.IntPtr hWnd, int nCmdShow);
"@ -ErrorAction SilentlyContinue
} catch {}

function Hide-MsInfoWindows {
    foreach ($p in (Get-Process msinfo32 -ErrorAction SilentlyContinue)) {
        if ($p.MainWindowHandle -ne 0) {
            try { [Win.Native]::ShowWindow($p.MainWindowHandle, 0) | Out-Null } catch {}
        }
    }
}

$isSystem = ($env:USERNAME -eq "$($env:COMPUTERNAME)$")
Write-Log "=== ODC run start on $comp (SYSTEM context: $isSystem) ==="

# ---- retention: remove ODC outputs older than RetentionDays ----
try {
    $cutoff = (Get-Date).AddDays(-$RetentionDays)
    Get-ChildItem $DestFolder -File -ErrorAction SilentlyContinue |
        Where-Object { ($_.Name -like 'ODC_*.zip' -or $_.Name -like 'ODC_LogCollector_*.log') -and $_.LastWriteTime -lt $cutoff } |
        ForEach-Object {
            Write-Log "Retention: removing old file $($_.Name)"
            Remove-Item $_.FullName -Force -ErrorAction SilentlyContinue
        }
}
catch { Write-Log "Retention: $($_.Exception.Message)" }

$odc    = $null
$odcZip = $null
try {
    Push-Location $WorkDir

    # Download the Intune One Data Collector and its configuration
    Write-Log "ODC: downloading collector + config"
    Invoke-WebRequest -Uri 'https://aka.ms/intunePS1' -OutFile (Join-Path $WorkDir 'IntuneODCStandAlone.ps1') -UseBasicParsing -ErrorAction Stop
    Invoke-WebRequest -Uri 'https://aka.ms/intuneXML' -OutFile (Join-Path $WorkDir 'Intune.xml') -UseBasicParsing -ErrorAction Stop

    $preZips = @(Get-ChildItem $WorkDir -Filter *.zip -ErrorAction SilentlyContinue | Select-Object -Expand FullName)
    $startT  = Get-Date

    # ---- environment diagnostics ----
    Write-Log "DIAG: USERNAME=$env:USERNAME"
    Write-Log "DIAG: USERPROFILE=$env:USERPROFILE"
    Write-Log "DIAG: TEMP=$env:TEMP"
    Write-Log "DIAG: WorkDir=$WorkDir"
    $dlNames = (Get-ChildItem $WorkDir -File -ErrorAction SilentlyContinue | Select-Object -Expand Name) -join ', '
    Write-Log "DIAG: downloaded files = $dlNames"

    # Capture the collector's own console output (if any)
    $stdOut = Join-Path $WorkDir 'odc_stdout.txt'
    $stdErr = Join-Path $WorkDir 'odc_stderr.txt'

    Write-Log "ODC: launching hidden (timeout $OdcTimeoutMin min)"
    $odc = Start-Process -FilePath 'powershell.exe' `
        -ArgumentList '-NoProfile','-ExecutionPolicy','Bypass','-WindowStyle','Hidden','-File',(Join-Path $WorkDir 'IntuneODCStandAlone.ps1') `
        -WorkingDirectory $WorkDir -WindowStyle Hidden -PassThru `
        -RedirectStandardOutput $stdOut -RedirectStandardError $stdErr

    # Block until ODC finishes (tracked); suppress its System Information window throughout.
    $deadline = (Get-Date).AddMinutes($OdcTimeoutMin)
    $tick     = 0
    while (-not $odc.HasExited) {
        $tick++
        Hide-MsInfoWindows

        # poll for the output zip (it may appear at or just before process end)
        $cand = Get-ChildItem $WorkDir -Filter *.zip -ErrorAction SilentlyContinue |
                Where-Object { $_.FullName -notin $preZips -and $_.LastWriteTime -ge $startT } |
                Sort-Object LastWriteTime -Descending | Select-Object -First 1
        if ($cand) {
            $s1 = $cand.Length; Start-Sleep -Seconds 5; $cand.Refresh()
            if ($cand.Length -eq $s1 -and $cand.Length -gt 0) {
                $odcZip = $cand
                Write-Log "DIAG: zip detected -> $($cand.FullName) ($([math]::Round($cand.Length/1MB,2)) MB)"
                break
            }
        }

        # heartbeat about once a minute (loop sleeps 3s, so every 20 ticks)
        if ($tick % 20 -eq 1) {
            $zips = (Get-ChildItem $WorkDir -Filter *.zip -ErrorAction SilentlyContinue | Select-Object -Expand Name) -join ', '
            $msi  = @(Get-Process msinfo32 -ErrorAction SilentlyContinue).Count
            Write-Log "DIAG: t+$([int]((Get-Date)-$startT).TotalSeconds)s odc-running=True ; msinfo32 procs=$msi ; zips in workdir: $(if ($zips) { $zips } else { 'none yet' })"
        }

        if ((Get-Date) -gt $deadline) {
            Write-Log "ODC: TIMEOUT after $OdcTimeoutMin min - stopping"
            try { Stop-Process -Id $odc.Id -Force -ErrorAction SilentlyContinue } catch {}
            Get-Process msinfo32 -ErrorAction SilentlyContinue | Stop-Process -Force -ErrorAction SilentlyContinue
            break
        }

        Start-Sleep -Seconds 3
    }

    if ($odc.HasExited) {
        Write-Log "DIAG: ODC process exited (code $($odc.ExitCode)) at t+$([int]((Get-Date)-$startT).TotalSeconds)s"
    }

    # Final completion check: a new zip in the work folder = success.
    if (-not $odcZip) {
        Start-Sleep -Seconds 5
        $odcZip = Get-ChildItem $WorkDir -Filter *.zip -ErrorAction SilentlyContinue |
                  Where-Object { $_.FullName -notin $preZips -and $_.LastWriteTime -ge $startT } |
                  Sort-Object LastWriteTime -Descending | Select-Object -First 1
        if ($odcZip) { Write-Log "DIAG: zip found after exit -> $($odcZip.FullName)" }
    }

    # dump whatever the collector printed
    foreach ($f in @($stdOut, $stdErr)) {
        if (Test-Path $f) {
            $txt = Get-Content $f -Raw -ErrorAction SilentlyContinue
            if ($txt -and $txt.Trim()) { Write-Log "DIAG: $([IO.Path]::GetFileName($f)) >>> $($txt.Trim())" }
        }
    }

    # inventory of the work folder for troubleshooting
    $contents = (Get-ChildItem $WorkDir -Recurse -ErrorAction SilentlyContinue | Select-Object -Expand Name) -join ', '
    Write-Log "DIAG: workdir contents: $(if ($contents) { $contents } else { 'empty' })"

    if ($odcZip) {
        $dst = Join-Path $DestFolder ("ODC_{0}_{1}.zip" -f $comp, $stamp)
        Copy-Item $odcZip.FullName $dst -Force
        Write-Log "ODC: collected -> $dst (source: $($odcZip.FullName))"
    } else {
        Write-Log "ODC: no output zip found within $OdcTimeoutMin min"
    }
}
catch {
    Write-Log "ODC: ERROR ($($_.Exception.Message))"
}
finally {
    Pop-Location -ErrorAction SilentlyContinue
}

# ---- teardown: stop any lingering processes, then remove the entire _odcwork folder ----
try {
    if ($odc -and -not $odc.HasExited) {
        Stop-Process -Id $odc.Id -Force -ErrorAction SilentlyContinue
    }
    Get-Process msinfo32 -ErrorAction SilentlyContinue | Stop-Process -Force -ErrorAction SilentlyContinue
    Start-Sleep -Seconds 2
    if (Test-Path $WorkDir) {
        Remove-Item $WorkDir -Recurse -Force -ErrorAction SilentlyContinue
        if (Test-Path $WorkDir) {
            Start-Sleep -Seconds 3
            Remove-Item $WorkDir -Recurse -Force -ErrorAction SilentlyContinue
        }
    }
    if (Test-Path $WorkDir) {
        Write-Log "Teardown: WARNING - $WorkDir still present"
    } else {
        Write-Log "Teardown: _odcwork folder removed"
    }
}
catch { Write-Log "Teardown: $($_.Exception.Message)" }

Write-Log "=== ODC run end. Outputs in $DestFolder ==="