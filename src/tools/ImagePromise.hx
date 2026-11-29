package tools;

import js.html.ImageElement;
import js.lib.Promise;

abstract ImagePromise(Promise<ImageElement>){
	public function new(url:String) {
		this = new Promise((resolve, reject) -> {
			var img = document.createImageElement();
			img.onload = () -> {
				resolve(img);
			};
			img.onerror = () -> {
				reject('Failed to fetch "$url"');
			};
			img.src = url;
		});
	}
}