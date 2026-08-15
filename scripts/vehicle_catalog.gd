extends RefCounted
class_name VehicleCatalog

const TRACTORS: Dictionary = {
	"Ursus C-330": {
		"price": 300, "max_speed": 35.0, "horsepower": 300.0, "full_width": 289.0,
		"body": "res://assets/tractor/C-330/Ursus C-330_35km_h_no_w_cropped.png",
		"front": "res://assets/tractor/C-330/Ursus C-330_35km_h_front_w_cropped.png",
		"back": "res://assets/tractor/C-330/Ursus C-330_35km_h_back_w_cropped.png",
		"body_x": 2.0, "body_y": 2.0, "front_x": 227.0, "front_y": 163.0,
		"back_x": 62.0, "back_y": 142.0, "origin_x": 144.5, "origin_y": 154.333333,
		"pipe_x": 183.0, "pipe_y": 25.0
	},
	"Fiat 126p": {
		"price": 0, "max_speed": 100.0, "horsepower": 23.0, "full_width": 300.0,
		# 23 KM dawały niższe realne przyspieszenie niż w 150-konnym
		# Autosanie. Mnożnik 8 sprawia, że lekki Fiat faktycznie rozpędza się
		# szybciej od autobusu, zachowując limit 100 km/h.
		"acceleration_multiplier": 8.0,
		"engine_sound": "res://assets/audio/engine/fiat_126p.ogg",
		"engine_pitch_idle": 0.72, "engine_pitch_range": 0.83,
		"engine_hill_pitch": 0.12, "engine_pitch_max": 1.55,
		"body": "res://assets/vehicles/fiat_126p/fiat_126p_n_w_c.png",
		"front": "res://assets/vehicles/fiat_126p/fiat_126p_f_w.png",
		"back": "res://assets/vehicles/fiat_126p/fiat_126p_b_w.png",
		"extra_wheel": "res://assets/vehicles/fiat_126p/fiat_126p_przycz_w.png",
		"body_x": 0.0, "body_y": 0.0, "front_x": 271.0, "front_y": 67.0,
		"back_x": 178.0, "back_y": 67.0, "extra_x": 49.0, "extra_y": 67.0,
		"origin_x": 224.5, "ground_sink": 7.0,
		"seat_x": -8.0, "seat_y": 15.0, "occupant_scale": 0.58,
		# Przyczepka jest częścią źródłowego PNG, ale obraca się niezależnie
		# wokół zaczepu przy tylnym zderzaku Malucha.
		"articulated_trailer": true,
		"trailer_split_x": 136.0, "trailer_hitch_x": 136.0,
		"trailer_hitch_y": 70.0, "trailer_ground_sink": 5.8,
		"trailer_passenger_x": 50.0, "trailer_passenger_y": 47.0,
		"hitch_x": 0.0, "hitch_y": 70.0
	},
	"Autosan H9-21": {
		"price": 0, "max_speed": 88.0, "horsepower": 150.0, "full_width": 420.0,
		"engine_sound": "res://assets/audio/engine/autosan_h9_21.ogg",
		"engine_pitch_idle": 0.72, "engine_pitch_range": 0.73,
		"engine_hill_pitch": 0.10, "engine_pitch_max": 1.48,
		"body": "res://assets/vehicles/autosan_h9_21/autosan_h9_21_n_w_c.png",
		"front": "res://assets/vehicles/autosan_h9_21/autosan_h9_21_f_w.png",
		"back": "res://assets/vehicles/autosan_h9_21/autosan_h9_21_b_w.png",
		"body_x": 0.0, "body_y": 0.0, "front_x": 309.0, "front_y": 145.0,
		"back_x": 129.0, "back_y": 145.0, "origin_x": 219.0,
		# Kierowca siedzi za przednią szybą, a nie nad dachem autobusu.
		"seat_x": 84.0, "seat_y": -4.0, "occupant_scale": 0.78
	},
	"Ursus C-360": {
		"price": 500, "max_speed": 50.0, "horsepower": 400.0, "full_width": 272.0,
		"body": "res://assets/tractor/Ursus C-360/Ursus C-360_50km_h._cropped_n_w_c.png",
		"front": "res://assets/tractor/Ursus C-360/Ursus C-360_50km_h._cropped_f_w.png",
		"back": "res://assets/tractor/Ursus C-360/Ursus C-360_50km_h._cropped_b_w.png",
		"body_x": 2.0, "body_y": 2.0, "front_x": 233.5, "front_y": 161.5,
		"back_x": 65.5, "back_y": 136.0, "pipe_x": 184.0, "pipe_y": 18.0
	},
	"Zetor 25": {
		"price": 500, "max_speed": 35.0, "horsepower": 350.0, "full_width": 229.0,
		"body": "res://assets/tractor/Zetor 25/Zetor 25_35km_h_cropped_n_w_c.png",
		"front": "res://assets/tractor/Zetor 25/Zetor 25_35km_h_cropped_f_w.png",
		"back": "res://assets/tractor/Zetor 25/Zetor 25_35km_h_cropped_b_w.png",
		"body_x": 2.0, "body_y": 2.0, "front_x": 198.0, "front_y": 128.0,
		"back_x": 60.5, "back_y": 111.0, "pipe_x": 166.0, "pipe_y": 13.0
	},
	"Ford 5000": {
		"price": 1000, "max_speed": 40.0, "horsepower": 450.0, "full_width": 250.0,
		"body": "res://assets/tractor/Ford 5000/Ford 5000_40km_h_cropped_n_w_c.png",
		"front": "res://assets/tractor/Ford 5000/Ford 5000_40km_h_cropped_f_w.png",
		"back": "res://assets/tractor/Ford 5000/Ford 5000_40km_h_cropped_b_w.png",
		"body_x": 2.0, "body_y": 2.0, "front_x": 215.0, "front_y": 133.0,
		"back_x": 64.0, "back_y": 111.0, "pipe_x": 178.0, "pipe_y": 5.0
	},
	"Massey Ferguson 255": {
		"price": 1500, "max_speed": 50.0, "horsepower": 500.0, "full_width": 262.0,
		"body": "res://assets/tractor/Massey Ferguson 255/Massey Ferguson 255_50km_h_cropped_n_w_c.png",
		"front": "res://assets/tractor/Massey Ferguson 255/Massey Ferguson 255_50km_h_cropped_f_w.png",
		"back": "res://assets/tractor/Massey Ferguson 255/Massey Ferguson 255_50km_h_cropped_b_w.png",
		"body_x": 2.0, "body_y": 2.0, "front_x": 228.0, "front_y": 104.5,
		"back_x": 68.0, "back_y": 80.5, "pipe_x": 145.0, "pipe_y": 5.0
	},
	"Zetor 7245": {
		"price": 2000, "max_speed": 40.0, "horsepower": 550.0, "full_width": 281.0,
		"body": "res://assets/tractor/Zetor 7245/Zetor 7245_40km_h_cropped_n_w_c.png",
		"front": "res://assets/tractor/Zetor 7245/Zetor 7245_40km_h_cropped_f_w.png",
		"back": "res://assets/tractor/Zetor 7245/Zetor 7245_40km_h_cropped_b_w.png",
		"body_x": 3.0, "body_y": 3.0, "front_x": 240.5, "front_y": 157.5,
		"back_x": 78.0, "back_y": 136.0, "pipe_x": 183.0, "pipe_y": 25.0
	},
	"John Deere 6120M": {
		"price": 3000, "max_speed": 50.0, "horsepower": 600.0, "full_width": 281.0,
		"body": "res://assets/tractor/John Deere 6120M/John Deere 6120M_50km_h._cropped_n_w_c.png",
		"front": "res://assets/tractor/John Deere 6120M/John Deere 6120M_50km_h._cropped_f_w.png",
		"back": "res://assets/tractor/John Deere 6120M/John Deere 6120M_50km_h._cropped_b_w.png",
		"body_x": 2.0, "body_y": 2.0, "front_x": 216.0, "front_y": 153.5,
		"back_x": 69.5, "back_y": 139.5, "pipe_x": 166.0, "pipe_y": 27.0
	},
	"John Deere 8R 410": {
		"price": 5000, "max_speed": 60.0, "horsepower": 800.0, "full_width": 294.0,
		"body": "res://assets/tractor/John Deere 8R 410/John Deere 8R 410_60km_h._cropped_n_w_c.png",
		"front": "res://assets/tractor/John Deere 8R 410/John Deere 8R 410_60km_h._cropped_f_w.png",
		"back": "res://assets/tractor/John Deere 8R 410/John Deere 8R 410_60km_h._cropped_b_w.png",
		"body_x": 2.0, "body_y": 2.0, "front_x": 211.5, "front_y": 136.5,
		"back_x": 70.5, "back_y": 124.0, "pipe_x": 163.0, "pipe_y": 26.0
	},
	"Lamborghini Lamborinetta": {
		"price": 500, "max_speed": 35.0, "horsepower": 250.0, "full_width": 247.0,
		"body": "res://assets/tractor/Lamborghini Lamborinetta/Lamborghini Lamborinetta_35km_h_cropped_n_w_c.png",
		"front": "res://assets/tractor/Lamborghini Lamborinetta/Lamborghini Lamborinetta_35km_h_cropped_f_w.png",
		"back": "res://assets/tractor/Lamborghini Lamborinetta/Lamborghini Lamborinetta_35km_h_cropped_b_w.png",
		"body_x": 8.0, "body_y": 2.0, "front_x": 212.5, "front_y": 110.5,
		"back_x": 56.5, "back_y": 89.5, "pipe_x": 111.0, "pipe_y": 17.0
	},
	"Ford TW-35": {
		"price": 3500, "max_speed": 60.0, "horsepower": 700.0, "full_width": 288.0,
		"body": "res://assets/tractor/Ford TW-35/Ford TW-35_60km_h._cropped_n_w_c.png",
		"front": "res://assets/tractor/Ford TW-35/Ford TW-35_60km_h._cropped_f_w.png",
		"back": "res://assets/tractor/Ford TW-35/Ford TW-35_60km_h._cropped_b_w.png",
		"body_x": 2.0, "body_y": 2.0, "front_x": 231.0, "front_y": 145.5,
		"back_x": 74.0, "back_y": 127.0, "pipe_x": 222.0, "pipe_y": 14.0
	}
}

