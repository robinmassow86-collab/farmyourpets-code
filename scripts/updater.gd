extends Node
## Auto-Updater: fragt beim Start das neueste GitHub-Release ab.
## Ist es neuer als die laufende Version, wird der Installer heruntergeladen,
## still ausgeführt und das Spiel startet danach automatisch neu.

const REPO := "robinmassow86-collab/farmyourpets-releases"
const USER_AGENT := "User-Agent: FarmYourPets-Updater"

var status := ""
var current_version := "0.0.0"

var _check: HTTPRequest
var _download: HTTPRequest
var _installer_path := ""


func _ready() -> void:
	current_version = str(ProjectSettings.get_setting("application/config/version", "0.0.0"))
	if OS.has_feature("editor") or not OS.has_feature("windows"):
		status = "Dev-Modus: kein Auto-Update"
		return

	_check = HTTPRequest.new()
	add_child(_check)
	_check.request_completed.connect(_on_check_done)
	var err := _check.request(
		"https://api.github.com/repos/%s/releases/latest" % REPO,
		[USER_AGENT, "Accept: application/vnd.github+json"])
	if err != OK:
		status = "Update-Suche fehlgeschlagen"
	else:
		status = "Suche nach Updates..."


func _on_check_done(result: int, code: int, _headers: PackedStringArray, body: PackedByteArray) -> void:
	if result != HTTPRequest.RESULT_SUCCESS or code != 200:
		status = "Update-Suche nicht möglich (offline?)"
		return
	var data = JSON.parse_string(body.get_string_from_utf8())
	if typeof(data) != TYPE_DICTIONARY:
		status = "Update-Antwort unlesbar"
		return

	var remote := str(data.get("tag_name", ""))
	if not _is_newer(remote, current_version):
		status = "Aktuell (neueste Version)"
		return

	var url := ""
	for asset in data.get("assets", []):
		if str(asset.get("name", "")).ends_with("Setup.exe"):
			url = str(asset.get("browser_download_url", ""))
			break
	if url == "":
		status = "Update %s ohne Installer" % remote
		return

	status = "Lade Update %s..." % remote
	var dir := ProjectSettings.globalize_path("user://update")
	DirAccess.make_dir_recursive_absolute(dir)
	_installer_path = dir.path_join("FarmYourPets-Setup.exe")

	_download = HTTPRequest.new()
	add_child(_download)
	_download.download_file = _installer_path
	_download.request_completed.connect(_on_download_done)
	var err := _download.request(url, [USER_AGENT])
	if err != OK:
		status = "Download fehlgeschlagen"


func _on_download_done(result: int, code: int, _headers: PackedStringArray, _body: PackedByteArray) -> void:
	if result != HTTPRequest.RESULT_SUCCESS or code != 200:
		status = "Download fehlgeschlagen (%d)" % code
		return
	status = "Installiere Update..."
	OS.create_process(_installer_path, ["/SILENT", "/SUPPRESSMSGBOXES", "/NORESTART"])
	get_tree().quit()


func _is_newer(remote_tag: String, local: String) -> bool:
	var r := remote_tag.trim_prefix("v").split(".")
	var l := local.trim_prefix("v").split(".")
	for i in 3:
		var rv := int(r[i]) if i < r.size() else 0
		var lv := int(l[i]) if i < l.size() else 0
		if rv != lv:
			return rv > lv
	return false
