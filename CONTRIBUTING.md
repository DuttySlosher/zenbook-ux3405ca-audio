# Contributing

The most useful contribution is a reproducible comparison on the **same hardware at the same moderate volume**. Use the hardware-report form. Report negative results too. A `VSPK` value alone is not enough. Avoid maximum-volume tests. Review [SECURITY.md](SECURITY.md) before sharing output.

## Local checks

Use Git, Bash, GNU coreutils, diffutils, findutils, patch, gzip, ShellCheck and Python 3. From the project root, without `sudo`:

```bash
./tools/check
```

This runs syntax checks, ShellCheck, fixture-based compatibility tests, forward/reverse patch checks, the source manifest, local links and tracked-file checks. It does not test electrical behaviour, UEFI enrollment or a real kernel transaction. `./zenbook test-build` is a separate, unprivileged build check for matching Fedora systems with the development packages installed.

## Pull requests

- Keep changes to upstream C in `ux3405ca.patch`. Do not edit the pristine kernel snapshot to hide a delta. Document any rebase, source RPM hashes and compiler versions.
- Make eligibility checks fail closed. Do not broaden hardware IDs or weaken driver checks without evidence and review. Include both a passing and failing fixture for new cases.
- Never commit modules, signing material, personal logs, firmware or machine-specific calibration. Keep unrelated EQ and desktop customizations outside the driver package.
- After an intentional runtime change, run `./tools/manifest > SHA256SUMS`, review the diff and rerun the checks. Test from a clean clone before publishing.

## Release process

Update `VERSION` and [CHANGELOG.md](CHANGELOG.md), refresh the manifest, commit, then run `./tools/package`. This checks and archives only the committed tree in `dist/` and produces an external SHA-256 file. Verify it inside `dist/` with `sha256sum -c *.sha256`. Mark experimental builds as pre-releases. List the kernels actually tested and separate build success from live observations. Do not distribute private keys or binaries.
