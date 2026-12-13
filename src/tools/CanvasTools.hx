package tools;

import js.html.CanvasElement;
import js.html.CanvasRenderingContext2D;

class CanvasTools {
	public static function createSameSized(canvas:CanvasElement) {
		var result = document.createCanvasElement();
		result.width = canvas.width;
		result.height = canvas.height;
		return result;
	}
	public static function mirrorContext2d(canvas:CanvasElement, target:CanvasElement) {
		canvas.width = target.width;
		canvas.height = target.height;
		return canvas.getContext2d();
	}
	//
	public static function fillCircle(ctx:CanvasRenderingContext2D, x:Float, y:Float, size:Float) {
		ctx.beginPath();
		ctx.arc(x, y, size, 0, Math.PI * 2, false);
		ctx.closePath();
		ctx.fill();
	}
	public static function strokeCircle(ctx:CanvasRenderingContext2D, x:Float, y:Float, size:Float) {
		ctx.beginPath();
		ctx.arc(x, y, size, 0, Math.PI * 2, false);
		ctx.closePath();
		ctx.stroke();
	}
	public static function fillCircleTL(ctx:CanvasRenderingContext2D, x:Float, y:Float, size:Float) {
		ctx.beginPath();
		ctx.arc(
			x + size / 2,
			y + size / 2,
			size / 2,
			0, Math.PI * 2, false
		);
		ctx.closePath();
		ctx.fill();
	}
	public static inline function drawWithGCOp(ctx:CanvasRenderingContext2D, op:GlobalCompositeOperation, fn:Void->Void) {
		var prevGCOp = ctx.globalCompositeOperation;
		ctx.globalCompositeOperation = op;
		fn();
		ctx.globalCompositeOperation = prevGCOp;
	}
	//
	public static function createLinearGradientOverCircle(ctx:CanvasRenderingContext2D, x:Float, y:Float, r:Float, dir:Float) {
		return ctx.createLinearGradient(
			x - Math.cos(dir) * r,
			y - Math.sin(dir) * r,
			x + Math.cos(dir) * r,
			y + Math.sin(dir) * r,
		);
	}
}