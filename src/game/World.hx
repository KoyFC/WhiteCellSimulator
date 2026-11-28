package game;

import fried.physics2d.Collider2D;
import fried.scene.Transform2D;

class World {
	public static inline var WIDTH = 1920;
	public static inline var HEIGHT = 1080;

	public static inline function clamp(value:Float, min:Float, max:Float):Float {
		return value < min ? min : (value > max ? max : value);
	}

	public static function keepInside(collider:Collider2D):Void {
		var owner = Std.downcast(collider.transform.parent, Transform2D);
		if (owner == null) {
			return;
		}
		owner.x += clamp(collider.left, 0, WIDTH - (collider.right - collider.left)) - collider.left;
		owner.y += clamp(collider.top, 0, HEIGHT - (collider.bottom - collider.top)) - collider.top;
	}
}
