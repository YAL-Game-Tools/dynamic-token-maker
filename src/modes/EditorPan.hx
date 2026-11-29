package modes;

class EditorPan extends EditorMode {
	override function enable() {
		panner.style.cursor = "grab";
	}
	override function disable() {
		panner.style.cursor = null;
	}
	var prevCursor = "";
	override function handleMove(e:EditorMouseEvent) {
		if (e.kind == Down) {
			prevCursor = panner.style.cursor;
			panner.style.cursor = "grabbing";
		}
		if (e.kind == Up) {
			panner.style.cursor = prevCursor;
		}
		var update = false;
		if (e.globalDX != 0) {
			Panner.x += e.globalDX;
			update = true;
		}
		if (e.globalDY != 0) {
			Panner.y += e.globalDY;
			update = true;
		}
		if (update) Panner.updateSoon();
	}
	override function handleZoom(e:EditorMouseEvent) {
		var delta = -0.2 * e.wheelDelta;
		Panner.scale += delta;
		Panner.x -= e.x * delta;
		Panner.y -= e.y * delta;
		Panner.updateSoon();
	}
}