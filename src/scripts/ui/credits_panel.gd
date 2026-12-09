class_name CreditsPanel
extends VBoxContainer
## Credits shown from the Esc menu (office and field). Same content as the old title menu.

func _ready() -> void:
	add_theme_constant_override("separation", 10)
	add_child(UITheme.title_label(tr("menu.credits.heading"), 40))
	for line: Array in [[tr("menu.credits.design"), "Daniel Verner"], [tr("menu.credits.models"), tr("menu.credits.model_source")],
			[tr("menu.credits.sound"), tr("menu.credits.original")], ["Engine", "Godot Engine (MIT)"],
			[tr("menu.credits.fonts"), tr("menu.credits.faces")], [tr("menu.credits.school"), tr("menu.credits.school_name")]]:
		add_child(UITheme.label(line[0], 15, UITheme.TEXT_DIM))
		add_child(UITheme.label(line[1], 21))
