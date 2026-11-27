extends Node3D

const PLAYER_SCRIPT = preload("res://scripts/player.gd")
const PANEL_SCRIPT = preload("res://scripts/swing_panel.gd")

var mats: Dictionary = {}

func _ready() -> void:
	_make_materials()
	_make_environment()
	_make_ground()
	_make_roads()
	_make_colony()
	_make_street_furniture()
	_spawn_player()
	print("DESI-DM Colony 01 loaded: 500m x 500m blockout environment.")

func _make_materials() -> void:
	mats["ground"] = _mat(Color(0.31, 0.36, 0.25), 1.0)
	mats["road"] = _mat(Color(0.105, 0.115, 0.12), 0.94)
	mats["concrete"] = _mat(Color(0.48, 0.48, 0.45), 0.92)
	mats["wall"] = _mat(Color(0.72, 0.66, 0.53), 0.9)
	mats["white"] = _mat(Color(0.82, 0.81, 0.74), 0.82)
	mats["brick"] = _mat(Color(0.48, 0.23, 0.16), 0.96)
	mats["roof"] = _mat(Color(0.32, 0.29, 0.25), 0.9)
	mats["glass"] = _mat(Color(0.12, 0.34, 0.43, 0.58), 0.18, true)
	mats["metal"] = _mat(Color(0.18, 0.20, 0.21), 0.38)
	mats["grass"] = _mat(Color(0.19, 0.31, 0.16), 1.0)
	mats["paint_yellow"] = _mat(Color(0.92, 0.69, 0.16), 0.8)
	mats["paint_white"] = _mat(Color(0.88, 0.88, 0.82), 0.8)
	mats["wood"] = _mat(Color(0.30, 0.17, 0.09), 0.85)
	mats["peach"] = _mat(Color(0.72, 0.39, 0.25), 0.88)
	mats["sand"] = _mat(Color(0.68, 0.56, 0.39), 0.92)
	mats["terracotta"] = _mat(Color(0.39, 0.16, 0.10), 0.96)
	mats["trim"] = _mat(Color(0.20, 0.22, 0.22), 0.52)
	mats["cream"] = _mat(Color(0.78, 0.68, 0.51), 0.9)
	mats["leaf"] = _mat(Color(0.10, 0.25, 0.11), 1.0)
	mats["fabric"] = _mat(Color(0.48, 0.23, 0.18), 0.95)
	mats["ceramic"] = _mat(Color(0.42, 0.24, 0.16), 0.78)
	mats["lux_dark"] = _mat(Color(0.075, 0.09, 0.11), 0.34)
	mats["lux_stone"] = _mat(Color(0.31, 0.32, 0.33), 0.72)
	mats["lux_trim"] = _mat(Color(0.68, 0.58, 0.39), 0.28)
	mats["pool"] = _mat(Color(0.025, 0.36, 0.58, 0.82), 0.12, true)
	mats["sofa"] = _mat(Color(0.66, 0.61, 0.52), 0.94)
	mats["screen"] = _mat(Color(0.012, 0.025, 0.045), 0.2)
	var glow := _mat(Color(1.0, 0.63, 0.24), 0.25)
	glow.emission_enabled = true
	glow.emission = Color(1.0, 0.42, 0.12)
	glow.emission_energy_multiplier = 1.4
	mats["warm_glow"] = glow

func _mat(color: Color, rough: float, transparent := false) -> StandardMaterial3D:
	var m := StandardMaterial3D.new()
	m.albedo_color = color
	m.roughness = rough
	if transparent:
		m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
		m.metallic = 0.15
	return m

func _make_environment() -> void:
	var world_env := WorldEnvironment.new()
	var env := Environment.new()
	env.background_mode = Environment.BG_SKY
	var sky := Sky.new()
	var sky_mat := ProceduralSkyMaterial.new()
	sky_mat.sky_top_color = Color(0.16, 0.34, 0.58)
	sky_mat.sky_horizon_color = Color(0.72, 0.78, 0.82)
	sky_mat.ground_bottom_color = Color(0.16, 0.18, 0.15)
	sky_mat.ground_horizon_color = Color(0.52, 0.55, 0.48)
	sky.sky_material = sky_mat
	env.sky = sky
	env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.ambient_light_color = Color(0.62, 0.66, 0.72)
	env.ambient_light_energy = 0.55
	env.tonemap_mode = Environment.TONE_MAPPER_FILMIC
	world_env.environment = env
	add_child(world_env)

	var sun := DirectionalLight3D.new()
	sun.rotation_degrees = Vector3(-48, -32, 0)
	sun.light_energy = 1.35
	sun.shadow_enabled = true
	add_child(sun)

func _make_ground() -> void:
	_static_box("Terrain_500m", Vector3(0, -0.7, 0), Vector3(500, 1.0, 500), mats["ground"])
	# Low perimeter berm and rocky outcrops mark the current playable boundary.
	for i in range(24):
		var x := -238.0 + float(i) * 20.5
		_rock(Vector3(x, -0.15, -238 + sin(float(i)) * 4.0), Vector3(4.0, 1.5, 3.0))
		_rock(Vector3(x, -0.15, 238 + cos(float(i)) * 4.0), Vector3(4.5, 1.8, 3.5))

func _make_roads() -> void:
	# Main cross roads, connecting all four neighbourhood blocks.
	_static_box("NorthSouth_MainRoad", Vector3(0, -0.12, 0), Vector3(13, 0.24, 500), mats["road"])
	_static_box("EastWest_MainRoad", Vector3(0, -0.11, 0), Vector3(500, 0.22, 13), mats["road"])
	# Secondary loop roads around the central blocks.
	for z in [-165.0, 165.0]:
		_static_box("SecondaryRoad", Vector3(0, -0.1, z), Vector3(500, 0.2, 8), mats["road"])
	for x in [-165.0, 165.0]:
		_static_box("SecondaryRoad", Vector3(x, -0.1, 0), Vector3(8, 0.2, 500), mats["road"])
	# Sidewalk strips.
	for x in [-8.2, 8.2, -169.8, -160.2, 160.2, 169.8]:
		_static_box("Footpath", Vector3(x, 0.03, 0), Vector3(2.0, 0.18, 500), mats["concrete"])
	for z in [-8.2, 8.2, -169.8, -160.2, 160.2, 169.8]:
		_static_box("Footpath", Vector3(0, 0.03, z), Vector3(500, 0.18, 2.0), mats["concrete"])
	# Broken white lane markings and crosswalks.
	for i in range(25):
		var z := -240.0 + float(i) * 20.0
		_mesh_box("LaneDash", Vector3(0, 0.025, z), Vector3(0.16, 0.035, 7.0), mats["paint_white"])
		var x := -240.0 + float(i) * 20.0
		_mesh_box("LaneDash", Vector3(x, 0.025, 0), Vector3(7.0, 0.035, 0.16), mats["paint_white"])
	for i in range(7):
		var z := -6.0 + float(i) * 2.0
		_mesh_box("Crosswalk", Vector3(-10.0, 0.04, z), Vector3(3.2, 0.04, 0.85), mats["paint_white"])
		_mesh_box("Crosswalk", Vector3(10.0, 0.04, z), Vector3(3.2, 0.04, 0.85), mats["paint_white"])

