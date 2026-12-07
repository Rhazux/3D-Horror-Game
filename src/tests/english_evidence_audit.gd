extends SceneTree
func _initialize() -> void:
    run.call_deferred()

func run() -> void:
    var g = load("res://scripts/cases/nc_generator.gd")
    var E = load("res://scripts/cases/evidence_text.gd")
    var B = load("res://scripts/cases/case_brief.gd")
    var F = load("res://scripts/cases/case_file.gd")
    var R = load("res://scripts/cases/result_text.gd")
    var fixture: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://tests/fixtures/nc_v1_codes.json"))
    var codes: Array = fixture.keys()
    codes.append_array("N222-AAAAB-A,N112-AAAAW-A,N122-AAAA4-A,N132-AAABF-A,N142-AAAA8-A,N212-AAAAX-A,N232-AAAA7-A,N242-AAAA4-A,N312-AAAAW-A,N322-AAABE-A,N332-AAAA4-A,N342-AAABD-A,N412-AAAAX-A,N422-AAABD-A,N432-AAAAW-A,N442-AAAA6-A".split(","))
    var untranslated := {}
    var count := 0
    var unchanged := 0
    for code: String in codes:
        var c: Dictionary = g.from_code(code)
        if c.is_empty() or not c.has("evidence"):
            continue
        var before := JSON.stringify(c, "", true)
        var v: Dictionary = B.view(c)
        var file = F.new(c)
        var result: Dictionary = R.view(file.grade(), c)
        if result.get("dims", []).size() != file.dims().size() or v.get("title", "") == c.title:
            untranslated[code + "/brief-or-report"] = "case projection incomplete"
        for e: Dictionary in c.evidence:
            var view: Dictionary = E.view(c,e)
            for column in ["front","title","back"]:
                var value: String = view[column]
                if value == e[column] and not value.is_empty() or value.contains("{") or value.begins_with("doc."):
                    var id: String = str(c.gen_version) + "/" + String(e.id) + "/" + column
                    untranslated[id] = value.left(110)
        if before == JSON.stringify(c, "", true) and (not fixture.has(code) or before.sha256_text() == fixture[code]):
            unchanged += 1
        count += 1
    print("CASE CONTENT AUDIT evaluated=",count," canonical unchanged=",unchanged," unresolved=",untranslated.size())
    for id: String in untranslated:
        print(id," ",untranslated[id])
    quit(0 if count == codes.size() and unchanged == codes.size() and untranslated.is_empty() else 1)
