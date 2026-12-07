extends SceneTree

func _initialize() -> void:
    run.call_deferred()

func run() -> void:
    var scene := ""
    var mounted := false
    var size_arg := ""
    for argument in OS.get_cmdline_user_args():
        if argument.begins_with("--qa-pack="):
            mounted = ProjectSettings.load_resource_pack(argument.trim_prefix("--qa-pack="), false)
        if argument.begins_with("--qa-size="):
            size_arg = argument.trim_prefix("--qa-size=")
        if argument.begins_with("--qa-scene="):
            scene = argument.trim_prefix("--qa-scene=")
    if not mounted or not scene.begins_with("res://tests/"):
        quit(2)
        return
    var packed := load(scene) as PackedScene
    if not packed:
        quit(3)
        return
    if not size_arg.is_empty():
        root.borderless = true
        root.size = Vector2i(int(size_arg.get_slice("x",0)), int(size_arg.get_slice("x",1)))
        await process_frame
        await process_frame
    start_sampling()
    var test := packed.instantiate()
    root.add_child(test)

var seen := {}
var sink: FileAccess
var pending := {}
func start_sampling() -> void:
    for arg in OS.get_cmdline_user_args():
        if arg.begins_with("--sample-path="):
            sink = FileAccess.open(arg.trim_prefix("--sample-path="), FileAccess.WRITE)
    if sink:
        node_added.connect(watch)
        process_frame.connect(sample_frame)

func watch(node: Node) -> void:
    if node is Label or node is Button or node is RichTextLabel or node is LineEdit or node is TextEdit or node is Label3D:
        pending[node.get_instance_id()] = weakref(node)
        if node is CanvasItem:
            node.draw.connect(record.bind(node))

func record(node: Node) -> void:
    if not node.is_visible_in_tree():
        return
    var texts := [str(node.text)]
    if node is LineEdit or node is TextEdit: texts.append(node.placeholder_text)
    if node is OptionButton:
        for i in node.item_count: texts.append(node.get_item_text(i))
    for value: String in texts:
        if not value.is_empty() and not seen.has(value):
            seen[value] = true
            sink.store_line(JSON.stringify([node.get_class(),value]))

func sample_frame() -> void:
    for id in pending.keys():
        var node: Node = pending[id].get_ref()
        if is_instance_valid(node): record(node)
        else: pending.erase(id)
    sink.flush()
