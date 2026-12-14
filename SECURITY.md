# Security and hardware safety

This is experimental, privileged driver code. Treat every release as source to inspect, not a trusted binary. Do not install on a machine whose recovery options you have not verified. Do not bypass Secure Boot, force an incompatible build or disable the smart amp’s protection.

## Trust boundary

`setup` asks before using DNF. `zenbook prepare` installs root-owned code and creates a local signing key in `/var/lib/zenbook-ux3405ca/` with mode `0600`. An enrolled machine owner key can authorize **other kernel modules**, not only this audio driver. Protect the private key like an administrator credential. Enroll only the fingerprint you verified locally. An internal checksum list is not proof of authenticity. Prefer a reviewed commit from a trusted source.

## Reporting

If a private **Report a vulnerability** option is available under GitHub Security, use it for signing, privilege, module-selection or hardware-safety concerns. Otherwise request a private contact from the maintainer without publishing sensitive details. Include the project version and a minimal description. Do not attach complete logs, firmware, ACPI dumps, calibration data, serial numbers, private keys, passwords or recovery material.

If audio distorts, the device becomes unusually hot or faults recur, stop playback, [roll back](docs/maintenance.md#rollback) and contact the manufacturer if the problem persists on stock software.
