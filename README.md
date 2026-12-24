# EdidSmith

EdidSmith reads the modes a display advertises and calculates how much bandwidth a video signal needs. Try the free CLI or MCP server on an Apple Silicon Mac or x86_64 Linux. The Linux release needs glibc 2.35 or newer and libcurl 4.

Prefer a window? [EdidSmith for Mac](#edidsmith-for-mac) is a free app that reads an EDID and checks a signal against the cable.

[![raydeoliveira/edidsmith MCP server](https://glama.ai/mcp/servers/raydeoliveira/edidsmith/badges/score.svg)](https://glama.ai/mcp/servers/raydeoliveira/edidsmith)

> **Product Hub:** [raymonddeoliveira.com/software#edidsmith](https://www.raymonddeoliveira.com/software#edidsmith) · **Releases:** [GitHub Releases](https://github.com/raydeoliveira/edidsmith/releases) · **Verified MCP:** [Glama](https://glama.ai/mcp/servers/raydeoliveira/edidsmith) · **Official MCP Registry:** [io.github.raydeoliveira/edidsmith](https://registry.modelcontextprotocol.io/v0.1/servers/io.github.raydeoliveira%2Fedidsmith/versions/latest) · **Free Core:** `brew install raydeoliveira/tap/edidsmith` · **Skill:** `npx skills add raydeoliveira/edidsmith`

## Check USB-C bandwidth for 3D glasses

A 1920 × 1080 Half SBS frame squeezes both views into one picture. If your player expands it to Full SBS before sending it to the glasses, the cable carries **3840 × 1080**. Use the size of the signal leaving the computer.

```sh
brew install raydeoliveira/tap/edidsmith
edidsmith edid budget --width 3840 --height 1080 --hz 120 --link usbc-2lane --bpc 8 --json
```

At 8 bits per color channel, this signal takes 99.7% of the modeled two-lane link. Change `--bpc 8` to `--bpc 10` and the same frame needs 16.144 Gbps. Check **`data.fits`** even when the command exits 0. A successful calculation can return `false`.

| Signal at 120 Hz | Bits per channel | USB-C HBR3 lanes | Required / available (Gbps) | `data.fits` |
|---|---:|---:|---:|---|
| Half SBS · 1920 × 1080 | 8 | 2 | 6.589 / 12.96 | true |
| Full SBS · 3840 × 1080 | 8 | 2 | 12.915 / 12.96 | true |
| Full SBS · 3840 × 1080 | 10 | 2 | 16.144 / 12.96 | false |
| Full SBS · 3840 × 1080 | 10 | 4 | 16.144 / 25.92 | true |

These CVT-RB2 calculations assume uncompressed 4:4:4 color. Switching to `--link usbc-4lane` changes the calculation. It cannot change the link your dock negotiated or establish which modes your glasses support.

### Preview the EDID for glasses or a projector

These built-in samples work offline. They leave your display settings alone.

```sh
edidsmith edid inspect --fixture xreal-ar-glasses
edidsmith edid patch --fixture xreal-ar-glasses --preset full-sbs-1080p-120 --link usbc-2lane --dry-run --json
edidsmith edid patch --fixture projector-hdmi-3d --preset hdmi-3d-framepack --dry-run --json
```

The XREAL sample starts at 1920 × 1080 and 60 Hz. The patch preview plans two 1920 × 1080 views at 120 Hz. Try adding `--bpc 10` to that preview. It exits 2 with `BANDWIDTH_EXCEEDED`.

The projector preview lists frame packing, top-and-bottom and half side-by-side under `data.changes`. Both successful previews return `checksums_valid: true` and leave both output paths empty. No physical glasses or projector were used for these tests.

The preview is free. [EdidSmith Pro ($29 once)](https://buy.polar.sh/polar_cl_pIMhrQJ83UQ82DxtgU7wU4yRWDOm9KHFbH32k35gjKV?utm_source=github&utm_medium=listing&utm_campaign=edidsmith&utm_content=readme&utm_term=en) lets you save the patched EDID on macOS and Linux. Only macOS supports installing the override with EdidSmith.

Have a key? Use the [current GitHub release](https://github.com/raydeoliveira/edidsmith/releases/latest) and supply the key privately through `EDIDSMITH_LICENSE_KEY`. Keep it out of prompts and shared configuration files.

If you need all four tools, the [$49 Spatial bundle](https://buy.polar.sh/polar_cl_KTtCY3iQC4bzjqp93aC6LCog8UZqzZzuDgkAs3BvF74?utm_source=github&utm_medium=listing&utm_campaign=spatial-bundle&utm_content=readme&utm_term=en) includes EdidSmith, xrctl, DepthPipe and GlassWeave. The four individual keys cost $106. StereoWeave is sold separately.

<details>
<summary>Español · Ancho de banda para gafas 3D</summary>

Para unas gafas 3D en modo `Full SBS`, calcula el ancho de banda de la imagen completa. A 120 Hz y 8 bits por canal, 3840 × 1080 ocupa el 99,7 % del enlace simulado. Con 10 bits supera el límite. Comprueba `data.fits`.

```sh
edidsmith edid budget --width 3840 --height 1080 --hz 120 --link usbc-2lane --bpc 8 --json
```

</details>

<details>
<summary>Português do Brasil · Largura de banda para óculos 3D</summary>

Para óculos 3D no modo `Full SBS`, calcule a largura de banda do quadro inteiro. A 120 Hz e 8 bits por canal, 3840 × 1080 usa 99,7% da capacidade simulada. Com 10 bits, o sinal ultrapassa o limite. Confira `data.fits`.

```sh
edidsmith edid budget --width 3840 --height 1080 --hz 120 --link usbc-2lane --bpc 8 --json
```

</details>

<details>
<summary>Français · Débit pour les lunettes 3D</summary>

Pour des lunettes 3D en mode `Full SBS`, calculez le débit des deux vues réunies. À 120 Hz avec 8 bits par composante, 3840 × 1080 utilise 99,7 % du débit disponible dans ce modèle. À 10 bits, le signal dépasse la limite. Vérifiez `data.fits`.

```sh
edidsmith edid budget --width 3840 --height 1080 --hz 120 --link usbc-2lane --bpc 8 --json
```

</details>

<details>
<summary>العربية · عرض النطاق المطلوب لنظارات ثلاثية الأبعاد</summary>

لحساب عرض النطاق المطلوب لنظارات ثلاثية الأبعاد في وضع `Full SBS`، استخدم عرض الصورتين معًا. عند 120 هرتز و8 بت لكل قناة، تستهلك الصورة بدقة 3840 × 1080 نحو 99.7٪ من سعة الوصلة في هذا النموذج. عند 10 بت تتجاوز السعة. تحقّق من `data.fits`.

```sh
edidsmith edid budget --width 3840 --height 1080 --hz 120 --link usbc-2lane --bpc 8 --json
```

</details>

<details>
<summary>简体中文 · 计算 3D 眼镜所需的带宽</summary>

使用 `Full SBS` 模式的 3D 眼镜时，请按左右两幅画面的总宽度计算带宽。以 3840 × 1080、120 Hz 为例，每个颜色通道 8 位时，带宽占用率为 99.7%。改成 10 位就会超过此模型的上限。请查看 `data.fits`。

```sh
edidsmith edid budget --width 3840 --height 1080 --hz 120 --link usbc-2lane --bpc 8 --json
```

</details>

## EdidSmith for Mac

EdidSmith for Mac reads the EDID from a connected display or a saved file and lists the timings and limits it reports. Pick a resolution, refresh rate, color depth and connection to see whether the signal fits the cable. You can also preview a DisplayID patch. The app is free and never changes your display settings. Saving a patch takes the command-line tool and a Pro key.

[Download EdidSmith for Mac 0.2.3](https://github.com/raydeoliveira/edidsmith/releases/download/v0.2.3/EdidSmith-macOS-arm64.zip) (1.5 MB). It needs an Apple Silicon Mac with macOS 14 or later. The interface comes in English, Spanish, Brazilian Portuguese, French, Japanese, Simplified Chinese and Arabic. We've tested the app with sample EDIDs, not with a connected 3D display.

Homebrew users can run `brew install --cask raydeoliveira/tap/edidsmith-app` instead.

macOS blocks the first launch because the app is not notarized by Apple. If you downloaded the ZIP, check it before you extract it. The result should be `7622d7c8cb0a97077fc30af66dad2112bd449944a7a421081dcca42eaa12caa8`.

```sh
shasum -a 256 EdidSmith-macOS-arm64.zip
```

Open the app once, then choose **Open Anyway** under **System Settings → Privacy & Security**.

## What It Does / What It Does Not Do

| Capability | Status | Notes |
|---|---|---|
| EDID 1.3/1.4 base block (`0x00..0x7F`) | Supported | Established/Standard timings, DTDs, `0xFC` name, `0xFD` Range Limits (+255 offsets & CVT), `0xFE`/`0xFF`; byte 24 bits 4-3 count as colour encodings only for a digital EDID 1.4+ input |
| Multi-block CTA-861 (`0x02`) | Supported | Audio (`1`), SVD (`2`, VIC 1..219 + native bit 7), HDMI 1.4 VSDB with 3D fields, HF-VSDB (`C4-5D-D8`) and HF-SCDB (`0x79`, two reserved bytes) in the HDMI 2.1 layout (FRL, ALLM, QFT/FVA, QMS, VRR, DSC), Speaker (`4`), extended `0x00/0x05/0x06/0x0E/0x0F` |
| DisplayID 1.x and 2.0/2.1 (`0x70`) | Supported | Dual inner+outer checksums, `payloadLen <= 121`; 2.x blocks `0x20` (OUI as hex), `0x21` (gamma from byte 28), `0x22`, `0x23`, `0x25`, `0x27`, `0x28`, `0x2A` (Type X, 6 + revision bits 6-4 bytes per descriptor); 1.x Type I timings (`0x03`, 10 kHz clock), other 1.x blocks reported as not decoded |
| VESA CVT 1.2 RB v2 & Link-Budget Solver | Supported | V sync 8, V back porch 6, V front porch = V blank - 14; pixel clock rounded down to `10 kHz` (or `1 kHz` with `--khz1`), `1000/1001` NTSC, 15 HDMI/DP/USB-C link standards, 4:2:2 at 24 bpp on HDMI TMDS, DSC 1.2 8 bpp floor |
| Safe EDID & DisplayID Patcher | Supported | `full-sbs-1080p`, `full-sbs-1080p-120` (appends a CTA-861 block when the base block is full), `force-rgb444` (EDID 1.4+ digital inputs only), `hdmi-3d-framepack` (merged into an existing HDMI VSDB, CTA revision raised to 3), `inject-vrr`, `inject-displayid-t7`; `--out`/`--plist` refuse to overwrite the input without `--force` |
| Staged Display Override (confirm, then install) | Supported on macOS | Not on Linux (see [Linux](#linux-x86_64)). Writes `<target>.pending`, installs with `rename(2)` only after `y`; checks the plist's EDID bytes 8-11 and `DisplayVendorID`/`DisplayProductID` against the flags; `lstat` symlink guard; keeps the first snapshot with SHA-256 provenance; byte-for-byte readback |
| Built-in Quirk DB & Stdio MCP Server | Supported | 6-entry quirk DB, `--from-json -` composability, JSON-RPC 2.0 `mcp` (`2025-03-26`, batches; `probe_displays` returns the `probe --json` document) |
| Kernel extensions / SIP disabling | Not used | Zero kexts or DriverKit extensions; relies on standard macOS override plists |
| Automatic WindowServer reload | Not supported | Writing macOS `/Library/Displays/Contents/Resources/Overrides` requires `sudo` and display reconnect/reboot |

## Install & Uninstall

The Homebrew package installs the macOS build on Apple Silicon with macOS Sonoma (14) or later, and the Linux build on x86_64 Linux with glibc 2.35 or later. Inspect a bundled DisplayID fixture without connecting a display.

```sh
brew install raydeoliveira/tap/edidsmith
edidsmith edid inspect --fixture displayid21-5k-tiled --json
```

The release page provides the macOS and Linux archives, the MCP bundle and SHA-256 checksums. [Version 0.2.3 downloads](https://github.com/raydeoliveira/edidsmith/releases/tag/v0.2.3)

### Linux (x86_64)

The Linux build needs glibc 2.35 or later (Ubuntu 22.04+, Debian 12+) and libcurl 4. `probe` reads each connected connector's EDID from `/sys/class/drm` and exits `3` when none is connected; parsing, `edid patch`, the CVT solver, the quirk catalog and `mcp` work as on macOS.

```sh
sudo apt-get install -y libcurl4   # Debian and Ubuntu
curl -fLO https://github.com/raydeoliveira/edidsmith/releases/download/v0.2.3/edidsmith-0.2.3-linux-x86_64.tar.gz
curl -fLO https://github.com/raydeoliveira/edidsmith/releases/download/v0.2.3/SHA256SUMS.txt
sha256sum --ignore-missing -c SHA256SUMS.txt
tar -xzf edidsmith-0.2.3-linux-x86_64.tar.gz
sudo install -m 0755 edidsmith-0.2.3-linux-x86_64/edidsmith /usr/local/bin/edidsmith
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
# edidsmith 0.2.3 (commercial, arm64)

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

Start the stdio JSON-RPC 2.0 MCP server (`2025-03-26`):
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
| `2` | Usage, invalid EDID, patch exceeds bandwidth, non-TTY without `--yes`, plist/display identity mismatch, an override edidsmith did not install (without `--force`), or `UPSTREAM_ENVELOPE_FAILED` |
| `3` | External hardware or SPI symbol unavailable |
| `4` | Permission or symlink (`lstat`) denied |
| `5` | Pro license required or invalid |
| `130` | Interrupted (`SIGINT`/`SIGTERM`/`SIGHUP`/`SIGQUIT`); a staged override is deleted and the current one kept |

## License & Security

- Binaries: [COMMERCIAL_LICENSE.md](COMMERCIAL_LICENSE.md) (free core and Polar.sh Pro)
- This repository's documentation, packaging manifests, Dockerfile and skill files: [MIT License](LICENSE)
- Security policy: [SECURITY.md](SECURITY.md)
