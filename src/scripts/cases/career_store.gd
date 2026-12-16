extends RefCounted
## Existing R5 files remain readable. Preserve their top-level shapes. A new
## generation carries a digest of the parsed data, excluding the stamp itself.
## The archive is also the durable queue of unclaimed career awards.

const STAMP := "_ledger_stamp"
const FORMAT := 2
static var last_error := ""
static var _writer := ""
static var _blocked := false


## Godot 4.7.2 on Windows tracks only child PIDs in is_process_running().
## Its ordinary open file handles share reads and writes but refuse DELETE.
## Publish our own empty lease BEFORE checking competitors. If launches
## race, one or both can decline, but they cannot both acquire the writer.
## Even after a forced stop, Windows releases the handle. Only empty marker
## files in our own lease directory are candidates for reclamation.
static var _lease: FileAccess


static func lock_writer() -> bool:
	if _lease:
		return true
	var root := DataDir.absolute().path_join("writer_leases")
	var own := str(OS.get_process_id()) + ".lease"
	var marker := root.path_join(own)
	_blocked = true
	last_error = "Cannot open the profile folder for writing. Check access and disk space."
	if DirAccess.make_dir_recursive_absolute(root) != OK:
		return false
	if FileAccess.file_exists(marker):
		var old := FileAccess.open(marker,FileAccess.READ)
		if not old or old.get_length() != 0:
			return false
		old.close()
	_lease = FileAccess.open(marker,FileAccess.WRITE_READ)
	if not _lease:
		return false
	_writer = marker
	var entries := DirAccess.get_files_at(root)
	var ok := entries.has(own)
	for name in entries:
		if name == own or not name.ends_with(".lease"):
			continue
		var token := name.trim_suffix(".lease")
		if not token.is_valid_int() or int(token) <= 0:
			continue
		var other := root.path_join(name)
		# On other platforms file unlink does not imply exclusivity.
		# Prefer a conservative refusal to concurrent writes.
		if OS.get_name() == "Windows":
			var check := FileAccess.open(other,FileAccess.READ)
			if check and check.get_length() == 0:
				check.close()
				if DirAccess.remove_absolute(other) == OK or not FileAccess.file_exists(other):
					continue
		ok = false
		break
	if not ok:
		release_writer()
		last_error = "This profile is in use. Close the other copy of Shelved Files before continuing."
		return false
	_blocked = false
	last_error = ""
	return true


static func release_writer() -> void:
	if _lease:
		_lease.close()
		_lease = null
		DirAccess.remove_absolute(_writer)
		_writer = ""


static func _bad(message: String) -> bool:
	last_error = message
	return false


static func _fetch(path: String, archive: bool, validate: Callable) -> Dictionary:
	if DirAccess.dir_exists_absolute(path):
		return {"state":"unavailable"}
	if not FileAccess.file_exists(path):
		return {"state":"missing"}
	var f := FileAccess.open(path, FileAccess.READ)
	if not f:
		return {"state":"unavailable"}
	var text := f.get_as_text()
	f.close()
	var parser := JSON.new()
	if text.is_empty() or parser.parse(text) != OK:
		return {"state":"damaged"}
	var data: Variant = parser.data
	if (archive and not data is Array) or (not archive and not data is Dictionary):
		return {"state":"damaged"}
	if archive and data.size() > 0 and not data[0] is Dictionary:
		return {"state":"damaged"}
	var first: Dictionary = ({} if data.is_empty() else data[0]) if archive else data
	var revision := 0
	if first.has(STAMP):
		var meta: Variant = first[STAMP]
		first.erase(STAMP)
		if not meta is Dictionary or not _whole(meta.get("format")) or not _whole(meta.get("revision")):
			return {"state":"damaged"}
		if int(meta.format) > FORMAT:
			return {"state":"future"}
		revision = int(meta.revision)
		if int(meta.format) != FORMAT or revision < 1 or meta.get("sha256") != JSON.stringify(data, "", true, true).sha256_text():
			return {"state":"damaged"}
	elif not archive and first.has("account_version"):
		return {"state":"future" if _whole(first.account_version) and int(first.account_version) > FORMAT else "damaged"}
	if not validate.call(data):
		return {"state":"damaged"}
	return {"state":"valid", "data":data, "revision":revision}


