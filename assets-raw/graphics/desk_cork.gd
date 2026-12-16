extends SceneTree
## The 1.6 m × .9 m dispatch card, one pixel per mm. No bitmap inputs.
## Offline tool. Run Godot --headless --script desk_cork.gd -- --dest=...
const W:=1600
const H:=900

func noise(seed_id:int,freq:float,cellular:=false) -> FastNoiseLite:
	var n:=FastNoiseLite.new()
	n.seed=seed_id
	n.frequency=freq
	n.fractal_octaves=3
	n.fractal_gain=.47
	if cellular:
		n.noise_type=FastNoiseLite.TYPE_CELLULAR
		n.fractal_type=FastNoiseLite.FRACTAL_NONE
		n.cellular_jitter=.94
		n.cellular_return_type=FastNoiseLite.RETURN_CELL_VALUE
		n.cellular_distance_function=FastNoiseLite.DISTANCE_EUCLIDEAN
	else:
		n.noise_type=FastNoiseLite.TYPE_SIMPLEX_SMOOTH
	return n

func _init() -> void:
	var dest:=""
	for arg in OS.get_cmdline_user_args():
		if arg.begins_with("--dest="):dest=arg.trim_prefix("--dest=")
	if dest.is_empty():
		quit(2)
		return
	var random:=RandomNumberGenerator.new()
	random.seed=104319
	var press:=noise(769,.005)
	var warp:=noise(431,.197)
	var granules:=noise(36,.31,true)
	var flakes:=noise(92,.21,true)
	var pores:=noise(971,.55,true)
	var field:=Image.create(W,H,false,Image.FORMAT_RGB8)
	var last:=PackedFloat32Array()
	last.resize(W)
	for y in H:
		var low:=0.
		for x in W:
			var u:=x+warp.get_noise_2d(x,y)*1.6
			var v:=y+warp.get_noise_2d(x+122,y-400)*1.46
			var cork:=granules.get_noise_2d(u*.82,v)
			var shred:=flakes.get_noise_2d(u+.31*v,.94*v)
			var hole:=pores.get_noise_2d(u*.6,v)
			var grain:=random.randf_range(-6.,6.)
			var relief:=.75*cork+.25*shred-minf(1.,maxf(0.,(.95-hole)*-34.))
			var shadow:=(relief-.48*low-.52*last[x])*6.
			last[x]=relief
			low=relief
			var tone:=17.*cork+12.*shred+6.*hole+11.*press.get_noise_2d(x,y)+grain+shadow
			if hole>.955:tone-=35.
			if hole<-.973:tone+=16.
			field.set_pixel(x,y,Color8(clampi(roundi(174.+tone),38,239),clampi(roundi(117.+.92*tone),22,216),clampi(roundi(76.+.75*tone+shred*4.),12,194)))
	# Dark punctures where pins once held paper. A light lip below each dent.
	for i in 168:
		var x:=random.randi_range(0,W-2)
		var y:=random.randi_range(0,H-2)
		field.set_pixel(x,y,field.get_pixel(x,y).darkened(.51))
		field.set_pixel(x,y+1,field.get_pixel(x,y+1).lightened(.14))
	var result:=field.save_webp(dest.path_join("pressed_cork.webp"),true,.959)
	print("CCU / pressed cork / ",field.get_size()," / ",error_string(result))
	quit(result)
