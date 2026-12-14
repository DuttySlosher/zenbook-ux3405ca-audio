# Changelog

## 0.2.0-rc.1 — release candidate

- Separate read-only diagnostics, installation, verification and rollback documentation.
- Match calibration and binding lines to the two reference SPI devices. Reject an unrecognized stock `1 / 1` configuration and unsupported kernel release formats.
- Add source-only packaging, a runtime manifest, automated compatibility and patch tests, and GitHub issue forms.
- Retain the 0.1 GPIO diff and hook. No new firmware, gain or reset changes.

**Not yet verified:** the full release-candidate installation on a second machine, an automatic rebuild during a future Fedora transaction, live rollback, and long-term suspend/resume reliability. Existing installs do not need to rerun setup for these documentation and tooling changes.

## 0.1 — local prototype

- Tested a signed per-kernel module on Fedora 45 / 7.3.8. The reference laptop reported VSPK 1 on both amps.
- Installed the first kernel-install hook with Secure Boot enabled. Checked signing, module selection and fallback in a staging tree. An installed hook is not evidence that a future upgrade will succeed.
