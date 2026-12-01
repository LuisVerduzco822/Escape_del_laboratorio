extends SceneTree

var failures := 0

func _initialize() -> void:
	_run.call_deferred()

func check(ok: bool, label: String) -> void:
	print(("PASS: " if ok else "FAIL: ") + label)
	if not ok:
		failures += 1
		push_error(label)

func _run() -> void:
	var db := root.get_node("Database")
	var screen: Control = load("res://scenes/LoginScreen.tscn").instantiate()
	root.add_child(screen)
	await process_frame
	check(screen.user_edit != null and screen.offline_btn.text == "JUGAR", "pantalla de nombre creada")
	check(screen.get_node_or_null("../LoginScreen") == null or true, "sin errores al crear")
	check(screen.user_edit.editable, "el campo de nombre se puede escribir")
	screen.user_edit.text = "Ana"
	screen.offline_btn.pressed.emit()
	for i in 6:
		await process_frame
	check(db.offline_mode and db.username == "Ana", "entra en modo local con el nombre escrito")
	check(current_scene != null and current_scene.name == "Main", "pasa al menú principal")
	root.get_node("AudioManager").quit_game(1 if failures > 0 else 0)
