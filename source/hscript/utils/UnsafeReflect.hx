package hscript.utils;

/**
 * hscript-improved 的 UnsafeReflect（CNE 依赖）。
 * CodenameCrew 的 hscript-improved 在 `hscript/utils/UnsafeReflect.hx`，
 * 标准 haxelib 的 hscript 2.x 没有，这里补一个等价实现：
 * 调用失败不抛异常（脚本里调用不存在的成员时返回 null）。
**/
class UnsafeReflect {
  public static function callMethodSafe(o:Dynamic, func:Dynamic, args:Array<Dynamic>):Dynamic {
    if (func == null) return null;
    try {
      return Reflect.callMethod(o, func, args == null ? [] : args);
    } catch (e:Dynamic) {
      return null;
    }
  }

  public static function field(o:Dynamic, name:String):Dynamic {
    try return Reflect.field(o, name) catch (e:Dynamic) return null;
  }
}
