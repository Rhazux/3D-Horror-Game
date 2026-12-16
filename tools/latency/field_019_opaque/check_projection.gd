extends Node
## External QA, independent of the four movement replays. Compare the two atlas
## projections in float32 for one million input rays, including the equator.
const COUNT := 1048576
const CODE := """#version 450
layout(local_size_x = 64) in;
layout(set=0, binding=0, std430) buffer Results {
    uint max_delta;
    uint changed;
    uint invalid;
    uint lanes;
} result;
uint mix_num(uint x) {
    x ^= x >> 16;
    x *= 0x7feb352du;
    x ^= x >> 15;
    x *= 0x846ca68bu;
    return x ^ (x >> 16);
}
float rand01(uint x) { return float(mix_num(x) >> 8u) / 16777216.0; }
vec2 original(vec3 pos, vec4 rect, vec2 flip) {
    rect.xy += pos.z >= 0.0 ? flip : vec2(0.0);
    pos.xy /= length(pos) + abs(pos.z);
    pos.xy = pos.xy * 0.5 + 0.5;
    return rect.xy + pos.xy * rect.zw;
}
vec2 trial(vec3 pos, vec4 rect, vec2 flip) {
    vec2 half_extent = rect.zw * 0.5;
    vec2 negative_centre = rect.xy + half_extent;
    vec2 positive_centre = negative_centre + flip;
    vec2 centre = pos.z >= 0.0 ? positive_centre : negative_centre;
    return centre + (pos.xy / (length(pos) + abs(pos.z))) * half_extent;
}
void main() {
    uint i = gl_GlobalInvocationID.x;
    uint stripe = mix_num(i + 417u);
    vec3 pos = vec3(rand01(i), rand01(i + 1u), rand01(i + 2u)) * 2.0 - 1.0;
    if ((i & 7u) == 0u) pos.z = 0.0;
    if ((i & 7u) == 1u) pos.z *= 1e-7;
    // Cover both tile adjacencies, including a row wrap.
    uint side = 4u << ((stripe >> 17u) % 4u);
    uint tile = stripe % (side * side - 1u);
    vec2 origin = vec2(tile % side, tile / side) / float(side);
    vec2 flip = (tile % side == side - 1u ? vec2(1.0 - float(side), 1.0) : vec2(1.0, 0.0)) / float(side);
    float texel = 1.0 / 4096.0;
    vec4 rect = vec4(origin + texel, vec2(1.0 / float(side) - 2.0 * texel));
    vec2 a = original(pos, rect, flip);
    vec2 b = trial(pos, rect, flip);
    vec2 diff = abs(a - b) * 4096.0;
    float error = max(diff.x, diff.y);
    if (any(isnan(diff)) || any(isinf(diff)) || any(lessThan(b,vec2(0.0))) || any(greaterThan(b,vec2(1.0)))) atomicAdd(result.invalid, 1u);
    if (error > 0.0) atomicAdd(result.changed, 1u);
    atomicMax(result.max_delta, floatBitsToUint(error));
    atomicAdd(result.lanes, 1u);
}
"""

func _ready():
	run.call_deferred()

func run():
	var device := RenderingServer.create_local_rendering_device()
	if not device:
		get_tree().quit(4)
		return
	var source := RDShaderSource.new()
	source.source_compute = CODE
	var bytes := device.shader_compile_spirv_from_source(source)
	if not bytes.compile_error_compute.is_empty():
		printerr(bytes.compile_error_compute)
		device.free()
		get_tree().quit(3)
		return
	var shader := device.shader_create_from_spirv(bytes)
	var pipeline := device.compute_pipeline_create(shader)
	var initial := PackedInt32Array([0,0,0,0]).to_byte_array()
	var buffer := device.storage_buffer_create(initial.size(),initial)
	var blob := RDUniform.new()
	blob.uniform_type = RenderingDevice.UNIFORM_TYPE_STORAGE_BUFFER
	blob.binding = 0
	blob.add_id(buffer)
	var bindings := device.uniform_set_create([blob],shader,0)
	var job := device.compute_list_begin()
	device.compute_list_bind_compute_pipeline(job,pipeline)
	device.compute_list_bind_uniform_set(job,bindings,0)
	device.compute_list_dispatch(job,COUNT >> 6,1,1)
	device.compute_list_end()
	device.submit()
	device.sync()
	var data := device.buffer_get_data(buffer)
	for id in [bindings,pipeline,shader,buffer]: device.free_rid(id)
	device.free()
	var delta := data.decode_float(0)
	var changed := data.decode_u32(4)
	var invalid := data.decode_u32(8)
	var count := data.decode_u32(12)
	print("PROJECTION_END rays ",count," changed ",changed," invalid ",invalid," max_texel_delta %.9f" % delta)
	if invalid != 0 or count != COUNT or delta >= .001:
		get_tree().quit(2)
		return
	await get_tree().process_frame
	get_node("/root/GameState").quit_game()
