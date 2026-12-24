extends Node

## Online extension point for the future Laravel API.
## Offline gameplay must never depend on this service.

signal request_finished(success: bool, payload: Dictionary)

@export var api_base_url := ""

var is_configured: bool:
	get:
		return not api_base_url.strip_edges().is_empty()

func request_cloud_save(save_payload: Dictionary) -> void:
	if not is_configured:
		request_finished.emit(false, {"reason": "Online service belum dikonfigurasi."})
		return
	var request := HTTPRequest.new()
	add_child(request)
	request.request_completed.connect(_on_request_completed.bind(request))
	var headers := ["Content-Type: application/json"]
	var body := JSON.stringify(save_payload)
	var error := request.request(api_base_url.trim_suffix("/") + "/api/v1/cloud-save", headers, HTTPClient.METHOD_POST, body)
	if error != OK:
		request_finished.emit(false, {"reason": "Gagal memulai request: %s" % error})
		request.queue_free()

func _on_request_completed(result: int, response_code: int, _headers: PackedStringArray, body: PackedByteArray, request: HTTPRequest) -> void:
	var text := body.get_string_from_utf8()
	var parsed = JSON.parse_string(text)
	var payload: Dictionary = parsed if parsed is Dictionary else {"body": text}
	request_finished.emit(result == HTTPRequest.RESULT_SUCCESS and response_code >= 200 and response_code < 300, payload)
	request.queue_free()
