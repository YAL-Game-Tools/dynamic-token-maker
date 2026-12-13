package tools;

class ColorTools {
	public static function rgb(r, g, b) {
		return 'rgb(${Math.round(r)}, ${Math.round(g)}, ${Math.round(b)})';
	}
	public static function merge(c1, c2, ratio:Float) {
		var r1 = (1 - ratio) * 100;
		var r2 = ratio * 100;
		return 'color-mix(in srgb, $c1 $r1%, $c2 $r2%)';
	}
}