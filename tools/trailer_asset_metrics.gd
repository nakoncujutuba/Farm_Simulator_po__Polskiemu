extends SceneTree


func _initialize() -> void:
	var paths := [
		"res://assets/trailer/Trzytonowka/Trzytonowka_3t_no_w_cropped.png",
		"res://assets/trailer/Trzytonowka/trzytonowka_cargo_overlay.png",
		"res://assets/trailer/Trzytonowka/loading/trzytonowka_loading_02.png.png",
		"res://assets/trailer/Trzytonowka/loading/trzytonowka_loading_03.png.png",
		"res://assets/trailer/Trzytonowka/loading/trzytonowka_loading_04.png.png",
		"res://assets/trailer/Trzytonowka/loading/trzytonowka_loading_05.png",
		"res://assets/trailer/Trzytonowka/loading/trzytonowka_loading_06.png"
	]
	for path in paths:
		var texture: Texture2D = load(path)
		var image := texture.get_image()
		print("%s size=%s used=%s" % [path.get_file(), image.get_size(), image.get_used_rect()])
		if path.ends_with("trzytonowka_cargo_overlay.png"):
			for minimum_pixels in [2, 10, 30]:
				var last_row := -1
				for y in range(image.get_height()):
					var opaque := 0
					for x in range(image.get_width()):
						if image.get_pixel(x, y).a > 0.15:
							opaque += 1
					if opaque >= minimum_pixels:
						last_row = y
				print("cargo last row with >=%d opaque pixels: %d" % [minimum_pixels, last_row])
	quit()
