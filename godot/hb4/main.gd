extends Control
## Menu, seleção de níveis, HUD e telas de vitória/derrota.

const C_BG := Color("0f172a")
const C_PANEL := Color("1e293b")
const C_ACCENT := Color("0ea5e9")
const C_ACCENT_L := Color("38bdf8")
const C_MUTED := Color("94a3b8")
const C_RED := Color("ef4444")
const SAVE_PATH := "user://save.cfg"


# ---- ícones desenhados por código -------------------------------------
class BucketIcon extends Control:
    var ring := Color("0ea5e9")
    func _draw() -> void:
        var c := size / 2.0
        draw_circle(c, size.x / 2.0, Color(ring.r, ring.g, ring.b, 0.18))
        draw_arc(c, size.x / 2.0 - 2.0, 0.0, TAU, 48, ring, 3.0, true)
        var w := size.x * 0.34
        draw_colored_polygon(PackedVector2Array([
            c + Vector2(-w, -w * 0.8), c + Vector2(w, -w * 0.8),
            c + Vector2(w * 0.7, w * 0.9), c + Vector2(-w * 0.7, w * 0.9)
        ]), Color("38bdf8"))

class StarRow extends Control:
    var count := 0
    func _draw() -> void:
        for i in 3:
            var c := Vector2(size.x / 2.0 + (i - 1) * 44.0, size.y / 2.0)
            var col := Color("fbbf24") if i < count else Color("475569")
            var pts := PackedVector2Array()
            for k in 10:
                var r := 18.0 if k % 2 == 0 else 8.0
                var a := -PI / 2.0 + k * PI / 5.0
                pts.append(c + Vector2(cos(a), sin(a)) * r)
            draw_colored_polygon(pts, col)


var levels: Array
var current := 0
var unlocked := 0
var stars := {}
var muted := false

var screens := {}
var level: Level
var game_ui: Control
var overlay: Control
var level_grid: GridContainer
var level_label: Label
var ink_label: Label
var ink_bar: ProgressBar
var hint_label: Label
var release_btn: Button
var sound_btn: Button
var api: Api
var username := ""
var login_user: LineEdit
var login_pass: LineEdit
var login_status: Label
var menu_user_label: Label
var account_btn: Button
var ranking_label: Label


func _ready() -> void:
    levels = Levels.get_all()
    _load_save()
    var bg := ColorRect.new()
    bg.color = C_BG
    bg.mouse_filter = Control.MOUSE_FILTER_IGNORE
    add_child(bg)
    bg.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
    api = Api.new()
    add_child(api)
    _build_menu()
    _build_login()
    _build_ranking()
    _build_levels()
    _build_game()
    _build_overlay()
    _show("login")


# ---------------------------------------------------------------- helpers UI

func _sb(color: Color, radius := 12) -> StyleBoxFlat:
    var s := StyleBoxFlat.new()
    s.bg_color = color
    s.set_corner_radius_all(radius)
    return s


func _btn(parent: Node, text: String, pos: Vector2, size: Vector2, color: Color, font_color := Color.WHITE) -> Button:
    var b := Button.new()
    b.text = text
    b.position = pos
    b.size = size
    b.add_theme_font_size_override("font_size", 16)
    b.add_theme_color_override("font_color", font_color)
    b.add_theme_color_override("font_hover_color", font_color)
    b.add_theme_color_override("font_pressed_color", font_color)
    b.add_theme_color_override("font_disabled_color", Color(1, 1, 1, 0.35))
    b.add_theme_stylebox_override("normal", _sb(color))
    b.add_theme_stylebox_override("hover", _sb(color.lightened(0.12)))
    b.add_theme_stylebox_override("pressed", _sb(color.darkened(0.15)))
    b.add_theme_stylebox_override("disabled", _sb(Color("334155")))
    b.add_theme_stylebox_override("focus", StyleBoxEmpty.new())
    parent.add_child(b)
    return b


func _lbl(parent: Node, text: String, pos: Vector2, w: float, fsize: int, color: Color, align := HORIZONTAL_ALIGNMENT_CENTER) -> Label:
    var l := Label.new()
    l.text = text
    l.position = pos
    l.size = Vector2(w, fsize + 10)
    l.horizontal_alignment = align
    l.add_theme_font_size_override("font_size", fsize)
    l.add_theme_color_override("font_color", color)
    parent.add_child(l)
    return l


func _new_screen(key: String) -> Control:
    var s := Control.new()
    add_child(s)
    s.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
    screens[key] = s
    return s


