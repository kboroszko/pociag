class_name VintageIcons
extends RefCounted
## Vector-style procedural canvas drawing helpers for vintage Orient Express icons and inspect close-ups.

const CREAM := Color(0.96, 0.91, 0.81, 1.0)
const GOLD := Color(0.94, 0.77, 0.34, 1.0)
const GOLD_DARK := Color(0.65, 0.48, 0.18, 1.0)
const VELVET := Color(0.68, 0.12, 0.16, 1.0)
const MAHOGANY := Color(0.28, 0.12, 0.08, 1.0)
const STEEL := Color(0.72, 0.76, 0.82, 1.0)
const INK := Color(0.14, 0.11, 0.10, 1.0)
const BLUE_CURTAIN := Color(0.16, 0.30, 0.58, 1.0)


static func draw_icon(canvas: CanvasItem, icon_id: String, rect: Rect2, tint: Color = CREAM) -> void:
	var c: Vector2 = rect.get_center()
	var r: float = minf(rect.size.x, rect.size.y) * 0.36

	match icon_id:
		"hand":
			# Stylized gloved hand / pickup palm
			canvas.draw_rect(Rect2(c.x - r * 0.44, c.y - r * 0.05, r * 0.88, r * 0.72), tint, true)
			for i: int in range(4):
				var fx: float = c.x - r * 0.38 + float(i) * (r * 0.25)
				var fh: float = r * (0.58 if (i == 1 or i == 2) else 0.46)
				canvas.draw_rect(Rect2(fx, c.y - r * 0.08 - fh, r * 0.16, fh + r * 0.1), tint, true)
			canvas.draw_rect(Rect2(c.x - r * 0.66, c.y + r * 0.06, r * 0.28, r * 0.32), tint, true)
		"inspect":
			# Magnifying glass
			var glass_c: Vector2 = c + Vector2(-r * 0.14, -r * 0.14)
			var gr: float = r * 0.48
			canvas.draw_circle(glass_c, gr * 0.82, Color(0.45, 0.72, 0.88, 0.25))
			canvas.draw_arc(glass_c, gr, 0.0, TAU, 24, GOLD, maxf(2.5, r * 0.18), true)
			var handle_start: Vector2 = glass_c + Vector2(gr * 0.72, gr * 0.72)
			var handle_end: Vector2 = c + Vector2(r * 0.78, r * 0.78)
			canvas.draw_line(handle_start, handle_end, tint, maxf(3.0, r * 0.22), true)
		"push_pull":
			# Open palm with bidirectional arrows
			canvas.draw_line(Vector2(c.x - r * 0.88, c.y), Vector2(c.x + r * 0.88, c.y), GOLD, maxf(2.2, r * 0.14), true)
			canvas.draw_polygon(PackedVector2Array([
				Vector2(c.x - r * 0.96, c.y),
				Vector2(c.x - r * 0.62, c.y - r * 0.26),
				Vector2(c.x - r * 0.62, c.y + r * 0.26),
			]), PackedColorArray([GOLD, GOLD, GOLD]))
			canvas.draw_polygon(PackedVector2Array([
				Vector2(c.x + r * 0.96, c.y),
				Vector2(c.x + r * 0.62, c.y - r * 0.26),
				Vector2(c.x + r * 0.62, c.y + r * 0.26),
			]), PackedColorArray([GOLD, GOLD, GOLD]))
			canvas.draw_rect(Rect2(c.x - r * 0.30, c.y - r * 0.30, r * 0.60, r * 0.60), tint, true)
			canvas.draw_rect(Rect2(c.x - r * 0.30, c.y - r * 0.30, r * 0.60, r * 0.60), GOLD_DARK, false, 2.0)
		"release":
			# Downward release / drop X mark
			var d: float = r * 0.48
			canvas.draw_line(c + Vector2(-d, -d), c + Vector2(d, d), GOLD, maxf(2.8, r * 0.20), true)
			canvas.draw_line(c + Vector2(d, -d), c + Vector2(-d, d), GOLD, maxf(2.8, r * 0.20), true)
		"hint":
			# Question mark / lantern spark
			canvas.draw_arc(c + Vector2(0, -r * 0.22), r * 0.32, PI * 0.9, TAU + PI * 0.22, 16, tint, maxf(2.4, r * 0.18), true)
			canvas.draw_line(c + Vector2(0, r * 0.08), c + Vector2(0, r * 0.32), tint, maxf(2.4, r * 0.18), true)
			canvas.draw_circle(c + Vector2(0, r * 0.58), maxf(2.0, r * 0.11), GOLD)
		"settings":
			# Vintage brass gear
			canvas.draw_arc(c, r * 0.45, 0.0, TAU, 18, tint, maxf(2.6, r * 0.20), true)
			for i: int in range(8):
				var ang: float = float(i) * (TAU / 8.0)
				var p1: Vector2 = c + Vector2(cos(ang), sin(ang)) * r * 0.48
				var p2: Vector2 = c + Vector2(cos(ang), sin(ang)) * r * 0.78
				canvas.draw_line(p1, p2, GOLD, maxf(2.6, r * 0.18), true)
		"screwdriver":
			# Red handle + steel shaft
			canvas.draw_line(c + Vector2(-r * 0.72, r * 0.72), c + Vector2(-r * 0.10, r * 0.10), VELVET, maxf(5.5, r * 0.38), true)
			canvas.draw_line(c + Vector2(-r * 0.10, r * 0.10), c + Vector2(r * 0.06, -r * 0.06), GOLD, maxf(4.5, r * 0.28), true)
			canvas.draw_line(c + Vector2(r * 0.06, -r * 0.06), c + Vector2(r * 0.76, -r * 0.76), STEEL, maxf(2.5, r * 0.14), true)
		"small_key", "carriage2_key", "dining_key", "greenhouse_key", "clock_key", "storage_key", "library_key", "aquarium_key", "music_key", "observatory_key", "laundry_key", "elevator_key", "gallery_key", "lab_key", "exit_key":
			var key_col: Color = GOLD if icon_id == "small_key" else Color(1.0, 0.88, 0.45)
			var bow: Vector2 = c + Vector2(-r * 0.44, r * 0.15)
			canvas.draw_arc(bow, r * 0.30, 0.0, TAU, 16, key_col, maxf(2.6, r * 0.18), true)
			var tip: Vector2 = c + Vector2(r * 0.68, -r * 0.45)
			canvas.draw_line(bow + Vector2(r * 0.22, -r * 0.12), tip, key_col, maxf(2.6, r * 0.18), true)
			canvas.draw_line(tip, tip + Vector2(r * 0.10, r * 0.28), key_col, maxf(2.4, r * 0.16), true)
			canvas.draw_line(tip - Vector2(r * 0.20, -r * 0.10), tip - Vector2(r * 0.10, -r * 0.34), key_col, maxf(2.4, r * 0.16), true)
		"fuse", "spare_fuse":
			# Ceramic & brass cylindrical fuse
			canvas.draw_line(c + Vector2(-r * 0.62, r * 0.38), c + Vector2(r * 0.62, -r * 0.38), CREAM, maxf(6.0, r * 0.44), true)
			canvas.draw_line(c + Vector2(-r * 0.68, r * 0.42), c + Vector2(-r * 0.42, r * 0.26), GOLD, maxf(6.5, r * 0.48), true)
			canvas.draw_line(c + Vector2(r * 0.42, -r * 0.26), c + Vector2(r * 0.68, -r * 0.42), GOLD, maxf(6.5, r * 0.48), true)
			canvas.draw_line(c + Vector2(-r * 0.20, r * 0.12), c + Vector2(r * 0.20, -r * 0.12), VELVET, maxf(2.0, r * 0.14), true)
		"heavy_weight", "weight_10", "weight_20", "weight_30":
			# Heavy brass/iron weight
			var top_w: float = r * 0.44
			var bot_w: float = r * 0.68
			var pts := PackedVector2Array([
				Vector2(c.x - top_w, c.y - r * 0.30),
				Vector2(c.x + top_w, c.y - r * 0.30),
				Vector2(c.x + bot_w, c.y + r * 0.64),
				Vector2(c.x - bot_w, c.y + r * 0.64),
			])
			canvas.draw_polygon(pts, PackedColorArray([GOLD_DARK, GOLD, GOLD_DARK, Color(0.32, 0.24, 0.14)]))
			canvas.draw_arc(c + Vector2(0, -r * 0.50), r * 0.22, 0.0, TAU, 14, GOLD, maxf(2.5, r * 0.16), true)
		"wires":
			for wi: int in range(3):
				var wcol: Color = [VELVET, Color(0.24, 0.58, 0.88), GOLD][wi]
				var wy: float = c.y + float(wi - 1) * r * 0.36
				canvas.draw_line(Vector2(c.x - r * 0.72, wy), Vector2(c.x + r * 0.72, wy), wcol, maxf(2.8, r * 0.18), true)
				canvas.draw_circle(Vector2(c.x - r * 0.72, wy), r * 0.12, GOLD)
				canvas.draw_circle(Vector2(c.x + r * 0.72, wy), r * 0.12, GOLD)
		"pump_handle":
			canvas.draw_line(c + Vector2(-r * 0.55, r * 0.55), c + Vector2(r * 0.35, -r * 0.35), GOLD, maxf(3.6, r * 0.24), true)
			canvas.draw_line(c + Vector2(r * 0.10, -r * 0.60), c + Vector2(r * 0.60, -r * 0.10), VELVET, maxf(4.0, r * 0.28), true)
		"gear_small", "gear_medium", "gear_large", "drive_gear":
			var gr: float = r * (0.42 if icon_id == "gear_small" else (0.56 if icon_id == "gear_medium" else 0.70))
			var gcol: Color = GOLD if icon_id != "gear_medium" else STEEL
			canvas.draw_arc(c, gr * 0.68, 0.0, TAU, 18, gcol, maxf(2.8, r * 0.20), true)
			for i: int in range(8):
				var ang: float = float(i) * (TAU / 8.0)
				canvas.draw_line(c + Vector2(cos(ang), sin(ang)) * gr * 0.68, c + Vector2(cos(ang), sin(ang)) * gr, gcol, maxf(2.4, r * 0.16), true)
		"clock_hand", "clock_hand_2":
			canvas.draw_line(c + Vector2(-r * 0.62, r * 0.50), c + Vector2(r * 0.68, -r * 0.55), GOLD, maxf(3.2, r * 0.20), true)
			canvas.draw_circle(c + Vector2(-r * 0.45, r * 0.36), r * 0.16, GOLD)
		"track_piece", "track_piece_2":
			canvas.draw_line(c + Vector2(-r * 0.72, -r * 0.28), c + Vector2(r * 0.72, -r * 0.28), STEEL, maxf(2.6, r * 0.16), true)
			canvas.draw_line(c + Vector2(-r * 0.72, r * 0.28), c + Vector2(r * 0.72, r * 0.28), STEEL, maxf(2.6, r * 0.16), true)
			for ti: int in range(-1, 2):
				var tx: float = c.x + float(ti) * r * 0.48
				canvas.draw_line(Vector2(tx, c.y - r * 0.42), Vector2(tx, c.y + r * 0.42), MAHOGANY, maxf(2.6, r * 0.18), true)
		"mini_loco":
			canvas.draw_rect(Rect2(c.x - r * 0.62, c.y - r * 0.18, r * 1.15, r * 0.48), VELVET, true)
			canvas.draw_rect(Rect2(c.x - r * 0.62, c.y - r * 0.46, r * 0.44, r * 0.32), GOLD, true)
			canvas.draw_rect(Rect2(c.x + r * 0.22, c.y - r * 0.48, r * 0.18, r * 0.32), INK, true)
			canvas.draw_circle(c + Vector2(-r * 0.35, r * 0.40), r * 0.16, GOLD)
			canvas.draw_circle(c + Vector2(r * 0.28, r * 0.40), r * 0.16, GOLD)
		"keycard":
			canvas.draw_rect(Rect2(c.x - r * 0.68, c.y - r * 0.44, r * 1.36, r * 0.88), CREAM, true)
			canvas.draw_rect(Rect2(c.x - r * 0.68, c.y - r * 0.22, r * 1.36, r * 0.20), INK, true)
			canvas.draw_rect(Rect2(c.x - r * 0.50, c.y + r * 0.10, r * 0.34, r * 0.20), GOLD, true)
		"pipe_connector", "pipe_1", "pipe_2", "pipe_3", "coolant_pipe":
			canvas.draw_line(c + Vector2(-r * 0.68, 0.0), c + Vector2(r * 0.68, 0.0), Color(0.84, 0.52, 0.28), maxf(5.0, r * 0.36), true)
			canvas.draw_rect(Rect2(c.x - r * 0.74, c.y - r * 0.28, r * 0.22, r * 0.56), GOLD, true)
			canvas.draw_rect(Rect2(c.x + r * 0.52, c.y - r * 0.28, r * 0.22, r * 0.56), GOLD, true)
		"laundry_delicate", "laundry_linen", "laundry_wool":
			var lcol: Color = CREAM if icon_id == "laundry_linen" else (Color(0.42, 0.68, 0.88) if icon_id == "laundry_delicate" else VELVET)
			canvas.draw_rect(Rect2(c.x - r * 0.56, c.y - r * 0.40, r * 1.12, r * 0.80), lcol, true)
			canvas.draw_rect(Rect2(c.x - r * 0.56, c.y - r * 0.40, r * 1.12, r * 0.80), GOLD_DARK, false, 2.0)
		"splitting_lens":
			var tri := PackedVector2Array([
				c + Vector2(0.0, -r * 0.68),
				c + Vector2(r * 0.66, r * 0.54),
				c + Vector2(-r * 0.66, r * 0.54),
			])
			canvas.draw_polygon(tri, PackedColorArray([Color(0.55, 0.88, 0.98, 0.85), Color(0.45, 0.76, 0.94, 0.85), Color(0.70, 0.95, 1.0, 0.85)]))
			canvas.draw_polyline(PackedVector2Array([tri[0], tri[1], tri[2], tri[0]]), CREAM, 2.2, true)
		"flask_a", "flask_b", "flask_c", "ingredient_kit", "ticket_stamped":
			canvas.draw_circle(c + Vector2(0.0, r * 0.22), r * 0.45, Color(0.32, 0.82, 0.62, 0.85))
			canvas.draw_rect(Rect2(c.x - r * 0.16, c.y - r * 0.64, r * 0.32, r * 0.52), CREAM, true)
			canvas.draw_arc(c + Vector2(0.0, r * 0.22), r * 0.45, 0.0, TAU, 18, CREAM, 2.2, true)
		"fragments", "painting_pieces", "letter_blocks", "clue_tokens":
			for pi: int in range(3):
				var off := Vector2((float(pi) - 1.0) * r * 0.34, (float(pi % 2) - 0.5) * r * 0.24)
				canvas.draw_rect(Rect2(c + off - Vector2(r * 0.26, r * 0.28), Vector2(r * 0.52, r * 0.56)), CREAM, true)
				canvas.draw_rect(Rect2(c + off - Vector2(r * 0.26, r * 0.28), Vector2(r * 0.52, r * 0.56)), GOLD_DARK, false, 1.8)
		_:
			canvas.draw_circle(c, r * 0.45, GOLD)


