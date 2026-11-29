package modes;

@:expose("EditorMoveBackground")
class EditorMoveBackground extends EditorMode {
	override function enable() {
		panner.style.cursor = "move";
	}
	override function disable() {
		panner.style.cursor = null;
	}
	override function handleMove(e:EditorMouseEvent) {
		var update = false;
		if (e.localDX != 0) {
			App.bgDX.addNumber(-e.localDX);
			update = true;
		}
		if (e.localDY != 0) {
			App.bgDY.addNumber(-e.localDY);
			update = true;
		}
		if (update) App.drawSoon();
	}
	override function handleZoom(e:EditorMouseEvent) {
		// ...I think this is the largest number of unique zoom behaviours
		// that I've had in a single application
		var pad = App.getPadding();
		var ex = e.x, ey = e.y;
		//ex = pad + 100; ey = pad;
		var bx, by, bz, lx, ly;
		inline function toLocal() {
			bx = App.bgDX.parseAsNumber();
			by = App.bgDY.parseAsNumber();
			bz = App.bgScale.parseAsNumber(1);
			lx = (ex - (pad - bx)) / bz;
			ly = (ey - (pad - by)) / bz;
		}
		toLocal();
		//Console.log(osh(lx, ly, bx, by, bz));
		bz += -0.2 * e.wheelDelta;
		
		// lx = (ex - (pad - bx)) / bz
		// lx * bz = ex - pad + bx
		// bx = lx * bz - ex + pad
		var nx = lx * bz - ex + pad;
		var ny = ly * bz - ey + pad;
		//Console.log(osh(nx, ny, bz));
		#if 1
		App.bgDX.valueAsNumber = nx;
		App.bgDY.valueAsNumber = ny;
		App.bgScale.valueAsNumber = bz;
		#end
		///
		#if 0 // verify
		toLocal();
		Console.log(osh(lx, ly, bx, by, bz));
		#end
		//
		App.drawSoon();
		/*
		var delta = -0.2 * e.wheelDelta;
		Console.log(e.x, e.y, delta);
		App.bgDX.valueAsNumber = cx - (e.foreX + cx) * delta;
		App.bgDY.valueAsNumber = cy - (e.foreY + cy) * delta;
		App.bgScale.valueAsNumber = App.bgScale.parseAsNumber(1) + delta;
		App.drawSoon();
		*/
	}
}