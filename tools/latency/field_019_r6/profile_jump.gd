extends Node
## Measure the standalone compute kernels, never during a game replay.
## Timestamps include local queue submit+sync. These are not frame times.
const BATCH := 32
const PAIRS := 12
var rd: RenderingDevice
var out := ""

func _ready():
	for arg in OS.get_cmdline_user_args():
		if arg.begins_with("--out="):
			out = arg.trim_prefix("--out=")
	run.call_deferred()

func make_image(n: int, data: PackedByteArray = PackedByteArray()) -> RID:
	var f := RDTextureFormat.new()
	f.texture_type = RenderingDevice.TEXTURE_TYPE_3D
	f.format = RenderingDevice.DATA_FORMAT_R8G8B8A8_UINT
	f.width = n
	f.height = n
	f.depth = n
	f.usage_bits = RenderingDevice.TEXTURE_USAGE_STORAGE_BIT | RenderingDevice.TEXTURE_USAGE_CAN_COPY_FROM_BIT
	var arrays: Array[PackedByteArray] = []
	if not data.is_empty():
		arrays.append(data)
	return rd.texture_create(f, RDTextureView.new(), arrays)

func make_binding(slot: int, image: RID) -> RDUniform:
	var u := RDUniform.new()
	u.uniform_type = RenderingDevice.UNIFORM_TYPE_IMAGE
	u.binding = slot
	u.add_id(image)
	return u

func prepare(filename: String, phase: String, source: RID, dest: RID) -> Array:
	var shader := RDShaderSource.new()
	var text := FileAccess.get_file_as_string(out.path_join(filename))
	shader.source_compute = text.replace("#[compute]", "").replace("#VERSION_DEFINES", "#define " + phase)
	var spirv := rd.shader_compile_spirv_from_source(shader, false)
	if spirv.compile_error_compute != "":
		push_error(spirv.compile_error_compute)
		return []
	var id := rd.shader_create_from_spirv(spirv)
	var pipeline := rd.compute_pipeline_create(id)
	var bindings := rd.uniform_set_create([make_binding(1, source), make_binding(2, dest)], id, 0)
	return [bindings, pipeline, id]

func batch(kernel: Array, n: int, step: int, width: int) -> int:
	var pc := PackedInt32Array([0, 0, 0, n, 0, 0, 0, step, int(n == 64), 0, 0, 0]).to_byte_array()
	var cl := rd.compute_list_begin()
	rd.compute_list_bind_compute_pipeline(cl, kernel[1])
	rd.compute_list_bind_uniform_set(cl, kernel[0], 0)
	rd.compute_list_set_push_constant(cl, pc, pc.size())
	var groups := n / width
	for index in BATCH:
		rd.compute_list_dispatch(cl, groups, groups, groups)
		if index < BATCH - 1:
			rd.compute_list_add_barrier(cl)
	rd.compute_list_end()
	var start := Time.get_ticks_usec()
	rd.submit()
	rd.sync()
	return Time.get_ticks_usec() - start

func run():
	rd = RenderingServer.create_local_rendering_device()
	if not rd:
		get_tree().quit(4)
		return
	var rng := RandomNumberGenerator.new()
	rng.seed = 190316
	for n in [64, 128]:
		var data := PackedInt32Array()
		data.resize(n * n * n)
		for index in data.size():
			var pick := rng.randi()
			var scale := 2 if n == 64 else 1
			var x: int = (index % n) * scale
			var y: int = ((index / n) % n) * scale
			var z: int = (index / (n * n)) * scale
			if pick % 5 == 1:
				data[index] = x | (y << 8) | (z << 16) | (((pick >> 9) % 255 + 1) << 24)
		var src := make_image(n, data.to_byte_array())
		var dst := make_image(n)
		var steps := [32, 16, 8, 4, 2, 1] if n == 64 else [1]
		for step in steps:
			var mode := "MODE_JUMPFLOOD" if step >= 16 else "MODE_JUMPFLOOD_OPTIMIZED"
			var group := 4 if step >= 16 else 8
			var programs := [prepare("R5.glsl", mode, src, dst), prepare("R6.glsl", mode, src, dst)]
			if programs[0].is_empty() or programs[1].is_empty():
				get_tree().quit(5)
				return
			var ref := PackedByteArray()
			for k in 2:
				batch(programs[k], n, step, group)
				var result := rd.texture_get_data(dst, 0)
				if k == 0:
					ref = result
				elif result != ref or result.size() != n * n * n * 4 or ref.count(0) == ref.size():
					push_error("Unexpected kernel output")
					get_tree().quit(6)
					return
			for i in PAIRS:
				var times := [0, 0]
				for j in 2:
					var v := (j + i) % 2
					times[v] = batch(programs[v], n, step, group)
				print("PAIR ", n, " ", step, " ", i, " ", BATCH, " ", times[0], " ", times[1])
			for kernel in programs:
				for rid in kernel:
					rd.free_rid(rid)
		rd.free_rid(src)
		rd.free_rid(dst)
	rd.free()
	print("BENCH_END")
	get_tree().quit()