func _make_colony() -> void:
	# Public facilities are placed on the main road for easy navigation.
	_build_facility("CITY HOSPITAL", Vector3(-92, 0, -92), Vector2(42, 30), Color(0.83, 0.82, 0.75), "H")
	_build_facility("POLICE STATION", Vector3(92, 0, -92), Vector2(34, 27), Color(0.70, 0.76, 0.82), "P")
	_build_facility("PUBLIC SCHOOL", Vector3(-92, 0, 92), Vector2(42, 32), Color(0.78, 0.68, 0.50), "S")
	_build_facility("COMMUNITY MARKET", Vector3(92, 0, 92), Vector2(38, 30), Color(0.76, 0.60, 0.44), "M")
	# Residential plots in the four blocks; each has a boundary and a working gate.
	var house_positions := [
		Vector3(-205,0,-105), Vector3(-165,0,-105), Vector3(-205,0,-65), Vector3(-165,0,-65),
		Vector3(165,0,-105), Vector3(205,0,-105), Vector3(165,0,-65), Vector3(205,0,-65),
		Vector3(-205,0,65), Vector3(-165,0,65), Vector3(-205,0,105), Vector3(-165,0,105),
		Vector3(165,0,65), Vector3(205,0,65), Vector3(165,0,105), Vector3(205,0,105),
		Vector3(-115,0,-205), Vector3(-75,0,-205), Vector3(75,0,205), Vector3(115,0,205)
	]
	for i in range(house_positions.size()):
		_build_house(house_positions[i], i)
	_build_luxury_villa(Vector3(75, 0, -210))

func _build_facility(title: String, center: Vector3, footprint: Vector2, color: Color, sign_text: String) -> void:
	var root := Node3D.new()
	root.name = title.replace(" ", "_")
	root.position = center
	add_child(root)
	var w := footprint.x
	var d := footprint.y
	# Yard and boundary wall.
	_mesh_box("FacilityYard", Vector3(0, 0.08, 0), Vector3(w + 12, 0.16, d + 12), mats["grass"], root)
	_boundary(root, w + 10, d + 10, 1.4)
	# Main shell, floor and roof. Front is toward negative Z.
	_mesh_box("InteriorFloor", Vector3(0, 0.2, 0), Vector3(w, 0.4, d), mats["concrete"], root)
	_mesh_box("BackWall", Vector3(0, 3.0, d * 0.5), Vector3(w, 5.6, 0.6), mats["white"], root)
	_mesh_box("LeftWall", Vector3(-w * 0.5, 3.0, 0), Vector3(0.6, 5.6, d), mats["white"], root)
	_mesh_box("RightWall", Vector3(w * 0.5, 3.0, 0), Vector3(0.6, 5.6, d), mats["white"], root)
	_mesh_box("FrontLeft", Vector3(-w * 0.34, 3.0, -d * 0.5), Vector3(w * 0.32, 5.6, 0.6), mats["white"], root)
	_mesh_box("FrontRight", Vector3(w * 0.34, 3.0, -d * 0.5), Vector3(w * 0.32, 5.6, 0.6), mats["white"], root)
	_mesh_box("FrontHeader", Vector3(0, 5.35, -d * 0.5), Vector3(w * 0.36, 0.9, 0.6), mats["white"], root)
	_mesh_box("Roof", Vector3(0, 5.9, 0), Vector3(w + 1, 0.5, d + 1), mats["roof"], root)
	_mesh_box("SignBoard", Vector3(0, 6.5, -d * 0.5 - 0.35), Vector3(min(w * 0.7, 15.0), 1.2, 0.25), mats["metal"], root)
	_label_mesh(sign_text, Vector3(0, 6.5, -d * 0.5 - 0.51), root)
	var door := _make_panel(root, Vector3(-0.8, 0.35, -d * 0.5 - 0.35), Vector3(1.6, 2.5, 0.16), Color(0.25,0.18,0.12), 100, "Entrance")
	# Facility windows.
	for wx in [-w * 0.3, 0.0, w * 0.3]:
		_make_window(root, Vector3(wx, 3.0, -d * 0.5 - 0.33))
	# Interior partitions and simple furnishings.
	_mesh_box("InteriorPartition", Vector3(0, 2.0, 1.0), Vector3(0.25, 3.6, d * 0.35), mats["wall"], root)
	for j in range(3):
		_mesh_box("InteriorDesk", Vector3(-w * 0.22 + j * 4.0, 1.0, 3.0), Vector3(2.2, 1.8, 1.0), mats["wood"], root)
	_mesh_box("ParkingApron", Vector3(0, 0.12, -d * 0.5 - 8.0), Vector3(w + 10, 0.2, 7.0), mats["concrete"], root)
	_make_gate(root, Vector3(0, 0.0, -d * 0.5 - 13.0), w * 0.35)


