package parts;

import js.html.AnchorElement;
import js.html.DocumentTimeline;
import js.html.URL;
import haxe.DynamicAccess;
import js.html.SelectElement;
import js.html.InputElement;
import js.html.Blob;
import js.html.KeyboardEvent;

class ImageSaver {
	static var outFormat:SelectElement = document.querySelectorAuto("#out-format");
	static var outQuality:InputElement = document.querySelectorAuto("#out-quality");
	public static var outName:InputElement = document.querySelectorAuto("#out-name");
	static var downloader:AnchorElement = document.querySelectorAuto("#downloader");
	static function render(mode:TokenDrawMode, then:(blob:Blob, ext:String, mime:String)->Void, forcePNG = false) {
		var canvas = App.draw(mode);
		function handle(mime:String, ext:String, ?quality:Float) {
			var fn = blob -> then(blob, ext, mime);
			if (quality != null) {
				canvas.toBlob(fn, mime, quality);
			} else {
				canvas.toBlob(fn, mime);
			}
		}
		switch (forcePNG ? "png" : outFormat.value) {
			case "webp-ll": handle("image/webp", "webp", 1);
			case "webp": {
				var q = outQuality.parseAsNumber(-1);
				handle("image/webp", "webp", q >= 0 ? q / 100 : null);
			}
			default: handle("image/png", "png");
		}
	}
	static function notify(button:InputElement, prevText:String, newText:String, trouble:Bool) {
		button.value = newText;
		window.setTimeout(() -> {
			button.value = prevText;
		}, 700);
	}
	static function initCopySave(mode:TokenDrawMode, modeString:String) {
		var suffix:InputElement = document.querySelectorAuto('#out-suffix-$modeString');
		//
		var copyText:String = null;
		var copyButton:InputElement = document.querySelectorAuto('#copy-$modeString');
		copyButton.addEventListener("click", _ -> {
			copyText ??= copyButton.value;
			copyButton.value = "Copying...";
			render(mode, (blob, ext, mime) -> {
				var data = new DynamicAccess();
				data[mime] = blob;
				var items = [new ClipboardItem(data)];
				window.navigator.clipboard.write(cast items).then(_ -> {
					notify(copyButton, copyText, "Copied!", false);
				}, e -> {
					Console.error(e);
					notify(copyButton, copyText, "Error!", false);
				});
			}, true);
		});
		//
		var saveText:String = null;
		var saveButton:InputElement = document.querySelectorAuto('#save-$modeString');
		saveButton.addEventListener("click", _ -> {
			render(mode, (blob, ext, mime) -> {
				static var url:String = null;
				if (url != null) URL.revokeObjectURL(url);
				url = URL.createObjectURL(blob);
				downloader.href = url;
				var name = StringTools.trim(outName.value) + suffix.value;
				if (name == "") name = "Token";
				downloader.download = name + "." + ext;
				downloader.click();
			});
		});
	}
	public static function init() {
		initCopySave(Subject, "subject");
		initCopySave(Token, "token");
	}
}
@:native("ClipboardItem")
extern class ClipboardItem {
	function new(pairs:Any);
}