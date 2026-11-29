package modes;

import js.html.MouseEvent;

class EditorMouseEvent {
	public var event:MouseEvent;
	public var kind:EditorMouseEventKind;
	//
	public var x = 0.;
	public var y = 0.;
	//public var px = 0.;
	//public var py = 0.;
	public var localDX = 0.;
	public var localDY = 0.;
	public var globalDX = 0.;
	public var globalDY = 0.;
	public var wheelDelta = 0.;
	//
	public var foreX(get, never):Float;
	function get_foreX() return x - App.foreDX;
	public var foreY(get, never):Float;
	function get_foreY() return y - App.foreDY;
	//
	public function new(event:MouseEvent, kind:EditorMouseEventKind) {
		this.event = event;
		this.kind = kind;
	}
}
enum EditorMouseEventKind {
	Down;
	Move;
	Up;
	Zoom;
}
