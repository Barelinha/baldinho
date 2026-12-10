class_name Level
extends Node2D
## Tabuleiro: desenho das rampas, física da água, balde e espinhos.

signal ink_changed(ratio: float)
signal released
signal finished(won: bool, stars: int)

const BOARD := Vector2(400, 560)
const CUP_W := 80.0
const CUP_H := 70.0
const OUTLET_Y := 46.0
const C_OBS := Color("64748b")
const C_SPIKE := Color("ef4444")
const C_INK := Color("0f172a")

var data: Dictionary
var input_enabled := true

var ink_max := 1.0
var ink_left := 1.0
var need_count := 1
var spawn_x := 200.0
var cup_x := 200.0

var drawing := false
var releasing := false
var done := false
var spawned := 0
var spawn_timer := 0.0
var check_timer := 0.0
var slow_checks := 0
var time_since_spawn_end := 0.0
var cup_count := 0

var line: Line2D
var strokes: Node2D
var drops_node: Node2D
var cup_area: Area2D


func _ready() -> void:
	ink_max = float(data.ink)
	ink_left = ink_max
	need_count = int(ceil(data.drops * data.need))
	spawn_x = data.spawn_x
	cup_x = data.cup
	drops_node = Node2D.new()
	strokes = Node2D.new()
	add_child(drops_node)
	add_child(strokes)
	_build_world()
	ink_changed.emit(1.0)


# ---------------------------------------------------------------- mundo

func _build_world() -> void:
	_add_box(Vector2(-10, BOARD.y / 2), Vector2(20, BOARD.y * 2))
	_add_box(Vector2(BOARD.x + 10, BOARD.y / 2), Vector2(20, BOARD.y * 2))
	_add_box(Vector2(BOARD.x / 2, BOARD.y + 10), Vector2(BOARD.x + 40, 20))
	for o in data.obstacles:
		_add_box(o.pos, o.size, o.rot)
	# paredes do balde
	_add_box(Vector2(cup_x - CUP_W / 2, BOARD.y - CUP_H / 2), Vector2(4, CUP_H))
	_add_box(Vector2(cup_x + CUP_W / 2, BOARD.y - CUP_H / 2), Vector2(4, CUP_H))
	cup_area = _make_area(Vector2(cup_x, BOARD.y - CUP_H / 2), Vector2(CUP_W - 6, CUP_H - 4))
	for s in data.spikes:
		var a := _make_area(Vector2((s[0] + s[1]) / 2.0, BOARD.y - 8), Vector2(s[1] - s[0], 16))
		a.body_entered.connect(func(b: Node) -> void:
			if b is Drop:
				b.queue_free())


func _add_box(pos: Vector2, size: Vector2, rot := 0.0) -> StaticBody2D:
	var body := StaticBody2D.new()
	body.position = pos
	body.rotation = rot
	var cs := CollisionShape2D.new()
	var sh := RectangleShape2D.new()
	sh.size = size
	cs.shape = sh
	body.add_child(cs)
	add_child(body)
	return body


func _make_area(pos: Vector2, size: Vector2) -> Area2D:
	var a := Area2D.new()
	a.position = pos
	a.collision_layer = 0
	a.collision_mask = 2
	var cs := CollisionShape2D.new()
	var sh := RectangleShape2D.new()
	sh.size = size
	cs.shape = sh
	a.add_child(cs)
	add_child(a)
	return a


# ---------------------------------------------------------------- desenho (input)

func _input(event: InputEvent) -> void:
	if not input_enabled or releasing or done:
		return
	if event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT:
		if event.pressed:
			var p := get_local_mouse_position()
			if Rect2(Vector2.ZERO, BOARD).has_point(p) and ink_left > 0.5:
				_begin_stroke(p)
		else:
			_end_stroke()
	elif event is InputEventMouseMotion and drawing:
		_extend_stroke(get_local_mouse_position())


func _begin_stroke(p: Vector2) -> void:
	line = Line2D.new()
	line.width = 5.0
	line.default_color = C_INK
	line.joint_mode = Line2D.LINE_JOINT_ROUND
	line.begin_cap_mode = Line2D.LINE_CAP_ROUND
	line.end_cap_mode = Line2D.LINE_CAP_ROUND
	line.antialiased = true
	line.add_point(p)
	strokes.add_child(line)
	drawing = true


func _extend_stroke(p: Vector2) -> void:
	p = p.clamp(Vector2.ZERO, BOARD)
	var last := line.get_point_position(line.get_point_count() - 1)
	var d := last.distance_to(p)
	if d < 5.0:
		return
	if d > ink_left:
		p = last + (p - last).normalized() * ink_left
		d = ink_left
	line.add_point(p)
	ink_left -= d
	ink_changed.emit(ink_left / ink_max)
	if ink_left <= 0.5:
		_end_stroke()


