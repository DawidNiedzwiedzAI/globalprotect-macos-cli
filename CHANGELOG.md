# Changelog

## [0.2.1](https://github.com/DawidNiedzwiedzAI/globalprotect-macos-cli/releases/tag/v0.2.1) · 2026-12-20

First public release. Download the standalone `gpvpn` script or the project ZIP with documentation, examples and tests. Both files have SHA-256 checksums.

### Highlights

- Connect, disconnect or preview an action through the installed GlobalProtect app.
- Use `gpvpn run --silent -- PROGRAM` to start a job after confirming the tunnel and preserve its exit status.
- Check tunnel status without opening the panel. Run `gpvpn doctor` to inspect the local setup.

### Changes since the prototype

- Require the interface name and address family to agree with the GlobalProtect service. Reject stale or unusable addresses before starting a job.
- Check hostname labels and IPv4 octets in both the CLI and the panel helper. Exclude the options menu and secure text fields from portal selection.
- Remove the saved portal lookup from `doctor`. Read only the visible portal when evaluating Connect.
- Isolate test locks from live actions and cover failed job prerequisites, argument boundaries and standard input.

## 0.2.0 (prototype)

- Added `run`, result notifications, silent mode and verbose diagnostics to the single-file controller.
- Supported status, diagnostics, connect, disconnect, toggle, preview and an optional portal check.
