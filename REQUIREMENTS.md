# IR_KIT Requirements

This document lists all third-party tools used by the IR_KIT scripts. These tools are **not** included in this repository and must be downloaded separately. Each tool is subject to its own license terms.

---

## Memory Acquisition

| Tool | Version | Platform | Download | License |
|------|---------|----------|----------|---------|
| WinPmem | mini x64 RC2 | Windows | https://github.com/Velocidex/WinPmem/releases | Apache 2.0 |
| AVML | 0.21.0 | Linux | https://github.com/microsoft/avml/releases | MIT |

> **Note:** `lin_IR.sh` calls `avml acquire`, a subcommand that older AVML releases (such as 0.14.0) do not have. Use 0.21.0 or later. Download the `avml` asset (x86-64) and keep the file name `avml`.

## Volatile Data / Artifact Collection

| Tool | Version | Platform | Download | License |
|------|---------|----------|----------|---------|
| KAPE (Kroll Artifact Parser and Extractor) | Latest | Windows | https://www.kroll.com/en/services/cyber-risk/incident-response-litigation-support/kroll-artifact-parser-extractor-kape | Freeware (Registration Required) |
| CyberTriage Collector | 4.0 | Windows | https://www.cybertriage.com/download/ | Commercial (Free Lite Version Available) |
| UAC (Unix-like Artifacts Collector) | Latest | Linux, macOS | https://github.com/tclahr/uac | Apache 2.0 |

> **Note:** KAPE Modules are not bundled with this toolkit. After placing KAPE in `TOOLS/Vol_Acquisition/KAPE/`, sync Modules by running `Get-KAPEUpdate.ps1` or using `gkape.exe`.

## Filesystem Acquisition

| Tool | Version | Platform | Download | License |
|------|---------|----------|----------|---------|
| FTK Imager (Portable) | 4.7 | Windows | https://www.exterro.com/digital-forensics-software/ftk-imager | Freeware (Registration Required) |
| FTK Imager (Command Line) | Latest | Windows | https://www.exterro.com/digital-forensics-software/ftk-imager | Freeware (Registration Required) |
| Fuji | Latest | macOS | https://github.com/Lazza/Fuji | See GitHub repository |

## Live Triage / Threat Scanning

| Tool | Version | Platform | Download | License |
|------|---------|----------|----------|---------|
| osTriage | 2.5.2.3 | Windows | Requires ICAC Affiliation | ICAC Affiliates Only |

## Encryption Detection

| Tool | Version | Platform | Download | License |
|------|---------|----------|----------|---------|
| Encrypted Disk Detector (EDD) | 3.1.0 | Windows | https://www.magnetforensics.com/resources/encrypted-disk-detector/ | Freeware |

## Utility Tools

| Tool | Version | Platform | Download | License |
|------|---------|----------|----------|---------|
| Windows Terminal (Portable) | Latest | Windows | https://github.com/microsoft/terminal/releases | MIT |
| CamStudio Portable | Latest | Windows | https://camstudio.org/ | GPL v2 |
| HashMyFiles | 2.50 | Windows | https://www.nirsoft.net/utils/hash_my_files.html | Freeware |
| Mouse Jiggle | Latest | Windows | https://github.com/cerebrate/mousejiggle/releases | MS-PL |
| NotMyFault | Latest | Windows | https://learn.microsoft.com/en-us/sysinternals/downloads/notmyfault | Sysinternals EULA |
| System Informer | 4.0 | Windows | https://systeminformer.com/ | MIT |

---

## Installation Notes

1. Download each tool from the links above.
2. Place the tools in the corresponding directory under `TOOLS/`:
   - `TOOLS/Vol_Acquisition/winpmem/` - WinPmem
   - `TOOLS/Vol_Acquisition/avml/` - AVML
   - `TOOLS/Vol_Acquisition/KAPE/` - KAPE
   - `TOOLS/Vol_Acquisition/cybertriage/` - CyberTriage Collector
   - `TOOLS/Vol_Acquisition/uac/` - UAC (uac script + artifacts/, bin/, config/, lib/, profiles/ subdirectories)
   - `TOOLS/FS_Acquisition/FTK Imager_4.7_portable/` - FTK Imager GUI
   - `TOOLS/FS_Acquisition/FTK_Imager-commandline/` - FTK Imager CLI
   - `TOOLS/FS_Acquisition/Fuji/` - Fuji (macOS)
   - `TOOLS/Live_Triage/osTriage25/` - osTriage
   - `TOOLS/Encryption/` - EDD
   - `TOOLS/Other_Tools/Terminal/` - Windows Terminal
   - `TOOLS/Other_Tools/Camstudio/` - CamStudio
   - `TOOLS/Other_Tools/HashMyFiles/` - HashMyFiles
   - `TOOLS/Other_Tools/MouseJiggle.exe` - Mouse Jiggle (place executable directly in Other_Tools/)
   - `TOOLS/Other_Tools/NotMyFault/` - NotMyFault
   - `TOOLS/Other_Tools/SystemInformer/` - System Informer

3. Some tools require registration or license keys before download. Plan accordingly.
