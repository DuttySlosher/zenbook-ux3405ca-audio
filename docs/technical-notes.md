# Evidence and implementation

## Reference case

ASUS Zenbook 14 OLED UX3405CA, BIOS 314, Fedora 45 KDE, Intel SOF, ALC294 and two CS35L41 B2 amplifiers. The right speaker faded on a repeated voice clip with EasyEffects bypassed. The software mixer stayed fixed and the two digital repeats were sample-identical. That rules out a level change at the monitor point, not an acoustic or electrical problem downstream.

| BIOS | Kernel | Driver | VSPK left / right | Scope of observation |
| --- | --- | --- | --- | --- |
| 314 | 7.2.11 | Fedora | 1 / 0 | Boot logs only |
| 314 | 7.3.8 | Fedora | 1 / 0 | Right speaker faded on repeated clips |
| 314 | 7.3.8 | Locally signed experimental module | 1 / 1 | Both amps calibrated; normal listening improved; one near-maximum repeat still faded |
| 316 | 7.3.8 | Override selected but not loaded | Not bound | No speaker output; both local signing certificates absent from the enrolled list |
| 316 | 7.3.8 | Fedora after rollback | 1 / 0 | Both amps calibrated; owner reports normal playback |

**BIOS 316 follow-up:** The owner used ASUS EZ Flash via USB. After rollback and reboot, the running module’s GNU build ID matched the installed Fedora-signed module, Secure Boot was enabled and the update hook was absent. The same `1 / 0` readings occurred with and without the original symptom. This observation does not isolate what changed in the BIOS or establish that GPIO1 caused the fade.

Both amps loaded `spk-prot` on the working BIOS 316 boot. A short diagnostic on BIOS 314 with the patch recorded no amplifier communication errors. No calibrated microphone or blinded trial was used. `VSPK` describes the configured GPIO role; it is not a measurement of the speaker supply voltage. The cause is not settled. See [kernel bug 221896](https://bugzilla.kernel.org/show_bug.cgi?id=221896) and [Gemayel Lira’s proposal](https://github.com/glira/cs35l41_driver).

## Why this patch is narrow

`missing_speaker_id_gpio2()` first runs the existing speaker ID mapping and ACPI parser. The [diff](../ux3405ca.patch) preserves errors, checks the DMI board and ACPI subsystem, then requires right amp index 1, speaker ID 1, external boost and a valid GPIO1 marked unused. It assigns `CS35l41_VSPK_SWITCH` only in that case. No gain, reset or suspend modifications from other branches are included.

The [build helper](../build) first compares the Fedora module’s `.rodata` with the reference, then compares `.text` and `.data` from an unpatched build against the installed target kernel’s driver. Only then does it apply the diff with zero fuzz and check the result’s name, dependencies, version magic and log marker. These are conservative consistency checks, not a complete ABI or hardware-safety proof. The initial setup also recognizes the reference one-off module by a specific digest. It does not adopt arbitrary local overrides.

The [kernel-install hook](../46-zenbook-audio.install) runs before Fedora’s `50-depmod` and `50-dracut`. It uses root-owned sources without downloading anything. On a new compatible kernel, the module is built locally, signed and placed under `/usr/lib/modules/<release>/updates/zenbook/`. It does not overwrite the vendor module. There is no DKMS service, kernel pin or autonomous firmware update. Out-of-tree modules produce the kernel’s `O` taint, even when signed.

## Why Windows may sound different

[ASUS supplies Dolby Atmos software for Windows](https://www.asus.com/uk/supportonly/ux3405ca/helpdesk_download/). The proprietary speaker processing and tuning are separate from the Cirrus protection firmware. Fedora does not include that model’s Windows driver and service. Stereo EQ can change tonal balance, not decode Atmos objects. HDMI passthrough to an external receiver is a different use case.

## Source provenance

The original C files and private HDA headers in `src/sound/hda/` come from Linux 7.3.8 in the signature-verified Fedora source RPM. An external `Kbuild` compiles just the HDA core. The diff is applied only to a temporary copy. The kernel’s licensing notices are retained.

| Artifact | SHA-256 |
| --- | --- |
| `kernel-7.3.8-300.fc45.src.rpm` | `96159217a8463f2ed6b9b54fc62f3aab3b299d0ac7d4bb63c12b556428ac0d2b` |
| `linux-7.3.8.tar.xz` | `49a7220d17a20fba37d4c039ffc7b126bbf2418c46b9a0e4f08133cdaae2223d` |

The long-term goal is a reviewed upstream fix, not a permanent dependency on this override.