func _show(which: String) -> void:
    for k in screens:
        screens[k].visible = (k == which)
    overlay.visible = false
    if which != "game" and level != null:
        level.queue_free()
        level = null
    if which == "levels":
        _refresh_levels()
    elif which == "menu":
        _refresh_menu()
    elif which == "ranking":
        _load_ranking()


# ---------------------------------------------------------------- menu

func _build_menu() -> void:
    var s := _new_screen("menu")
    var icon := BucketIcon.new()
    icon.position = Vector2(190, 150)
    icon.size = Vector2(100, 100)
    s.add_child(icon)
    _lbl(s, "HAPPY BALDINHO", Vector2(40, 280), 400, 32, Color.WHITE)
    _lbl(s, "Guie a água e encha o balde de alegria!", Vector2(40, 328), 400, 14, C_MUTED)
    var play := _btn(s, "JOGAR AGORA", Vector2(40, 420), Vector2(400, 52), C_ACCENT_L, C_BG)
    play.pressed.connect(func() -> void: _show("levels"))
    var how := _btn(s, "COMO JOGAR", Vector2(40, 484), Vector2(400, 46), C_PANEL, C_MUTED)
    var dlg := AcceptDialog.new()
    dlg.title = "Como jogar"
    dlg.ok_button_text = "Entendi"
    dlg.dialog_text = "1. Arraste o dedo (ou mouse) no quadro para desenhar uma rampa.\n2. A tinta é limitada: use com sabedoria!\n3. Toque em SOLTAR ÁGUA.\n4. Leve água suficiente até o balde e fuja dos espinhos vermelhos.\n\nSobrar tinta dá mais estrelas."
    add_child(dlg)
    how.pressed.connect(func() -> void: dlg.popup_centered(Vector2i(400, 260)))
    var rank := _btn(s, "RANKING ONLINE", Vector2(40, 542), Vector2(400, 46), C_PANEL, C_ACCENT_L)
    rank.pressed.connect(func() -> void: _show("ranking"))
    account_btn = _btn(s, "SAIR DA CONTA", Vector2(40, 600), Vector2(400, 40), Color("334155"), C_MUTED)
    account_btn.pressed.connect(_on_account)
    menu_user_label = _lbl(s, "", Vector2(20, 30), 440, 13, C_MUTED)


# ---------------------------------------------------------------- níveis

func _build_levels() -> void:
    var s := _new_screen("levels")
    var back := _btn(s, "Voltar", Vector2(12, 10), Vector2(80, 36), C_PANEL)
    back.pressed.connect(func() -> void: _show("menu"))
    _lbl(s, "Níveis", Vector2(40, 90), 400, 28, Color.WHITE)
    level_grid = GridContainer.new()
    level_grid.columns = 3
    level_grid.position = Vector2(50, 160)
    level_grid.size = Vector2(380, 400)
    level_grid.add_theme_constant_override("h_separation", 16)
    level_grid.add_theme_constant_override("v_separation", 16)
    s.add_child(level_grid)


func _refresh_levels() -> void:
    for c in level_grid.get_children():
        c.queue_free()
    for i in levels.size():
        var b := Button.new()
        var st: int = stars.get(i, 0)
        b.text = "%d\n%s" % [i + 1, "*".repeat(st)]
        b.custom_minimum_size = Vector2(110, 100)
        b.add_theme_font_size_override("font_size", 22)
        b.add_theme_stylebox_override("normal", _sb(C_ACCENT if i <= unlocked else C_PANEL, 16))
        b.add_theme_stylebox_override("hover", _sb(C_ACCENT_L, 16))
        b.add_theme_stylebox_override("pressed", _sb(C_ACCENT.darkened(0.2), 16))
        b.add_theme_stylebox_override("disabled", _sb(C_PANEL, 16))
        b.add_theme_stylebox_override("focus", StyleBoxEmpty.new())
        b.disabled = i > unlocked
        b.pressed.connect(_start_level.bind(i))
        level_grid.add_child(b)


# ---------------------------------------------------------------- jogo / HUD

