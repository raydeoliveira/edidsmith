# EdidSmith

[![raydeoliveira/edidsmith MCP server](https://glama.ai/mcp/servers/raydeoliveira/edidsmith/badges/score.svg)](https://glama.ai/mcp/servers/raydeoliveira/edidsmith)

> **Product Hub:** [raymonddeoliveira.com/software#edidsmith](https://www.raymonddeoliveira.com/software#edidsmith) · **Releases:** [GitHub Releases](https://github.com/raydeoliveira/edidsmith/releases) · **Verified MCP:** [Glama](https://glama.ai/mcp/servers/raydeoliveira/edidsmith) · **Official MCP Registry:** [io.github.raydeoliveira/edidsmith](https://registry.modelcontextprotocol.io/v0.1/servers/io.github.raydeoliveira%2Fedidsmith/versions/latest) · **Free Core:** `brew install raydeoliveira/tap/edidsmith` · **Skill:** `npx skills add raydeoliveira/edidsmith`

Clean-room EDID 1.3/1.4, CTA-861, and DisplayID 1.x/2.x parser, VESA CVT 1.2 reduced-blanking v2 link-budget solver, display quirk catalog, and a staged (confirm, then install) display override CLI and stdio MCP server for macOS Apple Silicon (~1.1 MB stripped `arm64` binary, zero third-party dependencies). The Linux `x86_64` build (~60 MB with the Swift runtime; needs glibc 2.35+ and libcurl 4) reads connected displays from DRM sysfs and runs the parser, patcher, solver and MCP server; it does not install overrides.

## Try in 10 Seconds (Zero Hardware Needed)

```sh
brew install raydeoliveira/tap/edidsmith
edidsmith edid inspect --fixture displayid21-5k-tiled --json
edidsmith edid budget --width 3840 --height 1080 --hz 60 --link usbc-2lane --json
```

Computes VESA CVT-RB2 pixel clock (`261300 kHz`), link load (`6.271 Gbps`, `48.4%` of `usbc-2lane`), and decoded DisplayID 2.1 blocks offline with zero attached hardware. To keep the examples handy, star [EdidSmith on GitHub](https://github.com/raydeoliveira/edidsmith).

## What It Does / What It Does Not Do

| Capability | Status | Notes |
|---|---|---|
| EDID 1.3/1.4 base block (`0x00..0x7F`) | Supported | Established/Standard timings, DTDs, `0xFC` name, `0xFD` Range Limits (+255 offsets & CVT), `0xFE`/`0xFF`; byte 24 bits 4-3 count as colour encodings only for a digital EDID 1.4+ input |
| Multi-block CTA-861 (`0x02`) | Supported | Audio (`1`), SVD (`2`, VIC 1..219 + native bit 7), HDMI 1.4 VSDB with 3D fields, HF-VSDB (`C4-5D-D8`) and HF-SCDB (`0x79`, two reserved bytes) in the HDMI 2.1 layout (FRL, ALLM, QFT/FVA, QMS, VRR, DSC), Speaker (`4`), extended `0x00/0x05/0x06/0x0E/0x0F` |
| DisplayID 1.x and 2.0/2.1 (`0x70`) | Supported | Dual inner+outer checksums, `payloadLen <= 121`; 2.x blocks `0x20` (OUI as hex), `0x21` (gamma from byte 28), `0x22`, `0x23`, `0x25`, `0x27`, `0x28`, `0x2A` (Type X, 6 + revision bits 6-4 bytes per descriptor); 1.x Type I timings (`0x03`, 10 kHz clock), other 1.x blocks reported as not decoded |
| VESA CVT 1.2 RB v2 & Link-Budget Solver | Supported | V sync 8, V back porch 6, V front porch = V blank - 14; pixel clock rounded down to `10 kHz` (or `1 kHz` with `--khz1`), `1000/1001` NTSC, 15 HDMI/DP/USB-C link standards, 4:2:2 at 24 bpp on HDMI TMDS, DSC 1.2 8 bpp floor |
| Safe EDID & DisplayID Patcher | Supported | `full-sbs-1080p`, `full-sbs-1080p-120` (appends a CTA-861 block when the base block is full), `force-rgb444` (EDID 1.4+ digital inputs only), `hdmi-3d-framepack` (merged into an existing HDMI VSDB, CTA revision raised to 3), `inject-vrr`, `inject-displayid-t7`; `--out`/`--plist` refuse to overwrite the input without `--force` |
| Staged Display Override (confirm, then install) | Supported on macOS | Not on Linux (see [Linux](#linux-x86_64)). Writes `<target>.pending`, installs with `rename(2)` only after `y`; checks the plist's EDID bytes 8-11 and `DisplayVendorID`/`DisplayProductID` against the flags; `lstat` symlink guard; keeps the first snapshot with SHA-256 provenance; byte-for-byte readback |
| Built-in Quirk DB & Stdio MCP Server | Supported | 6-entry quirk DB, `--from-json -` composability, JSON-RPC 2.0 `mcp` (`2024-11-05`, batches; `probe_displays` returns the `probe --json` document) |
| Kernel extensions / SIP disabling | Not used | Zero kexts or DriverKit extensions; relies on standard macOS override plists |
| Automatic WindowServer reload | Not supported | Writing macOS `/Library/Displays/Contents/Resources/Overrides` requires `sudo` and display reconnect/reboot |

## Install & Uninstall

The Homebrew package installs the macOS build on Apple Silicon with macOS Sonoma (14) or later, and the Linux build on x86_64 Linux with glibc 2.35 or later. Inspect a bundled DisplayID fixture without connecting a display.

```sh
brew install raydeoliveira/tap/edidsmith
edidsmith edid inspect --fixture displayid21-5k-tiled --json
```

The release page provides the macOS and Linux archives, the MCP bundle and SHA-256 checksums. [Version 0.2.1 downloads](https://github.com/raydeoliveira/edidsmith/releases/tag/v0.2.1)

### Linux (x86_64)

The Linux build needs glibc 2.35 or later (Ubuntu 22.04+, Debian 12+) and libcurl 4. `probe` reads each connected connector's EDID from `/sys/class/drm` and exits `3` when none is connected; parsing, `edid patch`, the CVT solver, the quirk catalog and `mcp` work as on macOS.

```sh
sudo apt-get install -y libcurl4   # Debian and Ubuntu
curl -fLO https://github.com/raydeoliveira/edidsmith/releases/download/v0.2.1/edidsmith-0.2.1-linux-x86_64.tar.gz
curl -fLO https://github.com/raydeoliveira/edidsmith/releases/download/v0.2.1/SHA256SUMS.txt
sha256sum --ignore-missing -c SHA256SUMS.txt
tar -xzf edidsmith-0.2.1-linux-x86_64.tar.gz
sudo install -m 0755 edidsmith-0.2.1-linux-x86_64/edidsmith /usr/local/bin/edidsmith
edidsmith probe --json
```

edidsmith does not install EDID overrides on Linux: `edid apply` and `edid restore` write macOS override plists, which Linux ignores. With Pro, `edid patch --out <name>.bin` writes the patched EDID; the kernel can load such a file from `/lib/firmware/edid/` with the `drm.edid_firmware=<connector>:edid/<name>.bin` boot parameter.

To run the MCP server in a container, build the repository's [Dockerfile](https://github.com/raydeoliveira/edidsmith/blob/main/Dockerfile) with `docker build --platform linux/amd64 -t edidsmith .` and start it with `docker run -i --rm edidsmith`. It runs `edidsmith mcp` as user `nobody` in `debian:bookworm-slim`.

### Uninstall

If you applied a display override, restore it with `edidsmith edid restore` before uninstalling.

```sh
brew uninstall edidsmith
```

The optional license cache and override snapshots are stored in `~/.config/edidsmith/`.

## Quick Start

### Human CLI
```bash
# 1. Inspect an EDID / DisplayID 2.1 fixture (or live attached display with `probe`)
edidsmith --version
# edidsmith 0.2.1 (commercial, arm64)

edidsmith edid inspect --fixture displayid21-5k-tiled
edidsmith quirks --vendor 3a4c --product 0574
```

### Compare a display connected directly and through a receiver

This command is available in the development source checkout. From that checkout, supply two saved raw EDIDs in capture order. The first file is from the display connected directly. The second is from the same display connected through the receiver, dock or switch.

```bash
swift run edidsmith edid compare direct.bin through.bin --vic 97 --pq --dynamic-hdr hdr10-plus
```

In a Samsung TV capture taken directly and through a Denon receiver, both EDIDs advertised VIC 97 and the PQ transfer function. The direct EDID alone had the HDR10+ Vendor-Specific Video Data Block. The capture owner posted both EDIDs in the [OSMC troubleshooting thread](https://discourse.osmc.tv/t/hdr10plus-file-not-playing-on-vero4k/93525/11).

```text
CTA VIC 97: unchanged
PQ EOTF: unchanged
HDR10+ VSVDB: removed
```

The direct capture’s block 1, byte 85 contained the three HDR10+ OUI bytes `8B 84 90`. Block and byte indices are zero-based. Use `--dynamic-hdr dolby-vision` to check for the Dolby Vision block, or omit either HDR flag to inspect fewer fields. Add `--json` for the original evidence bytes, SHA-256 of each capture and other timing descriptors.

The video verdict covers explicit short video descriptors in standalone CTA revision-3 extensions, including YCbCr 4:2:0-only VICs. Base EDID timings, DisplayID timings and optional 4:2:0 capability maps can describe additional ways to carry a mode. The PQ check reads the EOTF flag in CTA static metadata. The vendor check identifies the OUI in a CTA Vendor-Specific Video Data Block. `unknown` means the available bytes could not settle the requested claim. Playback, cable bandwidth and vendor-specific payload compatibility require separate evidence.

### AI-Agent `--json` & `--from-json -` Usage

With EdidSmith installed, add the [agent instructions](SKILL.md) to your project for EDID inspection and display bandwidth checks.

```sh
npx skills add raydeoliveira/edidsmith
```

```bash
edidsmith edid budget --width 3840 --height 1080 --hz 60 --link usbc-2lane --json
```
Measured output:
```json
{"data":{"bpc":8,"chroma":"444","dsc_enabled":false,"effective_required_gbps":6.271,"fits":true,"link":"usbc-2lane","link_capacity_gbps":12.96,"recommendation":"Fits usbc-2lane uncompressed (48.4% link utilization).","required_gbps":6.271,"solved_mode":{"bpc":8,"chroma":"444","fits":true,"height":1080,"pixel_clock_khz":261300,"refresh_hz":60,"stereo_layout":null,"width":3840},"timing":{"h_blank":80,"h_front_porch":8,"h_sync_positive":true,"h_sync_width":32,"height":1080,"interlaced":false,"pixel_clock_khz":261300,"preferred":false,"refresh_hz":60,"source":"cvt-rb2","stereo_mode":null,"v_blank":31,"v_front_porch":17,"v_sync_positive":false,"v_sync_width":8,"width":3840},"utilization_percent":48.4},"error":null,"ok":true,"schema_version":1}
```

```bash
edidsmith quirks --vendor 3a4c --product 0574 --json
```
Measured output:
```json
{"data":{"count":1,"matches":[{"category":"ar-glasses","known_issues":["macOS suppresses 3840x1080 Full-SBS DTD over USB-C DP Alt Mode without an explicit CVT-RB2 override.","Some USB-C 2-lane hubs restrict high-refresh 3840x1080@120Hz."],"manufacturer_code":"NRL","model_name":"XREAL Air / One AR Glasses","notes":"Verify 2-lane vs 4-lane USB-C DP Alt Mode budget before applying 120 Hz Full-SBS.","product_id_hex":"0574","quirk_id":"xreal-full-sbs","recommended_link":"usbc-4lane","recommended_presets":["full-sbs-1080p","full-sbs-1080p-120"],"vendor_id_hex":"3a4c"}]},"error":null,"ok":true,"schema_version":1}
```

Pipe outputs across tools via `--from-json -` (upstream `ok: false` fails closed with exit `2` `UPSTREAM_ENVELOPE_FAILED`; explicit CLI flags override piped fields):
```bash
edidsmith edid patch --fixture xreal-ar-glasses --preset full-sbs-1080p --dry-run --json \
  | edidsmith edid budget --from-json - --link hdmi21-frl3 --json
```

Start the stdio JSON-RPC 2.0 MCP server (`2024-11-05`):
```bash
edidsmith mcp
```

## Safety & Recovery

1. **Probe & Validate First**: `probe` probes external displays only by default (`exit 3` if absent; pass `--sim` or `--fixture <name>` for hardware-free runs). `EDIDParser` validates both outer 128B block checksums and DisplayID `0x70` inner checksums before patching or applying.
2. **STW-003 Patcher Guards**: Never overwrites Block 1 DisplayID (`0x70`), never clobbers `0xFC`/`0xFD`/`0xFE`/`0xFF` descriptors, rejects CTA DBC overflow (`> 123B`), and preserves `dtdOffset == 0 -> 4` alignment.
3. **Symlink Guard & Atomic Snapshots**: `FileOverrideStorageAdapter` checks paths with `lstat` (`exit 4` on symlink traversal), snapshots an existing override before replacing it, and verifies byte-for-byte readback.
4. **Staged Install, Nothing Left Behind**: `edid apply` refuses (`exit 2`) a plist whose EDID bytes 8-11 or `DisplayVendorID`/`DisplayProductID` differ from `--display-vendor`/`--display-product`, and a non-interactive stdin without `--yes`. It writes and verifies `<target>.pending`, then waits up to `--confirm-timeout <sec=15>` (`poll()` on a monotonic deadline, `sigaction` handlers with `sa_flags = 0`) for `y` + Enter. Only then does it snapshot the current override, `rename(2)` the staged file over the target and verify it by readback. Any other answer, a timeout, a hang-up or a closed stderr (`exit 1`), or `SIGINT`/`SIGTERM`/`SIGHUP`/`SIGQUIT` (`exit 130`) deletes the staged file; the current override is never touched. `SIGKILL` or another unhandled fatal signal during the prompt can leave `<target>.pending` behind, never a changed target; the next `apply` overwrites it and `restore` removes it.
5. **Snapshot Provenance**: the first snapshot is kept until `edid restore` consumes it, with the SHA-256 of what edidsmith installed recorded beside it. `apply` refuses a target changed outside edidsmith and `restore` refuses to replace or delete an override edidsmith did not install, unless `--force`.
6. **Hardware Test Scope**: All EDID/DisplayID codecs, link budgets, multi-display matching, Linux DRM sysfs/debugfs helpers, `lstat` symlink guards, `openpty` prompt tests (`SIGINT`/`SIGTERM`/`SIGHUP`/`SIGQUIT` -> `exit 130`, hang-up, `SIGKILL`), Polar loopback HTTP licensing, CLI composability, and MCP stdio behavior pass automated tests on Apple Silicon macOS. Physical external 3D monitors and Linux kernel `debugfs` nodes were not attached on the build host; test live overrides with `--dry-run` first.

## Exit Codes & CLI Reference

Run `edidsmith --help` or `edidsmith <command> --help` for human usage (add `--json` for a CLIEnvelope), or `edidsmith --describe` for the JSON capability manifest.

| Code | Meaning |
|---|---|
| `0` | Success |
| `1` | Runtime failure, unconfirmed or failed `edid apply` (nothing installed), or stdout closed |
| `2` | Usage, invalid EDID, bandwidth exceeded, non-TTY without `--yes`, plist/display identity mismatch, an override edidsmith did not install (without `--force`), or `UPSTREAM_ENVELOPE_FAILED` |
| `3` | External hardware or SPI symbol unavailable |
| `4` | Permission or symlink (`lstat`) denied |
| `5` | Pro license required or invalid (omitted when built with `-DOSS_EDITION`) |
| `130` | Interrupted (`SIGINT`/`SIGTERM`/`SIGHUP`/`SIGQUIT`); a staged override is deleted and the current one kept |

## License & Security

- Binaries: [COMMERCIAL_LICENSE.md](COMMERCIAL_LICENSE.md) (Commercial Free Core + Polar.sh Pro; the `-DOSS_EDITION` build unlocks all features offline)
- This repository's documentation, packaging manifests, Dockerfile and skill files: [MIT License](LICENSE)
- Security policy: [SECURITY.md](SECURITY.md)
