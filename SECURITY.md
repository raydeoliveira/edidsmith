# Security Policy — EdidSmith

## Reporting a Vulnerability
Report security vulnerabilities privately via GitHub Security Advisories on `https://github.com/raydeoliveira/edidsmith`.

## Security & Hardware Safety Model
- **Zero external dependencies**: Built strictly against system frameworks (`Foundation`, `CoreGraphics`, `IOKit` on macOS; DRM sysfs/debugfs on Linux).
- **Zero telemetry**: No background process and no telemetry. The commercial build makes outbound HTTPS calls only to the Polar license API: on `license activate` and `license deactivate`, and when `license status` or a Pro-gated write (`edid patch` file writes, `edid apply`, MCP `patch_edid` with `dry_run: false`) finds the cached validation older than 7 days or an `EDIDSMITH_LICENSE_KEY` other than the cached key. The `-DOSS_EDITION` build makes none.
- **Symlink & path validation**: Display override paths validate hex vendor/product IDs and check for symbolic links via `lstat` before disk writes. `edid apply` stages the override as `<target>.pending` and renames it into place only after confirmation; a timeout, refusal, hang-up or `SIGINT`/`SIGTERM`/`SIGHUP`/`SIGQUIT` deletes the staged file and leaves the current override untouched.
