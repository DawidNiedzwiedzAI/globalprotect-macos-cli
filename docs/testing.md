# Testing and troubleshooting

## Compatibility

**Verified on one Mac** with Apple silicon, macOS 27.2.1, GlobalProtect 6.3.3-1199 and an On-Demand profile. In Terminal, gpvpn 0.2.1 previewed Connect and established a tunnel. The test job printed `Job started` and returned the expected exit code 7 both on the initial connection and when run again with the tunnel active. The test then previewed Disconnect, disconnected and confirmed that `status` returned 1.

Test the actual launcher you plan to use. On the same Mac, a restricted launcher could read the disconnected state but could not confirm the panel action. A successful status check alone does not establish permission to control the panel.

IPv6 matching has synthetic coverage only. The detector compares the address text after removing a scope suffix and normalizing case. Equivalent IPv6 spellings may differ. Other client versions, localized panels, multiple portals and managed configurations need individual testing.

Do not depend on this tool in a headless session, on a locked desktop, with Always On policies or when the app reports an internal network without a tunnel. If the panel and local status disagree, stop automation.

## Offline suite

From the repository root on macOS, run the following commands.

```sh
./tests/run.zsh
/usr/bin/xmllint --noout docs/preview.svg
```

The suite uses zsh, Foundation and AppleScript supplied with macOS. It compiles the embedded helper, exercises its decision handlers and replaces real UI actions, notifications and network reads with synthetic data. A local app installation adds translated button labels. English defaults work without it. The tests use a separate temporary directory for the lock and simulated tunnel.

The suite covers both address families, missing and stale records, mismatched interfaces, button direction, portal comparison, feedback modes, timeouts, locking and job execution. It also checks a full simulated transition with separate stdout and stderr. It never needs a login or changes your VPN.

## Verify the launcher without changing the connection

Use the launcher that will actually run the automation. Open GlobalProtect and check its menu bar status before testing.

```sh
./gpvpn doctor
./gpvpn status --verbose
echo "$?"
./gpvpn toggle --dry-run --verbose
```

1. Check the client version, process and Accessibility result. A successful `doctor` does not prove that Automation is granted. Panel access is checked during preview.
2. Expect `connected` with code 0 or `disconnected` with code 1. Code 2 means the check failed. Compare the result with GlobalProtect.
3. Expect the preview to match the button in the panel. It may open the panel but must leave the connection unchanged.

## Optional live cycle

Only proceed with an authorized On-Demand profile, an initially disconnected client and a session that can tolerate connection changes. Keep the app visible and complete any sign-in normally.

```sh
./gpvpn run --silent -- /bin/sh -c 'echo "Job started"; exit 7'
echo "$?"
./gpvpn status --verbose
```

Expect `Job started` once, then `7` from the child. Verify that both the app and CLI show a connected tunnel. Repeating the job while connected should skip the panel. To check local notifications separately, run `./gpvpn status`.

When safe, restore the original disconnected state with `./gpvpn disconnect --verbose`. Compare the app with `./gpvpn status --verbose` and verify code 1. Never disconnect a session that was active before your test or that another task needs.

## Troubleshooting

| Observation | Suggested check |
| --- | --- |
| Access denied | Review Accessibility and Automation → System Events for the actual launcher. A different terminal or workflow app may have different access. |
| No matching button | Open the menu panel manually. Confirm the icon, UI language, active dialogs, On-Demand profile and permissions. |
| Busy or direction mismatch | Let the current transition finish. A second action may hold the per-user lock. Avoid retries with `toggle`. |
| Portal missing or mismatched | Select a portal in the client. A visible text field, combo box or single usable menu value is needed for Connect. For an already active tunnel, a pinned request stops. |
| Unknown status | Restricted process or network access, stale records and mismatched interface addresses can prevent detection. Compare with the app outside restricted environments. |
| No banner | Check notification settings, Focus and screen sharing. Use `--verbose` to inspect the operation. |
| Timeout | Check the app or browser for sign-in and MFA. Inspect status again before retrying. |
| Job skipped | Check the VPN exit code. Check that the program exists, is executable and follows `--`. |

For a reproducible report, follow [the contribution guide](../CONTRIBUTING.md).
