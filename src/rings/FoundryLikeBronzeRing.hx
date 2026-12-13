package rings;

import js.html.CanvasGradient;
import js.html.CanvasRenderingContext2D;
import js.html.InputElement;

/**
	Close enough to pass for a real Foundry ring in chat!
	(I've been told that I can't distribute a copy of the actual Foundry ring)
**/
class FoundryLikeBronzeRing extends TokenRing {
	//
	static var radiiArray:Array<Array<Float>> = [
		// [outer edge, highlight edge, accent starts, inner fade]
		[0.115, 0.09, 0.055, -0.05],
		[0.08, 0.052, 0.030, -0.05],
		[0.08, 0.052, 0.030, -0.05],
		[0.05, 0.035, 0.02, -0.05],
		[0.05, 0.035, 0.02, -0.05],
	];
	//
	static var ringSize:InputElement;
	static var currentRadii(get, never):Array<Float>;
	static function get_currentRadii() {
		ringSize ??= App.findInput("#out-token-ring-size");
		return radiiArray[Std.parseInt(ringSize.value)];
	}
	static var galleryColors:InputElement;
	//
	override function getWidth(r:Float, f:Float):Float {
		return currentRadii[0] * f;
	}
	override function draw(ctx:CanvasRenderingContext2D, x:Float, y:Float, r:Float, f:Float) {
		var grad:CanvasGradient;
		var radii = currentRadii;
		//
		galleryColors ??= App.findInput("#out-token-ring-gallery-colors");
		var useGalleryColors = galleryColors.checked;
		//
		var outerRad = r + f * radii[0];
		var outerBright = "#7b5442";
		var outerDark = "#1a1313";
		grad = ctx.createLinearGradientOverCircle(x, y, r, Math.PI / 4);
		grad.addColorStop(0, outerBright);
		grad.addColorStop(0.1, merge(outerBright, outerDark, 0.5));
		grad.addColorStop(0.5, merge(outerBright, outerDark, 0.7));
		grad.addColorStop(1, outerDark);
		ctx.fillStyle = grad;
		ctx.fillCircle(x, y, outerRad);
		//
		var innerRad = r + f * radii[1];
		grad = ctx.createLinearGradientOverCircle(x, y, innerRad, Math.PI / 2 * 0.9);
		grad.addColorStop(0, "#593c1f");
		grad.addColorStop(1, "#dcc5ab");
		ctx.fillStyle = grad;
		ctx.fillCircle(x, y, innerRad);
		//
		var edgeColor = "#be9b83";
		grad = ctx.createLinearGradientOverCircle(x, y, innerRad, Math.PI / 4);
		grad.addColorStop(0.0, edgeColor + "FF");
		grad.addColorStop(0.1, edgeColor + "00");
		var edgeWidth = f * 0.003;
		ctx.lineWidth = edgeWidth;
		ctx.strokeStyle = grad;
		ctx.strokeCircle(x, y, innerRad + edgeWidth / 2);
		//
		var accentRad = r + f * radii[2];
		grad = ctx.createRadialGradient(x, y, r, x, y, accentRad);
		for (step in 0 ... 3) {
			var fade = step == 1 ? 184/255 : 1;
			var color;
			if (step == 1) {
				color = useGalleryColors ? "#2f0904" : merge("black", "#3e100F", 0.71);
			} else {
				color = useGalleryColors ? "#3d1010" : "#3e100F";
			}
			if (step == 2 && !useGalleryColors) grad.addColorStop(0.8, color);
			grad.addColorStop(step / 2, color);
			if (step == 0 && !useGalleryColors) grad.addColorStop(0.2, color);
		}
		ctx.fillStyle = grad;
		ctx.fillCircle(x, y, accentRad);
		
		// this little light rim that gallery tokens sometimes have for flavor
		if (useGalleryColors) {
			var accentEdgeColor = "#571916";
			grad = ctx.createLinearGradientOverCircle(x, y, r, Math.PI / 4);
			grad.addColorStop(0.0, accentEdgeColor + "FF");
			grad.addColorStop(0.1, accentEdgeColor + "00");
			grad.addColorStop(0.9, accentEdgeColor + "00");
			grad.addColorStop(1.0, accentEdgeColor + "FF");
			ctx.lineWidth = edgeWidth;
			ctx.strokeStyle = grad;
			ctx.strokeCircle(x, y, r + edgeWidth / 2);
		}
		
		//
		var fadeRad = r + f * radii[3];
		grad = ctx.createRadialGradient(x, y, fadeRad, x, y, r);
		var fadeStart = useGalleryColors ? "#1a1818" : "#272322";
		grad.addColorStop(0, fadeStart);
		grad.addColorStop(0.5, fadeStart);
		grad.addColorStop(1, useGalleryColors ? "#0a0101" : "#130f0e");
		ctx.fillStyle = grad;
		ctx.fillCircle(x, y, r);
		//
	}
}