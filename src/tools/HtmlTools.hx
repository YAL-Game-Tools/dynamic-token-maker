package tools;

import js.html.InputElement;
import js.html.SelectElement;
import js.html.Node;
import haxe.Rest;
import js.html.Document;
import haxe.extern.EitherType;
import js.html.Element;
import js.Browser.document;

class HtmlTools {
	private static inline function asElement(el:EitherType<Document, Element>):Element {
		return cast el;
	}
	
	public static inline function querySelectorEls(el:EitherType<Document, Element>, selectors:String):ElementList {
		return cast asElement(el).querySelectorAll(selectors);
	}
	public static inline function querySelectorAllAuto<T:Element>(el:EitherType<Document, Element>, selectors:String, ?c:Class<T>):ElementListOf<T> {
		return cast asElement(el).querySelectorAll(selectors);
	}
	public static inline function querySelectorAuto<T:Element>(
		el:EitherType<Document, Element>, selectors:String, ?c:Class<T>
	):T {
		return cast asElement(el).querySelector(selectors);
	}
	public static function appendMixed(el:Element, values:Rest<EitherType<String, Node>>) {
		for (item in values) {
			el.append(item);
		}
	}
	public static function appendOption(select:SelectElement, name:String, ?value:String) {
		var option = document.createOptionElement();
		option.append(name);
		if (value != null) option.value = value;
		select.append(option);
		return option;
	}
	public static function parseAsNumber(input:InputElement, defValue = 0.) {
		var value = Std.parseFloat(input.value);
		if (Math.isFinite(value)) {
			input.classList.remove("error");
			return value;
		} else {
			input.classList.add("error");
			return defValue;
		}
	}
	public static function parseAsRounded(input:InputElement, defValue = 0) {
		return Math.round(parseAsNumber(input, defValue));
	}
	public static function addNumber(input:InputElement, delta:Float) {
		var value = parseAsNumber(input) + delta;
		input.valueAsNumber = value;
		return value;
	}
}
extern class ElementList implements ArrayAccess<Element> {
	public var length(default, never):Int;
	public function item(index:Int):Element;
}
extern class ElementListOf<T:Element> implements ArrayAccess<T> {
	public var length(default, never):Int;
	public function item(index:Int):T;
}