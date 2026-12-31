extends CanvasLayer

## Semnale pe care alte sisteme (sunet, HUD, dialoguri) le pot asculta
signal meniu_deschis
signal meniu_inchis

## Permite dezactivarea meniului în scene speciale (ex. un viitor ecran de titlu)
@export var activ: bool = true

@onready var overlay: Control = $Overlay
@onready var buton_continua: Button = $Overlay/CenterContainer/PanelContainer/VBoxContainer/ButonContinua

var este_deschis: bool = false


func _ready() -> void:
	# Ne asigurăm că meniul rulează și primește input chiar și când jocul este pus pe pauză
	process_mode = Node.PROCESS_MODE_ALWAYS
	overlay.visible = false
	este_deschis = false


func _unhandled_input(event: InputEvent) -> void:
	if not activ:
		return

	# "ui_cancel" este mapat implicit în Godot pe tasta Escape
	if event.is_action_pressed("ui_cancel"):
		comuta_meniu()
		get_viewport().set_input_as_handled()


## Comută între starea deschisă și cea închisă a meniului
func comuta_meniu() -> void:
	if este_deschis:
		inchide_meniu()
	else:
		deschide_meniu()


## Deschide meniul și pune jocul pe pauză
func deschide_meniu() -> void:
	if este_deschis:
		return

	este_deschis = true
	overlay.visible = true
	get_tree().paused = true
	# Permitem navigarea și din tastatură (săgeți / Enter) imediat după deschidere
	buton_continua.grab_focus()
	meniu_deschis.emit()


## Închide meniul și reia jocul
func inchide_meniu() -> void:
	if not este_deschis:
		return

	este_deschis = false
	overlay.visible = false
	get_tree().paused = false
	meniu_inchis.emit()


## Activează sau dezactivează posibilitatea de a deschide meniul
func seteaza_activ(valoare: bool) -> void:
	activ = valoare
	if not activ and este_deschis:
		inchide_meniu()


func _exit_tree() -> void:
	# Siguranță: nu lăsăm jocul blocat pe pauză dacă nodul este eliminat cât timp meniul era deschis
	if este_deschis:
		get_tree().paused = false


func _on_continua_pressed() -> void:
	inchide_meniu()


func _on_reporneste_pressed() -> void:
	# FOARTE IMPORTANT: scoatem pauza înainte de a reîncărca scena
	inchide_meniu()
	get_tree().reload_current_scene()


func _on_iesire_pressed() -> void:
	inchide_meniu()
	get_tree().quit()
