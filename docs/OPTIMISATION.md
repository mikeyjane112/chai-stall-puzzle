# Optimisation — Chai Stall Puzzle

Target device: sub-$150 Android phone, MediaTek Helio G-series,
2–3 GB RAM, 720p screen. Target: **download <30 MB, 60 fps,
no crash, playable offline, battery-friendly.**

## What changed (6 Dec 2026) and why

| Change | Where | Why |
|---|---|---|
| `textures/vram_compression/import_etc2_astc=true` | `project.godot` → `[rendering]` | **Required for Android export** — Godot refuses to export to Android without it. Also the main size win: textures are stored compressed in GPU memory (ETC2/ASTC) instead of raw, so a 2 GB RAM phone does not run out of memory on the tile art. |
| `anti_aliasing/quality/msaa_2d=0` | `project.godot` → `[rendering]` | No MSAA on a flat 2D puzzle. It burns GPU time on Helio phones and buys almost nothing on crisp tile art. |
| `textures/default_texture_filter=1` (Linear) | `project.godot` → `[rendering]` | Scaled tiles stay smooth. No anisotropic filtering (that is the expensive one). |
| `window/size/stretch/mode="canvas_items"`, `stretch/aspect="expand"` | `project.godot` → `[display]` | One 720×1280 design size, but phones are tall, short and notched. `expand` fills the screen instead of black bars. Test on a tall phone and a short phone. |
| `window/energy_saving/keep_screen_on=true` | `project.godot` → `[display]` | Screen must not sleep in the middle of a puzzle. |
| `input_devices/pointing/emulate_touch_from_mouse=true`, `emulate_mouse_from_touch=true` | `project.godot` → `[input_devices]` | Test drag with a mouse on desktop; touch works the same on a phone. Zero cost on device. |
| Android export preset | `export_presets.cfg` | One preset, `Android`. Gradle build ON (needed for AAB), arm64-v8a only, min SDK 24, target SDK 36 (see `app.md` — check the current Play requirement on the day you upload, Google moves this date). No extra permissions except Internet / network state. |
| Physics ticks left at 60 | `project.godot` → `[physics]` | Deliberately **not** lowered. This puzzle has almost no physics bodies, so 60 ticks costs nothing here, and lowering it would make drag feel laggy. |

## What was NOT changed, and why

- **No art was resized or re-compressed yet** — the skeleton has no
  real art, only placeholders. When art lands: keep every texture
  ≤1024×1024, use `.webp` or compressed PNG for 2D sprites, and
  never ship a 4K texture in a 2D puzzle.
- **No audio compression yet** — same reason, no real audio yet.
  When it lands: OGG Vorbis, mono, 44.1 kHz, short loops. No WAV
  files in the APK.
- **No ads / IAP plugins** — they add MBs and native libraries.
  Add them only after the retention gate passes (D1 ≥ 30%).
- **Jolt / Terrain3D / Voxel / Recast: not used** — see
  `docs/THIRD_PARTY_REPOS.md`. They are 3D tools; adding them to
  a 2D puzzle would only add size.

## Size budget (aim for this, measure every export)

| Item | Budget |
|---|---|
| Total download (AAB, Play) | **<30 MB** |
| Godot engine + scripts (base) | ~15–18 MB (arm64 only — this is why armeabi-v7a is OFF) |
| Art + audio + data | <10 MB — if it is bigger, compress art first |
| Install size on phone | <100 MB |

If the AAB is over 30 MB, check in this order: 1) did both
architectures get exported by mistake? 2) is there a big
uncompressed texture / audio file? 3) is a plugin bundled?

## What to test on a low-end phone (do not trust desktop fps)

1. **Install the debug APK** (see `app.md`) on a sub-₹10,000
   Helio phone with 2–3 GB RAM. Not a flagship, not an emulator.
2. **fps:** play 5 minutes, drag pieces fast, clear rows.
   Target 60 fps, accept 30 fps minimum with no stutter.
   In Godot: `Debug > Visible Performance` / the FPS counter,
   or check on-device with Android's GPU profiling.
3. **RAM:** in Android Settings → Developer options → Memory,
   or `adb shell dumpsys meminfo`. Target <150 MB while playing.
   If it climbs every minute, something is leaking (new nodes
   created every clear and never freed — check `grid.gd`).
4. **Install size:** Settings → Apps → Chai Stall Puzzle.
   Compare with the <30 MB download target.
5. **Battery / heat:** 15 minutes of play should not make the
   phone hot. If it does, fps is probably uncapped or something
   is redrawing every frame — check for `_process()` work that
   should only run on input.
6. **Crash / ANR:** force-close, rotate the phone, press Home
   and come back, lock and unlock. No crash, no freeze, no
   "app isn't responding". Check Play Console → Android Vitals
   after an internal test (see `app.md`).
7. **Offline:** turn on aeroplane mode. The game must play
   fully — no network call on start-up, no loading spinner
   waiting for the internet.

## Not verified here

Godot is **not installed on this workspace VM**, so none of the
above was tested in the editor, and no APK/AAB was built here.
`export_presets.cfg` was written from the Godot 4 preset format
and the Play requirements checked on 6 Dec 2026 (target API 36,
16 KB page-size support needs Godot 4.5+ — use 4.6/4.7 stable,
see `app.md`). Open the project in Godot first: the editor
will validate the preset and tell you if a key is wrong for
your exact Godot version. Fix it there, do not guess.
