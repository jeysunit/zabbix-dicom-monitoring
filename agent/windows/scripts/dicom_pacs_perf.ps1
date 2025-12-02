param(
    [string]$ip,
    [string]$port,
    [string]$aet,
    [string]$aec,
    [string]$timeout
)

# Validate arguments
if (-not $ip -or -not $port -or -not $aet -or -not $aec -or -not $timeout) {
    [Console]::Error.WriteLine("Usage: dicom_pacs_perf.ps1 <ip> <port> <calling_aet> <called_aet> <timeout>")
    Write-Output "-9"
    exit 0
}

$ECHOSCU = "C:\dcmtk-3.6.9-win64-dynamic\bin\echoscu.exe"

# Build command
$arguments = "-to $timeout -aet $aet -aec $aec $ip $port"

# Prepare process
$psi = New-Object System.Diagnostics.ProcessStartInfo
$psi.FileName = $ECHOSCU
$psi.Arguments = $arguments
$psi.RedirectStandardError = $true
$psi.RedirectStandardOutput = $true
$psi.UseShellExecute = $false
$psi.CreateNoWindow = $true

$process = New-Object System.Diagnostics.Process
$process.StartInfo = $psi

# Measure time
$start = Get-Date
$process.Start() | Out-Null
$stdout = $process.StandardOutput.ReadToEnd()
$stderr = $process.StandardError.ReadToEnd()
$process.WaitForExit()
$end = Get-Date

$elapsed = ($end - $start).TotalSeconds
$exit = $process.ExitCode

# Failure handling
if ($exit -ne 0) {
    if ($stderr -match "No response from peer") {
        Write-Output "-1"
    }
    elseif ($stderr -match "Association") {
        Write-Output "-2"
    }
    else {
        Write-Output "-3"
    }
    exit 0
}

# Success (3 decimals)
"{0:N3}" -f $elapsed
exit 0
