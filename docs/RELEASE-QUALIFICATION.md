# Rt:Tailscale — Release Qualification

## Product boundary

Rt:Tailscale is a muOS .muxapp wrapper around the Tailscale daemon and CLI, with a local web panel, optional Taildrop and a muOS user-init integration. It does not replace the operating system's network manager or claim a connected tailnet merely because the service starts.

## Automated acceptance

- Shell syntax and launcher checks pass.
- Configuration file is a regular file no larger than 64 KiB.
- App/config/rt.conf and its temporary replacement are not symlinks.
- Config is created/replaced atomically with mode 0600 and umask 077.
- Keys are restricted to the documented uppercase identifier grammar.
- Values reject control characters and cannot inject additional config lines.
- FIFO, directory and oversized config files fail closed before parsing.
- Existing node state is migrated only from documented locations and daemon identity checks prevent duplicate processes.

## muOS device acceptance

Record RG35XX H/H700 model, exact muOS build, Tailscale version, architecture, network interface and package SHA-256. Verify install, daemon start/stop/restart, userspace fallback when TUN is unavailable, login, tailnet peer discovery, local-only panel binding, PIN/session behavior, Taildrop and autostart. Test on a trusted LAN and verify no secrets appear in logs or exported diagnostics.

## Release blockers

- Config permissions differ from 0600 or a write follows a symlink/non-regular path.
- Panel exposed beyond loopback without a reviewed authenticated proxy design.
- Tailscale daemon or panel process duplication.
- Login, TUN fallback or tailnet connectivity claimed from shell-only tests.
- Missing physical muOS evidence.

## Target

Target artifact: muOS .muxapp for the supported H700/AArch64 profile. Existing version remains unchanged until the device matrix and release owner approve a bump. Do not publish a release based only on shell tests.
