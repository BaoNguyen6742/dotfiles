# System config installer requirements

## Goal

Install the repository's SDDM config and theme as root-owned files on Linux machines that already run SDDM, without tying the live login screen to a Git checkout or a particular package manager.

## Inputs and outputs

- Input: one tracked SDDM theme, the greeter and QML modules installed on the target machine, and optional destination and Qt-version overrides.
- Output: a preview that explains the selected Qt version, or installed copies for that version and the information needed to remove them safely.

## In scope

- Preview without root or modifications.
- Install, update, and uninstall the SDDM config and theme.
- Default to `--qt auto`: choose Qt 6 if its SDDM greeter and effects module are present, otherwise choose Qt 5 if both of its requirements are present.
- Accept `--qt 5` and `--qt 6` to force a version, while still checking its required files. If no allowed version is available, report what is missing before writing anything.
- Preserve any existing config the installer is explicitly allowed to replace, and restore it on uninstall.
- Document fresh installation, including how to check theme compatibility before applying it.

## Out of scope

- Installing or configuring SDDM dependencies, PAM, or keyrings.
- Restarting or enabling SDDM automatically.
- Migration from a previous Stow installation.
- Installing other system packages or changing how home-directory packages use Stow.

## Constraints

- Use standard Linux shell tools; do not require or invoke a package manager.
- Install real files owned by root. No symlinks back into the checkout, home-directory ACL changes, or writes to distro-owned theme files.
- Support different SDDM layouts through explicit overrides instead of guessing. Check for the SDDM greeter and its QML module, not the desktop session’s Qt version.
- Keep Qt variants out of Git. Generate only the chosen version from the shared theme. Do not require a working greeter to uninstall.

## Done means

- A preview explains what would happen and does not write anything.
- A fresh install, repeated install, update, and uninstall work against an isolated test root without restarting a service.
- Isolated tests cover the auto preference, fallback, manual overrides, and missing prerequisites. The generated copy contains the matching QML import and SDDM metadata. A real greeter preview is separate from installer validation.
- Moving the checkout does not affect installed files. Existing config and unrecognized files are not silently overwritten or removed.
