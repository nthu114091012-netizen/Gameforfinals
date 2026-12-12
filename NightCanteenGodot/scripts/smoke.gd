extends SceneTree

func _initialize() -> void:
	call_deferred("_run")

func _run() -> void:
	var game = load("res://main.tscn").instantiate()
	root.add_child(game)
	await process_frame
	game._start()
	for q in game.data["preTest"]:
		game._answer_quiz(int(q["answer"]))
		game._advance()
	for q in game.data["level1"]:
		game._answer_quiz(int(q["answer"]))
		game._advance()
	for q in game.data["level2"]:
		for i in range(q["items"].size()):
			game._assign_classification(i, q["items"][i]["category"])
		game._submit_classification()
		game._advance()
	for q in game.data["level3"]:
		game.picked.clear()
		for needed in q["needTags"]:
			for i in range(q["dishes"].size()):
				if q["dishes"][i]["tag"] == needed:
					game.picked.append(i)
					break
		game._submit_meal()
		game._advance()
	for q in game.data["postTest"]:
		game._answer_quiz(int(q["answer"]))
		game._advance()
	if game.phase != "end" or game.pre_score != game.data["preTest"].size() or game.post_score != game.data["postTest"].size():
		push_error("Flow smoke check failed")
		quit(1)
		return
	print("FLOW_OK score=", game.score, " stock=", game.stock)
	game.queue_free()
	await process_frame
	await process_frame
	quit(0)

