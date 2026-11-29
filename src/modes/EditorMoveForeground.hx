package modes;

class EditorMoveForeground extends EditorMode {
	override function enable() {
		panner.style.cursor = "move";
	}
	override function disable() {
		panner.style.cursor = null;
	}
	override function handleMove(e:EditorMouseEvent) {
		var update = false;
		if (e.localDX != 0) {
			App.panX.addNumber(-e.localDX);
			update = true;
		}
		if (e.localDY != 0) {
			App.panY.addNumber(-e.localDY);
			update = true;
		}
		if (update) App.drawSoon();
	}
	override function handleZoom(e:EditorMouseEvent) {
		var mouseX = e.foreX, mouseY = e.foreY;
		//Console.log(mouseX, mouseY);
		var oldSize = App.panSize.parseAsNumber();
		var scale = Math.pow(1.05, -e.wheelDelta);
		var newSize = oldSize * scale;
		//
		var cx = App.panX.parseAsNumber();
		var nx = mouseX - (mouseX - cx) * scale;
		var cy = App.panY.parseAsNumber();
		var ny = mouseY - (mouseY - cy) * scale;
		//
		var currPad = App.getPadding();
		App.panX.valueAsNumber = nx;
		App.panY.valueAsNumber = ny;
		App.panSize.valueAsNumber = newSize;
		var nextPad = App.getPadding();
		//
		{
			var dp = -(nextPad - currPad);
			var dx = (nx - cx);
			var dy = (ny - cy);
			//Console.log(mouseX, mouseY, dp, dx, dy);
			Panner.x += (dp + dx) * Panner.scale;
			Panner.y += (dp + dy) * Panner.scale;
			Panner.updateSoon();
		}
		App.drawSoon();
	}
}