class_name Infra
extends Resource


@export var infra_id: int

@export var infra_type: String

@export var infra_config: Dictionary

@export var status: Dictionary

@export var provisions: Array


func _init(id: int = 0, type: String = "", config = {}, prov = [], stat = {}) -> void:
	infra_id = id
	infra_type = type
	infra_config = config if config is Dictionary else {}
	provisions = prov if prov is Array else []
	status = stat if stat is Dictionary else {}


## Builds an Infra from an API object by key, so it works for both the
## infra endpoint (with `provisions`) and the registry endpoint (without).
static func from_dict(data: Dictionary) -> Infra:
	return Infra.new(
		int(data.get("infra_id", 0)),
		str(data.get("infra_type", "")),
		data.get("infra_config", {}),
		data.get("provisions", []),
		data.get("status", {}),
	)


## Returns the provision entry of the given type, or an empty dictionary.
func get_provision(provision_type: String) -> Dictionary:
	for p in provisions:
		if p is Dictionary and p.get("type") == provision_type:
			return p
	return {}


## Headlamp URL: from the headlamp provision state, else the legacy config.
func get_web_ui_url() -> String:
	var state: Dictionary = get_provision("headlamp").get("state", {})
	var url := str(state.get("url", "")).strip_edges()
	if url == "" or url == "<null>":
		url = str(infra_config.get("web_ui_url", "")).strip_edges()
	if url == "<null>":
		url = ""
	if url == "" and infra_config.has("web_ui_port"):
		url = "http://localhost:" + str(int(infra_config["web_ui_port"]))
	return url


## Headlamp token: from the headlamp provision state, else the legacy config.
func get_web_ui_token() -> String:
	var state: Dictionary = get_provision("headlamp").get("state", {})
	var token = state.get("token", infra_config.get("web_ui_token", ""))
	return "" if token == null else str(token)
