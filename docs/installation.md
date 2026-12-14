# Installation • Fedora 45

[Overview](../README.md) · [Recovery](maintenance.md) · [Driver details](technical-notes.md)

## 1. Decide whether to test

> [!TIP]
> The reference laptop now sounds normal on **BIOS 316 with the stock Fedora driver** after an [ASUS EZ Flash update via USB](../README.md#how-to-try-the-usb-update). Check that route first. If playback is normal, skip the entire installation, even if `./zenbook check` passes.

This is for a **reproducible right-side fade** on the exact hardware in the [compatibility table](../README.md#start-with-a-read-only-check). It is not for no audio, broken headphones, other models or general differences in sound quality. Check first for an official kernel or BIOS fix. Use a supported stock kernel if it resolves the issue.

Before starting:

- Use a conventional Fedora 45 x86_64 RPM installation, not an Atomic desktop, container or VM. Keep a known-good boot option and any disk recovery keys available.
- Keep Secure Boot enabled. Confirm you can access shim’s MOK Manager at the laptop. Read the [security notes](../SECURITY.md) about adding a persistent signing key.
- Test identical material at moderate volume with other effects bypassed. Review the [patch](../ux3405ca.patch), [setup](../setup), [helper](../zenbook), [build script](../build) and [hook](../46-zenbook-audio.install). No command here should be piped from a website into a root shell.
- **Already have the earlier hook?** Run `./zenbook status`. If it reports an installed hook, do not rerun setup over it. For a planned replacement use the old version’s rollback, boot the stock driver, and verify the symptom before proceeding. This release is not an in-place upgrade.

## 2. Check the source and hardware

From the project root, as a regular user:

```bash
sha256sum --check --quiet SHA256SUMS
./zenbook status
./zenbook check
```

The internal manifest covers installation files, not the entire repository. It detects accidental changes, not a malicious publisher. If you cannot access the kernel journal, use the manual path below. If checks reject your hardware, **stop**. Never substitute another model’s speaker ID or calibration data.

## 3. Prepare the local build

```bash
./setup
```

Review the DNF transaction before accepting. The helper installs development dependencies, tries a build, stages root-owned source in `/usr/local/lib/zenbook-ux3405ca/` and repeats the build. Only compatible builds proceed to enrollment. The original module is not overwritten. If it reports a driver mismatch, use [troubleshooting](maintenance.md) instead of forcing the patch.

<details>
<summary>Manual alternative for restricted journal access</summary>

Use these commands **instead of** `./setup`, only after reviewing the source:

```bash
sudo ./zenbook check
sudo dnf install gcc make binutils patch xz kmod mokutil openssl dracut policycoreutils elfutils-libelf-devel openssl-devel dwarves "kernel-devel-matched-$(uname -r)"
sudo ./zenbook prepare
```

</details>

## 4. Enroll only the local certificate

The helper creates a root-only key and displays the public certificate fingerprints. **Record them before restarting.** Set a temporary MOK password at the local prompt. Never paste it into an issue. If this exact key is already enrolled, skip to step 5.

1. Reboot into MOK Manager and select **Enroll MOK**.
2. Use **View key**. Verify both the fingerprint and `UX3405CA local speaker modules`. If they differ or you cannot identify the key, stop.
3. Continue, confirm, enter the temporary password and reboot. Do not enroll unrelated requests.

## 5. Enable and verify

```bash
sudo /usr/local/lib/zenbook-ux3405ca/zenbook enable
```

If successful, restart into the target kernel. The helper does not swap drivers during playback. After login:

```bash
/usr/local/lib/zenbook-ux3405ca/zenbook status
```

Look for `Update hook installed`, a selected path under `updates/zenbook/`, the right-side **experimental** marker from this boot, both calibrations, and `VSPK: 1`, `SPKID: 1`, `FW EN: 1` on both amps. Start at low volume. If there is distortion, unusual heat, a resume fault or no benefit, stop testing and [roll back](maintenance.md#rollback).
