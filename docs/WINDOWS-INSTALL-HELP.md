# Windows installation: what to send to users

Send the **compiled `.exe` installer asset**, not this repository's source zip, `.cmd`, `.ps1`, `.sh`, Linux `.run`, Mac `.pkg`, or an HTML page renamed as an executable.

The 2.9 source adds a stable asset name `JustSayIt-Windows-Setup.exe`; the Actions workflow will build and attach it after the repository is available. **Do not advertise the 2.9 alias as available before publishing it.** A GitHub suspension/private/unavailable repository returns an error page; it is not a working application download.

## If a terminal asks for Enter

This repository's historical `install-windows.cmd` ran PowerShell and `pause`. Opening that file can produce exactly this symptom. The 2.9 launchers no longer perform installation; they only open the compiled download. This identifies a matching source-code path, not the exact unobserved customer error. For an actual Setup failure, collect its Inno Setup log from the user's Temp folder and the error text.

## Managed computer constraints

- Per-user setup installs without UAC/admin credentials into LocalAppData. It does not write Program Files, HKLM or system services.
- The app/installer use Windows' GUI subsystem; CI verifies the PE header.
- No PowerShell, execution-policy override or large model download is required by the default setup path. Models are a separate app-readiness step.
- SmartScreen, WDAC, AppLocker, antivirus and company policy can block unsigned executables even when they require no admin rights. Only the organisation can approve that. Do not disable protections or treat portable mode as a bypass.
- Supported: Windows 10 2004+ / Windows 11 on x64-compatible hardware. “Every computer” includes unsupported operating systems and policies, so it is not a testable promise.

## Current blocker

On 2026-11-19 GitHub reported the owner account suspended (API 403) and the public repo returned 404. Restore the account/repository before sending any GitHub release links or claiming automatic updates can work. Existing saved notes are local and unaffected.

**Resolved later on 2026-11-19:** the browser session was accessible and the user completed GitHub CLI device authorization. API identity/admin/push checks and the remaining source push succeeded. The earlier errors are retained as troubleshooting history; new download links still require completed release builds and publication.