func _build_game() -> void:
    var s := _new_screen("game")
    game_ui = s
    var home := _btn(s, "Menu", Vector2(12, 10), Vector2(64, 36), C_PANEL)
    home.pressed.connect(func() -> void: _show("menu"))
    _lbl(s, "Baldinho", Vector2(140, 14), 200, 18, C_ACCENT_L)
    sound_btn = _btn(s, "Som", Vector2(404, 10), Vector2(64, 36), C_PANEL)
    sound_btn.pressed.connect(_toggle_sound)

    level_label = _lbl(s, "", Vector2(20, 56), 300, 13, C_MUTED, HORIZONTAL_ALIGNMENT_LEFT)
    ink_label = _lbl(s, "Tinta: 100%", Vector2(320, 56), 140, 13, C_ACCENT_L, HORIZONTAL_ALIGNMENT_RIGHT)
    ink_bar = ProgressBar.new()
    ink_bar.position = Vector2(20, 80)
    ink_bar.size = Vector2(440, 8)
    ink_bar.show_percentage = false
    ink_bar.max_value = 100.0
    ink_bar.value = 100.0
    ink_bar.add_theme_stylebox_override("background", _sb(C_PANEL, 4))
    ink_bar.add_theme_stylebox_override("fill", _sb(C_ACCENT, 4))
    s.add_child(ink_bar)

    hint_label = Label.new()
    hint_label.position = Vector2(200, 108)
    hint_label.size = Vector2(232, 20)
    hint_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
    hint_label.add_theme_font_size_override("font_size", 11)
    hint_label.add_theme_color_override("font_color", Color.WHITE)
    hint_label.add_theme_stylebox_override("normal", _sb(Color(0.12, 0.16, 0.23, 0.9), 10))
    hint_label.mouse_filter = Control.MOUSE_FILTER_IGNORE
    s.add_child(hint_label)

    var reset := _btn(s, "Reiniciar", Vector2(20, 712), Vector2(96, 52), C_PANEL)
    reset.pressed.connect(func() -> void: _start_level(current))
    release_btn = _btn(s, "SOLTAR ÁGUA", Vector2(128, 712), Vector2(332, 52), C_ACCENT)
    release_btn.pressed.connect(func() -> void:
        if level != null:
            level.release())


func _start_level(i: int) -> void:
    if level != null:
        level.queue_free()
    current = i
    _show("game")
    var data: Dictionary = levels[i]
    level = Level.new()
    level.data = data
    level.position = Vector2(40, 100)
    level.ink_changed.connect(_on_ink)
    level.released.connect(_on_released)
    level.finished.connect(_on_finished.bind(level))
    game_ui.add_child(level)
    game_ui.move_child(level, 0)
    level_label.text = "Nível %d: %s" % [i + 1, data.name]
    hint_label.text = " Dica: " + data.hint + " "
    hint_label.visible = true
    release_btn.disabled = false


func _on_ink(ratio: float) -> void:
    ink_bar.value = ratio * 100.0
    ink_label.text = "Tinta: %d%%" % roundi(ratio * 100.0)


func _on_released() -> void:
    release_btn.disabled = true
    hint_label.visible = false


func _on_finished(won: bool, st: int, lv: Level) -> void:
    if won:
        stars[current] = maxi(stars.get(current, 0), st)
        unlocked = mini(maxi(unlocked, current + 1), levels.size() - 1)
        _save()
    await get_tree().create_timer(0.7).timeout
    if lv != level or not is_instance_valid(lv):
        return
    lv.input_enabled = false
    _show_overlay(won, st)


func _toggle_sound() -> void:
    muted = not muted
    AudioServer.set_bus_mute(0, muted)
    sound_btn.text = "Mudo" if muted else "Som"


# ---------------------------------------------------------------- vitória / derrota

func _build_overlay() -> void:
    overlay = ColorRect.new()
    (overlay as ColorRect).color = Color(0.06, 0.09, 0.16, 0.85)
    add_child(overlay)
    overlay.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
    overlay.mouse_filter = Control.MOUSE_FILTER_STOP
    overlay.visible = false