func _build_luxury_villa(center: Vector3) -> void:
	var root := Node3D.new()
	root.name = "Personal_Luxury_Villa"
	root.position = center
	add_child(root)

	# Private compound, landscaped lawn, driveway and front boundary.
	_mesh_box("VillaCompound", Vector3(0, 0.08, 0), Vector3(58, 0.16, 54), mats["grass"], root)
	_mesh_box("VillaDriveway", Vector3(-15, 0.16, -17), Vector3(22, 0.18, 18), mats["lux_stone"], root)
	_mesh_box("VillaWalkway", Vector3(0, 0.18, -17), Vector3(9, 0.16, 16), mats["concrete"], root)
	_boundary(root, 57.0, 53.0, 1.6)
	_make_gate(root, Vector3(0, 0.0, -27.0), 7.0)
	for side in [-1.0, 1.0]:
		_mesh_box("GateFeaturePillar", Vector3(side * 4.2, 2.0, -27.0), Vector3(1.0, 4.0, 1.0), mats["lux_stone"], root)
		_mesh_box("PillarCap", Vector3(side * 4.2, 4.1, -27.0), Vector3(1.4, 0.25, 1.4), mats["lux_trim"], root)
		_mesh_box("PillarLantern", Vector3(side * 4.2, 3.4, -27.0), Vector3(0.35, 0.45, 0.35), mats["warm_glow"], root)

	# Two-storey modern villa shell with dark stone feature wall and broad roof slabs.
	_mesh_box("VillaGroundFloor", Vector3(0, 0.25, 0), Vector3(29, 0.5, 22), mats["lux_stone"], root)
	_mesh_box("VillaUpperFloor", Vector3(0, 4.25, 0), Vector3(27, 0.35, 21), mats["cream"], root)
	# Ground floor exterior walls; front entrance remains open between wall sections.
	_mesh_box("VillaBackWall", Vector3(0, 2.25, 10.7), Vector3(29, 4.0, 0.6), mats["cream"], root)
	_mesh_box("VillaLeftWall", Vector3(-14.2, 2.25, 0), Vector3(0.6, 4.0, 22), mats["cream"], root)
	_mesh_box("VillaRightWall", Vector3(14.2, 2.25, 0), Vector3(0.6, 4.0, 22), mats["cream"], root)
	_mesh_box("VillaFrontLeft", Vector3(-11.0, 2.25, -10.7), Vector3(6.4, 4.0, 0.6), mats["cream"], root)
	_mesh_box("VillaFrontRight", Vector3(11.0, 2.25, -10.7), Vector3(6.4, 4.0, 0.6), mats["cream"], root)
	_mesh_box("VillaFrontHeader", Vector3(0, 3.85, -10.7), Vector3(15.6, 0.8, 0.6), mats["cream"], root)
	_mesh_box("VillaStoneFeature", Vector3(0, 2.35, -11.05), Vector3(5.2, 4.1, 0.32), mats["lux_dark"], root)
	_mesh_box("VillaEntryCanopy", Vector3(0, 4.25, -13.0), Vector3(11, 0.35, 5.0), mats["lux_dark"], root)
	for side in [-1.0, 1.0]:
		_mesh_box("EntryColumn", Vector3(side * 5.0, 2.1, -14.7), Vector3(0.42, 4.2, 0.42), mats["lux_trim"], root)

	# Upper storey, front and side glazing, balcony and glass-look railings.
	_mesh_box("UpperBackWall", Vector3(0, 6.35, 10.2), Vector3(27, 4.0, 0.55), mats["cream"], root)
	_mesh_box("UpperLeftWall", Vector3(-13.2, 6.35, 0), Vector3(0.55, 4.0, 20), mats["cream"], root)
	_mesh_box("UpperRightWall", Vector3(13.2, 6.35, 0), Vector3(0.55, 4.0, 20), mats["cream"], root)
	_mesh_box("UpperFrontLeft", Vector3(-9.5, 6.35, -10.2), Vector3(7.4, 4.0, 0.55), mats["cream"], root)
	_mesh_box("UpperFrontRight", Vector3(9.5, 6.35, -10.2), Vector3(7.4, 4.0, 0.55), mats["cream"], root)
	_mesh_box("UpperRoof", Vector3(0, 8.55, 0), Vector3(29, 0.45, 22), mats["lux_dark"], root)
	_mesh_box("UpperParapetFront", Vector3(0, 9.0, -10.5), Vector3(29, 0.65, 0.45), mats["lux_dark"], root)
	_mesh_box("UpperParapetBack", Vector3(0, 9.0, 10.5), Vector3(29, 0.65, 0.45), mats["lux_dark"], root)
	_mesh_box("UpperParapetLeft", Vector3(-14.3, 9.0, 0), Vector3(0.45, 0.65, 21), mats["lux_dark"], root)
	_mesh_box("UpperParapetRight", Vector3(14.3, 9.0, 0), Vector3(0.45, 0.65, 21), mats["lux_dark"], root)
	_mesh_box("FrontBalconyFloor", Vector3(0, 4.55, -13.1), Vector3(22, 0.28, 5.0), mats["lux_stone"], root)
	_mesh_box("BalconyGlassRail", Vector3(0, 5.15, -15.45), Vector3(21.5, 1.0, 0.12), mats["glass"], root)
	for bx in range(-10, 11, 2):
		_mesh_box("BalconyRailPost", Vector3(float(bx), 5.15, -15.45), Vector3(0.07, 1.0, 0.16), mats["lux_trim"], root)

	# Large reflective-looking window panels on the facade and both side elevations.
	for wx in [-8.5, -5.5, 5.5, 8.5]:
		_mesh_box("GroundFloorGlazing", Vector3(wx, 2.35, -11.05), Vector3(2.2, 2.9, 0.12), mats["glass"], root)
		_mesh_box("UpperFloorGlazing", Vector3(wx, 6.35, -10.55), Vector3(2.2, 2.9, 0.12), mats["glass"], root)
	for wz in [-6.0, 0.0, 6.0]:
		_mesh_box("SideWindowLeft", Vector3(-14.55, 5.8, wz), Vector3(0.12, 2.4, 3.0), mats["glass"], root)
		_mesh_box("SideWindowRight", Vector3(14.55, 5.8, wz), Vector3(0.12, 2.4, 3.0), mats["glass"], root)

	# Main entry and a compact room plan with named furnishing zones.
	_make_panel(root, Vector3(-0.9, 0.35, -11.15), Vector3(1.8, 2.8, 0.16), Color(0.12, 0.08, 0.055), 100, "Villa main door")
	_mesh_box("LivingRoomSofa", Vector3(-5.0, 0.9, -2.0), Vector3(6.0, 1.0, 1.2), mats["sofa"], root)
	_mesh_box("LivingRoomCoffeeTable", Vector3(-5.0, 0.55, -5.0), Vector3(2.8, 0.18, 1.4), mats["lux_dark"], root)
	_mesh_box("LivingRoomTV", Vector3(-5.0, 2.1, 8.0), Vector3(4.5, 2.3, 0.18), mats["screen"], root)
	_mesh_box("DiningTable", Vector3(5.0, 0.9, -2.0), Vector3(4.0, 0.18, 2.0), mats["wood"], root)
	_mesh_box("KitchenIsland", Vector3(7.0, 1.1, 6.0), Vector3(5.0, 1.2, 1.8), mats["lux_stone"], root)
	_mesh_box("KitchenBackCounter", Vector3(10.0, 1.0, 9.0), Vector3(5.0, 1.8, 0.8), mats["wood"], root)
	_mesh_box("GroundFloorPartition", Vector3(0, 1.8, 4.0), Vector3(0.18, 3.0, 9.0), mats["cream"], root)
	# Upper-floor bedrooms, gaming room and gym zones.
	_mesh_box("UpperFloorBedroomBed", Vector3(-7.0, 5.2, 2.0), Vector3(4.0, 0.65, 3.0), mats["wood"], root)
	_mesh_box("UpperFloorBedroomMattress", Vector3(-7.0, 5.65, 2.0), Vector3(3.8, 0.22, 2.8), mats["sofa"], root)
	_mesh_box("GamingRoomDesk", Vector3(7.0, 5.3, 3.0), Vector3(4.5, 0.18, 1.2), mats["wood"], root)
	_mesh_box("GamingRoomMonitor", Vector3(7.0, 6.2, 3.55), Vector3(2.2, 1.4, 0.12), mats["screen"], root)
	_mesh_box("GymBench", Vector3(7.0, 5.0, -5.0), Vector3(3.0, 0.45, 0.8), mats["lux_dark"], root)
	_mesh_box("GymWeightRack", Vector3(10.5, 5.8, -5.0), Vector3(0.25, 2.0, 2.0), mats["metal"], root)
	_mesh_box("BathroomVanity", Vector3(-10.0, 5.4, -6.0), Vector3(3.0, 1.0, 1.0), mats["cream"], root)

	# Private swimming pool, deck, loungers and planted garden.
	_mesh_box("PoolDeck", Vector3(21.0, 0.18, 0.0), Vector3(13.0, 0.2, 19.0), mats["concrete"], root)
	_mesh_box("SwimmingPoolWater", Vector3(21.0, 0.32, 0.0), Vector3(10.5, 0.12, 15.5), mats["pool"], root)
	_mesh_box("PoolEdge", Vector3(21.0, 0.38, -8.0), Vector3(13.0, 0.3, 0.55), mats["cream"], root)
	for lounge_x in [17.0, 24.5]:
		_mesh_box("PoolLounger", Vector3(lounge_x, 0.55, -11.0), Vector3(1.2, 0.25, 3.0), mats["sofa"], root)
	for plant_x in [-24.0, -18.0, 18.0, 26.0]:
		_tree(Vector3(plant_x, 0.0, 18.0), root)
		_potted_plant(root, Vector3(plant_x, 0.0, -20.0))

	_add_villa_architecture_and_interiors(root)

	# Warm facade strips and practical exterior lights; point lights illuminate nearby surfaces.
	for side in [-1.0, 1.0]:
		_mesh_box("FacadeWarmLightStrip", Vector3(side * 12.8, 4.35, -10.95), Vector3(0.12, 0.12, 19.0), mats["warm_glow"], root)
		_villa_point_light(root, Vector3(side * 10.0, 4.8, -12.0), 1.6, 8.0)
		_villa_point_light(root, Vector3(side * 10.0, 8.0, -10.0), 1.2, 7.0)
	_villa_point_light(root, Vector3(0, 3.4, -14.0), 2.0, 10.0)
	_villa_point_light(root, Vector3(21.0, 2.2, 0.0), 1.4, 8.0)
	_label_mesh("PERSONAL LUXURY VILLA", Vector3(0, 3.2, -11.3), root)


