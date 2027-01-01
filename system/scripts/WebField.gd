class_name WebField
extends Node
## ช่องกรอกของเบราว์เซอร์ วางทับ LineEdit พอดี (ใช้เฉพาะเว็บบนจอสัมผัส)
## มือถือเปิดคีย์บอร์ดเฉพาะเมื่อผู้ใช้แตะช่องกรอกจริงของหน้าเว็บ การสั่งเปิดจาก Godot มาช้าไปและมักถูกบล็อก

const JS := """
window.qsField = window.qsField || (() => {
	const m = {};
	let n = 0;
	return {
		make(cb, hint) {
			const e = document.createElement('input');
			e.placeholder = hint;
			e.autocapitalize = 'none';
			e.autocomplete = 'off';
			e.spellcheck = false;
			e.setAttribute('autocorrect', 'off');
			e.setAttribute('aria-label', hint);
			e.style.cssText = 'position:fixed;display:none;box-sizing:border-box;margin:0;z-index:5;outline:none;'
				+ 'color:#fff;background:#0c1a31;border:solid #2a5a99;font-family:system-ui,sans-serif;touch-action:manipulation';
			e.addEventListener('input', () => cb('input', e.value));
			e.addEventListener('focus', () => { e.style.borderColor = '#19c8ff'; });
			e.addEventListener('blur', () => { e.style.borderColor = '#2a5a99'; });
			e.addEventListener('paste', (ev) => ev.stopPropagation());
			e.addEventListener('keydown', (ev) => {
				if (ev.key === 'Enter' && !ev.isComposing) {
					ev.preventDefault();
					e.blur();
					cb('enter', e.value);
				}
			});
			document.body.appendChild(e);
			m[++n] = e;
			return n;
		},
		place(id, show, x, y, w, h, fs, secret) {
			const e = m[id];
			if (!show) { e.style.display = 'none'; return; }
			const r = document.getElementById('canvas').getBoundingClientRect();
			const s = e.style, k = r.height;
			s.left = r.left + x * r.width + 'px';
			s.top = r.top + y * k + 'px';
			s.width = w * r.width + 'px';
			s.height = h * k + 'px';
			s.fontSize = fs * k + 'px';
			s.padding = '0 ' + fs * k * 0.6 + 'px';
			s.borderWidth = Math.max(1, fs * k * 0.12) + 'px';
			s.borderRadius = fs * k * 0.6 + 'px';
			const t = secret ? 'password' : 'text';
			if (e.type !== t) e.type = t;
			s.display = 'block';
		},
		setText(id, v) { m[id].value = v; },
		focus(id) { m[id].focus(); },
		drop(id) { m[id].remove(); delete m[id]; },
	};
})();
"""

var line: LineEdit
var js: JavaScriptObject
var cb: JavaScriptObject
var id := 0
var last_text := ""
var last_place: Array = []

static func needed() -> bool:
	return OS.has_feature("web") and Game.is_touch

func _ready() -> void:
	line = get_parent()
	line.virtual_keyboard_enabled = false
	JavaScriptBridge.eval(JS, true)
	js = JavaScriptBridge.get_interface("qsField")
	cb = JavaScriptBridge.create_callback(_on_js)
	id = int(js.make(cb, line.placeholder_text))
	line.focus_entered.connect(func():
		_sync()
		js.focus(id)
		line.release_focus.call_deferred())
	_sync()

func _exit_tree() -> void:
	if js != null and id > 0:
		js.drop(id)
		id = 0

func _on_js(args: Array) -> void:
	last_text = str(args[1])
	line.text = last_text
	if args[0] == "enter":
		line.text_submitted.emit(last_text)

func _process(_d: float) -> void:
	_sync()

func _sync() -> void:
	if id == 0:
		return
	if line.text != last_text:
		last_text = line.text
		js.setText(id, last_text)
	var vp := line.get_viewport()
	var win := Vector2(vp.get_window().size)
	var r := vp.get_final_transform() * line.get_global_transform_with_canvas() * Rect2(Vector2.ZERO, line.size)
	var fs: float = line.get_theme_font_size("font_size") * r.size.y / maxf(line.size.y, 1.0)
	var p := [line.is_visible_in_tree() and not _covered(), r.position.x / win.x, r.position.y / win.y, r.size.x / win.x, r.size.y / win.y, fs / win.y, line.secret, win]
	if p != last_place:
		last_place = p
		js.place(id, p[0], p[1], p[2], p[3], p[4], p[5], p[6])

## ช่องของหน้าเว็บอยู่เหนือภาพเกมเสมอ จึงต้องซ่อนเมื่อมีหน้าต่างอื่นเปิดทับ
func _covered() -> bool:
	var top: Node = null
	for o in get_tree().get_nodes_in_group("dialog_overlay"):
		if not o.is_queued_for_deletion():
			top = o
	return top != null and not top.is_ancestor_of(line)
