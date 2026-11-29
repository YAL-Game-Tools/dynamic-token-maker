package tools;

import haxe.macro.Context;
import haxe.macro.Expr;
import haxe.macro.TypedExprTools;

/** @author YellowAfterlife */
class ObjectShorthandMacro {
	public static macro function osh(args:Array<Expr>):Expr {
		var pairs:Array<ObjectField> = [];
		for (arg in args) {
			var unpacked = arg;
			for (_ in 0 ... 8) {
				switch (unpacked.expr) {
					case EDisplay(e, displayKind): unpacked = e;
					case ECast(e, t): unpacked = e;
					case EUntyped(e): unpacked = e;
					default: break;
				}
			}
			switch (unpacked.expr) {
				case EField(e, field, kind):
					pairs.push({ field: field, expr: arg });
				case EConst(CIdent(name)):
					pairs.push({ field: name, expr: arg });
				case EObjectDecl(extras):
					for (field in extras) pairs.push(field);
				case EBlock([]):
					// probably just caught mid-completion
				case EArrayDecl([]):
					// ditto
				case EArrayDecl(exprs):
					var first = exprs[0];
					var obj = Context.typeExpr(first);
					var p = exprs[0].pos;
					switch (obj.t) {
						case TAnonymous(_.get() => at):
							for (field in at.fields) {
								var fieldName = field.name;
								pairs.push({
									field: fieldName,
									expr: macro @:pos(p) $first.$fieldName
								});
							}
						default:
							Context.error("Can't unpack " + obj.t, exprs[0].pos);
					}
				default:
					Context.error("Expected a `field`, `object.field`, or `{ ...fields }`. Got " + arg.expr.getName(), arg.pos);
			}
		}
		return {
			expr: EObjectDecl(pairs),
			pos: Context.currentPos(),
		}
	}
}