static func _whole(value: Variant) -> bool:
	return (value is float or value is int) and value >= 0 and value <= 9007199254740991 and int(value) == value


static func read(path: String, archive: bool, validate: Callable) -> Dictionary:
	last_error = ""
	var primary := _fetch(path, archive, validate)
	if primary.state == "valid":
		return primary
	var name := path.get_file()
	if primary.state in ["unavailable", "future"]:
		_bad("Check access to %s or use a compatible version. No changes were saved." % name)
		return primary
	var backup := _fetch(path + ".bak", archive, validate)
	if backup.state == "valid":
		backup.recovered = true
		last_error = "Recovered %s from its verified backup." % name
		return backup
	if primary.state == "missing" and backup.state == "missing":
		return {"state":"new", "revision":0, "data":[] if archive else {}}
	_bad("Cannot read %s or its backup. Keep both files. Restore a known good copy in %s." % [name, path.get_base_dir()])
	return {"state":"damaged"}


static func _verified_copy(source: String, target: String) -> bool:
	var staging := target + ".tmp"
	if DirAccess.copy_absolute(source, staging) != OK:
		return false
	var digest := FileAccess.get_sha256(source)
	if digest.is_empty() or digest != FileAccess.get_sha256(staging):
		return false
	return DirAccess.rename_absolute(staging, target) == OK


## The rename is the commit point. Failure to refresh the second copy
## afterwards must not prompt a second transaction.
static func commit(path: String, data: Variant, archive: bool, validate: Callable, expected: int) -> bool:
	if _blocked:
		return _bad("The other copy owns this profile. Close it and restart.")
	var previous := read(path, archive, validate)
	if previous.state not in ["new", "valid"]:
		return false
	if previous.revision != expected:
		return _bad("This record changed. Reopen it before saving.")
	if (archive and data.is_empty()) or not validate.call(data):
		return _bad("Invalid %s. The previous record was kept." % path.get_file())
	var target := ProjectSettings.globalize_path(path)
	var temp := target + ".tmp"
	var normalized: Variant = JSON.parse_string(JSON.stringify(data, "", true, true))
	if normalized == null:
		return _bad("Could not encode the record.")
	var digest := JSON.stringify(normalized, "", true, true).sha256_text()
	var first: Dictionary = normalized[0] if archive else normalized
	first[STAMP] = {"format":FORMAT, "revision":expected + 1, "sha256":digest}
	var failed := "Could not save %s. Check permissions and free space, then try again." % path.get_file()
	var tmp := FileAccess.open(temp, FileAccess.WRITE)
	if not tmp:
		return _bad(failed)
	var text := JSON.stringify(normalized, "", true, true)
	var stored := tmp.store_string(text)
	tmp.flush()
	var ok := stored and tmp.get_error() == OK
	tmp.close()
	if not ok or FileAccess.get_sha256(temp) != text.sha256_text():
		return _bad(failed)
	var probe := _fetch(temp, archive, validate)
	if probe.state != "valid" or probe.revision != expected + 1:
		return _bad(failed)
	if previous.state == "valid":
		var good := target + ".bak" if previous.get("recovered",false) else target
		if expected == 0 and not FileAccess.file_exists(target + ".r5") and not _verified_copy(good, target + ".r5"):
			return _bad(failed)
		if good == target and FileAccess.get_sha256(target) != FileAccess.get_sha256(target + ".bak"):
			if not _verified_copy(target, target + ".bak"):
				return _bad(failed)
	if DirAccess.rename_absolute(temp, target) != OK:
		return _bad(failed)
	last_error = ""
	if not _verified_copy(target, target + ".bak"):
		last_error = "Record saved. The backup could not be refreshed. Check available disk space."
	return true
