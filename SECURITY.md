# Privacy and security

## What the script can do

gpvpn runs as the current user. Panel actions use AppleScript through System Events. Accessibility is a powerful permission. Review the script and grant access only to a trusted launcher permitted by your administrator. The launcher can run other code with its own permissions.

- `status` reads the app identifier, the local network service and interface state. It never needs the panel. Use `--silent` to suppress the default notification.
- `doctor` checks versions, client process, Accessibility and tunnel state. It does not open the panel, test Automation or read a saved portal from preferences.
- `connect` can launch the installed app. When a button press is needed, the helper reads the panel and checks its visible portal before connecting. It never edits the selection. The app handles authentication, MFA and policy prompts.
- `--portal` is an optional UI comparison. Its argument can appear in process lists and shell history. Omit it if you want to avoid recording the host there.
- `run` executes the program you supply with your account's permissions. Use a trusted executable and keep credentials out of arguments. A job can write files, make network requests or expose its own output.

The script has no telemetry. It creates an empty per-user lock file in the temporary directory and sends fixed messages to macOS Notification Center unless you choose another mode. Notification history can reveal the connection state. The operating system, client, browser and jobs have their own logging behavior.

## Limits

Local interface state can change immediately after a check. A tunnel alone cannot prove that a destination is routed through it. If your job needs a specific service, verify that service independently and handle connectivity loss. A timeout does not cancel an in-progress sign-in. Never use automation to override a managed policy.

## Reporting a concern

For a security issue, use the repository's private vulnerability reporting option if available. Otherwise request a private contact channel without posting sensitive details. Share a minimal synthetic example. Omit real hosts, usernames, IP addresses, logs, screenshots, cookies, tokens, certificates and authentication links.
