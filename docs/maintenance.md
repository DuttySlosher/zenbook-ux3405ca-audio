# Updates, troubleshooting and rollback

[Overview](../README.md) · [Installation](installation.md)

## No speaker sound after a BIOS update

On the reference UX3405CA, the first boot after updating from 314 to 316 via USB showed an unmuted speaker output, but neither amp was bound. The local signing certificates were no longer enrolled, while the custom module was still selected. Check the current boot rather than relying on the volume slider:

```bash
mokutil --sb-state
mokutil --list-enrolled | grep -Ei 'Zenbook|UX3405CA'
lsmod | grep snd_hda_scodec_cs35l41
sudo journalctl -k -b -o cat | grep -i 'CS35L41 Bound'
```

If you installed this override and see the same symptoms, [roll back](#rollback) and reboot after success. Keep Secure Boot enabled. On the test unit, both speakers worked on the stock driver even though the right amp still logged `VSPK: 0`. If you never installed the override, the rollback helper does not apply to you.

## After a kernel update

```bash
/usr/local/lib/zenbook-ux3405ca/zenbook status
journalctl -t zenbook-ux3405ca --since '7 days ago' --no-pager
```

The update transaction may have occurred **before** your current boot. A message in the journal can explain why the hook skipped the build. No message is not proof of success. Check this boot’s kernel log too. `modinfo` tells you what would be selected on disk, not necessarily what is running.

| Observation | Next step |
| --- | --- |
| Stock driver works properly | Keep it. Retire the override rather than reapplying it. |
| `Missing kernel-devel` | Check that `kernel-devel-matched-$(uname -r)` is available for the running kernel. Install the matching package, then retry the installed helper’s `enable` command if the stock issue persists. |
| `.rodata`, `.text`, `.data` or header mismatch | Stop. This may be a different driver or compiler. Compare current upstream code. Do not change the hashes to force a match. |
| Missing calibration, different speaker ID or different SPI topology | This package is not a match. Do not copy calibration data or disable protection. |
| Stock driver in the current initramfs | Do not force installation. Ask a Fedora maintainer to review the boot image before making changes. |
| Pending key or unknown signer | Check `mokutil --list-new` and your locally recorded fingerprints. Do not approve an unknown certificate. |
| No journal access | Ask an administrator to run the diagnostic. Do not share an entire journal. |
| Hook installed but no new driver | Ensure Fedora used `kernel-install`, inspect installation logs and check header availability. A skipped build must not be treated as a successful fix. |

## Rollback

If audio is unstable, use a known-good unmodified kernel from the boot menu if necessary. Run the **installed** helper, not a newly downloaded script:

```bash
sudo /usr/local/lib/zenbook-ux3405ca/zenbook rollback
```

This retires the matching hook, archives recognized module overrides across installed kernels and runs `depmod`. It can also regenerate affected initramfs images with `dracut` if they contain the override. Check free space in `/boot` first. **Do not reboot after a failed boot-image operation** until you have confirmed a working boot option. The helper refuses unknown modifications.

Confirm the selected path is back under `kernel/` before rebooting:

```bash
modinfo -n snd_hda_scodec_cs35l41
```

After reboot, run `./zenbook status` from your checkout. Expect the distribution module, no active update hook and no experimental marker. If unexpected, keep the stock fallback and report the sanitized output.

## Retiring the signing key

Rollback does not erase archived modules, build dependencies, local source or the MOK. Once stock audio boots, verify the certificate and ensure nothing still depends on it. Only then, if you want to remove **this project’s** enrollment:

```bash
sudo openssl x509 -inform DER -in /var/lib/zenbook-ux3405ca/module.der -noout -subject -fingerprint -sha256
sudo mokutil --delete /var/lib/zenbook-ux3405ca/module.der
```

Confirm only the matching certificate in MOK Manager at reboot. The private key remains on disk under root-only access; use your usual secure key-retirement procedure. Do not remove unrelated keys or reset the entire MOK list.
