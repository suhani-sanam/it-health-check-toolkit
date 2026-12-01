# IT Support Health-Check Toolkit

A Windows PowerShell project that collects basic computer health information, checks network connectivity, identifies stopped automatic services, reviews recent System event-log errors, and generates an HTML report.

**Author:** Suhani Sanam K  
**Project type:** IT Support / Windows Administration / PowerShell Automation

> This project is intended as a basic diagnostic aid for IT support practice. It reports indicators that may need investigation; it does not automatically diagnose every underlying cause.

## Project Overview

The toolkit automates several routine first-line IT checks that a support technician may perform when investigating a Windows computer. Instead of collecting each item manually, the script gathers the information and saves it in a structured HTML report.

## Features

- **System information:** Computer name, logged-in user, Windows edition and build, manufacturer, model, CPU details, memory and uptime.
- **Disk monitoring:** Lists fixed drives, capacity and free space. Flags a drive when free space is below 15%.
- **Network configuration:** Collects active network adapters with an IPv4 default gateway, IPv4 address, gateway and DNS server details.
- **Connectivity checks:** Tests ICMP reachability to `8.8.8.8`, DNS resolution for `microsoft.com`, and TCP port 443 connectivity to Microsoft 365 and Zoho endpoints.
- **Windows services:** Lists services configured for automatic startup that are not currently running.
- **Event-log review:** Retrieves up to 10 System log error-level events from the previous 24 hours.
- **HTML reporting:** Creates a timestamped HTML report in the `reports` folder and opens it in the default browser.

## Project Structure

```text
it-health-check-toolkit/
├── README.md
├── HealthCheck.ps1
├── QuickFix.ps1                 # Optional helper script
├── reports/
│   └── .gitkeep
├── sample-report/
│   └── HealthReport_sample.html
└── screenshots/
    ├── powershell-output.png
    ├── html-report.png
    └── project-structure.png
```

The `reports` folder is used for reports generated on the local computer. The sample report is illustrative and does not represent real results from a particular device.

## Requirements

- Windows 10 or Windows 11
- Windows PowerShell 5.1 (recommended)
- Network connection for external connectivity tests
- Permission to read the relevant system information and event logs

Some commands or event-log records may be unavailable depending on Windows version, permissions, network policy, firewall rules or PowerShell environment.

## How to Run

1. Download or clone this repository.
2. Open Windows PowerShell.
3. Change directory to the project folder. For example:

   ```powershell
   cd "$HOME\OneDrive\Desktop\it-health-check-toolkit"
   ```

4. Run the script for the current PowerShell process:

   ```powershell
   Set-ExecutionPolicy -Scope Process -ExecutionPolicy Bypass
   ```

5. Execute the health-check script:

   ```powershell
   .\HealthCheck.ps1
   ```

   Alternatively, run it using:

   ```powershell
   powershell.exe -ExecutionPolicy Bypass -File .\HealthCheck.ps1
   ```

6. When execution completes, the report is saved in the `reports` folder and opened in your default browser.

## Output

The script creates a report with a filename similar to:

```text
reports/
└── HealthReport_COMPUTERNAME_2026-12-01_16-00.html
```

The computer name and timestamp will reflect the device and time when the script runs.

## Optional: QuickFix.ps1

The repository may also include `QuickFix.ps1`, an optional helper script for common support tasks:

- Flushes the Windows DNS resolver cache.
- Attempts to remove files and folders from the current user's temporary directory.
- Restarts the Print Spooler service.

**Important:** Review the script before running it. Run PowerShell as Administrator if required by the operations. Closing applications first is advisable because some temporary files may be in use. The Print Spooler restart can interrupt active print jobs. These actions are not part of the read-only health-check script.

## Troubleshooting

- **Script is blocked:** Check your organization's execution policy. The process-scoped command above applies only to the current PowerShell session and does not change the machine-wide policy.
- **A command is not recognized:** Confirm that you are using Windows PowerShell on Windows and that the relevant Windows module or cmdlet is available.
- **A connectivity check fails:** Check the local network, DNS, proxy and firewall rules. A blocked ping does not necessarily mean internet access is unavailable.
- **No network adapter is listed:** The script currently reports adapters with an IPv4 default gateway. A connected adapter without a gateway may not appear.
- **No event-log entries appear:** There may be no matching error-level System events in the selected time window, or access may be restricted.
- **A service is listed as stopped:** Not every automatic service being stopped indicates a fault. Review the service's purpose and dependencies before taking action.

## Screenshots

Add your own screenshots to the `screenshots` folder after running the script:

1. PowerShell window showing the completed health-check summary.
2. Browser displaying the generated HTML report.
3. GitHub repository showing the project files.

You can then display them here by adding:

```markdown
![PowerShell execution output](screenshots/powershell-output.png)

![Generated HTML report](screenshots/html-report.png)

![Project structure](screenshots/project-structure.png)
```

## Learning Outcomes

Through this project, I practised:

- PowerShell scripting and automation.
- Windows system information collection using CIM.
- Disk-space and network troubleshooting.
- Windows service and Event Viewer checks.
- HTML report generation using PowerShell.
- Basic documentation and GitHub project organisation.

## Disclaimer

This toolkit is a learning and portfolio project. Review all scripts before execution, test them in a suitable environment, and follow your organisation's IT security policies. The results are diagnostic indicators and should be verified before making system changes.

## Author

**Suhani Sanam K**

Interested in IT Support, Application Support, Windows Administration and IT Operations.