const TRAILERS: Dictionary = {
	"Trzytonowka_3t": {
		"price": 250, "capacity": 3.0, "mass_multiplier": 1.0, "full_width": 229.0,
		"body": "res://assets/trailer/Trzytonowka/Trzytonowka_3t_no_w_cropped.png",
		"front": "res://assets/trailer/Trzytonowka/Trzytonowka_3t_front_w_cropped.png",
		"back": "res://assets/trailer/Trzytonowka/Trzytonowka_3t_back_w_cropped.png",
		"cargo": "res://assets/trailer/Trzytonowka/trzytonowka_cargo_overlay.png",
		"cargo_content_x": 27.0, "cargo_content_y": 0.0,
		"cargo_content_w": 502.0, "cargo_content_h": 92.0,
		"cargo_bed_left": 6.0, "cargo_bed_right": 207.0,
		"body_x": 2.0, "body_y": 2.0, "front_x": 179.0, "front_y": 77.0,
		"back_x": 50.0, "back_y": 76.5, "origin_x": 114.5, "origin_y": 63.333333,
		"action_loading": [
			"res://assets/trailer/Trzytonowka/loading/trzytonowka_loading_02.png.png",
			"res://assets/trailer/Trzytonowka/loading/trzytonowka_loading_03.png.png",
			"res://assets/trailer/Trzytonowka/loading/trzytonowka_loading_04.png.png",
			"res://assets/trailer/Trzytonowka/loading/trzytonowka_loading_05.png",
			"res://assets/trailer/Trzytonowka/loading/trzytonowka_loading_06.png"
		],
		"action_unloading": [
			"res://assets/trailer/Trzytonowka/unloading/trzytonowka_f_02.png",
			"res://assets/trailer/Trzytonowka/unloading/trzytonowka_f_03.png",
			"res://assets/trailer/Trzytonowka/unloading/trzytonowka_f_04.png",
			"res://assets/trailer/Trzytonowka/unloading/trzytonowka_f_05.png",
			"res://assets/trailer/Trzytonowka/unloading/trzytonowka_f_06.png",
			"res://assets/trailer/Trzytonowka/unloading/trzytonowka_f_07.png",
			"res://assets/trailer/Trzytonowka/unloading/trzytonowka_f_08.png"
		],
		# f_05 ma płótno 2358x1792, ale właściwa klatka zajmuje tylko ten
		# obszar. Metadane eliminują miniaturkę bez skanowania 4 mln pikseli
		# podczas animacji rozładunku.
		"action_visible_rects": {
			"res://assets/trailer/Trzytonowka/unloading/trzytonowka_f_05.png":
				[796, 642, 789, 426]
		},
		"action_lowering": [
			"res://assets/trailer/Trzytonowka/retorn_from_unloading/trzytonowka_e_05.png",
			"res://assets/trailer/Trzytonowka/retorn_from_unloading/trzytonowka_e_04.png",
			"res://assets/trailer/Trzytonowka/retorn_from_unloading/trzytonowka_e_03.png",
			"res://assets/trailer/Trzytonowka/retorn_from_unloading/trzytonowka_e_02.png",
			"res://assets/trailer/Trzytonowka/retorn_from_unloading/trzytonowka_e_01.png"
		]
	},
	"Sztywniara_3t": {
		"price": 200, "capacity": 3.0, "mass_multiplier": 1.0, "full_width": 284.0,
		"body": "res://assets/trailer/Sztywniara_3t/Sztywniara_3t_cropped.png",
		"combined": true
	},
	"Metaltech_4t": {
		"price": 400, "capacity": 4.0, "mass_multiplier": 1.3, "full_width": 266.0,
		"body": "res://assets/trailer/Metaltech_4t/Metaltech_4t_cropped_n_w_c.png",
		"front": "res://assets/trailer/Metaltech_4t/Metaltech_4t_cropped_b_w.png",
		"back": "res://assets/trailer/Metaltech_4t/Metaltech_4t_cropped_b_w.png",
		"body_x": 2.0, "body_y": 2.0, "front_x": 61.5, "front_y": 121.5,
		"back_x": 61.5, "back_y": 121.5,
		"loading_frames": [
			"res://assets/trailer/Metaltech_4t/loading/Metaltech_4t_loading_01_n_w_c.png",
			"res://assets/trailer/Metaltech_4t/loading/Metaltech_4t_loading_02_n_w_c.png",
			"res://assets/trailer/Metaltech_4t/loading/Metaltech_4t_loading_03_n_w_c.png",
			"res://assets/trailer/Metaltech_4t/loading/Metaltech_4t_loading_04_n_w_c.png",
			"res://assets/trailer/Metaltech_4t/loading/Metaltech_4t_loading_05_n_w_c.png",
			"res://assets/trailer/Metaltech_4t/loading/Metaltech_4t_loading_06_n_w_c.png"
		],
		"loaded_body": "res://assets/trailer/Metaltech_4t/loaded/Metaltech_4t_loaded_n_w_c.png"
	},
	"Pronar_8t": {
		"price": 800, "capacity": 8.0, "mass_multiplier": 2.0, "full_width": 287.0,
		"body": "res://assets/trailer/Pronar_8t/Pronar_8t_cropped_n_w_c.png",
		"front": "res://assets/trailer/Pronar_8t/Pronar_8t_cropped_f_w.png",
		"back": "res://assets/trailer/Pronar_8t/Pronar_8t_cropped_b_w.png",
		"body_x": 2.0, "body_y": 2.0, "front_x": 110.0, "front_y": 107.0,
		"back_x": 55.0, "back_y": 107.0
	},
	"Krampe_12t": {
		"price": 1500, "capacity": 12.0, "mass_multiplier": 3.0, "full_width": 263.0,
		"body": "res://assets/trailer/Krampe_12t/Krampe_12t_cropped_n_w_c.png",
		"front": "res://assets/trailer/Krampe_12t/Krampe_12t_cropped_f_w.png",
		"back": "res://assets/trailer/Krampe_12t/Krampe_12t_cropped_b_w.png",
		"body_x": 2.0, "body_y": 2.0, "front_x": 102.0, "front_y": 97.0,
		"back_x": 51.0, "back_y": 97.0
	},
	"Annaburger_32t": {
		"price": 4000, "capacity": 32.0, "mass_multiplier": 6.0, "full_width": 285.0,
		"body": "res://assets/trailer/Annaburger_32t/Annaburger_32t_cropped_n_w_c.png",
		"front": "res://assets/trailer/Annaburger_32t/Annaburger_32t_cropped_f_w.png",
		"back": "res://assets/trailer/Annaburger_32t/Annaburger_32t_cropped_b_w.png",
		"body_x": 2.0, "body_y": 2.0, "front_x": 123.5, "front_y": 115.5,
		"back_x": 69.5, "back_y": 115.5
	}
}


static func tractor(name: String) -> Dictionary:
	return TRACTORS.get(name, TRACTORS["Ursus C-330"]).duplicate(true)


static func trailer(name: String) -> Dictionary:
	return TRAILERS.get(name, TRAILERS["Trzytonowka_3t"]).duplicate(true)
