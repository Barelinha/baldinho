class_name Api
extends Node



var api_key := "AIzaSyBf8d6jstC6Uey5_B1k9Bv9fxGgcoKH1ns"
var db_url := "https://happy-baldinho-default-rtdb.firebaseio.com/"  

var id_token := ""
var uid := ""


func is_configured() -> bool:
	return not api_key.begins_with("COLE_AQUI") and not db_url.begins_with("COLE_AQUI")



func sign_up(email: String, password: String, cb: Callable) -> void:
	_auth("accounts:signUp", email, password, cb)


func sign_in(email: String, password: String, cb: Callable) -> void:
	_auth("accounts:signInWithPassword", email, password, cb)


func _auth(endpoint: String, email: String, password: String, cb: Callable) -> void:
	var url := "https://identitytoolkit.googleapis.com/v1/%s?key=%s" % [endpoint, api_key]
	request(HTTPClient.METHOD_POST, url, {"email": email, "password": password, "returnSecureToken": true}, cb)




func _db(path: String) -> String:
	var url := db_url.strip_edges().trim_suffix("/") + path + ".json"
	if id_token != "":
		url += "?auth=" + id_token
	return url


func db_get(path: String, cb: Callable) -> void:
	request(HTTPClient.METHOD_GET, _db(path), null, cb)


func db_put(path: String, body: Variant, cb: Callable) -> void:
	request(HTTPClient.METHOD_PUT, _db(path), body, cb)



func request(method: HTTPClient.Method, url: String, body: Variant, cb: Callable) -> void:
	var req := HTTPRequest.new()
	add_child(req)
	req.request_completed.connect(_on_done.bind(req, cb))
	var headers := PackedStringArray(["Content-Type: application/json"])
	var payload := ""
	if body != null:
		payload = JSON.stringify(body)
	var err := req.request(url, headers, method, payload)
	if err != OK:
		req.queue_free()
		cb.call({"ok": false, "code": 0, "error": "URL invalida (confira api.gd)", "data": null})


func _on_done(result: int, code: int, _headers: PackedStringArray, body: PackedByteArray, req: HTTPRequest, cb: Callable) -> void:
	req.queue_free()
	var out := {"ok": false, "code": code, "error": "", "data": null}
	if result != HTTPRequest.RESULT_SUCCESS:
		out["error"] = "Sem conexao com a internet / servidor."
	else:
		out["data"] = JSON.parse_string(body.get_string_from_utf8())
		if code >= 200 and code < 300:
			out["ok"] = true
		else:
			out["error"] = _friendly(_error_text(out["data"], code))
	if cb.is_valid():
		cb.call(out)


func _error_text(d: Variant, code: int) -> String:
	if d is Dictionary and d.has("error"):
		var e: Variant = d["error"]
		if e is Dictionary and e.has("message"):
			return str(e["message"])
		return str(e)
	return "Erro " + str(code)


func _friendly(m: String) -> String:
	if m.contains("EMAIL_EXISTS"):
		return "Este email ja esta cadastrado."
	if m.contains("EMAIL_NOT_FOUND") or m.contains("INVALID_PASSWORD") or m.contains("INVALID_LOGIN_CREDENTIALS"):
		return "Email ou senha incorretos."
	if m.contains("WEAK_PASSWORD"):
		return "Senha fraca: use no minimo 6 caracteres."
	if m.contains("INVALID_EMAIL"):
		return "Email invalido."
	if m.contains("API key not valid") or m.contains("API_KEY"):
		return "Chave da API invalida (confira api.gd)."
	if m.contains("OPERATION_NOT_ALLOWED"):
		return "Ative Email/Senha em Authentication > Metodo de login."
	if m.contains("Permission denied"):
		return "Permissao negada: confira as Regras do Realtime Database."
	if m.contains("TOO_MANY_ATTEMPTS"):
		return "Muitas tentativas. Aguarde um pouco."
	return m
