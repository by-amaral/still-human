extends SceneTree

# Ferramenta de importação: recorta materiais e registra regiões do atlas.
# Não roda durante o jogo. Os originais e seu canal alpha são preservados.
func _initialize() -> void:
	var names := ["table", "chair", "bed", "cabinet", "kitchen", "research", "turntable", "crates", "generator", "car", "rubble", "weeds", "repaired_chair", "photo", "barricade", "microscope"]
	var atlas := Image.load_from_file("res://assets/sources/household_atlas.png")
	var metadata := {}
	for index in names.size():
		var cell := Rect2i(index % 4 * atlas.get_width() / 4, index / 4 * atlas.get_height() / 4, atlas.get_width() / 4, atlas.get_height() / 4)
		var used := visible_bounds(atlas.get_region(cell))
		var region := Rect2i(cell.position + used.position, used.size)
		write_region(names[index], "household_atlas.png", region)
		metadata[names[index]] = [region.position.x, region.position.y, region.size.x, region.size.y]
	var neville := Image.load_from_file("res://assets/sources/neville.png")
	var neville_bounds := visible_bounds(neville)
	write_region("neville", "neville.png", neville_bounds)
	metadata["neville"] = [neville_bounds.position.x, neville_bounds.position.y, neville_bounds.size.x, neville_bounds.size.y]
	var surfaces := Image.load_from_file("res://assets/sources/material_atlas.png")
	var materials := ["wood", "kitchen_tile", "asphalt", "sidewalk", "earth", "plaster"]
	for index in materials.size():
		var cell := Rect2i(index % 3 * surfaces.get_width() / 3, index / 3 * surfaces.get_height() / 2, surfaces.get_width() / 3, surfaces.get_height() / 2)
		# Dois pixels de margem evitam amostrar o material vizinho.
		surfaces.get_region(cell.grow(-2)).save_png("res://assets/surfaces/" + materials[index] + ".png")
	FileAccess.open("res://assets/sources/regions.json", FileAccess.WRITE).store_string(JSON.stringify(metadata, "\t"))
	print("Atlas: ", atlas.get_size(), "; Neville: ", neville_bounds, "; superfícies: ", surfaces.get_size())
	quit()


func visible_bounds(image: Image) -> Rect2i:
	# Resíduos quase transparentes não devem deslocar o pivô do sprite.
	var minimum := image.get_size()
	var maximum := Vector2i.ZERO
	for y in image.get_height():
		for x in image.get_width():
			if image.get_pixel(x, y).a > 0.15:
				minimum = minimum.min(Vector2i(x, y))
				maximum = maximum.max(Vector2i(x, y))
	return Rect2i(minimum, maximum - minimum + Vector2i.ONE).grow(2).intersection(Rect2i(Vector2i.ZERO, image.get_size()))


func write_region(asset_name: String, source: String, region: Rect2i) -> void:
	var content := "[gd_resource type=\"AtlasTexture\" load_steps=2 format=3]\n\n[ext_resource type=\"Texture2D\" path=\"res://assets/sources/%s\" id=\"1\"]\n\n[resource]\natlas = ExtResource(\"1\")\nregion = Rect2(%d, %d, %d, %d)\nfilter_clip = true\n" % [source, region.position.x, region.position.y, region.size.x, region.size.y]
	FileAccess.open("res://assets/atlas/" + asset_name + ".tres", FileAccess.WRITE).store_string(content)
