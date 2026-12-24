# Changelog

All notable changes to EdidSmith are documented in this file.

## EdidSmith for Mac 0.2.3 - 2026-12-23

The first public build of the app. It reads a connected display or a saved EDID, checks a signal against a cable and previews DisplayID patches. It never changes display settings.

## [0.2.3] - 2026-12-20

- The command checks that your Polar key belongs to EdidSmith before it asks for a device seat. The free commands still work without a key.

## [0.2.2] - 2026-12-13

### Changed
- Upgraded `edidsmith mcp` handshake to `protocolVersion: "2025-03-26"`, replaced `anyOf` on `compare_edid.vic` with flat `"minimum": 1, "maximum": 219` (keeping exact runtime 1..127 / 193..219 validation), and enriched `compare_edid`, `patch_edid`, and `lookup_display_quirk` tool descriptions with Free-Core/Pro, return-shape, and error behavior disclosures alongside full MCP `annotations`.

## [0.2.1] - 2026-12-07

### Added
- Linux x86_64 build, `edidsmith-0.2.1-linux-x86_64.tar.gz`, compiled on Ubuntu 22.04 with Swift 6.4.3 and the Swift runtime linked in. It needs glibc 2.35 or newer and libcurl 4 (`libcurl4` on Debian and Ubuntu). Before release, `--version` and an MCP `initialize` + `tools/list` run from the archive in `debian:bookworm-slim` as user `nobody`.
- On Linux, `probe` reads connected displays from `/sys/class/drm` and exits `3` when none is connected. Parsing, `edid patch`, the CVT solver, the quirk catalog and `mcp` behave as on macOS.

### Not available on Linux
- `edid apply` and `edid restore` write macOS override plists, which Linux does not read. edidsmith does not install an EDID override on Linux; the kernel's `drm.edid_firmware=` parameter can load a patched EDID file.

### Changed
- Nothing changes on macOS except the version number. `--from-json` checks that `ok` is a JSON boolean (and refuses a boolean in a numeric field) with the same CoreFoundation test on both systems.
- The test suite builds and runs on Linux: 100 tests (101 on macOS; the IOKit SPI loader test is macOS-only). New fixture cases check that `probe` fails closed (exit `3`) when `/sys/class/drm` is missing or its only connector is disconnected.

## [0.2.0] - 2026-12-06