func _add_villa_architecture_and_interiors(root: Node3D) -> void:
	# Architectural depth: layered facade bands, reveals, sills, soffits and stone paving.
	for side in [-1.0, 1.0]:
		_mesh_box("VillaFacadeVerticalStone", Vector3(side * 13.65, 2.15, -10.98), Vector3(0.28, 4.1, 0.24), mats["lux_trim"], root)
		_mesh_box("UpperWindowSill", Vector3(side * 6.9, 4.72, -10.58), Vector3(5.0, 0.16, 0.55), mats["lux_stone"], root)
		_mesh_box("LowerWindowSill", Vector3(side * 6.9, 0.92, -11.10), Vector3(5.0, 0.16, 0.55), mats["lux_stone"], root)
		_mesh_box("BalconyPlanter", Vector3(side * 9.0, 4.85, -14.9), Vector3(2.6, 0.48, 0.65), mats["lux_stone"], root)
		for p in range(5):
			_potted_plant(root, Vector3(side * (8.0 + float(p) * 0.48), 5.1, -14.9))
	# A real stair flight links the ground floor to the upper floor.
	for i in range(14):
		var step_height := 0.22 + float(i) * 0.235
		var step_z := 7.0 - float(i) * 0.72
		_mesh_box("StairTread_%02d" % i, Vector3(1.2, step_height, step_z), Vector3(2.7, 0.22, 0.82), mats["lux_stone"], root)
	_mesh_box("StairLanding", Vector3(1.2, 3.55, -3.4), Vector3(3.0, 0.22, 2.0), mats["lux_stone"], root)
	_mesh_box("StairSideStringerLeft", Vector3(-0.22, 2.0, 1.8), Vector3(0.18, 4.0, 11.0), mats["lux_dark"], root)
	_mesh_box("StairSideStringerRight", Vector3(2.62, 2.0, 1.8), Vector3(0.18, 4.0, 11.0), mats["lux_dark"], root)
	for rail_x in [-0.22, 2.62]:
		_mesh_box("StairHandrail", Vector3(rail_x, 3.35, 1.6), Vector3(0.12, 0.12, 10.5), mats["lux_trim"], root)
	# Ground-floor room divisions, skirting and ceiling coves.
	_mesh_box("LivingRoomRug", Vector3(-5.0, 0.49, -3.2), Vector3(8.0, 0.05, 6.0), mats["fabric"], root)
	_mesh_box("LivingRoomCeilingCove", Vector3(-5.0, 3.75, -2.0), Vector3(9.0, 0.12, 8.0), mats["cream"], root)
	_mesh_box("DiningRoomFeatureWall", Vector3(7.0, 2.0, 4.6), Vector3(0.22, 3.5, 8.0), mats["lux_stone"], root)
	_mesh_box("KitchenTallCabinet", Vector3(11.2, 2.0, 7.5), Vector3(1.0, 3.0, 3.5), mats["wood"], root)
	_mesh_box("KitchenIslandTop", Vector3(7.0, 1.78, 6.0), Vector3(5.3, 0.14, 2.0), mats["cream"], root)
	_mesh_box("KitchenSink", Vector3(10.0, 1.88, 8.9), Vector3(1.0, 0.08, 0.48), mats["screen"], root)
	_mesh_box("KitchenHob", Vector3(8.0, 1.89, 8.9), Vector3(1.2, 0.06, 0.55), mats["lux_dark"], root)
	for burner_x in [7.65, 8.35]:
		for burner_z in [8.75, 9.05]:
			_mesh_box("CooktopBurner", Vector3(burner_x, 1.94, burner_z), Vector3(0.22, 0.04, 0.22), mats["metal"], root)
	for chair_x in [3.2, 6.8]:
		for chair_z in [-3.3, -0.7]:
			_mesh_box("DiningChairSeat", Vector3(chair_x, 1.05, chair_z), Vector3(0.9, 0.16, 0.9), mats["sofa"], root)
			_mesh_box("DiningChairBack", Vector3(chair_x, 1.65, chair_z + 0.38), Vector3(0.9, 1.1, 0.16), mats["wood"], root)
	# Ground-floor powder room with recognisable sanitary fittings.
	_mesh_box("PowderRoomPartition", Vector3(-11.0, 1.8, 4.0), Vector3(5.5, 3.0, 0.18), mats["cream"], root)
	_mesh_box("PowderRoomVanity", Vector3(-11.0, 1.0, 6.7), Vector3(2.2, 1.7, 1.0), mats["lux_stone"], root)
	_mesh_box("PowderRoomMirror", Vector3(-11.0, 2.5, 7.22), Vector3(1.5, 1.5, 0.08), mats["glass"], root)
	_mesh_box("PowderRoomToiletBase", Vector3(-10.0, 0.8, 2.4), Vector3(0.9, 0.8, 1.2), mats["cream"], root)
	_mesh_box("PowderRoomToiletTank", Vector3(-10.0, 1.45, 2.85), Vector3(0.85, 0.8, 0.28), mats["white"], root)
	# Upper floor: partitions create separate master bedroom, guest bedroom, gaming room and bath.
	_mesh_box("UpperBedroomDividerA", Vector3(0.0, 6.3, 0.0), Vector3(0.18, 3.6, 8.0), mats["cream"], root)
	_mesh_box("UpperBedroomDividerB", Vector3(5.2, 6.3, -2.0), Vector3(8.0, 3.6, 0.18), mats["cream"], root)
	_mesh_box("UpperBathDivider", Vector3(-8.2, 6.3, -3.8), Vector3(0.18, 3.6, 7.0), mats["cream"], root)
	_mesh_box("MasterBedHeadboard", Vector3(-7.0, 6.25, 4.2), Vector3(4.4, 1.8, 0.22), mats["wood"], root)
	_mesh_box("MasterBedDuvet", Vector3(-7.0, 5.92, 2.0), Vector3(3.8, 0.18, 2.6), mats["sofa"], root)
	_mesh_box("MasterBedPillowLeft", Vector3(-7.9, 6.08, 3.0), Vector3(1.2, 0.18, 0.55), mats["cream"], root)
	_mesh_box("MasterBedPillowRight", Vector3(-6.1, 6.08, 3.0), Vector3(1.2, 0.18, 0.55), mats["cream"], root)
	_mesh_box("MasterWardrobe", Vector3(-11.0, 6.9, 7.0), Vector3(3.0, 2.8, 1.0), mats["wood"], root)
	_mesh_box("GuestBedBase", Vector3(8.0, 5.25, -7.0), Vector3(3.2, 0.55, 2.4), mats["wood"], root)
	_mesh_box("GuestBedMattress", Vector3(8.0, 5.58, -7.0), Vector3(3.0, 0.2, 2.2), mats["sofa"], root)
	_mesh_box("GuestWardrobe", Vector3(11.5, 6.6, -7.0), Vector3(1.2, 2.6, 3.0), mats["wood"], root)
	_mesh_box("GamingPC", Vector3(8.9, 5.9, 3.0), Vector3(0.42, 0.9, 0.55), mats["lux_dark"], root)
	_mesh_box("GamingKeyboard", Vector3(7.0, 5.98, 3.35), Vector3(1.0, 0.06, 0.32), mats["metal"], root)
	_mesh_box("GamingChairSeat", Vector3(7.0, 5.5, 1.2), Vector3(1.0, 0.25, 1.0), mats["lux_dark"], root)
	_mesh_box("GamingChairBack", Vector3(7.0, 6.2, 1.65), Vector3(1.0, 1.2, 0.22), mats["lux_dark"], root)
	_mesh_box("UpperBathFloor", Vector3(-10.5, 4.62, -6.0), Vector3(4.5, 0.12, 5.0), mats["lux_stone"], root)
	_mesh_box("UpperBathShowerGlass", Vector3(-12.0, 6.0, -5.0), Vector3(0.08, 2.7, 3.0), mats["glass"], root)
	_mesh_box("UpperBathVanity", Vector3(-10.5, 5.45, -7.6), Vector3(2.2, 1.5, 0.8), mats["cream"], root)
	_mesh_box("UpperBathMirror", Vector3(-10.5, 6.65, -7.18), Vector3(1.5, 1.5, 0.08), mats["glass"], root)
	_mesh_box("UpperBathToilet", Vector3(-9.2, 5.1, -4.3), Vector3(0.8, 0.9, 1.0), mats["cream"], root)
	# Decorative ceiling fixtures and warm pools of light in the rooms.
	for p in [Vector3(-5.0, 3.55, -2.0), Vector3(7.0, 3.55, -2.0), Vector3(-7.0, 8.25, 2.0), Vector3(7.0, 8.25, 3.0), Vector3(8.0, 8.25, -7.0)]:
		_mesh_box("RecessedCeilingLight", p, Vector3(0.7, 0.08, 0.7), mats["warm_glow"], root)
		_villa_point_light(root, p + Vector3(0, -0.45, 0), 0.85, 6.5)
	_mesh_box("LivingPendantStem", Vector3(-5.0, 3.1, -2.0), Vector3(0.08, 0.7, 0.08), mats["lux_trim"], root)
	_mesh_box("LivingPendantShade", Vector3(-5.0, 2.7, -2.0), Vector3(1.0, 0.18, 1.0), mats["warm_glow"], root)
	# Garden path lights, pool underwater lights and a layered planting bed.
	for x in [-5.0, 0.0, 5.0]:
		for z in [-22.0, -18.0]:
			_mesh_box("GardenPathPaver", Vector3(x, 0.22, z), Vector3(2.2, 0.12, 1.6), mats["lux_stone"], root)
			_villa_point_light(root, Vector3(x, 0.8, z), 0.35, 3.5)
	for z in [-5.0, 0.0, 5.0]:
		_villa_point_light(root, Vector3(16.0, 0.55, z), 0.55, 4.0)
	_mesh_box("GardenRaisedPlanter", Vector3(-21.0, 0.5, 1.0), Vector3(7.0, 0.9, 14.0), mats["terracotta"], root)
	for z in [-4.0, 0.0, 4.0]:
		_potted_plant(root, Vector3(-21.0, 1.0, z))
	# External utility details: rainwater downpipes, AC condenser and roof tank base.
	for side in [-1.0, 1.0]:
		_mesh_box("RainwaterDownpipe", Vector3(side * 13.85, 2.1, 9.5), Vector3(0.12, 4.1, 0.12), mats["metal"], root)
	_mesh_box("ACOutdoorUnit", Vector3(11.5, 1.2, 10.0), Vector3(1.8, 1.1, 0.8), mats["metal"], root)
	_mesh_box("RoofTankPlinth", Vector3(8.0, 8.9, 6.0), Vector3(2.8, 0.35, 2.8), mats["lux_stone"], root)

