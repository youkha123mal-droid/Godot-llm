extends Node

# Attach to a Node in an empty scene. Copy a small GGUF to user://model.gguf first,
# or include it in the export (non-resource filter: *.gguf) and it will be copied.
func _ready() -> void:
	print("arm32: ", OS.has_feature("arm32"))
	print("class registered: ", ClassDB.class_exists("GDLlama"))
	if not ClassDB.class_exists("GDLlama"):
		return
	var llm = ClassDB.instantiate("GDLlama")
	add_child(llm)
	print("instance OK")

	if not FileAccess.file_exists("user://model.gguf"):
		var src := FileAccess.open("res://model.gguf", FileAccess.READ)
		if src == null:
			print("model.gguf not found")
			return
		var dst := FileAccess.open("user://model.gguf", FileAccess.WRITE)
		while src.get_position() < src.get_length():
			dst.store_buffer(src.get_buffer(1 << 20))
		dst.close()

	llm.model_path = ProjectSettings.globalize_path("user://model.gguf")
	llm.context_size = 512
	llm.n_batch = 64
	llm.n_ubatch = 64
	llm.n_thread = 4
	llm.n_predict = 16
	print("output: ", llm.generate_text_simple("Hello"))
