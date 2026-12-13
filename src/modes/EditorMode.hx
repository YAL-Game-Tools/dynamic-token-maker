package modes;

import js.html.Element;

class EditorMode {
	public var id:String;
	//
	private var panner(get, never):Element;
	inline function get_panner() return Panner.panner;
	//
	public function new() {
		
	}
	public function enable() {
		
	}
	public function disable() {
		
	}
	public function handleMove(e:EditorMouseEvent) {
		//
	}
	public function handleZoom(e:EditorMouseEvent) {
		//
	}
	public function afterDraw() {
		//
	}
	public function afterPanUpdate() {
		//
	}
}