func _villa_point_light(parent: Node3D, local_pos: Vector3, energy: float, range_value: float) -> void:
	var light := OmniLight3D.new()
	light.position = local_pos
	light.light_color = Color(1.0, 0.72, 0.43)
	light.light_energy = energy
	light.omni_range = range_value
	light.shadow_enabled = true
	parent.add_child(light)

func _build_house(center: Vector3, index: int) -> void:
	var root := Node3D.new()
	root.name = "Residential_House_%02d" % index
	root.position = center
	add_child(root)
	var w := 15.0 if index % 3 == 0 else 12.0
	var d := 13.0 if index % 2 == 0 else 11.0
	var wall_mat: Material = mats["sand"] if index % 4 == 0 else (mats["peach"] if index % 4 == 1 else (mats["cream"] if index % 4 == 2 else mats["brick"]))
	var accent_mat: Material = mats["terracotta"] if index % 2 == 0 else mats["trim"]

	# Plot, raised stone plinth and floor.
	_mesh_box("PlotGround", Vector3(0, 0.06, 0), Vector3(22, 0.12, 22), mats["grass"], root)
	_mesh_box("StonePlinth", Vector3(0, 0.28, 0), Vector3(w + 0.8, 0.5, d + 0.8), mats["concrete"], root)
	_mesh_box("InteriorFloor", Vector3(0, 0.55, 0), Vector3(w, 0.12, d), mats["cream"], root)

	# Four walls with a real front entrance opening.
	_mesh_box("BackWall", Vector3(0, 2.25, d * 0.5), Vector3(w, 3.4, 0.35), wall_mat, root)
	_mesh_box("LeftWall", Vector3(-w * 0.5, 2.25, 0), Vector3(0.35, 3.4, d), wall_mat, root)
	_mesh_box("RightWall", Vector3(w * 0.5, 2.25, 0), Vector3(0.35, 3.4, d), wall_mat, root)
	_mesh_box("FrontLeft", Vector3(-w * 0.32, 2.25, -d * 0.5), Vector3(w * 0.36, 3.4, 0.35), wall_mat, root)
	_mesh_box("FrontRight", Vector3(w * 0.32, 2.25, -d * 0.5), Vector3(w * 0.36, 3.4, 0.35), wall_mat, root)
	_mesh_box("FrontHeader", Vector3(0, 3.65, -d * 0.5), Vector3(w * 0.28, 0.6, 0.35), wall_mat, root)

	# Painted facade bands, corner trims and roof parapet break up the plain box silhouette.
	_mesh_box("FrontLowerAccent", Vector3(0, 0.95, -d * 0.5 - 0.20), Vector3(w - 0.5, 0.22, 0.10), accent_mat, root)
	_mesh_box("FrontTopBand", Vector3(0, 3.78, -d * 0.5 - 0.22), Vector3(w + 0.15, 0.20, 0.20), mats["cream"], root)
	for side in [-1.0, 1.0]:
		_mesh_box("FacadeCornerTrim", Vector3(side * (w * 0.5 - 0.18), 2.2, -d * 0.5 - 0.22), Vector3(0.18, 3.2, 0.16), accent_mat, root)
	_mesh_box("RoofSlab", Vector3(0, 4.05, 0), Vector3(w + 1.0, 0.35, d + 1.0), mats["roof"], root)
	_mesh_box("ParapetFront", Vector3(0, 4.52, -d * 0.5), Vector3(w + 0.9, 0.65, 0.35), accent_mat, root)
	_mesh_box("ParapetBack", Vector3(0, 4.52, d * 0.5), Vector3(w + 0.9, 0.65, 0.35), accent_mat, root)
	_mesh_box("ParapetLeft", Vector3(-w * 0.5, 4.52, 0), Vector3(0.35, 0.65, d + 0.6), accent_mat, root)
	_mesh_box("ParapetRight", Vector3(w * 0.5, 4.52, 0), Vector3(0.35, 0.65, d + 0.6), accent_mat, root)

	# Front porch: shaded canopy, columns, tiled steps and a detailed timber door.
	_mesh_box("PorchCanopy", Vector3(0, 3.15, -d * 0.5 - 1.25), Vector3(5.8, 0.24, 2.8), mats["roof"], root)
	for side in [-1.0, 1.0]:
		_mesh_box("PorchColumn", Vector3(side * 2.55, 1.65, -d * 0.5 - 2.35), Vector3(0.32, 3.0, 0.32), mats["cream"], root)
		_mesh_box("ColumnBase", Vector3(side * 2.55, 0.25, -d * 0.5 - 2.35), Vector3(0.55, 0.30, 0.55), mats["terracotta"], root)
	_mesh_box("EntranceStep1", Vector3(0, 0.25, -d * 0.5 - 1.0), Vector3(3.2, 0.25, 1.0), mats["concrete"], root)
	_mesh_box("EntranceStep2", Vector3(0, 0.12, -d * 0.5 - 1.65), Vector3(3.6, 0.18, 0.55), mats["cream"], root)
	var door := _make_panel(root, Vector3(-0.65, 0.62, -d * 0.5 - 0.2), Vector3(1.3, 2.25, 0.14), Color(0.24, 0.12, 0.055), 100, "Main door")
	for py in [0.35, 1.05, 1.72]:
		_mesh_box("DoorInsetPanel", Vector3(0, py, -0.09), Vector3(0.82, 0.42, 0.035), mats["wood"], door)
	_mesh_box("DoorHandle", Vector3(0.48, 1.05, -0.13), Vector3(0.07, 0.22, 0.08), mats["paint_yellow"], door)

	# Windows have deep reveals, metal frames, sills and visible security grilles.
	_make_window(root, Vector3(-w * 0.27, 2.45, -d * 0.5 - 0.2))
	_make_window(root, Vector3(w * 0.27, 2.45, -d * 0.5 - 0.2))
	for wx in [-w * 0.27, w * 0.27]:
		for gx in [-0.48, -0.16, 0.16, 0.48]:
			_mesh_box("WindowSecurityGrille", Vector3(wx + gx, 2.45, -d * 0.5 - 0.42), Vector3(0.045, 1.12, 0.06), mats["metal"], root)
		_mesh_box("WindowGrilleCrossbar", Vector3(wx, 2.45, -d * 0.5 - 0.43), Vector3(1.05, 0.05, 0.06), mats["metal"], root)

	# Interior: room divider, bed, bedding, wardrobe, kitchen counter, sink and dining set.
	_mesh_box("RoomDivider", Vector3(w * 0.12, 1.8, 1.2), Vector3(0.18, 2.5, d * 0.48), mats["cream"], root)
	_mesh_box("BedroomBedBase", Vector3(-w * 0.22, 0.95, 2.2), Vector3(3.2, 0.65, 2.4), mats["wood"], root)
	_mesh_box("BedMattress", Vector3(-w * 0.22, 1.35, 2.2), Vector3(3.0, 0.22, 2.2), mats["fabric"], root)
	_mesh_box("BedPillow", Vector3(-w * 0.22, 1.50, 1.35), Vector3(1.0, 0.18, 0.55), mats["cream"], root)
	_mesh_box("Wardrobe", Vector3(-w * 0.40, 1.65, 4.4), Vector3(1.5, 2.2, 0.8), mats["wood"], root)
	_mesh_box("KitchenCounter", Vector3(w * 0.27, 1.15, -2.8), Vector3(2.5, 1.2, 1.0), mats["wood"], root)
	_mesh_box("KitchenWorktop", Vector3(w * 0.27, 1.80, -2.8), Vector3(2.65, 0.12, 1.08), mats["trim"], root)
	_mesh_box("DiningTable", Vector3(0, 1.0, -1.0), Vector3(1.8, 0.15, 1.2), mats["wood"], root)
	for dx in [-0.65, 0.65]:
		for dz in [-0.35, 0.35]:
			_mesh_box("DiningTableLeg", Vector3(dx, 0.55, -1.0 + dz), Vector3(0.10, 0.8, 0.10), mats["wood"], root)

	# Yard boundary, sliding-style metal gate, drain cover, plants and roof water tank.
	_boundary(root, 21.0, 21.0, 1.0)
	_make_gate(root, Vector3(0, 0.0, -11.0), 3.2)
	_mesh_box("DrainChannel", Vector3(0, 0.12, -11.4), Vector3(21, 0.12, 0.45), mats["metal"], root)
	_mesh_box("RoofWaterTank", Vector3(w * 0.30, 5.35, d * 0.22), Vector3(1.8, 1.3, 1.8), mats["trim"], root)
	_mesh_box("HouseNumberPlate", Vector3(w * 0.36, 2.7, -d * 0.5 - 0.25), Vector3(0.9, 0.5, 0.10), mats["metal"], root)
	_label_mesh("%02d" % (index + 1), Vector3(w * 0.36, 2.7, -d * 0.5 - 0.32), root)
	for side in [-1.0, 1.0]:
		_rock(Vector3(side * 8.0, 0.35, 8.5), Vector3(0.7, 0.55, 0.8), root)
		_tree(Vector3(side * 7.0, 0.0, 7.0), root)
		_potted_plant(root, Vector3(side * 3.8, 0.0, -d * 0.5 - 2.0))
	_mesh_box("WallLight", Vector3(0, 2.95, -d * 0.5 - 0.32), Vector3(0.35, 0.28, 0.16), mats["paint_yellow"], root)

