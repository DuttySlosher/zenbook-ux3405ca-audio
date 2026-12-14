# Zenbook UX3405CA audio workaround (SOLVED)

**Fedora 45 · x86_64 · Cirrus Logic CS35L41 · Experimental**

## What worked for me: BIOS 316 via USB and the stock Fedora driver

I updated my **ASUS Zenbook 14 OLED UX3405CA** from BIOS 314 to **316** using **ASUS EZ Flash** from a USB drive. After removing the experimental driver and rebooting, both speakers sound right again. I no longer hear the right side fading. I kept Secure Boot enabled and stayed on Fedora 45 KDE, kernel `7.3.8-300.fc45.x86_64`.

> [!IMPORTANT]
> **Try the stock driver before installing this patch.** My right amp still reports `VSPK: 0` with working audio. If yours sounds fine, stop there. This is one laptop’s result, not confirmation that ASUS fixed the issue for everyone.

### How to try the USB update

1. Check your exact model and BIOS version: `cat /sys/class/dmi/id/{board_name,bios_version}`.
2. On the [ASUS UX3405CA BIOS page](https://www.asus.com/uk/supportonly/ux3405ca/helpdesk_bios/), I used **BIOS for ASUS EZ Flash Utility**, version **316**, not the Windows installer. Do not use this file on a different model or downgrade a newer BIOS to reproduce this test.
3. Follow [ASUS’s EZ Flash instructions](https://www.asus.com/support/faq/1008859/). Back up important data and have any disk recovery keys available. Extract the BIOS file to a FAT32 USB drive, connect AC power and select the file in the firmware’s EZ Flash utility. Do not interrupt the update.
4. Boot Fedora and test both speakers at moderate volume. **If you never installed this project, you do not need the rollback command.**

### Already using this patch?

My first boot after the update had **no sound at all**. The custom signing certificates were no longer enrolled, but Fedora was still selecting the custom module. I used the [installed rollback helper](docs/maintenance.md#rollback) and rebooted after it finished successfully:

```bash
sudo /usr/local/lib/zenbook-ux3405ca/zenbook rollback
```

That removed the override and its update hook. Both amps then loaded with Fedora’s signed driver. I did not need to disable Secure Boot or re-enroll the custom keys.

## Earlier experimental workaround

The rest of this project documents the driver experiment on **BIOS 314**. It includes a read-only diagnostic, the source patch, and a Fedora `kernel-install` hook for compatible updates.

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

## What changed with the patch on BIOS 314?

At normal listening levels I stopped noticing the right-channel drop. **One repeat at 99% volume still sounded quieter.** This is a single listening report, not a controlled acoustic measurement. Testing at maximum volume is unnecessary.

The [patch](ux3405ca.patch) keeps ACPI parsing and changes only an unused GPIO1 on the matching right amplifier to the speaker voltage switch function. It does **not** raise amplifier gain, replace firmware, disable protection, install an EQ or add Dolby Atmos. See [evidence and limitations](docs/technical-notes.md).

## Using the project

- **Before installing:** [Compatibility, key enrollment and installation](docs/installation.md). Keep a bootable stock kernel. Never enroll a key supplied by another person.
- **After an update:** [Check the loaded driver and troubleshoot skips](docs/maintenance.md). The hook only attempts compatible builds. It is not DKMS and does not guarantee support for future kernels.
- **Need to revert?** [Rollback and recovery](docs/maintenance.md#rollback) restores the stock module selection without live-reloading audio drivers.
- **Testing or contributing?** See [CONTRIBUTING.md](CONTRIBUTING.md), the [security policy](SECURITY.md) and [release notes](CHANGELOG.md).

**Validation:** The original installed helper restored stock audio after the BIOS update. The loaded module’s build ID matched Fedora’s signed module. The release candidate has local source checks and a matching build, but its full kernel-update cycle has not been verified. [See the before-and-after evidence](docs/technical-notes.md#reference-case).

## Attribution and license

Based on [Gemayel Lira’s GPIO1 proposal](https://github.com/glira/cs35l41_driver) for [Linux kernel bug 221896](https://bugzilla.kernel.org/show_bug.cgi?id=221896). This is an independent community project, not an ASUS, Cirrus Logic, Dolby or Fedora release.

Project changes and scripts: [GPL-2.0-only](LICENSE). Included Linux sources retain their [original notices](src/COPYING) and SPDX identifiers. No binaries, certificates or signing keys are included.
