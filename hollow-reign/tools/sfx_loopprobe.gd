extends SceneTree
## Dev (PT03 audio): plays one looping file alone so Godot's movie writer can record exactly what Godot plays at its
## seam (tools/sfx_loopcap.py measures it). Example, under the render lock:
##   VK_ICD_FILENAMES=/opt/lavapipe/lvp_icd.json xvfb-run -a -s "-screen 0 320x240x24" .tools/Godot_v4.6-stable_linux.x86_64 --path . \
##     --rendering-method mobile --resolution 64x64 --script res://tools/sfx_loopprobe.gd --write-movie /tmp/cap.avi -- \
##     --amb=res://assets/audio/music/hub.ogg --secs=8 --off=27.5969 --from=70.27
## --off is the stream's loop offset (Sfx.MUSIC_LOOP_FROM), --from where playback starts, --secs how long to record.
var frames := 0
var limit := 0
var p: AudioStreamPlayer
var from := 0.0
func _initialize() -> void:
	var path := ""
	var off := 0.0
	for a: String in OS.get_cmdline_user_args():
		if a.begins_with("--amb="): path = a.trim_prefix("--amb=")
		if a.begins_with("--secs="): limit = int(float(a.trim_prefix("--secs=")) * 60.0)
		if a.begins_with("--off="): off = float(a.trim_prefix("--off="))
		if a.begins_with("--from="): from = float(a.trim_prefix("--from="))
	var s: AudioStreamOggVorbis = load(path)
	s.loop = true
	s.loop_offset = off
	p = AudioStreamPlayer.new()
	p.stream = s
	root.add_child(p)
	print("len ", s.get_length(), " loop_offset ", s.loop_offset)
func _process(_d: float) -> bool:
	if frames == 0:
		p.play(from)
	frames += 1
	return frames >= limit
