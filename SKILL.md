---
name: edidsmith
description: >-
  Clean-room EDID 1.3/1.4, CTA-861, and DisplayID 1.x/2.x parser, VESA CVT 1.2 RB v2 link-budget
  solver, and staged display override CLI and MCP server. Use when
  inspecting display EDID/DisplayID capabilities, solving HDMI/DP/USB-C link bandwidths,
  patching Full-SBS 3840x1080 / RGB 4:4:4 / HDMI 3D / VRR / DisplayID Type VII overrides,
  or looking up display quirks.
---

# Skill: EdidSmith (`edidsmith`)

## Install & Discover

The v0.2.1 CLI and MCP bundle run on Apple Silicon with macOS 14+ (~1.1 MB) and on x86_64 Linux with glibc 2.35+ and libcurl 4 (~60 MB; `probe` reads `/sys/class/drm`, and `edid inspect`, `edid budget`, `edid patch`, `quirks`, `license`, and `mcp` run natively while `edid apply`/`restore` write macOS override plists only). [Release downloads](https://github.com/raydeoliveira/edidsmith/releases/tag/v0.2.1)

```bash
brew install raydeoliveira/tap/edidsmith
edidsmith --describe
```

## Safe Display & EDID Workflow
1. Probe attached external displays (or pass `--sim` / `--fixture <name>` without hardware):
   ```bash
   edidsmith probe --json
   edidsmith probe --fixture xreal-ar-glasses --json
   ```
2. Inspect EDID 1.3/1.4, CTA-861, and DisplayID 1.x/2.x blocks:
   ```bash
   edidsmith edid inspect --fixture displayid21-5k-tiled --json
   ```
3. Check VESA CVT 1.2 RB v2 timing and link bandwidth fit before patching (`--width` and `--height` are required; `--hz` defaults to 60):
   ```bash
   edidsmith edid budget --width 3840 --height 1080 --hz 60 --bpc 8 --chroma 444 --link usbc-2lane --json
   ```
4. Look up known display quirks offline:
   ```bash
   edidsmith quirks --vendor 3a4c --product 0574 --json
   ```
5. Dry-run EDID patch before writing files:
   ```bash
   edidsmith edid patch --fixture xreal-ar-glasses --preset full-sbs-1080p --dry-run --json
   ```
6. Apply: the override is staged as `<target>.pending` and installed only after `y` + Enter within `--confirm-timeout` seconds (or `--yes`); a timeout, any other answer, a hang-up or Ctrl-C deletes the staged file and keeps the current override. The plist's EDID and IDs must match the flags:
   ```bash
   edidsmith edid apply override.plist --display-vendor 3a4c --display-product 0574 --confirm-timeout 15 --json
   ```
7. Restore the override edidsmith replaced, or remove the one it installed (free, no license; refuses an override edidsmith did not install unless `--force`):
   ```bash
   edidsmith edid restore --display-vendor 3a4c --display-product 0574 --json
   ```

## UNIX Composability (`--from-json -`)
Chain canonical sub-objects (`display_identity`, `solved_mode`, `target_surface`, `optical_profile`) across Spatial Wedge tools. Explicit CLI flags override piped JSON fields, and upstream `ok: false` envelopes fail closed (`exit 2`, `UPSTREAM_ENVELOPE_FAILED`):
```bash
edidsmith edid patch --fixture xreal-ar-glasses --preset full-sbs-1080p --dry-run --json \
  | edidsmith edid budget --from-json - --link hdmi21-frl3 --json
```

## Native MCP Mode
Run `edidsmith mcp` over stdio (JSON-RPC 2.0, `protocolVersion: "2024-11-05"`) to expose `probe_displays` (the same document as `probe --json`), `inspect_edid`, `solve_link_budget`, `patch_edid` (`dry_run: true` default), and `lookup_display_quirk`. Batches (JSON arrays) get one array reply.

The development source checkout also exposes `compare_edid`. Pass raw EDID bytes as `direct_base64` and `through_base64`, plus integer `vic`. Optional `pq: true` checks the static HDR EOTF and `dynamic_hdr` accepts `"hdr10-plus"` or `"dolby-vision"`. Read each capture's status and evidence before attributing a playback issue to a changed advertisement. Use `tools/list` to check availability in an installed build.

## Exit Codes
- `0` ok | `1` runtime failure, unconfirmed apply (nothing installed), or stdout closed | `2` usage/validation/bandwidth/upstream-failed/identity mismatch | `3` hardware unavailable | `4` permission/symlink/debugfs denied | `5` Pro license required (`edidsmith license activate --key <KEY>`) | `130` interrupted (`SIGINT`/`SIGTERM`/`SIGHUP`/`SIGQUIT`); the staged override is deleted, the current one kept
