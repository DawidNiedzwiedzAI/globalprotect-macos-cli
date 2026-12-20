# gpvpn · GlobalProtect CLI for macOS

**gpvpn** connects through the GlobalProtect menu bar app on your Mac and runs your command once it detects the tunnel. Your program keeps its arguments, standard streams and exit status. All you need is [one script](gpvpn).

[![Download the latest gpvpn script](docs/download.svg)](https://github.com/DawidNiedzwiedzAI/globalprotect-macos-cli/releases/latest/download/gpvpn)

[Latest release](https://github.com/DawidNiedzwiedzAI/globalprotect-macos-cli/releases/latest) · [Full project ZIP](https://github.com/DawidNiedzwiedzAI/globalprotect-macos-cli/releases/download/v0.2.1/globalprotect-macos-cli-0.2.1.zip) · [SHA-256 checksums](https://github.com/DawidNiedzwiedzAI/globalprotect-macos-cli/releases/download/v0.2.1/SHA256SUMS) · [Changelog](CHANGELOG.md)

[Quick start](#quick-start) · [Automation](#automation) · [Commands](#commands) · [Exit codes](#exit-codes) · [Compatibility](docs/testing.md) · [MIT](LICENSE)

![Example terminal session. Preview Connect, run a report sync silently and check that the tunnel remains connected.](docs/preview.svg)

_Illustrative session with a fictional job. The sync command represents your own executable._

## Quick start

Use a Mac with **GlobalProtect configured for On-Demand connections** in `/Applications/GlobalProtect.app`. Connect manually once, select your usual portal and keep the menu bar icon visible. Follow your organization's rules for UI automation. [Palo Alto Networks documents the macOS panel and sign-in flow](https://docs.paloaltonetworks.com/globalprotect/user-guide/6-3/globalprotect-app-for-mac/use-the-globalprotect-app-for-mac).

Download [the standalone script](https://github.com/DawidNiedzwiedzAI/globalprotect-macos-cli/releases/latest/download/gpvpn) or extract the full project ZIP for examples and tests. In Terminal, open the folder containing `gpvpn`. Review the script and [verify your download](#verify-your-download) before running it.

Try these checks in an unlocked session. They leave the VPN connection unchanged.

```sh
chmod +x ./gpvpn
./gpvpn doctor
./gpvpn status --verbose
./gpvpn toggle --dry-run --verbose
```

- **Compare status with the app.** `disconnected` returns 1. If they disagree, stop and check [compatibility](docs/testing.md).
- **Check the preview.** Expect `Would press connect` or `Would press disconnect`. A preview can open the panel and prompt for access. It never presses a connection button.
- **Check the launcher.** Panel control requires [Accessibility](https://support.apple.com/guide/mac-help/mh43185/mac) and [Automation](https://support.apple.com/guide/mac-help/mchl07817563/mac) access to System Events. Review the trusted app that runs the script under System Settings → Privacy & Security. Each launcher may need separate permission.

If you are ready to connect, try a job that only prints a message.

```sh
./gpvpn run --silent -- /usr/bin/printf '%s\n' 'Job started.'
```

Complete any sign-in or MFA in the app or browser. **The VPN stays connected** when the job finishes. Use `./gpvpn disconnect` when it is safe to end the session.

### Verify your download

Compare the output for your file with its entry in `SHA256SUMS` from the [same release](https://github.com/DawidNiedzwiedzAI/globalprotect-macos-cli/releases/tag/v0.2.1). Use the original filename.

```sh
shasum -a 256 gpvpn
```

For the full project, run `shasum -a 256 globalprotect-macos-cli-0.2.1.zip` before extraction. If you downloaded both files and `SHA256SUMS` into one directory, run `shasum -a 256 -c SHA256SUMS` and expect two `OK` results. The checksums cover the two attached files. GitHub generates separate source archives.

### Optional installation

The rest of the examples assume `gpvpn` is on your `PATH`. If you already use `~/.local/bin`, these commands install or replace your personal copy. You can also use an absolute path. No package manager, background agent or administrator privileges are needed by the script.

```sh
mkdir -p "$HOME/.local/bin"
install -m 755 ./gpvpn "$HOME/.local/bin/gpvpn"
```

## Automation

### Run one program

```sh
gpvpn run --silent -- ./my-job "two words" --output report.csv
```

`run` connects if necessary and checks the tunnel again just before starting the job. A failed check skips the job. Everything after `--` is passed directly to the executable. For a script without an executable bit, pass its interpreter first, such as `/bin/zsh ./job.zsh`.

The job inherits the current directory and standard streams. VPN messages go to stderr, leaving stdout for the job. With `--silent`, only the job produces output for a valid request. Once it starts, its exit code becomes the result of `gpvpn run`.

### Guard several steps

```sh
gpvpn connect --silent || exit $?
# Run your VPN-dependent steps here.
```

Use `connect` for repeatable jobs. An active tunnel satisfies an unpinned request immediately. `toggle` reverses the current state, so reserve it for a deliberate manual action. See the [standalone example](examples/require-vpn.zsh).

### Check without connecting

```sh
if gpvpn status --silent; then
  echo "Tunnel detected"
else
  case $? in
    1) echo "No matching tunnel" ;;
    *) echo "Could not check the tunnel" >&2; exit 2 ;;
  esac
fi
```

## Commands

| Command | Behavior |
| --- | --- |
| `gpvpn status` | Print `connected` or `disconnected` without opening the panel. |
| `gpvpn doctor` | Show versions, client process, launcher access and tunnel detection. |
| `gpvpn connect` | Connect using the selected portal. Wait up to 300 seconds after pressing Connect. |
| `gpvpn disconnect` | Wait up to 30 seconds after pressing Disconnect. Succeed if already disconnected. |
| `gpvpn toggle` | Choose a direction from the current tunnel state and check the matching button. |
| `gpvpn run [options] -- PROGRAM [ARG ...]` | Confirm the tunnel before starting a program. |
| `gpvpn --help` / `--version` | Show usage or version. |

- `--dry-run` previews `connect`, `disconnect` or `toggle` with the client running. An already satisfied action returns the current state.
- `--timeout N` sets a confirmation limit of 1–3600 seconds. The original request may still complete after a timeout. The time limit applies only to tunnel confirmation.
- `--portal HOST` guards `connect` and `run` by checking the visible selection before Connect. Use a hostname or IPv4 address with an optional port, for example `gpvpn connect --portal vpn.example.org --dry-run`. The script never sets or switches a portal. An active tunnel cannot prove which portal was selected, so a pinned request then returns 2.

### Feedback

| Mode | Notification | VPN output |
| --- | --- | --- |
| `--notify` (default) | Request a local result banner | Result on stdout, progress and errors on stderr |
| `--silent` | None | No output for valid requests |
| `--verbose` | None | Result on stdout and diagnostic steps on stderr |

Set `GPVPN_MODE` to `notify`, `silent` or `verbose` to change the default. One explicit flag overrides it. Place it before the `--` separator. Help, version and doctor skip notifications. macOS controls [notification delivery](https://developer.apple.com/library/archive/documentation/LanguagesUtilities/Conceptual/MacAutomationScriptingGuide/DisplayNotifications.html). A suppressed banner leaves the exit code unchanged.

## Exit codes

| Code | Meaning before a job starts |
| --- | --- |
| 0 | Requested state confirmed, successful preview, connected status or completed diagnostic command. |
| 1 | `status` found no matching tunnel. |
| 2 | Client, permissions, portal, panel, lock or tunnel check failed. |
| 3 | Timed out waiting for a change. Check the client before retrying. |
| 64 | Invalid arguments or feedback mode. |

For a job that may return the same codes, use a separate `connect` step to distinguish setup failures. A program that cannot be executed can produce shell status 126 or 127.

## How it works

The zsh script reads the `gpd.pan` IPv4 and IPv6 records with `scutil`. A matching address on the named, active `utun` interface confirms a local tunnel. A missing pair of records means disconnected. An incomplete record without a confirmed family means unknown.

For changes, AppleScript asks System Events to find the app's panel and the expected button by name. It reads localized labels from the installed app when available. It stops on conflicting controls and serializes changes with a per-user lock. The script never opens a Terminal window itself. The panel and normal authentication prompts can still appear.

**Scope.** This is a point-in-time check. It cannot verify a particular route, reachability, gateway identity or continued connectivity while your job runs. Use it with a visible, unlocked desktop and an authorized On-Demand profile. Changes to the app's UI or macOS network records can affect detection.

[Testing and troubleshooting](docs/testing.md) · [Privacy and security](SECURITY.md) · [Contributing](CONTRIBUTING.md)

Independent project. GlobalProtect is a trademark of Palo Alto Networks. This project is unaffiliated with Palo Alto Networks.
