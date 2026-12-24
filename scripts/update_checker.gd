extends Node

## Checks a small version manifest hosted with the game's public source.
## The game never installs an APK silently; Android must handle installation.

signal update_available(version: String, mandatory: bool, notes: String, release_url: String)
signal check_failed(reason: String)

const MANIFEST_URL := "https://raw.githubusercontent.com/rafaramadhan09/AETHERIA-LOST-WORLD/main/update_manifest.json"

var _request: HTTPRequest
var _checking := false

func _ready() -> void:
	_request = HTTPRequest.new()
	_request.timeout = 10.0
	add_child(_request)
	_request.request_completed.connect(_on_manifest_loaded)

func check_for_updates() -> void:
	if _checking:
		return
	_checking = true
	var error := _request.request(MANIFEST_URL)
	if error != OK:
		_checking = false
		check_failed.emit("Tidak bisa memulai pemeriksaan update (kode %d)." % error)

func _on_manifest_loaded(result: int, response_code: int, _headers: PackedStringArray, body: PackedByteArray) -> void:
	_checking = false
	if result != HTTPRequest.RESULT_SUCCESS or response_code != 200:
		check_failed.emit("Server update tidak dapat dijangkau.")
		return

	var parsed: Variant = JSON.parse_string(body.get_string_from_utf8())
	if not (parsed is Dictionary):
		check_failed.emit("Format informasi update tidak valid.")
		return

	var manifest: Dictionary = parsed
	var remote_version := str(manifest.get("version", "")).strip_edges()
	var minimum_version := str(manifest.get("minimum_supported_version", "0.0.0")).strip_edges()
	var release_url := str(manifest.get("release_url", "")).strip_edges()
	var notes := str(manifest.get("notes", "Pembaruan AETHERIA tersedia."))

	if remote_version.is_empty():
		check_failed.emit("Nomor versi update tidak ditemukan.")
		return
	if not release_url.begins_with("https://github.com/"):
		check_failed.emit("Tautan update tidak aman atau tidak valid.")
		return

	var local_version := str(ProjectSettings.get_setting("application/config/version", "0.1.0"))
	var is_newer := _compare_versions(remote_version, local_version) > 0
	var is_mandatory := bool(manifest.get("mandatory", false)) or _compare_versions(minimum_version, local_version) > 0

	if is_newer or is_mandatory:
		update_available.emit(remote_version, is_mandatory, notes, release_url)

func _compare_versions(left_version: String, right_version: String) -> int:
	var left_parts := _version_parts(left_version)
	var right_parts := _version_parts(right_version)
	var part_count: int = maxi(left_parts.size(), right_parts.size())

	for index in range(part_count):
		var left_value: int = int(left_parts[index]) if index < left_parts.size() else 0
		var right_value: int = int(right_parts[index]) if index < right_parts.size() else 0
		if left_value > right_value:
			return 1
		if left_value < right_value:
			return -1
	return 0

func _version_parts(version_text: String) -> PackedStringArray:
	var normalized := version_text.strip_edges()
	if normalized.begins_with("v") or normalized.begins_with("V"):
		normalized = normalized.substr(1)
	return normalized.split(".")
