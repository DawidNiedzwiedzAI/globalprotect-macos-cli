# Changelog

## 0.2.1 (unreleased)

- Require the interface name and address family to agree with the GlobalProtect service. Reject stale or unusable addresses before starting a job.
- Check hostname labels and IPv4 octets in both the CLI and the panel helper. Exclude the options menu and secure text fields from portal selection.
- Remove the saved portal lookup from `doctor`. Read only the visible portal when evaluating Connect.
- Isolate test locks from live actions and cover failed job prerequisites, argument boundaries and standard input.

## 0.2.0 (prototype)

- Added `run`, result notifications, silent mode and verbose diagnostics to the single-file controller.
- Supported status, diagnostics, connect, disconnect, toggle, preview and an optional portal check.
