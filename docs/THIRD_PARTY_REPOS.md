# The 5 repos from the Instagram reel — verified

Source reel: Nick Saraev (@nick_saraev), "Comment GAME and I'll send
these 10 GitHub repos for AAA-style games". The 5 repos he named are
all real. They are also **all 3D tools**. That matters more than the
hype: a 2D tile puzzle does not need a AAA 3D physics engine, a
65 km terrain system, or a voxel world.

Verified 6 Dec 2026 by web search against the official repos.
Licences and Godot versions are as stated on the repos / Godot docs
on that date — re-check the release notes before adding any of them.

## 1. Jolt Physics

- **URL:** https://github.com/jrouwe/JoltPhysics
- **What:** C++ multi-core rigid-body physics + collision library,
  MIT licence. Written by Jorrit Rouwe (ex-Guerrilla Games).
  Used in **Horizon Forbidden West** and **Death Stranding 2** —
  that part of the reel is true.
- **Godot:** Jolt was an experimental option in Godot 4.4 and is
  **built into Godot as the default 3D physics engine for new
  projects from Godot 4.6** (Godot 4.6 release notes). The old
  standalone extension (`godot-jolt/godot-jolt`) is now in
  maintenance mode. You do **not** clone `jrouwe/JoltPhysics` into
  a Godot project — you just pick "Jolt Physics" in
  Project Settings → Physics → 3D.
- **In Chai Stall Puzzle (2D)? No.** Godot's 2D physics engine is
  always Godot Physics; Jolt is 3D-only. A tile puzzle has no
  rigid bodies, no collisions, no ragdolls.
- **Where it fits:** Auto Rickshaw Rush (3D) — rickshaw driving,
  traffic collisions, crash tumbles. See
  `../auto-rickshaw-rush/README.md`.

## 2. Terrain3D

- **URL:** https://github.com/TokisanGames/Terrain3D
- **What:** High-performance, editable terrain system for Godot 4,
  written in C++ as a GDExtension, MIT licence. Terrains from
  64×64 m up to 65.5×65.5 km, sculpting, painting, trees/grass.
- **Godot:** Godot 4 only. v1.1.0 supports **Godot 4.5–4.8+**;
  v1.0.2 supports 4.4–4.7; v1.0.0 is for 4.3. Install from
  AssetLib inside Godot or from the release zip — do not just
  clone `main` and hope the version matches.
- **In Chai Stall Puzzle (2D)? No.** A 2D grid has no terrain,
  heightmap, mountains or foliage.
- **Where it fits:** Auto Rickshaw Rush (3D) — the Mumbai street
  landscape, if the runner is built in 3D. Even there, weigh it:
  a runner needs a long corridor, not 65 km of open terrain.

## 3. Effekseer

- **URLs:**
  - Editor / core library: https://github.com/effekseer/Effekseer
  - Godot 4 plugin: https://github.com/effekseer/EffekseerForGodot4
- **What:** Particle-effect editor (fire, explosions, magic,
  steam, sparkles) + runtimes for Unity / Unreal / Godot / WebGL.
  MIT licence. Current tool v1.80.8 (Oct 2026). The main repo is
  the *editor* — to play effects in a game you need the runtime
  for your engine, which for Godot is `EffekseerForGodot4`.
- **Godot:** Plugin needs **Godot 4.3+** (1.70e.6+); 1.70e.10
  needs 4.4+; 1.80.2 needs **Godot 4.6+**. It supports **both 2D
  (`EffekseerEmitter2D`) and 3D** — the only one of the five that
  can touch a 2D game at all.
- **In Chai Stall Puzzle (2D)? Not in v1.** It *could* do the
  steam puff on a clear and the sparkle on an order complete.
  But Godot's built-in `GPUParticles2D` does that with no native
  plugin, no extra build step and no extra megabytes — and the
  research target is <30 MB on low-end Android. Add Effekseer
  only if built-in particles prove insufficient. The hook is
  `scripts/effects.gd`.
- **Where it fits:** Auto Rickshaw Rush — near-miss sparks,
  crash explosions, dust, monsoon rain. That is the reel's
  "explosions / magic / combat effects" use case, for real.

## 4. Voxel Tools for Godot

- **URL:** https://github.com/Zylann/godot_voxel
- **What:** C++ module/extension for volumetric (voxel) 3D
  terrain in Godot 4, MIT licence. Real-time editable terrain
  with overhangs, caves and tunnels — the Minecraft / No Man's
  Sky style of world, not a heightmap.
- **Godot:** Godot 4. Module edition = custom Godot build
  (prebuilt `Godot 4.4.1 + Voxel Tools 1.4.1` releases exist).
  GDExtension edition works with official Godot builds on
  **4.4.1+**, but the docs say it is more recent and less tested.
  Godot 3 branch is no longer maintained.
- **In Chai Stall Puzzle (2D)? No.** Nothing here is a voxel,
  a cave or a destructible world.
- **Where it fits:** Almost nowhere in either game yet. Only if
  Auto Rickshaw Rush ever adds destructible obstacles / tunnels
  you can smash through — and that is a deliberate scope decision,
  not a default. Note it, don't install it.

## 5. Recast Navigation

- **URL:** https://github.com/recastnavigation/recastnavigation
- **What:** Industry-standard C++ navmesh toolset, zlib licence.
  `Recast/` builds the navmesh from level geometry,
  `Detour/` does runtime pathfinding, `DetourCrowd/` does crowd
  simulation. Used across the industry; Unreal's navmesh is
  built on it.
- **Godot:** **You do not add this repo to a Godot project.**
  Godot 4 already bakes navmeshes with Recast internally:
  `NavigationRegion3D` + `NavigationMesh` + `NavigationAgent3D`
  + `NavigationServer3D` are the Godot-native way in. Cloning
  the C++ repo yourself would be re-implementing what the
  engine already ships.
- **In Chai Stall Puzzle (2D)? No.** Nothing moves, nothing
  pathfinds. No NPCs, no crowds.
- **Where it fits:** Auto Rickshaw Rush (3D) — traffic cars and
  pedestrians finding their way around the street, and crowd
  avoidance, via Godot's built-in navigation (Recast underneath).
  The 2D equivalent, if ever needed, is `AStarGrid2D` — also
  built in, also no repo needed.

## Summary table

| Repo | Licence | Godot | 2D puzzle | 3D runner |
|---|---|---|---|---|
| Jolt Physics | MIT | Built into 4.6+ (3D) | No — 3D-only | Yes — vehicle / collisions |
| Terrain3D | MIT | 4.4–4.8+ (by version) | No — no terrain | Maybe — street landscape |
| Effekseer (+ Godot 4 plugin) | MIT | 4.3+ (plugin) | Later, maybe — built-in particles first | Yes — near-miss / crash FX |
| Voxel Tools | MIT | 4.4.1+ (GDExtension) | No | Only if destructible obstacles |
| Recast Navigation | zlib | Built into Godot 4 navmesh | No — nothing pathfinds | Yes, via built-in NavigationServer3D |

## The reel's claim, checked

"Claude Code can now build AAA-style games if you give it these
10 GitHub repos" is marketing, not engineering. These repos are
real tools, and they are good at what they do — but dropping them
into a project does not make a game AAA, and using all five in a
2D puzzle would make the game *worse* (bigger, slower, harder to
build on low-end phones). Pick the tool that fits the game you are
actually making. For Chai Stall Puzzle, that tool is Godot's
built-in 2D stack. For Auto Rickshaw Rush, four of the five earn
their place.
