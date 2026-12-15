package tools;
import haxe.io.Bytes;
import haxe.io.Path;
import sys.io.File;
import haxe.macro.Context;
import haxe.macro.Compiler;
import sys.FileSystem;
using StringTools;

class UpdatePHP {
	public static macro function run():Void {
		Context.onAfterGenerate(() -> {
			var dir = Path.directory(Compiler.getOutput());
			var now = Date.now();
			var nowStr = DateTools.format(Date.now(), "%F_%H-%M");
			var indexHTML = File.getContent(Path.join([dir, "index.html"]));
			indexHTML = indexHTML.replace("BUILD_DATE", nowStr);
			indexHTML = ~/"([^"]+)\?mtime"/g.map(indexHTML, (rx:EReg) -> {
				var rel = rx.matched(1);
				var stat = FileSystem.stat(Path.join([dir, rel]));
				var time = DateTools.format(stat.mtime, "%F_%H-%M");
				return '"$rel?t=$time"';
			});
			File.saveContent(Path.join([dir, "index.php"]), indexHTML);
		});
	}
}