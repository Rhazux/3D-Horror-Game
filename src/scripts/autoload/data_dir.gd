class_name DataDir
extends RefCounted
## Kam hra ukládá data (nastavení, rozehraný spis, archiv, historie spisů, kariéra, měření).
## Výchozí je běžná složka hry (user://, na Windows %APPDATA%\Odlozene-spisy\).
## Pro testy a slepý test jde spustit s odděleným profilem, který nesáhne na hráčova data:
##   Odlozene-spisy.exe -- --profil=test        → user://profily/test/
##   Odlozene-spisy.exe -- --data-dir=C:\cesta  → přesně tahle složka

static var root := _detect()


static func _detect() -> String:
	for a in OS.get_cmdline_user_args():
		if a.begins_with("--data-dir="):
			return _ensure(a.substr(11).replace("\\\\", "/").trim_suffix("/") + "/")
		if a.begins_with("--profil="):
			return _ensure("user://profily/%s/" % a.substr(9).validate_filename())
	if "--district-benchmark" in OS.get_cmdline_user_args():
		return _ensure("user://profily/district-benchmark/")
	return "user://"


static func _ensure(dir: String) -> String:
	var abs := ProjectSettings.globalize_path(dir) if dir.begins_with("user://") else dir
	DirAccess.make_dir_recursive_absolute(abs)
	return dir


static func p(name: String) -> String:
	return root + name


static func is_default() -> bool:
	return root == "user://"


## Skutečná cesta na disku (pro výpis v menu a v testech).
static func absolute() -> String:
	return ProjectSettings.globalize_path(root) if root.begins_with("user://") else root
