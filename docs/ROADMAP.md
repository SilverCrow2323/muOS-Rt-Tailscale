# Roadmap — Rt:Tailscale

## M0 — Reliable service lifecycle
- [x] Start/stop/restart/ensure/status for tailscaled.
- [x] Watchdog, explicit stopped/stopped_all state and userspace-networking fallback.
- [x] Migrate node state from supported muOS/community app locations.
- [x] Add PIN-protected panel, QR login and Taildrop receiver.

## M1 — Credential and configuration hardening
- [x] Keep panel PIN/key owner-only.
- [x] Keep proxy credentials and service configuration owner-only.
- [x] Add regression tests for invalid config keys, newline/control-character injection, symlink redirection and owner-only config permissions.
- [ ] Add malformed URL and secret-redaction diagnostics tests.
  - Evidence: [Quality run #46179381956](https://github.com/SilverCrow2323/muOS-Rt-Tailscale/actions/runs/46179381956) passed on `bf0d113`.
- [ ] Verify state migration never overwrites an existing node identity.

## M2 — Device integration
- [ ] Test kernel TUN and userspace fallback on physical H700 firmware.
- [ ] Test Wi-Fi loss/recovery, boot ordering, explicit stop and repeated daemon restart.
- [ ] Test Taildrop path, conflict rename, storage exhaustion and cancellation.
- [ ] Test panel authentication, session invalidation and LAN/tailnet reachability.

## M3 — Maintenance release
- [ ] Pin upstream binary version and SHA-256 per architecture.
- [ ] Rebuild and verify the muOS .muxapp package.
- [ ] Publish notes with tested muOS version/device matrix and known limitations.

## Acceptance
Config/state files containing credentials are owner-only; no secrets appear in logs; daemon stop cannot be undone by watchdog races; host tests pass; physical network and boot tests are recorded separately.

## Release target
Maintain the current 2.6.x line until config security, binary provenance and physical H700 tests are documented. No release is created by this change.

## Release readiness verification — 2026-11-28

- Workflow evidence: https://github.com/SilverCrow2323/muOS-Rt-Tailscale/actions/runs/46179561226.
- The `checks` job passed on `888a146`. This validates the host-side checks for the current configuration-protection change. It does not prove a live Tailscale login, daemon connectivity, route behavior or persistence on an H700 device.

## Configuration path-safety regression verification — 2026-11-29

- [x] Make the newline-injection fixture construct an actual embedded newline with printf; add a separate assertion that a literal backslash-n remains a single safe value.
- [x] Add per-stage test output for owner-only config creation, symlinked config file/directory, invalid key/newline rejection and symlinked temporary-file refusal.
- Evidence: [quality run #46280497123](https://github.com/SilverCrow2323/muOS-Rt-Tailscale/actions/runs/46280497123) passed on 114e1bb.
- This remains host-side path-safety evidence. Physical muOS boot, Tailscale login, TUN/userspace routing, Taildrop and recovery tests remain open.
