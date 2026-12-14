# Zenbook UX3405CA audio workaround

**Fedora 45 · x86_64 · Cirrus Logic CS35L41 · Experimental**

Does the **right speaker start loud and then fade**, even when the same clip plays at the same volume? This project tests a narrow Linux driver change on one variant of the ASUS Zenbook 14 OLED. It includes a read-only diagnostic, the source patch, and a Fedora `kernel-install` hook for compatible updates.

![On the reference laptop the left amplifier kept VSPK 1 and the right changed from 0 to 1.](docs/signal-path.svg)

> [!WARNING]
> This changes a physical amplifier pin. **A `VSPK: 0` reading alone is not a diagnosis.** If your speakers already play evenly, only sound muffled, or have missing calibration, do not install this module. Never use it on a UX3405MA or a different speaker variant.

## Start with a read-only check

From a clone or extracted release, run as your usual user:

```bash
./zenbook status
./zenbook check
```

`status` reports the running kernel, selected module and boot evidence. `check` compares your machine with the reference configuration. Neither command changes settings, plays audio or requests administrator access. A pass means the **configuration matches**, not that the patch will work.

| Check | Reference configuration |
| --- | --- |
| Laptop | ASUS UX3405CA · BIOS 314 on the test unit |
| Audio | Realtek ALC294 · subsystem `1043:1A63` · two CS35L41 amps |
| Both amplifiers | `BST: 1`, `SPKID: 1`, `FW EN: 1`, calibration applied |
| Stock driver | Left `VSPK: 1`, right `VSPK: 0` |
| Build tested | Fedora 45 KDE, RPM installation, `7.3.8-300.fc45.x86_64` |
| Boot | UEFI, shim/MOK, Secure Boot enabled |

## What changed on the test laptop?

At normal listening levels the owner stopped noticing the right-channel drop. **One repeat at 99% volume still sounded quieter.** This is a single listening report, not a controlled acoustic measurement. Testing at maximum volume is unnecessary.

The [patch](ux3405ca.patch) keeps ACPI parsing and changes only an unused GPIO1 on the matching right amplifier to the speaker voltage switch function. It does **not** raise amplifier gain, replace firmware, disable protection, install an EQ or add Dolby Atmos. See [evidence and limitations](docs/technical-notes.md).

## Using the project

- **Before installing:** [Compatibility, key enrollment and installation](docs/installation.md). Keep a bootable stock kernel. Never enroll a key supplied by another person.
- **After an update:** [Check the loaded driver and troubleshoot skips](docs/maintenance.md). The hook only attempts compatible builds. It is not DKMS and does not guarantee support for future kernels.
- **Need to revert?** [Rollback and recovery](docs/maintenance.md#rollback) restores the stock module selection without live-reloading audio drivers.
- **Testing or contributing?** See [CONTRIBUTING.md](CONTRIBUTING.md), the [security policy](SECURITY.md) and [release notes](CHANGELOG.md).

**Validation:** The one-off module ran with Secure Boot on the reference laptop. The original update hook was installed. This release candidate has local source checks and a matching build, but a full kernel update and live rollback have not been verified. The preferred long-term fix is a reviewed upstream change.

## Attribution and license

Based on [Gemayel Lira’s GPIO1 proposal](https://github.com/glira/cs35l41_driver) for [Linux kernel bug 221896](https://bugzilla.kernel.org/show_bug.cgi?id=221896). This is an independent community project, not an ASUS, Cirrus Logic, Dolby or Fedora release.

Project changes and scripts: [GPL-2.0-only](LICENSE). Included Linux sources retain their [original notices](src/COPYING) and SPDX identifiers. No binaries, certificates or signing keys are included.