static func draw_inspect_closeup(canvas: CanvasItem, art_id: String, rect: Rect2, font: Font = null) -> void:
	# Rich dark velvet / mahogany backdrop frame
	canvas.draw_rect(rect, Color(0.11, 0.08, 0.07, 1.0), true)
	canvas.draw_rect(rect.grow(-4.0), Color(0.16, 0.11, 0.09, 1.0), true)
	canvas.draw_rect(rect.grow(-4.0), GOLD_DARK, false, 2.0)

	var c: Vector2 = rect.get_center()
	var s: float = minf(rect.size.x, rect.size.y) * 0.42

	match art_id:
		"coffee_cups":
			# Two porcelain cups on saucers with cold coffee
			for dx: float in [-s * 0.46, s * 0.44]:
				var sc: Vector2 = c + Vector2(dx, s * 0.18 if dx < 0 else -s * 0.08)
				canvas.draw_circle(sc, s * 0.36, CREAM)
				canvas.draw_circle(sc, s * 0.25, Color(0.84, 0.80, 0.72))
				canvas.draw_circle(sc, s * 0.20, Color(0.16, 0.08, 0.05))
				canvas.draw_arc(sc + Vector2(s * 0.28, 0.0), s * 0.10, -PI * 0.5, PI * 0.5, 10, CREAM, 3.0)
		"newspaper":
			# Folded newspaper with smudged unreadable date
			var paper_r := Rect2(c.x - s * 0.75, c.y - s * 0.65, s * 1.5, s * 1.3)
			canvas.draw_rect(paper_r, CREAM, true)
			canvas.draw_rect(paper_r, GOLD_DARK, false, 2.0)
			canvas.draw_rect(Rect2(paper_r.position.x + 10, paper_r.position.y + 10, paper_r.size.x - 20, s * 0.24), INK, true)
			for row: int in range(5):
				var y: float = paper_r.position.y + s * 0.45 + float(row) * s * 0.16
				canvas.draw_line(Vector2(paper_r.position.x + 12, y), Vector2(paper_r.end.x - 14, y), Color(0.35, 0.32, 0.28), 2.5)
			# Ink smudge over date corner
			canvas.draw_circle(Vector2(paper_r.end.x - s * 0.26, paper_r.position.y + s * 0.40), s * 0.16, Color(0.12, 0.10, 0.09, 0.82))
		"wristwatch":
			# Leather strap + brass watch frozen at 11:47
			canvas.draw_rect(Rect2(c.x - s * 0.18, c.y - s * 0.88, s * 0.36, s * 1.76), MAHOGANY, true)
			canvas.draw_circle(c, s * 0.48, GOLD)
			canvas.draw_circle(c, s * 0.40, CREAM)
			canvas.draw_arc(c, s * 0.40, 0.0, TAU, 24, INK, 2.0, true)
			# 11:47 hands
			canvas.draw_line(c, c + Vector2(-s * 0.10, -s * 0.22), INK, 3.5, true)
			canvas.draw_line(c, c + Vector2(-s * 0.24, s * 0.20), INK, 2.5, true)
			canvas.draw_circle(c, 3.0, VELVET)
		"photo_frame":
			# Brass frame with two figures, one face scratched out
			var fr := Rect2(c.x - s * 0.62, c.y - s * 0.74, s * 1.24, s * 1.48)
			canvas.draw_rect(fr, GOLD, true)
			var inner := fr.grow(-8.0)
			canvas.draw_rect(inner, Color(0.84, 0.78, 0.66), true)
			# Left figure intact
			canvas.draw_rect(Rect2(c.x - s * 0.38, c.y - s * 0.05, s * 0.28, s * 0.54), Color(0.24, 0.26, 0.34), true)
			canvas.draw_circle(Vector2(c.x - s * 0.24, c.y - s * 0.24), s * 0.15, Color(0.86, 0.72, 0.58))
			# Right figure with face violently scratched out
			canvas.draw_rect(Rect2(c.x + s * 0.10, c.y - s * 0.05, s * 0.28, s * 0.54), Color(0.28, 0.16, 0.16), true)
			var face_c := Vector2(c.x + s * 0.24, c.y - s * 0.24)
			canvas.draw_circle(face_c, s * 0.15, Color(0.86, 0.72, 0.58))
			for k: int in range(-2, 3):
				canvas.draw_line(face_c + Vector2(-s * 0.16, float(k) * 4.0), face_c + Vector2(s * 0.16, float(-k) * 3.5), INK, 2.6)
		"ticket":
			# Vintage punched ticket with destination crossed out
			var tr := Rect2(c.x - s * 0.80, c.y - s * 0.44, s * 1.60, s * 0.88)
			canvas.draw_rect(tr, Color(0.90, 0.76, 0.38), true)
			canvas.draw_rect(tr, GOLD_DARK, false, 2.0)
			canvas.draw_circle(Vector2(tr.position.x, c.y), 8.0, Color(0.16, 0.11, 0.09))
			canvas.draw_circle(Vector2(tr.end.x, c.y), 8.0, Color(0.16, 0.11, 0.09))
			if font != null:
				canvas.draw_string(font, Vector2(tr.position.x + 16, c.y - 10), "CLASS I PASS", HORIZONTAL_ALIGNMENT_LEFT, -1, 12, INK)
				canvas.draw_string(font, Vector2(tr.position.x + 16, c.y + 18), "DEST: ??????", HORIZONTAL_ALIGNMENT_LEFT, -1, 13, INK)
			canvas.draw_line(Vector2(tr.position.x + 14, c.y + 14), Vector2(tr.end.x - 16, c.y + 10), INK, 4.0)
			canvas.draw_line(Vector2(tr.position.x + 14, c.y + 20), Vector2(tr.end.x - 20, c.y + 18), INK, 3.5)
		"child_drawing":
			# Child's crayon drawing on crumpled paper: train + two stick figures + text
			var dr := Rect2(c.x - s * 0.78, c.y - s * 0.78, s * 1.56, s * 1.56)
			canvas.draw_rect(dr, CREAM, true)
			canvas.draw_rect(dr, GOLD_DARK, false, 2.0)
			# Simple crayon train
			canvas.draw_rect(Rect2(c.x - s * 0.54, c.y - s * 0.42, s * 0.90, s * 0.28), BLUE_CURTAIN, true)
			canvas.draw_circle(Vector2(c.x - s * 0.38, c.y - s * 0.10), s * 0.09, INK)
			canvas.draw_circle(Vector2(c.x + s * 0.16, c.y - s * 0.10), s * 0.09, INK)
			# Two hand-holding stick figures
			for idx: int in range(2):
				var fx: float = c.x - s * 0.22 if idx == 0 else c.x + s * 0.22
				var fy: float = c.y + s * 0.18 if idx == 0 else c.y + s * 0.28
				var col_f: Color = VELVET if idx == 0 else Color(0.18, 0.48, 0.26)
				canvas.draw_circle(Vector2(fx, fy - s * 0.12), s * 0.08, col_f)
				canvas.draw_line(Vector2(fx, fy - s * 0.04), Vector2(fx, fy + s * 0.20), col_f, 2.5)
			canvas.draw_line(Vector2(c.x - s * 0.14, c.y + s * 0.22), Vector2(c.x + s * 0.14, c.y + s * 0.28), INK, 2.0)
			if font != null:
				canvas.draw_string(font, Vector2(dr.position.x + 8, dr.end.y - 10), "\"get off together\"", HORIZONTAL_ALIGNMENT_LEFT, int(dr.size.x - 16), 11, INK)
		"engraved_seat":
			# Mahogany armrest with engraved name
			canvas.draw_rect(Rect2(c.x - s * 0.72, c.y - s * 0.46, s * 1.44, s * 0.92), MAHOGANY, true)
			canvas.draw_rect(Rect2(c.x - s * 0.64, c.y - s * 0.36, s * 1.28, s * 0.72), VELVET, true)
			canvas.draw_rect(Rect2(c.x - s * 0.56, c.y + s * 0.05, s * 1.12, s * 0.28), Color(0.42, 0.24, 0.12), true)
			if font != null:
				canvas.draw_string(font, Vector2(c.x - s * 0.46, c.y + s * 0.25), "CARVED NAME", HORIZONTAL_ALIGNMENT_LEFT, -1, 12, GOLD)
		"mirror":
			# Ornate mirror with lingering ghostly reflection
			var mr := Rect2(c.x - s * 0.50, c.y - s * 0.78, s * 1.00, s * 1.56)
			canvas.draw_rect(mr, GOLD, true)
			canvas.draw_rect(mr.grow(-8.0), Color(0.22, 0.30, 0.38), true)
			canvas.draw_circle(c + Vector2(0, -s * 0.18), s * 0.16, Color(0.75, 0.88, 0.96, 0.45))
			canvas.draw_rect(Rect2(c.x - s * 0.22, c.y, s * 0.44, s * 0.52), Color(0.75, 0.88, 0.96, 0.35), true)
		"window_silhouette":
			# Midnight window with blue curtains & mysterious silhouette
			var wr := Rect2(c.x - s * 0.72, c.y - s * 0.70, s * 1.44, s * 1.40)
			canvas.draw_rect(wr, Color(0.06, 0.10, 0.22), true)
			canvas.draw_circle(c + Vector2(0, -s * 0.16), s * 0.18, Color(0.02, 0.03, 0.06))
			canvas.draw_rect(Rect2(c.x - s * 0.26, c.y + s * 0.02, s * 0.52, s * 0.65), Color(0.02, 0.03, 0.06), true)
			canvas.draw_rect(Rect2(wr.position.x, wr.position.y, s * 0.30, wr.size.y), BLUE_CURTAIN, true)
			canvas.draw_rect(Rect2(wr.end.x - s * 0.30, wr.position.y, s * 0.30, wr.size.y), BLUE_CURTAIN, true)
			canvas.draw_rect(wr, GOLD, false, 3.0)
		"conductor_uniform":
			# Navy jacket with brass buttons
			canvas.draw_rect(Rect2(c.x - s * 0.55, c.y - s * 0.35, s * 1.10, s * 0.95), Color(0.10, 0.15, 0.30), true)
			for row: int in range(3):
				canvas.draw_circle(Vector2(c.x - s * 0.10, c.y - s * 0.10 + float(row) * s * 0.24), 4.5, GOLD)
				canvas.draw_circle(Vector2(c.x + s * 0.10, c.y - s * 0.10 + float(row) * s * 0.24), 4.5, GOLD)
			canvas.draw_rect(Rect2(c.x - s * 0.30, c.y - s * 0.74, s * 0.60, s * 0.26), Color(0.10, 0.15, 0.30), true)
			canvas.draw_rect(Rect2(c.x - s * 0.34, c.y - s * 0.52, s * 0.68, s * 0.08), GOLD, true)
		"luggage_tag":
			# Vintage luggage label
			var tag := Rect2(c.x - s * 0.64, c.y - s * 0.36, s * 1.28, s * 0.72)
			canvas.draw_rect(tag, Color(0.92, 0.84, 0.64), true)
			canvas.draw_rect(tag, VELVET, false, 3.0)
			canvas.draw_circle(Vector2(tag.position.x + 14, c.y), 6.0, GOLD_DARK)
			canvas.draw_line(Vector2(tag.position.x + 28, c.y - 10), Vector2(tag.end.x - 14, c.y - 10), INK, 2.5)
			canvas.draw_line(Vector2(tag.position.x + 28, c.y + 10), Vector2(tag.end.x - 24, c.y + 10), INK, 2.5)
		"cabinet":
			canvas.draw_rect(Rect2(c.x - s * 0.52, c.y - s * 0.72, s * 1.04, s * 1.44), MAHOGANY, true)
			canvas.draw_rect(Rect2(c.x - s * 0.40, c.y - s * 0.58, s * 0.80, s * 0.86), Color(0.45, 0.70, 0.84, 0.45), true)
			canvas.draw_circle(c + Vector2(0, -s * 0.14), s * 0.18, GOLD)
			canvas.draw_rect(Rect2(c.x - s * 0.52, c.y - s * 0.72, s * 1.04, s * 1.44), GOLD, false, 2.5)
		"fuse_box":
			canvas.draw_rect(Rect2(c.x - s * 0.52, c.y - s * 0.64, s * 1.04, s * 1.28), Color(0.24, 0.27, 0.31), true)
			canvas.draw_rect(Rect2(c.x - s * 0.40, c.y - s * 0.50, s * 0.80, s * 1.00), Color(0.14, 0.16, 0.18), true)
			draw_icon(canvas, "fuse", Rect2(c.x - s * 0.36, c.y - s * 0.25, s * 0.42, s * 0.50), CREAM)
			canvas.draw_rect(Rect2(c.x + s * 0.08, c.y - s * 0.18, s * 0.22, s * 0.36), Color(0.45, 0.15, 0.12), false, 2.5)
		"suitcase":
			canvas.draw_rect(Rect2(c.x - s * 0.68, c.y - s * 0.40, s * 1.36, s * 0.88), Color(0.42, 0.20, 0.11), true)
			canvas.draw_rect(Rect2(c.x - s * 0.42, c.y - s * 0.40, s * 0.12, s * 0.88), GOLD_DARK, true)
			canvas.draw_rect(Rect2(c.x + s * 0.30, c.y - s * 0.40, s * 0.12, s * 0.88), GOLD_DARK, true)
			canvas.draw_arc(c + Vector2(0, -s * 0.40), s * 0.20, PI, TAU, 12, GOLD, 3.5)
		"door":
			canvas.draw_rect(Rect2(c.x - s * 0.46, c.y - s * 0.78, s * 0.92, s * 1.56), MAHOGANY, true)
			canvas.draw_rect(Rect2(c.x - s * 0.30, c.y - s * 0.58, s * 0.60, s * 0.54), Color(0.25, 0.42, 0.55, 0.55), true)
			canvas.draw_rect(Rect2(c.x - s * 0.30, c.y - s * 0.58, s * 0.60, s * 0.54), GOLD, false, 2.0)
			canvas.draw_circle(Vector2(c.x + s * 0.28, c.y + s * 0.06), 6.0, GOLD)
		"wall_panel":
			canvas.draw_rect(Rect2(c.x - s * 0.56, c.y - s * 0.68, s * 1.12, s * 1.36), MAHOGANY, true)
			canvas.draw_rect(Rect2(c.x - s * 0.40, c.y - s * 0.52, s * 0.80, s * 1.04), GOLD_DARK, false, 2.5)
			for px: float in [-s * 0.44, s * 0.44]:
				for py: float in [-s * 0.56, s * 0.56]:
					canvas.draw_circle(c + Vector2(px, py), 4.0, GOLD)
		"crate":
			canvas.draw_rect(Rect2(c.x - s * 0.62, c.y - s * 0.62, s * 1.24, s * 1.24), Color(0.58, 0.40, 0.22), true)
			canvas.draw_rect(Rect2(c.x - s * 0.62, c.y - s * 0.62, s * 1.24, s * 1.24), MAHOGANY, false, 4.0)
			canvas.draw_line(Vector2(c.x - s * 0.58, c.y - s * 0.58), Vector2(c.x + s * 0.58, c.y + s * 0.58), MAHOGANY, 4.0)
		"trolley":
			canvas.draw_rect(Rect2(c.x - s * 0.68, c.y + s * 0.16, s * 1.36, s * 0.16), MAHOGANY, true)
			canvas.draw_line(Vector2(c.x - s * 0.56, c.y + s * 0.16), Vector2(c.x - s * 0.56, c.y - s * 0.56), GOLD, 4.0)
			canvas.draw_circle(Vector2(c.x - s * 0.44, c.y + s * 0.42), s * 0.14, INK)
			canvas.draw_circle(Vector2(c.x + s * 0.44, c.y + s * 0.42), s * 0.14, INK)
		"lever":
			canvas.draw_rect(Rect2(c.x - s * 0.44, c.y + s * 0.34, s * 0.88, s * 0.26), Color(0.24, 0.26, 0.29), true)
			canvas.draw_line(Vector2(c.x, c.y + s * 0.34), Vector2(c.x + s * 0.34, c.y - s * 0.46), GOLD, 5.0, true)
			canvas.draw_circle(Vector2(c.x + s * 0.34, c.y - s * 0.46), s * 0.14, VELVET)
		"pressure_plate":
			canvas.draw_rect(Rect2(c.x - s * 0.68, c.y - s * 0.32, s * 1.36, s * 0.64), Color(0.30, 0.33, 0.36), true)
			canvas.draw_rect(Rect2(c.x - s * 0.54, c.y - s * 0.20, s * 1.08, s * 0.40), GOLD, false, 3.0)
		"menu_clue", "note_clue", "manifest", "star_chart", "music_sheet", "recipe", "notebook", "blueprint":
			var pr := Rect2(c.x - s * 0.72, c.y - s * 0.76, s * 1.44, s * 1.52)
			canvas.draw_rect(pr, CREAM, true)
			canvas.draw_rect(pr, GOLD_DARK, false, 2.5)
			canvas.draw_rect(Rect2(pr.position.x + 10, pr.position.y + 10, pr.size.x - 20, s * 0.20), VELVET, true)
			for row: int in range(5):
				var y: float = pr.position.y + s * 0.44 + float(row) * s * 0.20
				canvas.draw_line(Vector2(pr.position.x + 14, y), Vector2(pr.end.x - 14, y), INK, 2.2)
		"book", "bookshelf":
			for bi: int in range(4):
				var bcol: Color = [VELVET, BLUE_CURTAIN, Color(0.18, 0.42, 0.26), MAHOGANY][bi]
				var bx: float = c.x - s * 0.62 + float(bi) * s * 0.32
				canvas.draw_rect(Rect2(bx, c.y - s * 0.62, s * 0.26, s * 1.24), bcol, true)
				canvas.draw_rect(Rect2(bx + 3, c.y - s * 0.42, s * 0.20, s * 0.14), GOLD, true)
		"piano":
			canvas.draw_rect(Rect2(c.x - s * 0.76, c.y - s * 0.32, s * 1.52, s * 0.78), MAHOGANY, true)
			for ki: int in range(7):
				canvas.draw_rect(Rect2(c.x - s * 0.68 + float(ki) * s * 0.19, c.y - s * 0.10, s * 0.16, s * 0.46), CREAM, true)
			for bi: int in [0, 1, 3, 4, 5]:
				canvas.draw_rect(Rect2(c.x - s * 0.56 + float(bi) * s * 0.19, c.y - s * 0.10, s * 0.10, s * 0.28), INK, true)
		"clock":
			canvas.draw_circle(c, s * 0.66, GOLD)
			canvas.draw_circle(c, s * 0.55, CREAM)
			canvas.draw_line(c, c + Vector2(0.0, -s * 0.38), INK, 3.0)
			canvas.draw_line(c, c + Vector2(s * 0.28, 0.0), INK, 2.5)
		"aquarium", "fountain", "boiler", "cold_storage":
			canvas.draw_rect(Rect2(c.x - s * 0.72, c.y - s * 0.62, s * 1.44, s * 1.24), Color(0.14, 0.22, 0.30), true)
			canvas.draw_rect(Rect2(c.x - s * 0.62, c.y - s * 0.10, s * 1.24, s * 0.62), Color(0.24, 0.66, 0.84, 0.78), true)
			canvas.draw_rect(Rect2(c.x - s * 0.72, c.y - s * 0.62, s * 1.44, s * 1.24), GOLD, false, 2.5)
		"orrery", "mirror_laser":
			canvas.draw_circle(c, s * 0.66, Color(0.06, 0.09, 0.20))
			canvas.draw_arc(c, s * 0.56, 0.0, TAU, 24, GOLD, 2.2, true)
			canvas.draw_arc(c, s * 0.34, 0.0, TAU, 20, GOLD_DARK, 2.0, true)
			canvas.draw_circle(c, s * 0.14, Color(1.0, 0.85, 0.36))
		"gear":
			draw_icon(canvas, "gear_large", rect, GOLD)
		"washer":
			canvas.draw_rect(Rect2(c.x - s * 0.60, c.y - s * 0.68, s * 1.20, s * 1.36), STEEL, true)
			canvas.draw_rect(Rect2(c.x - s * 0.60, c.y - s * 0.68, s * 1.20, s * 1.36), GOLD, false, 2.5)
			canvas.draw_circle(c + Vector2(0.0, s * 0.08), s * 0.36, Color(0.22, 0.56, 0.78))
			canvas.draw_arc(c + Vector2(0.0, s * 0.08), s * 0.38, 0.0, TAU, 20, GOLD, 3.0)
		"table":
			canvas.draw_rect(Rect2(c.x - s * 0.70, c.y - s * 0.24, s * 1.40, s * 0.20), MAHOGANY, true)
			canvas.draw_rect(Rect2(c.x - s * 0.14, c.y - s * 0.04, s * 0.28, s * 0.68), MAHOGANY, true)
			canvas.draw_rect(Rect2(c.x - s * 0.44, c.y + s * 0.56, s * 0.88, s * 0.14), GOLD_DARK, true)
		_:
			draw_icon(canvas, art_id, rect, CREAM)