func _potted_plant(parent: Node3D, pos: Vector3) -> void:
	var pot := MeshInstance3D.new()
	var pot_mesh := CylinderMesh.new()
	pot_mesh.top_radius = 0.32
	pot_mesh.bottom_radius = 0.22
	pot_mesh.height = 0.55
	pot.mesh = pot_mesh
	pot.position = pos + Vector3(0, 0.28, 0)
	pot.material_override = mats["ceramic"]
	parent.add_child(pot)
	var leaves := MeshInstance3D.new()
	var leaf_mesh := SphereMesh.new()
	leaf_mesh.radius = 0.42
	leaf_mesh.height = 0.9
	leaves.mesh = leaf_mesh
	leaves.position = pos + Vector3(0, 0.85, 0)
	leaves.material_override = mats["leaf"]
	parent.add_child(leaves)

func _boundary(root: Node3D, width: float, depth: float, height: float) -> void:
	var t := 0.25
	_mesh_box("BoundaryBack", Vector3(0, height * 0.5, depth * 0.5), Vector3(width, height, t), mats["white"], root)
	_mesh_box("BoundaryLeft", Vector3(-width * 0.5, height * 0.5, 0), Vector3(t, height, depth), mats["white"], root)
	_mesh_box("BoundaryRight", Vector3(width * 0.5, height * 0.5, 0), Vector3(t, height, depth), mats["white"], root)

