import js.html.InputElement;
import modes.EditorHelper;
import js.html.KeyboardEvent;
import js.html.Element;
import js.html.CanvasElement;
import DynTokenMaker.previewCanvas in canvas;

class Panner {
	public static var x = 0.;
	public static var y = 0.;
	public static var scale = 1.;
	public static function toLocalX(value:Float) return (value - x) / scale;
	public static function toLocalY(value:Float) return (value - y) / scale;
	//
	public static var panner:Element = document.querySelector("#result");
	static var bounds:Element = document.querySelector("#canvas-bounds");
	static var boundsWidth = 0.;
	static var boundsHeight = 0.;
	//
	public static function update() {
		var tfs = 'translate(${x}px, ${y}px) scale($scale)';
		if (scale > 1) {
			App.previewCanvas.classList.add("zoomed-in");
		} else App.previewCanvas.classList.remove("zoomed-in");
		//Console.log(tfs);
		canvas.style.transform = tfs;
		bounds.style.left = x + "px";
		bounds.style.top = y + "px";
		updateBounds();
		EditorHelper.mode.afterPanUpdate();
	}
	public static function updateBounds() {
		var w = canvas.width * scale;
		var h = canvas.height * scale;
		if (boundsWidth != w || boundsHeight != h) {
			boundsWidth = w;
			boundsHeight = h;
			bounds.style.width = w + "px";
			bounds.style.height = h + "px";
		}
	}
	//
	static var updatingSoon = false;
	public static function updateIfNecessary() {
		if (updatingSoon) {
			updatingSoon = false;
			update();
			return true;
		} else return false;
	}
	public static function updateSoon() {
		if (updatingSoon) return;
		updatingSoon = true;
		window.requestAnimationFrame(_ -> {
			updateIfNecessary();
		});
	}
	public static function ready() {
		x = Math.round((panner.offsetWidth - canvas.width) / 2);
		y = Math.round((panner.offsetHeight - canvas.height) / 2);
		update();
	}
	public static function init() {
		panner.addEventListener("keydown", (e:KeyboardEvent) -> {
			if (e.code != "Space") return;
			var radio:InputElement = document.querySelectorAuto('#mode input:checked');
			var swap = EditorHelper.setMode("pan");
			if (swap != null) {
				var panRadio:InputElement = document.querySelectorAuto('#mode input[value="pan"]');
				if (panRadio != null) panRadio.checked = true;
				var swapBack = null;
				swapBack = function(e:KeyboardEvent) {
					if (e.code == "Space") {
						if (radio != null) radio.checked = true;
						EditorHelper.setMode(swap);
						window.removeEventListener("keyup", swapBack);
					}
				}
				window.addEventListener("keyup", swapBack);
			}
		});
		document.getElementById("pan-reset").addEventListener("click", (e) -> {
			scale = 1;
			for (_ in 0 ... 8) {
				if (canvas.height > panner.offsetHeight || canvas.width > panner.offsetWidth) {
					scale /= Math.sqrt(2);
				} else break;
			}
			ready();
		});
	}
}