# ============================================================================
#  HazVsRPG - Collectible Monitor
# ----------------------------------------------------------------------------
#  Watches every .txt file inside  source-text-files\  and adds their numbers
#  together. Whenever any file changes it rewrites:
#
#     total.txt        ->  e.g.  7 / 100
#     percentage.txt   ->  e.g.  7.00%
#
#  The target number (the "100") is read from  target.txt  -- edit that file
#  to change the goal. No need to touch this script.
#
#  Just leave this window open while you stream. Close it to stop.
# ============================================================================

# --- Work out where this script lives so it runs the same on any PC ---------
$Root       = Split-Path -Parent $MyInvocation.MyCommand.Definition
$SourceDir  = Join-Path $Root 'source-text-files'
$TargetFile = Join-Path $Root 'target.txt'
$TotalFile  = Join-Path $Root 'total.txt'
$PctFile    = Join-Path $Root 'percentage.txt'

# How often (in seconds) to check for changes. 0.5 is plenty responsive.
$PollSeconds = 0.5

# --- Helper: read a number out of a text file, ignoring junk/blank lines -----
function Read-Number($path) {
    if (-not (Test-Path -LiteralPath $path)) { return 0 }
    try {
        $raw = Get-Content -LiteralPath $path -Raw -ErrorAction Stop
    } catch {
        # File was locked mid-write (e.g. someone saving it). Treat as 0 for now;
        # the next poll will pick up the real value.
        return 0
    }
    if ([string]::IsNullOrWhiteSpace($raw)) { return 0 }

    # Grab the first number we find (handles "5", "5.5", " 5 ", "5\r\n", etc.)
    $m = [regex]::Match($raw, '-?\d+(\.\d+)?')
    if ($m.Success) {
        return [double]::Parse($m.Value, [System.Globalization.CultureInfo]::InvariantCulture)
    }
    return 0
}

# --- Helper: format a number cleanly (7 stays "7", 7.5 stays "7.5") ----------
function Format-Number($n) {
    if ($n -eq [math]::Floor($n)) { return [int]$n }
    return [math]::Round($n, 2)
}

# --- The core: tally everything up and write the output files ----------------
function Update-Outputs {
    # 1. Sum every .txt file in the source folder
    $sum = 0.0
    if (Test-Path -LiteralPath $SourceDir) {
        foreach ($f in Get-ChildItem -LiteralPath $SourceDir -Filter '*.txt' -File) {
            $sum += Read-Number $f.FullName
        }
    }

    # 2. Read the target (X). Fall back to 0 if missing/blank.
    $target = Read-Number $TargetFile

    # 3. Build the strings
    $sumText   = Format-Number $sum
    $totalText = "$sumText / $(Format-Number $target)"

    if ($target -gt 0) {
        $pct = ($sum / $target) * 100
    } else {
        $pct = 0
    }
    $pctText = ('{0:0.00}%' -f $pct)

    # 4. Write them out (no trailing newline -- cleaner for OBS text sources)
    [System.IO.File]::WriteAllText($TotalFile, $totalText)
    [System.IO.File]::WriteAllText($PctFile,   $pctText)

    return "$totalText    ($pctText)"
}

# --- Build a quick "signature" of all inputs so we only rewrite on change ----
function Get-Signature {
    $parts = @()
    if (Test-Path -LiteralPath $SourceDir) {
        foreach ($f in Get-ChildItem -LiteralPath $SourceDir -Filter '*.txt' -File | Sort-Object Name) {
            $parts += "$($f.Name)|$($f.Length)|$($f.LastWriteTimeUtc.Ticks)"
        }
    }
    if (Test-Path -LiteralPath $TargetFile) {
        $t = Get-Item -LiteralPath $TargetFile
        $parts += "TARGET|$($t.Length)|$($t.LastWriteTimeUtc.Ticks)"
    }
    return ($parts -join ';')
}

# ============================================================================
#  Run
# ============================================================================
Write-Host ''
Write-Host '  HazVsRPG tally monitor is running.' -ForegroundColor Green
Write-Host "  Watching: $SourceDir"
Write-Host "  Target  : $TargetFile  (edit this file to change the goal)"
Write-Host '  Keep this window open. Close it to stop.' -ForegroundColor Yellow
Write-Host ''

# Do one update immediately on startup
$result = Update-Outputs
Write-Host ("  [start]  {0}" -f $result)
$lastSig = Get-Signature

# Then loop forever, only rewriting when something actually changed
while ($true) {
    Start-Sleep -Seconds $PollSeconds
    $sig = Get-Signature
    if ($sig -ne $lastSig) {
        $lastSig = $sig
        try {
            $result = Update-Outputs
            $stamp  = (Get-Date).ToString('HH:mm:ss')
            Write-Host ("  [{0}]  {1}" -f $stamp, $result)
        } catch {
            Write-Host ("  [error] {0}" -f $_.Exception.Message) -ForegroundColor Red
        }
    }
}
