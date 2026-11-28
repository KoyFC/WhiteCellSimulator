package components;

import game.World;
import game.GameMode;
import game.VoxelModels;
import fried.physics2d.Collider2D;
import fried.physics2d.Physics2D;
import fried.graphics.Texture;
import fried.scene.Component;
import fried.scene.GameObject;
import fried.scene.Scene;
import fried.scene.SpriteRenderer;
import fried.scene.Transform2D;
import game.GameState;

class Projectile extends Component {
	static inline var DAMAGE = 1;

	static var overlapping:Array<Collider2D> = [];

	var velocityX:Float = 0;
	var velocityY:Float = 0;

	public var collider(default, null):Collider2D;

	var place:Transform2D;

	public static function create(scene:Scene, texture:Texture, priority:Int):Projectile {
		var object = new GameObject("Projectile", new Transform2D());
		object.addComponent(new SpriteRenderer(texture)).priority = priority;
		var projectile = object.addComponent(new Projectile());
		var hitbox = new GameObject("Hitbox", new Transform2D());
		hitbox.addComponent(new Collider2D(texture.width, texture.height));
		hitbox.transform.setParent(object.transform);
		scene.add(object);
		return projectile;
	}

	override function awake():Void {
		place = need(Transform2D);
	}

	override function start():Void {
		collider = gameObject.getComponentInChildren(Collider2D);
		if (gameObject.scene.camera3D != null) {
			gameObject.getComponent(SpriteRenderer).enabled = false;
		}
		MeshMirror.attach(gameObject, VoxelModels.antibody(GameMode.step(1, 4)));
	}

	public function fire(x:Float, y:Float, directionX:Float, directionY:Float, speed:Float):Void {
		var length = Math.sqrt(directionX * directionX + directionY * directionY);
		if (length == 0) {
			return;
		}
		velocityX = directionX / length * speed;
		velocityY = directionY / length * speed;
		place.x = x - (collider.centerX - place.x);
		place.y = y - (collider.centerY - place.y);
		place.rotation = Math.atan2(velocityY, velocityX) * 180 / Math.PI + 90;
		gameObject.active = true;
	}

	public function deactivate():Void {
		gameObject.active = false;
	}

	override function update(delta:Float):Void {
		if (GameState.isPaused) {
			return;
		}
		place.translate(velocityX * delta, velocityY * delta);
		if (collider.right < 0 || collider.left > World.WIDTH || collider.bottom < 0 || collider.top > World.HEIGHT) {
			deactivate();
			return;
		}

		Physics2D.overlapBoxAll(gameObject.scene, collider.left, collider.top, collider.right - collider.left, collider.bottom - collider.top,
			overlapping, collider);
		for (other in overlapping) {
			var enemy = other.gameObject.getComponentInParent(Enemy);
			if (enemy != null) {
				enemy.health.takeDamage(DAMAGE);
				deactivate();
				return;
			}
		}
	}
}
