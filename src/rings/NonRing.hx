package rings;

import js.html.CanvasRenderingContext2D;

class NonRing extends TokenRing {
	override function getWidth(r:Float, f:Float):Float {
		return 0;
	}
	override function draw(ctx:CanvasRenderingContext2D, x:Float, y:Float, r:Float, f:Float) {
		//
	}
}