func _end_stroke() -> void:
	if not drawing:
		return
	drawing = false
	var n := line.get_point_count()
	if n < 2:
		line.queue_free()
		return
	var body := StaticBody2D.new()
	for i in n - 1:
		var a := line.get_point_position(i)
		var b := line.get_point_position(i + 1)
		var cap := CapsuleShape2D.new()
		cap.radius = 3.0
		cap.height = a.distance_to(b) + 6.0
		var cs := CollisionShape2D.new()
		cs.shape = cap
		cs.position = (a + b) / 2.0
		cs.rotation = (b - a).angle() - PI / 2.0
		body.add_child(cs)
	strokes.add_child(body)


# ---------------------------------------------------------------- água

func release() -> void:
	if releasing or done:
		return
	_end_stroke()
	releasing = true
	released.emit()


func _physics_process(delta: float) -> void:
	if not releasing or done:
		return
	if spawned < data.drops:
		spawn_timer += delta
		while spawn_timer >= 0.05 and spawned < data.drops:
			spawn_timer -= 0.05
			_spawn_drop()
	else:
		time_since_spawn_end += delta
	check_timer += delta
	if check_timer >= 0.3:
		check_timer = 0.0
		_check_state()


func _spawn_drop() -> void:
	var d := Drop.new()
	d.position = Vector2(spawn_x + randf_range(-2.0, 2.0), OUTLET_Y)
	drops_node.add_child(d)
	d.linear_velocity = Vector2(0, 60)
	spawned += 1


func _check_state() -> void:
	# remove gotas que saíram do tabuleiro
	for d in drops_node.get_children():
		if d.position.y > BOARD.y + 60 or d.position.x < -40 or d.position.x > BOARD.x + 40:
			d.queue_free()
	cup_count = 0
	for b in cup_area.get_overlapping_bodies():
		if b is Drop:
			cup_count += 1
	if cup_count >= need_count:
		_finish(true)
		return
	if spawned < data.drops:
		return
	var moving := 0
	var alive := 0
	for d in drops_node.get_children():
		if d.is_queued_for_deletion():
			continue
		alive += 1
		if d.linear_velocity.length() > 15.0:
			moving += 1
	if alive == 0 or moving == 0:
		slow_checks += 1
	else:
		slow_checks = 0
	if slow_checks >= 4 or time_since_spawn_end > 20.0:
		_finish(false)


func _finish(won: bool) -> void:
	if done:
		return
	done = true
	var ratio := ink_left / ink_max
	var st := 0
	if won:
		st = 3 if ratio > 0.5 else (2 if ratio > 0.25 else 1)
	finished.emit(won, st)


# ---------------------------------------------------------------- visual

func _process(_delta: float) -> void:
	queue_redraw()


func _draw() -> void:
	draw_rect(Rect2(Vector2.ZERO, BOARD), Color.WHITE)
	var grid := Color(0.9, 0.93, 0.97)
	for x in range(0, int(BOARD.x) + 1, 20):
		draw_line(Vector2(x, 0), Vector2(x, BOARD.y), grid, 1.0)
	for y in range(0, int(BOARD.y) + 1, 20):
		draw_line(Vector2(0, y), Vector2(BOARD.x, y), grid, 1.0)

	for o in data.obstacles:
		draw_set_transform(o.pos, o.rot, Vector2.ONE)
		draw_rect(Rect2(-o.size / 2.0, o.size), C_OBS)
	draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)

	for s in data.spikes:
		var x: float = s[0]
		var x_end: float = s[1]
		while x < x_end - 1.0:
			var w := minf(14.0, x_end - x)
			draw_colored_polygon(PackedVector2Array([
				Vector2(x, BOARD.y), Vector2(x + w / 2.0, BOARD.y - 16), Vector2(x + w, BOARD.y)
			]), C_SPIKE)
			x += w

	_draw_cup()

	draw_rect(Rect2(spawn_x - 18, 0, 36, 40), C_OBS)
	if not releasing:
		draw_circle(Vector2(spawn_x, OUTLET_Y), 6.0, Color("0ea5e9"))

	draw_rect(Rect2(Vector2.ZERO, BOARD), Color("cbd5e1"), false, 2.0)


func _draw_cup() -> void:
	var l := cup_x - CUP_W / 2.0
	var r := cup_x + CUP_W / 2.0
	var top := BOARD.y - CUP_H
	draw_rect(Rect2(l, top, CUP_W, CUP_H), Color(0.93, 0.96, 1.0))
	var edge := Color("94a3b8")
	draw_polyline(PackedVector2Array([
		Vector2(l, top), Vector2(l, BOARD.y), Vector2(r, BOARD.y), Vector2(r, top)
	]), edge, 4.0)
	var happy := cup_count >= need_count
	var cy := BOARD.y - CUP_H * 0.45
	draw_circle(Vector2(cup_x - 12, cy), 2.5, edge)
	draw_circle(Vector2(cup_x + 12, cy), 2.5, edge)
	if happy:
		draw_arc(Vector2(cup_x, cy + 4), 8.0, 0.2, PI - 0.2, 12, edge, 2.0)
	else:
		draw_arc(Vector2(cup_x, cy + 16), 8.0, PI + 0.2, TAU - 0.2, 12, edge, 2.0)
