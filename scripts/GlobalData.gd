extends Node

const CUSTOM_AVATAR_PATH = "user://custom_fighter.png"

var selected_fighter_id: String = "custom"
var opponent_fighter_id: String = "kazuya_style"
var custom_face_texture: ImageTexture = null

func _ready() -> void:
    load_saved_avatar()

func load_saved_avatar() -> void:
    if FileAccess.file_exists(CUSTOM_AVATAR_PATH):
        var img = Image.new()
        if img.load(CUSTOM_AVATAR_PATH) == OK:
            custom_face_texture = ImageTexture.create_from_image(img)

func process_and_save_image(file_path: String) -> bool:
    var img = Image.new()
    if img.load(file_path) != OK:
        return false
    var w = img.get_width()
    var h = img.get_height()
    var min_side = min(w, h)
    var x_offset = (w - min_side) / 2
    var y_offset = (h - min_side) / 2
    var cropped = img.get_region(Rect2i(x_offset, y_offset, min_side, min_side))
    cropped.resize(256, 256, Image.INTERPOLATE_BILINEAR)
    cropped.save_png(CUSTOM_AVATAR_PATH)
    custom_face_texture = ImageTexture.create_from_image(cropped)
    selected_fighter_id = "custom"
    return true
