# System config installer requirements

## Goal

Install the repository's SDDM config and theme as root-owned files on Linux machines that already run SDDM, without tying the live login screen to a Git checkout or a particular package manager.

## Inputs and outputs

- Input: the SDDM payload tracked in this repository and, when needed, explicit destination paths.
- Output: a preview of the system changes, or installed copies and the information needed to remove them safely.

## In scope

- Preview without root or modifications.
- Install, update, and uninstall the SDDM config and theme.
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
- Support different SDDM layouts through explicit overrides instead of guessing.

## Done means

- A preview explains what would happen and does not write anything.
- A fresh install, repeated install, update, and uninstall work against an isolated test root without restarting a service.
- Moving the checkout does not affect installed files. Existing config and unrecognized files are not silently overwritten or removed.
