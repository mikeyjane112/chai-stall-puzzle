class_name StallEffects
extends Node2D
## Juice placeholder — deliberately NOT Effekseer (yet).
##
## v1 effects are Godot's built-in GPUParticles2D: a steam puff
## on a clear, a sparkle on an order complete. That is enough,
## costs no native plugin and adds no megabytes.
##
## Effekseer (effekseer/EffekseerForGodot4, Godot 4.3+) is the
## only reel repo that can work in 2D — add it only if built-in
## particles prove insufficient. When / if that happens, this
## is the file that changes: swap the GPUParticles2D nodes for
## EffekseerEmitter2D nodes and keep the same play_steam() /
## play_sparkle() API so main.gd does not change.
## See docs/THIRD_PARTY_REPOS.md, section 3.

func play_steam(at_position: Vector2) -> void:
	# TODO: add a GPUParticles2D child (steam texture, 12 particles,
	# 0.6 s lifetime) and emit it here. Placeholder prints so the
	# call sites in main.gd can be wired and tested now.
	print("steam at ", at_position)


func play_sparkle(at_position: Vector2) -> void:
	# TODO: same as play_steam, gold sparkle texture, 20 particles.
	print("sparkle at ", at_position)
