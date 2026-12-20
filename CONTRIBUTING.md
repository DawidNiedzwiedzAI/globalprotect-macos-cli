# Contributing to gpvpn

Small, reproducible changes are welcome. Keep the runtime in `gpvpn` and use the tools supplied by macOS. Separate launchers, device profiles and application integrations belong in their own projects.

1. Reproduce the behavior with a synthetic case in `tests/run.zsh` or `tests/panel.applescript`. Use `vpn.example.org`, `192.0.2.0/24` or `2001:db8::/32` for examples.
2. Run `./tests/run.zsh` on macOS and check `git diff --check`. If the preview changed, run `xmllint --noout docs/preview.svg` and inspect it at README width.
3. Explain what changed for the caller. Include the macOS and app versions, UI language, exit code and which tests you ran. Label simulations and live checks separately. See [testing](docs/testing.md).

Do not paste network dumps or client logs into issues. See [privacy and security](SECURITY.md) for private reporting and redaction guidance.