func _show_overlay(won: bool, st: int) -> void:
    for c in overlay.get_children():
        c.queue_free()
    var panel := Panel.new()
    panel.position = Vector2(40, 210)
    panel.size = Vector2(400, 340)
    panel.add_theme_stylebox_override("panel", _sb(C_PANEL, 20))
    overlay.add_child(panel)

    if won:
        var row := StarRow.new()
        row.position = Vector2(40, 235)
        row.size = Vector2(400, 50)
        row.count = st
        overlay.add_child(row)
        _lbl(overlay, "Nível Concluído!", Vector2(40, 300), 400, 26, Color.WHITE)
        _lbl(overlay, "Você deixou o balde muito feliz!", Vector2(40, 345), 400, 14, C_MUTED)
        var has_next := current + 1 < levels.size()
        var b1 := _btn(overlay, "PRÓXIMO NÍVEL →" if has_next else "VOLTAR AOS NÍVEIS", Vector2(64, 400), Vector2(352, 50), C_ACCENT_L, C_BG)
        b1.pressed.connect(func() -> void:
            if has_next:
                _start_level(current + 1)
            else:
                _show("levels"))
        var b2 := _btn(overlay, "Tentar Novamente", Vector2(64, 462), Vector2(352, 44), Color("334155"), C_MUTED)
        b2.pressed.connect(func() -> void: _start_level(current))
    else:
        var ic := BucketIcon.new()
        ic.ring = C_RED
        ic.position = Vector2(205, 235)
        ic.size = Vector2(70, 70)
        overlay.add_child(ic)
        _lbl(overlay, "O Balde Ficou Triste!", Vector2(40, 320), 400, 26, Color.WHITE)
        _lbl(overlay, "Pouca água chegou ao destino.", Vector2(40, 365), 400, 14, C_MUTED)
        var b1 := _btn(overlay, "TENTAR NOVAMENTE", Vector2(64, 410), Vector2(352, 50), C_ACCENT_L, C_BG)
        b1.pressed.connect(func() -> void: _start_level(current))
        var b2 := _btn(overlay, "Voltar aos Níveis", Vector2(64, 472), Vector2(352, 44), Color("334155"), C_MUTED)
        b2.pressed.connect(func() -> void: _show("levels"))
    overlay.visible = true


# ---------------------------------------------------------------- save

func _load_save() -> void:
    unlocked = 0
    stars = {}
    var cf := ConfigFile.new()
    if cf.load(SAVE_PATH) == OK:
        unlocked = cf.get_value("progress", "unlocked", 0)
        stars = cf.get_value("progress", "stars", {})


func _save() -> void:
    if username == "":
        # visitante: salva so no arquivo local
        var cf := ConfigFile.new()
        cf.set_value("progress", "unlocked", unlocked)
        cf.set_value("progress", "stars", stars)
        cf.save(SAVE_PATH)
    else:
        # logado: envia o progresso para o Firebase Realtime Database
        var st := {}
        var total := 0
        for k in stars:
            st["l" + str(k)] = stars[k]
            total += int(stars[k])
        api.db_put("/users/" + api.uid + "/progress", {"unlocked": unlocked, "stars": st}, _on_saved)
        api.db_put("/ranking/" + api.uid, {"name": username, "total_stars": total, "unlocked": unlocked}, _on_saved)


func _on_saved(res: Dictionary) -> void:
    if not res["ok"]:
        print("Falha ao salvar online: ", res["error"])


# ---------------------------------------------------------------- login (Firebase Authentication)

func _edit(parent: Node, pos: Vector2, sz: Vector2, placeholder: String, is_secret := false) -> LineEdit:
    var e := LineEdit.new()
    e.position = pos
    e.size = sz
    e.placeholder_text = placeholder
    e.secret = is_secret
    e.add_theme_font_size_override("font_size", 18)
    e.add_theme_color_override("font_color", Color.WHITE)
    e.add_theme_color_override("caret_color", C_ACCENT_L)
    var n := _sb(C_PANEL)
    n.content_margin_left = 12
    var f := _sb(C_PANEL.lightened(0.1))
    f.content_margin_left = 12
    e.add_theme_stylebox_override("normal", n)
    e.add_theme_stylebox_override("focus", f)
    parent.add_child(e)
    return e


func _build_login() -> void:
    var s := _new_screen("login")
    var ic := BucketIcon.new()
    ic.position = Vector2(205, 40)
    ic.size = Vector2(70, 70)
    s.add_child(ic)
    _lbl(s, "HAPPY BALDINHO", Vector2(40, 120), 400, 26, Color.WHITE)
    _lbl(s, "Entre para salvar seu progresso online", Vector2(40, 160), 400, 14, C_MUTED)
    login_user = _edit(s, Vector2(60, 205), Vector2(360, 50), "Email")
    login_user.virtual_keyboard_type = LineEdit.KEYBOARD_TYPE_EMAIL_ADDRESS
    login_pass = _edit(s, Vector2(60, 265), Vector2(360, 50), "Senha (minimo 6)", true)
    login_status = _lbl(s, "", Vector2(40, 322), 400, 13, C_MUTED)
    login_status.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
    login_status.size = Vector2(400, 40)
    var b1 := _btn(s, "ENTRAR", Vector2(60, 380), Vector2(360, 54), C_ACCENT_L, C_BG)
    b1.pressed.connect(_on_auth.bind("login"))
    var b2 := _btn(s, "CRIAR CONTA", Vector2(60, 446), Vector2(360, 48), C_PANEL, C_ACCENT_L)
    b2.pressed.connect(_on_auth.bind("register"))
    var b3 := _btn(s, "Jogar sem conta", Vector2(60, 506), Vector2(360, 42), Color("334155"), C_MUTED)
    b3.pressed.connect(_on_guest)
    if not api.is_configured():
        _set_status("Firebase nao configurado: preencha api_key e db_url no arquivo api.gd", true)


