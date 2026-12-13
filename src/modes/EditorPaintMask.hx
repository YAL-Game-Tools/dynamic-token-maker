package modes;

import js.html.Element;
import js.html.MouseEvent;
import js.html.InputElement;
import js.html.CanvasRenderingContext2D;
import js.html.CanvasElement;

class EditorPaintMask extends EditorMode {
	static var brushSize:InputElement = document.querySelectorAuto("#mask-brush-size");
	static var brushSizeSlider:InputElement = document.querySelectorAuto("#mask-brush-size-slider");
	static var wantErase:InputElement = document.querySelectorAuto("#mask-erase");
	static var brushPreview:Element = document.querySelectorAuto("#brush-preview");
	public static var ghostOpacity:InputElement = document.querySelectorAuto("#mask-ghost-opacity");
	public function new() {
		super();
		static var isReady = false;
		if (!isReady) {
			isReady = true;
			brushPreview.style.display = "none";
			Panner.panner.append(brushPreview);
			brushSize.addEventListener("input", e -> {
				var n = brushSize.valueAsNumber;
				if (Math.isFinite(n)) brushSizeSlider.valueAsNumber = n;
				syncBrushSize();
			});
			brushSizeSlider.addEventListener("input", e -> {
				var n = brushSizeSlider.valueAsNumber;
				if (Math.isFinite(n)) brushSize.valueAsNumber = n;
				syncBrushSize();
			});
			syncBrushSize();
			//
			document.getElementById("mask-clear").addEventListener("click", e -> {
				var canvas = App.addMaskCanvas;
				canvas.getContext2d().clearRect(-1, -1, canvas.width + 2, canvas.height + 2);
				App.drawSoon();
			});
		}
	}
	static function syncBrushSize() {
		static var currentSize = 0.0;
		var size = brushSize.valueAsNumber;
		if (!Math.isFinite(size)) return;
		size *= Panner.scale;
		if (size == currentSize) return;
		currentSize = size;
		var sizeStr = (cast size).toFixed(2);
		var halfStr = (cast (size / 2)).toFixed(2);
		var s = brushPreview.style;
		s.marginTop = s.marginLeft = '-${halfStr}px';
		s.width = s.height = '${sizeStr}px';
	}
	static function onMouseMove(e:MouseEvent) {
		//brushPreview.style.display = "";
		brushPreview.style.left = e.offsetX + "px";
		brushPreview.style.top = e.offsetY + "px";
	}
	override function enable() {
		App.drawSoon();
		brushPreview.style.display = "";
		Panner.panner.addEventListener("mousemove", onMouseMove);
		syncBrushSize();
	}
	override function disable() {
		App.drawSoon();
		brushPreview.style.display = "none";
		Panner.panner.removeEventListener("mousemove", onMouseMove);
	}
	//
	static var points:Array<{x:Float, y:Float }> = [];
	public static var isDrawing = false;
	public static var isErasing = false;
	public static function drawTo(ctx:CanvasRenderingContext2D, dx:Float, dy:Float) {
		if (points.length == 0) return;
		ctx.save();
		ctx.translate(dx, dy);
		ctx.lineWidth = Math.max(1, brushSize.parseAsNumber(0));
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
		var x = e.foreX, y = e.foreY;
		if (e.kind == Down) {
			points = [osh(x, y)];
			isDrawing = true;
			isErasing = e.event.button == 2;
			if (wantErase.checked) isErasing = !isErasing;
		} else if (points.length > 0) {
			//
			var last = points[points.length - 1];
			if (x != last.x || y != last.y) {
				points.push(osh(x, y));
			}
			//
			if (e.kind == Up) {
				isDrawing = false;
				//
				var canvas = App.addMaskCanvas;
				if (canvas.width < App.foreground.width || canvas.height < App.foreground.height) {
					var bigger = document.createCanvasElement();
					bigger.width = App.foreground.width;
					bigger.height = App.foreground.height;
					var biggerCtx = bigger.getContext2d();
					biggerCtx.drawImage(canvas, 0, 0);
					App.addMaskCanvas = canvas = bigger;
				}
				//
				if (isErasing) {
					var ctx = canvas.getContext2d();
					var op = ctx.globalCompositeOperation;
					ctx.globalCompositeOperation = "destination-out";
					drawTo(canvas.getContext2d(), 0, 0);
					ctx.globalCompositeOperation = op;
				} else {
					drawTo(canvas.getContext2d(), 0, 0);
				}
				//
				points = [];
			}
		}
		App.drawSoon();
	}
	override function handleZoom(e:EditorMouseEvent) {
		var n = brushSize.parseAsNumber(0) - e.wheelDelta * 5;
		brushSize.valueAsNumber = n;
		syncBrushSize();
	}
	override function afterPanUpdate() {
		syncBrushSize();
	}
}