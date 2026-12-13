package parts;

import js.html.FieldSetElement;
import js.html.SelectElement;
import rings.TokenRing;
import js.html.CanvasElement;
import js.html.CanvasRenderingContext2D;
import rings.*;

class RingDrawer {
	static var fieldSet:FieldSetElement;
	static var ringType:SelectElement;
	static var canvas:CanvasElement = document.createCanvasElement();
	//
	static var drawers:Map<String, TokenRing>;
	public static var current(get, never):TokenRing;
	static function get_current() {
		return drawers[ringType.value]; 
	}
	//
	public static function draw(dest:CanvasRenderingContext2D, x:Float, y:Float, r:Float, f:Float) {
		var ctx = canvas.mirrorContext2d(dest.canvas);
		current.draw(ctx, x, y, r, f);
		dest.drawImage(canvas, 0, 0);
	}
	//
	static function syncRingType() {
		fieldSet.setAttribute("data-ring-type", ringType.value);
	}
	public static function init() {
		fieldSet = document.querySelectorAuto("#token-texture");
		ringType = DynTokenMaker.findInput("#out-token-ring-type");
		ringType.addEventListener("change", syncRingType);
		syncRingType();
		//
		drawers = new Map();
		drawers["none"] = new NonRing();
		drawers["fl-bronze"] = new FoundryLikeBronzeRing();
	}
}