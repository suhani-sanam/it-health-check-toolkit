
<#
IT Support Health-Check Toolkit
Author: Suhani Sanam K
Collects system, disk, network, service and event-log details.
Saves an HTML report in the reports folder.
#>

# ---------- Initial setup ----------

$ComputerName = $env:COMPUTERNAME
$TimeStamp = Get-Date -Format "yyyy-MM-dd_HH-mm"

$ReportFolder = Join-Path $PSScriptRoot "reports"

if (-not (Test-Path $ReportFolder)) {
    New-Item -ItemType Directory -Path $ReportFolder -Force | Out-Null
}

$ReportPath = Join-Path $ReportFolder "HealthReport_$($ComputerName)_$($TimeStamp).html"

Write-Host "Running health check on $ComputerName ..." -ForegroundColor Cyan

# ---------- 1. System information ----------

$os = Get-CimInstance Win32_OperatingSystem
$cs = Get-CimInstance Win32_ComputerSystem
$cpu = Get-CimInstance Win32_Processor | Select-Object -First 1

$uptime = (Get-Date) - $os.LastBootUpTime

$system = [pscustomobject]@{
    'Computer Name'  = $ComputerName
    'User'           = $env:USERNAME
    'OS'             = $os.Caption
    'OS Build'       = $os.BuildNumber
    'Manufacturer'   = $cs.Manufacturer
    'Model'          = $cs.Model
    'CPU'            = $cpu.Name
    'CPU Load (%)'   = $cpu.LoadPercentage
    'RAM Total (GB)' = [math]::Round($cs.TotalPhysicalMemory / 1GB, 1)
    'RAM Free (GB)'  = [math]::Round($os.FreePhysicalMemory / 1MB, 1)
    'Uptime'         = "{0} days {1} hours" -f $uptime.Days, $uptime.Hours
}

# ---------- 2. Disk space ----------

$disks = Get-CimInstance Win32_LogicalDisk -Filter "DriveType=3" |
ForEach-Object {

    $freePct = if ($_.Size -gt 0) {
        [math]::Round(($_.FreeSpace / $_.Size) * 100, 1)
    } else {
        0
    }

    $status = 'OK'

    if ($freePct -lt 15) {
        $status = 'LOW SPACE'
    }

    [pscustomobject]@{
        'Drive'     = $_.DeviceID
        'Size (GB)' = [math]::Round($_.Size / 1GB, 1)
        'Free (GB)' = [math]::Round($_.FreeSpace / 1GB, 1)
        'Free (%)'  = $freePct
        'Status'    = $status
    }
}

# ---------- 3. Network configuration ----------

$ipInfo = Get-NetIPConfiguration |
Where-Object { $_.IPv4DefaultGateway } |
ForEach-Object {

    [pscustomobject]@{
        'Adapter'     = $_.InterfaceAlias
        'IPv4'        = ($_.IPv4Address.IPAddress -join ', ')
        'Gateway'     = ($_.IPv4DefaultGateway.NextHop -join ', ')
        'DNS Servers' = ($_.DNSServer.ServerAddresses -join ', ')
    }
}

# ---------- 4. Connectivity tests ----------

function Test-Check($Name, [scriptblock]$Test) {

    $ok = $false

    try {
        $ok = [bool](& $Test)
    }
    catch {
        $ok = $false
    }

    $result = 'FAIL'

    if ($ok) {
        $result = 'PASS'
    }

    [pscustomobject]@{
        'Check'  = $Name
        'Result' = $result
    }
}

$network = @(
    Test-Check 'Internet (ping 8.8.8.8)' {
        Test-Connection -ComputerName 8.8.8.8 -Count 2 -Quiet
    }

    Test-Check 'DNS (resolve microsoft.com)' {
        Resolve-DnsName microsoft.com -ErrorAction Stop
    }

    Test-Check 'Microsoft 365 (port 443)' {
        Test-NetConnection -ComputerName outlook.office365.com -Port 443 -InformationLevel Quiet -WarningAction SilentlyContinue
    }

    Test-Check 'Zoho (port 443)' {
        Test-NetConnection -ComputerName www.zoho.com -Port 443 -InformationLevel Quiet -WarningAction SilentlyContinue
    }
)

# ---------- 5. Automatic services not running ----------

$services = Get-CimInstance Win32_Service -Filter "StartMode='Auto' AND State<>'Running'" |
Select-Object @{Name='Service';Expression={$_.DisplayName}},
              @{Name='State';Expression={$_.State}}

# ---------- 6. System errors in the last 24 hours ----------

$events = Get-WinEvent -FilterHashtable @{
    LogName = 'System'
    Level = 2
    StartTime = (Get-Date).AddDays(-1)
} -MaxEvents 10 -ErrorAction SilentlyContinue |
Select-Object @{Name='Time';Expression={$_.TimeCreated}},
              @{Name='Source';Expression={$_.ProviderName}},
              @{Name='Event ID';Expression={$_.Id}},
              @{Name='Message';Expression={($_.Message -split "`n")[0]}}

# ---------- 7. Build HTML report ----------

$css = @"
<style>
body {
    font-family: Segoe UI, Arial;
    margin: 20px;
    color: #222;
}
h1, h2 {
    color: #0b5394;
}
h2 {
    border-bottom: 1px solid #ccc;
    padding-bottom: 4px;
}
table {
    border-collapse: collapse;
    margin-bottom: 20px;
}
th, td {
    border: 1px solid #ccc;
    padding: 6px 10px;
    text-align: left;
}
th {
    background: #0b5394;
    color: white;
}
</style>
"@

function ConvertTo-Section($Title, $Data) {

    if (-not $Data) {
        return "<h2>$Title</h2><p>No records found.</p>"
    }

    return ($Data | ConvertTo-Html -Fragment -PreContent "<h2>$Title</h2>" | Out-String)
}

$body = @(
    "<h1>IT Health Check Report</h1>"

    "<p>Computer: $ComputerName | Generated: $(Get-Date -Format 'dd MMM yyyy HH:mm')</p>"

    ($system | ConvertTo-Html -As List -Fragment -PreContent "<h2>System Information</h2>" | Out-String)

    (ConvertTo-Section 'Disk Space' $disks)

    (ConvertTo-Section 'Network Configuration' $ipInfo)

    (ConvertTo-Section 'Connectivity Tests' $network)

    (ConvertTo-Section 'Automatic Services Not Running' $services)

    (ConvertTo-Section 'System Errors (last 24 hours)' $events)
) -join "`n"

ConvertTo-Html -Head $css -Body $body -Title "Health Check - $ComputerName" |
Out-File -FilePath $ReportPath -Encoding utf8

# ---------- 8. Summary ----------

$lowDisks = @($disks | Where-Object Status -eq 'LOW SPACE').Count

$failedNet = @($network | Where-Object Result -eq 'FAIL').Count

Write-Host ""
Write-Host "========== HEALTH CHECK SUMMARY ==========" -ForegroundColor Cyan

Write-Host "Computer Name        : $ComputerName"
Write-Host "Disks with low space : $lowDisks"
Write-Host "Failed network checks: $failedNet"

Write-Host "Report saved to: $ReportPath" -ForegroundColor Green

# ---------- 9. Open HTML report ----------

Start-Process -FilePath $ReportPath
