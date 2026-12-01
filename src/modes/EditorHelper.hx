package modes;
import js.html.MouseEvent;
import js.html.UIEvent;
import js.html.InputElement;
import js.html.WheelEvent;
import modes.EditorMouseEvent.EditorMouseEventKind;
import js.html.PointerEvent;
import DynTokenMaker.previewCanvas in canvas;
import Panner.panner;

class EditorHelper {
	public static var mode:EditorMode = null;
	public static var modes = new Map<String, EditorMode>();
	public static var panMode:EditorPan;
	//
	static var mouseDown = false;
	static var mouseX = 0.;
	static var mouseY = 0.;
	static var wantPan = false;
	static function handleCanvasPointerEvent(e:PointerEvent, kind:EditorMouseEventKind) {
		var ox = e.offsetX, oy = e.offsetY;
		if (kind == Down) {
			mouseX = ox;
			mouseY = oy;
		}
		var lx = Panner.toLocalX(ox), ly = Panner.toLocalY(oy);
		var w = new EditorMouseEvent(e, kind);
		w.x = lx;
		w.y = ly;
		w.globalDX = (ox - mouseX);
		w.globalDY = (oy - mouseY);
		w.localDX = w.globalDX / Panner.scale;
		w.localDY = w.globalDY / Panner.scale;
		mouseX = ox;
		mouseY = oy;
		var m = wantPan ? panMode : mode;
		m.handleMove(w);
	}
	static function onCanvasMouseMove(e:PointerEvent) {
		//Console.info("m", e);
		handleCanvasPointerEvent(e, Move);
	}
	static function onCanvasMouseUp(e:PointerEvent) {
		mouseDown = false;
		panner.removeEventListener("pointermove", onCanvasMouseMove);
		panner.removeEventListener("pointerup", onCanvasMouseUp);
		handleCanvasPointerEvent(e, Up);
	}
	public static function setMode(id:String):String {
		var newMode = modes[id];
		var currMode = mode;
		if (newMode == null || currMode == newMode) return null;
		currMode.disable();
		mode = newMode;
		mode.enable();
		return currMode.id;
	}
	public static function init() {
		panner.addEventListener("contextmenu", (e:PointerEvent) -> {
			if (!e.shiftKey && !e.ctrlKey) {
				e.preventDefault();
				return false;
			} else {
				onCanvasMouseUp(e);
				return null;
			}
		});
		panner.addEventListener("pointerdown", (e:PointerEvent) -> {
			if (mouseDown) return;
			mouseDown = true;
			wantPan = e.button == 1;
			panner.setPointerCapture(e.pointerId);
			panner.addEventListener("pointermove", onCanvasMouseMove);
			panner.addEventListener("pointerup", onCanvasMouseUp);
			handleCanvasPointerEvent(e, Down);
		});
		panner.addEventListener("wheel", (e:WheelEvent) -> {
			var w = new EditorMouseEvent(e, Zoom);
			w.x = Panner.toLocalX(e.offsetX);
			w.y = Panner.toLocalY(e.offsetY);
			w.wheelDelta = e.deltaY / 120;
			mode.handleZoom(w);
		});
		//
		function onRadioChange() {
			var sel:InputElement = document.querySelectorAuto("#mode input:checked");
			if (sel == null) return;
			var id = sel.value;
			if (mode.id != id && modes.exists(id)) {
				mode.disable();
				mode = modes[id];
				mode.enable();
			}
		}
		for (radio in document.querySelectorAllAuto("#mode input", InputElement)) {
			radio.addEventListener("change", onRadioChange);
		}
		function addMode(id:String, mode:EditorMode) {
			mode.id = id;
			modes[id] = mode;
		}
		addMode("move-fg", new EditorMoveForeground());
		addMode("move-bg", new EditorMoveBackground());
		addMode("paint-mask", new EditorPaintMask());
		addMode("pan", panMode = new EditorPan());
		mode = modes["move-fg"];
		mode.enable();
		onRadioChange();
	}
}