func _set_status(text: String, is_error: bool) -> void:
    login_status.text = text
    login_status.add_theme_color_override("font_color", C_RED if is_error else C_ACCENT_L)


func _on_auth(mode: String) -> void:
    if not api.is_configured():
        _set_status("Firebase nao configurado: preencha api_key e db_url no arquivo api.gd", true)
        return
    var email := login_user.text.strip_edges()
    var p := login_pass.text
    if not email.contains("@") or not email.contains("."):
        _set_status("Digite um email valido.", true)
        return
    if p.length() < 6:
        _set_status("A senha precisa ter no minimo 6 caracteres.", true)
        return
    _set_status("Conectando...", false)
    if mode == "register":
        api.sign_up(email, p, _on_auth_done)
    else:
        api.sign_in(email, p, _on_auth_done)


func _on_auth_done(res: Dictionary) -> void:
    if not res["ok"]:
        _set_status(res["error"], true)
        return
    api.id_token = str(res["data"]["idToken"])
    api.uid = str(res["data"]["localId"])
    username = str(res["data"]["email"]).split("@")[0]
    _set_status("Carregando progresso...", false)
    api.db_get("/users/" + api.uid + "/progress", _on_progress_loaded)


func _on_progress_loaded(res: Dictionary) -> void:
    if not res["ok"]:
        _set_status(res["error"], true)
        return
    unlocked = 0
    stars = {}
    var d: Variant = res["data"]
    if d is Dictionary:
        unlocked = mini(int(d.get("unlocked", 0)), levels.size() - 1)
        var st: Variant = d.get("stars", {})
        if st is Dictionary:
            for k in st:
                stars[int(str(k).substr(1))] = int(st[k])
    login_pass.text = ""
    _set_status("", false)
    _show("menu")


func _on_guest() -> void:
    username = ""
    api.id_token = ""
    api.uid = ""
    _load_save()
    _set_status("", false)
    _show("menu")


func _on_account() -> void:
    # sair da conta (ou entrar, se for visitante)
    username = ""
    api.id_token = ""
    api.uid = ""
    _load_save()
    _show("login")


func _refresh_menu() -> void:
    if username == "":
        menu_user_label.text = "Modo visitante (progresso so neste aparelho)"
        account_btn.text = "ENTRAR / CRIAR CONTA"
    else:
        menu_user_label.text = "Conectado como " + username + " - progresso salvo no Firebase"
        account_btn.text = "SAIR DA CONTA"


# ---------------------------------------------------------------- ranking (Realtime Database)

func _build_ranking() -> void:
    var s := _new_screen("ranking")
    var back := _btn(s, "Voltar", Vector2(12, 10), Vector2(80, 36), C_PANEL)
    back.pressed.connect(func() -> void: _show("menu"))
    _lbl(s, "Ranking Online", Vector2(40, 90), 400, 28, Color.WHITE)
    ranking_label = _lbl(s, "", Vector2(50, 160), 380, 16, Color.WHITE, HORIZONTAL_ALIGNMENT_LEFT)
    ranking_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
    ranking_label.size = Vector2(380, 500)


func _load_ranking() -> void:
    if not api.is_configured():
        ranking_label.text = "Firebase nao configurado (api.gd)."
        return
    ranking_label.text = "Carregando..."
    api.db_get("/ranking", _on_ranking)


func _on_ranking(res: Dictionary) -> void:
    if not res["ok"]:
        ranking_label.text = res["error"]
        return
    var entries: Array = []
    if res["data"] is Dictionary:
        for k in res["data"]:
            if res["data"][k] is Dictionary:
                entries.append(res["data"][k])
    entries.sort_custom(func(a, b): return int(a.get("total_stars", 0)) > int(b.get("total_stars", 0)))
    var txt := ""
    var pos := 1
    for r in entries:
        if pos > 10:
            break
        txt += "%d. %s  -  %d estrelas  (nivel %d)\n" % [pos, str(r.get("name", "?")), int(r.get("total_stars", 0)), int(r.get("unlocked", 0)) + 1]
        pos += 1
    if txt == "":
        txt = "Ninguem no ranking ainda. Seja o primeiro!"
    ranking_label.text = txt
