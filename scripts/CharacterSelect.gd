extends Control

@onready var avatar_preview: TextureRect = $VBoxContainer/HBoxContainer/CustomCard/AvatarTexture
@onready var status_label: Label = $VBoxContainer/StatusLabel
@onready var selected_name_label: Label = $VBoxContainer/SelectedNameLabel

func _ready() -> void:
    update_ui()

func update_ui() -> void:
    if GlobalData.custom_face_texture != null:
        avatar_preview.texture = GlobalData.custom_face_texture
    match GlobalData.selected_fighter_id:
        "custom":
            selected_name_label.text = "PLAYER 1: YOU (CUSTOM FACE)  VS  CPU: SHADOW STRIKER"
            GlobalData.opponent_fighter_id = "kazuya_style"
        "kazuya_style":
            selected_name_label.text = "PLAYER 1: SHADOW STRIKER  VS  CPU: IRON FIST"
            GlobalData.opponent_fighter_id = "paul_style"
        "paul_style":
            selected_name_label.text = "PLAYER 1: IRON FIST  VS  CPU: SHADOW STRIKER"
            GlobalData.opponent_fighter_id = "kazuya_style"

func _on_upload_photo_pressed() -> void:
    OS.request_permissions()
    DisplayServer.file_dialog_show(
        "Select Fighter Face Photo",
        "",
        "",
        false,
        DisplayServer.FILE_DIALOG_MODE_OPEN_FILE,
        PackedStringArray(["*.png,*.jpg,*.jpeg,*.webp ; Image Files"]),
        _on_file_selected
    )

func _on_file_selected(status: bool, selected_paths: PackedStringArray, _filter_index: int) -> void:
    if not status or selected_paths.is_empty():
        status_label.text = "Photo selection cancelled."
        return
    if GlobalData.process_and_save_image(selected_paths[0]):
        status_label.text = "Success! Your face is ready for the arena."
        update_ui()
    else:
        status_label.text = "Failed to load selected image."

func _on_select_custom_pressed() -> void:
    GlobalData.selected_fighter_id = "custom"
    update_ui()

func _on_select_fighter2_pressed() -> void:
    GlobalData.selected_fighter_id = "kazuya_style"
    update_ui()

func _on_select_fighter3_pressed() -> void:
    GlobalData.selected_fighter_id = "paul_style"
    update_ui()

func _on_fight_button_pressed() -> void:
    get_tree().change_scene_to_file("res://scenes/Arena.tscn")
