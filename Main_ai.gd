extends Node
# Scene: Node (this script) with children GDLlama, GDSTT, GDTTS, GDAIManager

@onready var llm = $GDLlama
@onready var stt = $GDSTT
@onready var tts = $GDTTS
@onready var ai = $GDAIManager

func _ready() -> void:
	# models (files must be in user:// or an absolute path; res:// is copied automatically)
	llm.model_path = "user://model.gguf"
	llm.context_size = 512
	stt.model_path = "user://ggml-tiny.bin"
	tts.language = "en"          # or "ar" if an Arabic voice is installed

	# register what the manager can use: name, node, role
	ai.register_model("chat", llm, "chat")
	ai.register_model("stt", stt, "stt")
	ai.register_model("tts", tts, "tts")
	# optional: any other node as a custom tool (method + "finished" signal with ONE argument)
	# ai.register_tool("calc", $Calc, "run", "done", "Solve a math expression")

	ai.set_brain(llm)            # the LLM that decides which tool to use
	ai.routing_mode = "auto"     # auto | llm | rules   (use "rules" with very small models)
	ai.auto_speak = true         # speak chat answers through the TTS tool

	ai.routed.connect(func(tool, input): print("-> ", tool, ": ", input))
	ai.transcribed.connect(func(t): print("You said: ", t))
	ai.text_ready.connect(func(t): print("AI: ", t))
	ai.image_ready.connect(func(img): print("image: ", img))
	ai.failed.connect(func(m): push_error(m))

	ai.handle_text("Hello, who are you?")
	# for voice: ai.handle_audio($Mic.get_recording())   # AudioEffectRecord.get_recording()