func _make_gate(root: Node3D, local_pos: Vector3, opening: float) -> void:
	_mesh_box("GatePostLeft", local_pos + Vector3(-opening * 0.5 - 0.25, 1.1, 0), Vector3(0.5, 2.2, 0.5), mats["concrete"], root)
	_mesh_box("GatePostRight", local_pos + Vector3(opening * 0.5 + 0.25, 1.1, 0), Vector3(0.5, 2.2, 0.5), mats["concrete"], root)
	var gate := _make_panel(root, local_pos + Vector3(-opening * 0.5, 0.0, 0.0), Vector3(opening, 1.8, 0.16), Color(0.16,0.19,0.2), 105, "Gate")
	for i in range(7):
		_mesh_box("GateBar", Vector3(opening * (float(i) / 6.0), 0.95, 0.0), Vector3(0.09, 1.7, 0.18), mats["metal"], gate)

func _make_window(root: Node3D, local_pos: Vector3) -> void:
	_mesh_box("WindowFrame", local_pos + Vector3(0, 0, -0.04), Vector3(1.65, 1.15, 0.16), mats["metal"], root)
	var window := _make_panel(root, local_pos + Vector3(-0.72, -0.53, -0.13), Vector3(0.72, 1.05, 0.07), Color(0.18,0.42,0.52,0.72), 70, "Window")
	window.open_angle_degrees = 65
	_mesh_box("WindowSill", local_pos + Vector3(0, -0.62, -0.12), Vector3(1.9, 0.12, 0.32), mats["white"], root)

