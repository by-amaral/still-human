extends SceneTree
func bounds(image: Image) -> Rect2i:
	var low := image.get_size()
	var high := Vector2i.ZERO
	for y in image.get_height():
		for x in image.get_width():
			if image.get_pixel(x,y).a > 0.15:
				low = low.min(Vector2i(x,y))
				high = high.max(Vector2i(x,y))
	return Rect2i(low, high-low+Vector2i.ONE).grow(1).intersection(Rect2i(Vector2i.ZERO,image.get_size()))
func _initialize() -> void:
	var metadata := {}
	for group in [["lived_in_atlas.png",4,["dressed_table","armchair","pantry","wool_bed","cooking_counter","lit_research","backpack","supplies","bins","bicycle","barrel","bench","laundry","boards","lamp","leaves"]],["neville_parts.png",2,["torso","left_boot","right_boot","shadow"]]]:
		var img := Image.load_from_file("res://assets/sources/"+group[0])
		var columns: int = group[1]
		for i in group[2].size():
			var cell := Rect2i(i%columns*img.get_width()/columns,i/columns*img.get_height()/columns,img.get_width()/columns,img.get_height()/columns)
			var used := bounds(img.get_region(cell))
			var region := Rect2i(cell.position+used.position,used.size)
			metadata[group[2][i]] = [region.position.x,region.position.y,region.size.x,region.size.y]
			var content := "[gd_resource type=\"AtlasTexture\" load_steps=2 format=3]\n\n[ext_resource type=\"Texture2D\" path=\"res://assets/sources/%s\" id=\"1\"]\n\n[resource]\natlas = ExtResource(\"1\")\nregion = Rect2(%d, %d, %d, %d)\nfilter_clip = true\n" % [group[0],region.position.x,region.position.y,region.size.x,region.size.y]
			FileAccess.open("res://assets/atlas/"+group[2][i]+".tres",FileAccess.WRITE).store_string(content)
	FileAccess.open("res://assets/sources/revision_regions.json",FileAccess.WRITE).store_string(JSON.stringify(metadata,"\t"))
	var paper := Image.load_from_file("res://assets/sources/journal_paper.png")
	print("PAPER ",paper.get_size()," alpha=",paper.detect_alpha()," corner=",paper.get_pixel(0,0))
	quit()
