extends Node
## External Windows test driver. Run against copies of the renderer sources.
const N := 64
var device: RenderingDevice
var out: String
var failed := false
var total := 0

func _ready():
	for arg in OS.get_cmdline_user_args():
		if arg.begins_with("--out="): out = arg.trim_prefix("--out=")
	run.call_deferred()

func texture(format_id: int, data: PackedByteArray = PackedByteArray()) -> RID:
	var f := RDTextureFormat.new()
	f.texture_type = RenderingDevice.TEXTURE_TYPE_3D
	f.format = format_id
	f.width = N
	f.height = N
	f.depth = N
	f.usage_bits = RenderingDevice.TEXTURE_USAGE_STORAGE_BIT | RenderingDevice.TEXTURE_USAGE_CAN_COPY_FROM_BIT | RenderingDevice.TEXTURE_USAGE_CAN_COPY_TO_BIT
	var arrays: Array[PackedByteArray] = []
	if not data.is_empty(): arrays.append(data)
	return device.texture_create(f, RDTextureView.new(), arrays)

func binding(slot: int, ids: Array) -> RDUniform:
	var u := RDUniform.new()
	u.uniform_type = RenderingDevice.UNIFORM_TYPE_IMAGE
	u.binding = slot
	for id in ids: u.add_id(id)
	return u

func run_shader(shader_path: String, phase: String, data: PackedByteArray, shift: int, offset: int, half_grid: bool) -> PackedByteArray:
	var occ := phase == "MODE_OCCLUSION"
	var shader := RDShaderSource.new()
	var text := FileAccess.get_file_as_string(out.path_join(shader_path))
	shader.source_compute = text.replace("#[compute]","").replace("#VERSION_DEFINES","#define "+phase+"\n#define OCCLUSION_SIZE 8")
	var compiled := device.shader_compile_spirv_from_source(shader, false)
	if compiled.compile_error_compute != "":
		push_error(compiled.compile_error_compute)
		failed = true
		return PackedByteArray()
	var id := device.shader_create_from_spirv(compiled)
	var pipeline := device.compute_pipeline_create(id)
	var src := texture(RenderingDevice.DATA_FORMAT_R32_UINT if occ else RenderingDevice.DATA_FORMAT_R8G8B8A8_UINT, data)
	var dest: Array[RID] = []
	for i in (8 if occ else 1):
		dest.append(texture(RenderingDevice.DATA_FORMAT_R8_UNORM if occ else RenderingDevice.DATA_FORMAT_R8G8B8A8_UINT))
		device.texture_clear(dest.back(), Color(0,0,0,0), 0,1,0,1)
	var albedo := RID()
	var uniforms: Array[RDUniform] = [binding(2,dest)]
	if occ:
		albedo = texture(RenderingDevice.DATA_FORMAT_R16_UINT)
		uniforms.append(binding(1,[albedo]))
		uniforms.append(binding(3,[src]))
	else:
		uniforms.append(binding(1,[src]))
	var bindings := device.uniform_set_create(uniforms,id,0)
	if not bindings.is_valid():
		failed = true
		return PackedByteArray()
	var pc := PackedInt32Array([0,0,0,N,offset&1,(offset>>1)&1,(offset>>2)&1,shift,int(half_grid),0,0,0]).to_byte_array()
	var cl := device.compute_list_begin()
	device.compute_list_bind_compute_pipeline(cl,pipeline)
	device.compute_list_bind_uniform_set(cl,bindings,0)
	device.compute_list_set_push_constant(cl,pc,pc.size())
	var groups := (N/16+1) if occ else (N/8 if phase.ends_with("_OPTIMIZED") else N/4)
	device.compute_list_dispatch(cl,groups,groups,groups)
	device.compute_list_end()
	device.submit()
	device.sync()
	var raw := device.texture_get_data(dest[0],0)
	device.free_rid(bindings)
	device.free_rid(pipeline)
	device.free_rid(id)
	device.free_rid(src)
	if occ: device.free_rid(albedo)
	for d in dest: device.free_rid(d)
	return raw

func run():
	device = RenderingServer.create_local_rendering_device()
	if not device:
		get_tree().quit(4)
		return
	var rng := RandomNumberGenerator.new()
	rng.seed = 190316
	var volume := PackedInt32Array()
	volume.resize(N*N*N)
	for family in 6:
		var occ := family < 2
		for i in volume.size():
			var pick := rng.randi()
			if occ:
				volume[i] = (pick & 63) if ((pick >> 8) % (17 if family==0 else 3)) == 1 else 0
			else:
				var pos := i if family==2 else (pick % volume.size())
				var x := 2*(pos%N)
				var y := 2*((pos/N)%N)
				var z := 2*(pos/(N*N))
				volume[i] = (x | (y<<8) | (z<<16) | (((pick>>9)%255+1)<<24)) if pick%5==1 else 0
		var steps := [0,1,2,3,4,5,6,7] if occ else ([32,16] if family<4 else [8,4,2,1])
		for test in steps:
			var mode := "MODE_OCCLUSION" if occ else ("MODE_JUMPFLOOD" if family<4 else "MODE_JUMPFLOOD_OPTIMIZED")
			var ref := run_shader("R5.glsl",mode,volume.to_byte_array(),test,test,family!=5)
			var opt := run_shader("R6.glsl",mode,volume.to_byte_array(),test,test,family!=5)
			if failed or ref.size()!=N*N*N*(1 if occ else 4) or ref.size()!=opt.size() or ref.count(0)==ref.size():
				get_tree().quit(3)
				return
			var diff := 0
			var packed_diff := 0
			if ref != opt:
				for i in ref.size():
					if ref[i]!=opt[i]:
						diff+=1
						if not occ or (int(ref[i])/17)!=(int(opt[i])/17): packed_diff+=1
			total+=diff
			print("CHECK ",family," ",test," ",ref.size()," raw ",diff," packed ",packed_diff)
	device.free()
	print("VOLUME_END ",total)
	get_tree().quit(0 if total==0 else 2)