### Changed
- `edid apply` writes the override to `<target>.pending` and renames it over the target only after `y` + Enter (or `--yes`). A timeout, any other answer, a hang-up, a closed stderr, or `SIGINT`/`SIGTERM`/`SIGHUP`/`SIGQUIT` deletes the staged file and leaves the current override, snapshot and record untouched (exit `1`, or `130` for a signal). 0.1.0 installed the new override before the prompt and reverted it on timeout. `SIGPIPE` is ignored.
- `edid apply` refuses (exit `2`) a plist whose EDID bytes 8-11 or `DisplayVendorID`/`DisplayProductID` keys do not match `--display-vendor`/`--display-product`.
- Snapshots keep the first copy of a pre-existing override until `edid restore` consumes it, and a stale snapshot is dropped when no override exists. `snapshot_v<vendor>_p<product>.json` records the SHA-256 of the installed override and of the snapshot. `apply` refuses a target changed outside edidsmith and `restore` refuses to replace or delete an override edidsmith did not install; `--force` overrides both checks.
- License: a cache older than 7 days is re-validated with Polar using the stored activation id, and its validation time is refreshed. The license turns inactive only when Polar answers that the key or activation is not granted, or when Polar has been unreachable past the 14-day grace. Re-activating the same key validates its existing activation instead of taking a new seat. A cache without both key and activation id, or with a timestamp more than 300 s in the future, is not trusted. `deactivate` accepts an empty 2xx reply. An `EDIDSMITH_LICENSE_KEY` different from the cached key is validated and never cached. Under `sudo` the cache lives in the invoking user's home and is handed back to that user. `EDIDSMITH_POLAR_API_URL` is read only by debug and OSS builds.
- `--from-json`: `probe --json` and `edid inspect --json` envelopes carry the EDID bytes (`edid_base64`), and `edid patch --from-json` / `edid inspect --from-json` decode those bytes. 0.1.0 patched a built-in fixture matched by vendor/product, and `edid inspect` ignored `--from-json`. An envelope without bytes, or a multi-display envelope without a matching `--display-vendor`/`--display-product`, fails with exit `2`.
- CVT reduced blanking v2 follows VESA CVT 1.2: V sync 8, V back porch 6, V front porch = V blank - 14 (0.1.0 used a 1-line front porch). The pixel clock is rounded down to the clock step (0.1.0 rounded up). With `--ntsc` the blanking is solved at the nominal rate and only the clock takes the 1000/1001 factor. 3840x2160@60 is now 522.610 MHz (522.614 with `--khz1`) with V 2160/2208/2216/2222; 3840x1080@60 is 261.300 MHz (was 261.310) with a 17-line front porch.
- The DTD encoder refuses (`INVALID_EDID`) a vertical front porch or sync above 63 lines, or a horizontal one above 1023 px, instead of truncating it. 2560x1440@144 (front porch 89) therefore needs `inject-displayid-t7`. The `displayid21-5k-tiled` fixture's 2560x2880 base DTD keeps the RB v2 totals and clock with a 3-line front porch.
- Link budget: YCbCr 4:2:2 on `hdmi14`/`hdmi20` costs 24 bits per pixel at every bit depth (0.1.0: 2 x bpc), so 3840x2160@75 8-bit 4:2:2 no longer fits HDMI 2.0.
- HF-VSDB and HF-SCDB decode the HDMI 2.1 layout: ALLM is feature bit `0x02` (0.1.0 read `0x40`, which is QMS) and QFT/FVA is `0x04` (0.1.0 read `0x20`). New `qms` and `dsc_max_frl_rate` fields; `dsc_max_slices` comes from the byte after the DSC flags. The HF-SCDB skips its two reserved bytes. The `vrr-oled-hdmi21` fixture is re-encoded in this layout.
- DisplayID Type X (`0x2A`) descriptors are 6 + block-revision bits 6-4 bytes long. Byte 0 holds 4:2:0 (bit 7), stereo (bits 6-5) and the formula (bits 2-0); H/V active = 1 + LE16; refresh = 1 + byte 5, plus bits 9-8 in 7-byte descriptors. Reserved formula or stereo codes produce diagnostics.
- DisplayID Product ID `vendor_code` is the IEEE OUI in hex (`00-10-FA`), not ASCII. Display Parameters gamma is read from byte 28 (the block needs 29 bytes; 0.1.0 read byte 9). DisplayID 1.x sections no longer use 2.x tag meanings: Type I timings (`0x03`, 10 kHz clock) go to the new `type1_timings`, and other 1.x blocks produce a "not decoded" diagnostic.
- `hdmi-3d-framepack` merges `3D_present` and `3D_Structure_ALL` `0x0141` into an existing HDMI 1.4 VSDB. It keeps the physical address, deep-colour flags, TMDS clock, latency fields, HDMI VICs and existing 3D fields (0.1.0 replaced the whole VSDB), and raises a CTA-861 revision below 3 to 3. A VSDB with a reserved `3D_Multi_present` or truncated fields is refused.
- `force-rgb444` changes EDID byte 24 bits 4-3 only for an EDID 1.4+ digital input. On EDID 1.3 or analog inputs those bits are the display colour type, so they are left alone and the change list says so. `edid inspect` reports a digital EDID 1.3 base block as `RGB 4:4:4`.
- `full-sbs-1080p` and `full-sbs-1080p-120` on a 128-byte EDID with all four descriptor slots in use append a CTA-861 block for the new DTD (0.1.0: `INVALID_EDID`).
- `edid patch` refuses (exit `2`) an `--out` or `--plist` path that resolves to the input EDID file (same path or same inode), dry-run included, unless `--force` is given.
- `edid budget` requires `--width` and `--height` (or a `--from-json` envelope with `solved_mode`); 0.1.0 silently solved 3840x1080. `--hz` still defaults to 60.
- A closed or broken stdout ends the command with exit `1` and a message on stderr; 0.1.0 crashed on the failed write.
- `--help` with `--json` emits a CLIEnvelope `{command, usage}`. Every command and `edid` subcommand has its own `--help` page (`edid budget --help` lists `--khz1` and `--ntsc`). `--help` for an unknown command exits `2`.
- MCP: a JSON-RPC batch gets one array reply (notifications excluded; `[]` and non-object elements are Invalid Request), a scalar message is Invalid Request with `id: null`, and response objects get no reply. `probe_displays` returns the `probe --json` document (`displays[]` with `edid_document`, including `edid_base64`) instead of identity summaries.

### Removed
- `type10_timings[].vrr`: Type X has no VRR bit; stereo codes 1 and 2 set `is_3d`.

### Documentation
- README, `SKILL.md`, `SECURITY.md`, `packaging/llms.txt` and the Polar listing describe the staged install instead of an auto-revert watchdog, and `SECURITY.md` lists when the commercial build contacts Polar. The README's binary size (1,038,560 bytes, `strip -x` + ad-hoc signature), `--version` timing and `edid budget` example were re-measured for this release.

## [0.1.0] - 2026-11-21

### Added
- Clean-room Swift 6 EDID 1.4, multi-block CTA-861, and DisplayID 2.0/2.1 (`0x70`) parser and dual inner+outer checksum validator (`F02`, `F03`).
- VESA CVT-RB2 timing synthesizer (`1 kHz` / `10 kHz` / `1000/1001` NTSC) and 15-standard HDMI/DP/USB-C link-budget solver with DSC 1.2 8 bpp floor (`F04`).
- Safe EDID/DisplayID patcher (`full-sbs-1080p`, `full-sbs-1080p-120`, `force-rgb444`, `hdmi-3d-framepack`, `inject-vrr`, `inject-displayid-t7`), 6-entry `QuirkCatalog`, and 6 golden + 3 negative binary fixtures (`F05`).
- Isolated `SPIAdapter` (`dlopen`/`dlsym` `IOAVService*`), `MacDisplayAdapter`, `LinuxDRMDisplayAdapter`, `SimDisplayAdapter`, `FileOverrideStorageAdapter` (`lstat` symlink guard), and `TerminalConfirmationAdapter` 15s `sigaction` watchdog (`F06`).
- `--from-json -` composability, stdio JSON-RPC 2.0 `mcp` server (`2024-11-05`, `lookup_display_quirk`), `PolarLicenseAdapter` (`-DOSS_EDITION` seam), and Trinity packaging (`SKILL.md`, `server.json`, Homebrew, Polar, `package_release.sh`) (`F07`).