func _make_panel(root: Node3D, pos: Vector3, size: Vector3, color: Color, angle: float, panel_label: String) -> SwingPanel:
	var panel := SwingPanel.new()
	panel.position = pos
	panel.panel_size = size
	panel.panel_color = color
	panel.open_angle_degrees = angle
	panel.label = panel_label
	root.add_child(panel)
	return panel

func _make_street_furniture() -> void:
	for z in range(-220, 221, 55):
		_lamp(Vector3(11.5, 0, float(z)))
		_lamp(Vector3(-11.5, 0, float(z)))
	for x in range(-220, 221, 55):
		_lamp(Vector3(float(x), 0, 11.5))
		_lamp(Vector3(float(x), 0, -11.5))
	for z in [-145.0, -110.0, 110.0, 145.0]:
		for x in [-145.0, 145.0]:
			_tree(Vector3(x, 0, z))
	# Small planted traffic islands and scattered stones.
	_mesh_box("CentralTrafficIsland", Vector3(0, 0.15, 0), Vector3(3.0, 0.3, 3.0), mats["concrete"])
	_tree(Vector3(0, 0, 0))
	for i in range(55):
		var px := randf_range(-245.0, 245.0)
		var pz := randf_range(-245.0, 245.0)
		if absf(px) > 18.0 and absf(pz) > 18.0:
			_rock(Vector3(px, 0.0, pz), Vector3(randf_range(0.25,0.8), randf_range(0.2,0.6), randf_range(0.25,0.8)))

func _lamp(pos: Vector3) -> void:
	_static_box("StreetLampPole", pos + Vector3(0, 3.0, 0), Vector3(0.14, 6.0, 0.14), mats["metal"])
	_mesh_box("LampArm", pos + Vector3(0.8, 5.7, 0), Vector3(1.7, 0.12, 0.12), mats["metal"])
	_mesh_box("LampHead", pos + Vector3(1.55, 5.6, 0), Vector3(0.55, 0.18, 0.35), mats["paint_yellow"])

func _tree(pos: Vector3, parent: Node3D = null) -> void:
	var holder := Node3D.new()
	holder.position = pos
	if parent == null:
		add_child(holder)
	else:
		parent.add_child(holder)
	_mesh_box("TreeTrunk", Vector3(0, 1.3, 0), Vector3(0.45, 2.6, 0.45), mats["wood"], holder)
	var crown := MeshInstance3D.new()
	var sphere := SphereMesh.new()
	sphere.radius = 1.9
	sphere.height = 3.8
	crown.mesh = sphere
	crown.position = Vector3(0, 3.4, 0)
	crown.material_override = mats["grass"]
	holder.add_child(crown)

func _rock(pos: Vector3, size: Vector3, parent: Node3D = null) -> void:
	var mesh := MeshInstance3D.new()
	var sphere := SphereMesh.new()
	sphere.radius = 0.5
	sphere.height = 1.0
	mesh.mesh = sphere
	mesh.scale = size
	mesh.position = pos
	mesh.material_override = mats["concrete"]
	if parent == null:
		add_child(mesh)
	else:
		parent.add_child(mesh)

func _label_mesh(text_value: String, pos: Vector3, parent: Node3D) -> void:
	var label := Label3D.new()
	label.text = text_value
	label.position = pos
	label.font_size = 48
	label.outline_size = 10
	label.modulate = Color(1.0, 0.92, 0.55)
	label.pixel_size = 0.012
	parent.add_child(label)

func _mesh_box(name_value: String, pos: Vector3, size: Vector3, material: Material, parent: Node3D = null) -> MeshInstance3D:
	# Visual mesh and matching collision are grouped together so walls, props and furniture
	# have physical presence instead of being decorative pictures.
	var body := StaticBody3D.new()
	body.name = name_value + "_Physics"
	body.position = pos
	var mesh_instance := MeshInstance3D.new()
	mesh_instance.name = name_value
	var box := BoxMesh.new()
	box.size = size
	mesh_instance.mesh = box
	mesh_instance.material_override = material
	body.add_child(mesh_instance)
	var collision := CollisionShape3D.new()
	var shape := BoxShape3D.new()
	shape.size = size
	collision.shape = shape
	body.add_child(collision)
	if parent == null:
		add_child(body)
	else:
		parent.add_child(body)
	return mesh_instance

func _static_box(name_value: String, pos: Vector3, size: Vector3, material: Material) -> StaticBody3D:
	var body := StaticBody3D.new()
	body.name = name_value
	body.position = pos
	var mesh_instance := MeshInstance3D.new()
	var box := BoxMesh.new()
	box.size = size
	mesh_instance.mesh = box
	mesh_instance.material_override = material
	body.add_child(mesh_instance)
	var collision := CollisionShape3D.new()
	var shape := BoxShape3D.new()
	shape.size = size
	collision.shape = shape
	body.add_child(collision)
	add_child(body)
	return body

func _spawn_player() -> void:
	var player := CharacterBody3D.new()
	player.set_script(PLAYER_SCRIPT)
	player.name = "Player"
	player.position = Vector3(0, 0.2, 24)
	add_child(player)

