import js.html.CanvasRenderingContext2D;
import parts.*;
import js.html.URL;
import js.html.InputElement;
import js.html.Image;
import js.html.Element;
import js.html.SelectElement;
import modes.*;

@:expose("App")
class DynTokenMaker {
	/** what you see in the editor **/
	public static var previewCanvas = document.querySelectorAuto("#canvas");
	
	/** what gets saved/copied **/
	static var exportCanvas = document.createCanvasElement();
	
	/** painted bits that show outside the circle**/
	public static var addedMask = document.createCanvasElement();
	
	/** addedMask +- the current mask brush stroke **/
	static var currentAddedMask = document.createCanvasElement();
	
	/** what's in the ring **/
	static var inner = document.createCanvasElement();
	
	/** what's outside the ring **/
	static var outer = document.createCanvasElement();
	
	/** shows what you've added to the mask **/
	static var maskOutline = document.createCanvasElement();
	static var maskOutlineOuter = document.createCanvasElement();
	
	//static var bleed = document.createCanvasElement();
	//
	public static var foreground:TokenImage;
	public static var background:TokenImage;
	//
	public static function findInput<T:Element>(selector:String, ?c:Class<T>):T {
		var input:T = document.querySelectorAuto(selector);
		if (!input.classList.contains("update-on-change")) {
			input.classList.add("update-on-change");
			var eventType = "change";
			if (input.tagName == "INPUT" && (cast input:InputElement).type == "range") {
				// range inputs can't have errors so we can update them on `input`
				eventType = "input";
			}
			input.addEventListener(eventType, _ -> {
				draw();
			});
		}
		return input;
	}
	static var sizeRatio:SelectElement = findInput("#ratio");
	// circle
	public static var panX:InputElement = findInput("#pan-x");
	public static var panY:InputElement = findInput("#pan-y");
	public static var panSize:InputElement = findInput("#pan-size");
	public static var panBelow:InputElement = findInput("#pan-over");
	public static var panGhost:InputElement = findInput("#pan-ghost-opacity");
	// background
	public static var bgDX:InputElement = findInput("#bg-dx");
	public static var bgDY:InputElement = findInput("#bg-dy");
	public static var bgScale:InputElement = findInput("#bg-scale");
	public static var bgGhost:InputElement = findInput("#bg-ghost-opacity");
	// mask
	static var corners:Array<InputElement> = [for (i in 0 ... 4) findInput('#fill-corner-$i')];
	// output
	static var outFormat:SelectElement = findInput("#out-format");
	static var outQuality:InputElement = findInput("#out-quality");
	//
	public static var foreDX = 0;
	public static var foreDY = 0;
	static function getRatios() {
		return sizeRatio.value.split("/").map(s -> Std.parseInt(s));
	}
	public static function getCanvasSize(?r:Int, ?ratios:Array<Int>) {
		r ??= panSize.parseAsRounded();
		ratios ??= getRatios();
		return Math.round(r / ratios[1] * ratios[0]);
	}
	public static function getPadding(?r:Int, ?w:Int) {
		r ??= panSize.parseAsRounded();
		w ??= getCanvasSize(r);
		return (w - r) >> 1;
	}
	public static function draw(mode:TokenDrawMode = Preview) {
		var forExport = mode != Preview;
		var canvas = forExport ? exportCanvas : previewCanvas;
		var context = canvas.getContext2d();
		var x = panX.parseAsRounded();
		var y = panY.parseAsRounded();
		var r = panSize.parseAsRounded();
		var ratios = getRatios();
		//
		var canvasSize = getCanvasSize(r, ratios);
		var p = getPadding(r, canvasSize);
		if (sizeRatio.value == "1/1") {
			p = Math.ceil(RingDrawer.current.getWidth(r / 2, r * 1.5));
			canvasSize = r + p * 2;
		}
		canvas.width = canvasSize;
		canvas.height = canvasSize;
		//
		var h = canvas.width / 2;
		var hf = Math.floor(h);
		var hr = r / 2;
		var dx = foreDX = -(x - p);
		var dy = foreDY = -(y - p);
		//
		#if 0 // could gently blend outer and inner circles, but seems fine as-is
		var bleedCtx = bleed.mirrorContext2d(canvas);
		var bleedGrad = bleedCtx.createRadialGradient(h, h, hr - 5, h, h, hr);
		bleedGrad.addColorStop(0, "#00000000");
		bleedGrad.addColorStop(1, "#000000FF");
		bleedCtx.fillStyle = bleedGrad;
		bleedCtx.fillCircleTL(p, p, r);
		bleedCtx.globalCompositeOperation = "source-in";
		bleedCtx.drawImage(foreground, dx, dy);
		#end
		//
		inline function drawBackground(dest:CanvasRenderingContext2D) {
			dest.save();
			dest.translate(dx - bgDX.parseAsNumber(), dy - bgDY.parseAsNumber());
			var scale = bgScale.parseAsNumber(1);
			dest.scale(scale, scale);
			dest.drawImage(background, 0, 0);
			dest.restore();
		}
		if (background.yalReady) {
			var innerCtx = inner.mirrorContext2d(canvas);
			#if 1 // mask with circle!
			innerCtx.fillStyle = "blue";
			innerCtx.fillCircleTL(p, p, r);
			innerCtx.globalCompositeOperation = "source-in";
			#end
			drawBackground(innerCtx);
		}
		//
		var isPaintMask = (EditorHelper.mode is EditorPaintMask) && !forExport;
		if (isPaintMask) {
			var pmCtx = currentAddedMask.mirrorContext2d(canvas);
			pmCtx.drawImage(addedMask, dx, dy);
			if (EditorPaintMask.isDrawing) {
				if (EditorPaintMask.isErasing) {
					pmCtx.drawWithGCOp(Subtract, () -> {
						EditorPaintMask.drawTo(pmCtx, dx, dy);
					});
				} else EditorPaintMask.drawTo(pmCtx, dx, dy);
			}
		}
		inline function drawPaintMask(ctx:CanvasRenderingContext2D, qx:Float = 0, qy:Float = 0) {
			if (isPaintMask) {
				ctx.drawImage(currentAddedMask, qx, qy);
			} else {
				ctx.drawImage(addedMask, dx + qx, dy + qy);
			}
		}
		//
		if (foreground.yalReady) {
			var outerCtx = outer.mirrorContext2d(canvas);
			outerCtx.globalCompositeOperation = "source-over";
			for (i in 0 ... 4) {
				if (corners[i].checked) {
					var right = (i & 1) != 0;
					var bottom = (i & 2) != 0;
					var x1 = right ? hf : 0;
					var x2 = right ? canvas.width : hf;
					var y1 = bottom ? hf : 0;
					var y2 = bottom ? canvas.height : hf;
					outerCtx.fillRect(x1, y1, x2 - x1, y2 - y1);
				}
			}
			drawPaintMask(outerCtx);
			if (!background.yalReady || !panBelow.checked) {
				// if we don't have a background, we DO want to draw in the circle too!
				outerCtx.fillCircleTL(p, p, r);
			}
			outerCtx.drawWithGCOp(Overlap, () -> {
				outerCtx.drawImage(foreground, dx, dy);
			});
		}
		//
		for (step in -1 ... 2) {
			if (step == 0) {
				if (background.yalReady) context.drawImage(inner, 0, 0);
			} else if (panBelow.checked == (step < 0)) {
				if (foreground.yalReady) context.drawImage(outer, 0, 0);
			}
		}
		// draw ring:
		if (mode != Subject) {
			context.drawWithGCOp(Behind, () -> {
				RingDrawer.draw(context, p + r / 2, p + r / 2, r / 2, r * 1.5);
			});
		}
		// draw mask outline:
		if (isPaintMask) {
			var outlineCtx = maskOutline.mirrorContext2d(canvas);
			var outlineCtxOuter = maskOutlineOuter.mirrorContext2d(canvas);
			//
			static var dirs;
			dirs ??= [
				{ x: 1, y: 0 },
				{ x: 0, y: -1 },
				{ x: -1, y: 0 },
				{ x: 0, y: 1 },
			];
			// +-1px sans the cutout:
			for (dir in dirs) {
				drawPaintMask(outlineCtx, dir.x, dir.y);
			}
			/*outlineCtx.drawWithGCOp(Subtract, () -> {
				drawPaintMask(outlineCtx);
			});*/
			// black outer edge (+-1px):
			outlineCtx.drawWithGCOp(Overlap, () -> {
				outlineCtx.fillStyle = "black";
				outlineCtx.fillRect(0, 0, outlineCtx.canvas.width, outlineCtx.canvas.height);
			});
			for (dir in dirs) {
				outlineCtxOuter.drawImage(maskOutline, dir.x, dir.y);
			}
			// white inner edge:
			outlineCtx.drawWithGCOp(Overlap, () -> {
				outlineCtx.fillStyle = "white";
				outlineCtx.fillRect(0, 0, outlineCtx.canvas.width, outlineCtx.canvas.height);
			});
			outlineCtxOuter.drawImage(maskOutline, 0, 0);
			//
			outlineCtxOuter.drawWithGCOp(Subtract, () -> {
				drawPaintMask(outlineCtxOuter);
			});
			//
			for (step in 0 ... 2) context.drawImage(maskOutlineOuter, 0, 0);
		}
		// draw ghosts behind:
		if (!forExport) {
			var prevAlpha = context.globalAlpha;
			var panGhostAlpha = panGhost.parseAsNumber(0) / 100;
			if (panGhostAlpha > 0 && foreground.yalReady) context.drawWithGCOp(Behind, () -> {
				context.globalAlpha = panGhostAlpha;
				context.drawImage(foreground, dx, dy);
			});
			var bgGhostAlpha = bgGhost.parseAsNumber(0) / 100;
			if (bgGhostAlpha > 0 && background.yalReady) context.drawWithGCOp(Behind, () -> {
				context.globalAlpha = bgGhostAlpha;
				drawBackground(context);
			});
			context.globalAlpha = prevAlpha;
		}
		//
		if (!Panner.updateIfNecessary()) Panner.updateBounds();
		EditorHelper.mode.afterDraw();
		return canvas;
	}
	public static function drawSoon() {
		static var soon = false;
		if (soon) return;
		soon = true;
		window.requestAnimationFrame(_ -> {
			soon = false;
			draw();
		});
	}
	static var autoOutName = "";
	public static function main() {
		outFormat.addEventListener("change", e -> {
			outQuality.disabled = outFormat.value != "webp";
		});
		//
		var first = true;
		function createTokenImage(id:String) {
			var image:TokenImage = cast document.createImageElement();
			image.yalReady = false;
			image.addEventListener("load", () -> {
				image.yalReady = true;
				if (first) {
					if (foreground.yalReady && background.yalReady) {
						first = false;
						draw();
						Panner.ready();
					}
				} else {
					draw();
				}
			});
			//
			var clear:InputElement = document.querySelectorAuto('#clear-$id');
			clear.addEventListener("click", e -> {
				image.yalReady = false;
				draw();
			});
			//
			var button:InputElement = document.querySelectorAuto('#pick-$id');
			var picker:InputElement = document.querySelectorAuto('#input-$id');
			static var objects = new Map<String, String>();
			button.onclick = e -> { picker.click(); };
			picker.addEventListener("change", e -> {
				var file = picker.files[0];
				if (file == null) return;
				var currOutName = ImageSaver.outName.value;
				if (currOutName == "" || currOutName == autoOutName) {
					var newOutName = haxe.io.Path.withoutExtension(file.name);
					autoOutName = newOutName;
					ImageSaver.outName.value = newOutName;
				}
				//
				var last = objects[id];
				if (last != null) URL.revokeObjectURL(last);
				//
				var next = URL.createObjectURL(file);
				objects[id] = next;
				image.load(next);
			});
			//
			return image;
		}
		foreground = createTokenImage("fg");
		background = createTokenImage("bg");
		foreground.load("20180917-Tristian.webp");
		background.load("20180917-Tristian.jpg");
		//
		document.getElementById("fg-reset").addEventListener("click", e -> {
			if (foreground == null) return;
			var size = Math.round(Math.min(foreground.width, foreground.height) / 2);
			panSize.valueAsNumber = size;
			panX.valueAsNumber = (foreground.width - size) >> 1;
			panY.valueAsNumber = (foreground.height - size) >> 1;
			drawSoon();
		});
		document.getElementById("bg-reset").addEventListener("click", e -> {
			bgDX.valueAsNumber = 0;
			bgDY.valueAsNumber = 0;
			bgScale.valueAsNumber = 1;
			drawSoon();
		});
		//
		for (fs in document.querySelectorAllAuto("#config fieldset", Element)) {
			fs.querySelector("legend").addEventListener("click", e -> {
				if (fs.classList.contains("hide")) {
					fs.classList.remove("hide");
				} else fs.classList.add("hide");
			});
		}
		//
		RingDrawer.init();
		EditorHelper.init();
		ImageSaver.init();
		Panner.init();
	}
}
extern class TokenImage extends Image {
	public var yalReady:Bool;
	public inline function load(src:String) {
		this.yalReady = false;
		this.src = src;
	}
}
enum TokenDrawMode {
	Preview;
	Subject;
	Token;
}
