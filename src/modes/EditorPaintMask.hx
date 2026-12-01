package modes;

import js.html.CanvasRenderingContext2D;
import js.html.CanvasElement;

class EditorPaintMask extends EditorMode {
	override function enable() {
		App.drawSoon();
	}
	override function disable() {
		App.drawSoon();
	}
	//
	static var points:Array<{x:Float, y:Float }> = [];
	public static var isDrawing = false;
	public static function drawTo(ctx:CanvasRenderingContext2D, dx:Float, dy:Float) {
		if (points.length == 0) return;
		ctx.save();
		ctx.translate(dx, dy);
		ctx.lineWidth = 20;
		ctx.lineCap = "round";
		ctx.lineJoin = "round";
		ctx.strokeStyle = "white";
		var first = points[0];
		if (points.length > 1) {
			ctx.beginPath();
			ctx.moveTo(first.x, first.y);
			for (i in 1 ... points.length) {
				var p = points[i];
				ctx.lineTo(p.x, p.y);
			}
			//ctx.closePath();
			ctx.stroke();
		} else {
			ctx.fillStyle = "white";
			ctx.beginPath();
			ctx.arc(
				first.x, first.y, ctx.lineWidth / 2,
				0, Math.PI * 2, false
			);
			ctx.closePath();
			ctx.fill();
		}
		ctx.restore();
	}
	override function handleMove(e:EditorMouseEvent) {
		if (e.kind == Down) {
			points = [{ x: e.foreX, y: e.foreY }];
		} else {
			points.push({ x: e.foreX, y: e.foreY });
			if (e.kind == Up) {
				var canvas = App.addMaskCanvas;
				if (canvas.width < App.foreground.width || canvas.height < App.foreground.height) {
					var bigger = document.createCanvasElement();
					bigger.width = App.foreground.width;
					bigger.height = App.foreground.height;
					var biggerCtx = bigger.getContext2d();
					biggerCtx.drawImage(canvas, 0, 0);
					App.addMaskCanvas = canvas = bigger;
				}
				drawTo(canvas.getContext2d(), 0, 0);
				points = [];
			}
		}
		App.drawSoon();
	}
}