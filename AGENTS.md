# gpvpn development

## Start here

This repository owns an independent macOS command-line wrapper for the installed GlobalProtect app. The complete runtime lives in `gpvpn`, including the AppleScript panel helper. Read [README.md](README.md), [testing](docs/testing.md) and [security](SECURITY.md) before changing behavior. Keep the script self-contained and use English for project files.

Check the Git root, branch, revision, remotes and local changes before editing. On a new machine compare the checkout with the intended revision. Preserve local work. A branch without a remote is available only in the local clone.

## Repository check at chat start

On the first message of each new local Codex chat, including discussions, check once on macOS and Windows. Skip this check on request or when offline. This read-only check must never block the task.

1. Confirm the Git root and verify that `origin` points to `DawidNiedzwiedzAI/globalprotect-macos-cli` on GitHub before contacting GitHub. Inspect `git --no-optional-locks status --short --branch` and `git rev-parse --verify refs/heads/main`, even on a task branch.
2. Use GitHub `compare_commits` with that local main SHA as `base` and live `main` as `head`. Send only the repository name and revisions. Never upload local files. A cached tracking branch cannot establish freshness.
3. Stay quiet if identical. Briefly flag incoming commits (`ahead`), local-only commits (`behind`), divergence or relevant working changes. If the origin differs, main is missing or the comparison fails, report the check as inconclusive and continue.
4. Never fetch, pull, switch branches, stash, push, install, run the VPN client or modify files during this check. Only update when the user requests it.

## Verify locally

On macOS run `./tests/run.zsh` and `/usr/bin/xmllint --noout docs/preview.svg`. The suite requires the system zsh, AppleScript, Foundation and System Events dictionary. It should work without an installed VPN client. No build or package installation is required. Other systems can edit text but cannot verify macOS behavior.

Use synthetic fixtures by default. Never make a real connection change, grant permissions or run the live example as part of routine tests. Follow the manual procedure only when the user requests it and the session can tolerate the change.

## Review criteria

- An unrelated interface, a stale address or an indeterminate tunnel must block a dependent job. Cover it in `tests/run.zsh`. Ensure the real notification and panel functions stay stubbed in simulations.
- Keep the panel direction explicit. Exercise ambiguous labels, a changed portal and missing controls in `tests/panel.applescript`. Never automate passwords, MFA, client policy or private service endpoints.
- Preserve the contract for commands, modes, streams, arguments after `--` and exit codes. Keep integrations in their own projects. Never commit real configuration, unredacted diagnostics, sign-in links or screenshots of a deployment.

## Before release

Keep `GPVPN_VERSION`, the changelog and the planned version aligned. Review the diff, staged files, Git identity and the outgoing history. Verify the archive from a clean checkout with `git archive --format=zip --prefix=globalprotect-macos-cli/ -o ../globalprotect-macos-cli.zip HEAD`, extract it to a new directory and rerun the checks. Inspect the file list and executable bits. Treat offline tests, CI and a live session as separate results. Publish or push only on explicit request.
