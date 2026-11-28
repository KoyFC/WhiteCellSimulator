package components;

import game.GameState;
import game.World;
import game.GameMode;
import game.VoxelModels;
import fried.audio.Sound;
import fried.io.Assets;
import fried.physics2d.Collider2D;
import fried.physics2d.Physics2D;
import fried.graphics.Texture;
import fried.scene.Component;
import fried.scene.GameObject;
import fried.scene.Scene;
import fried.scene.SpriteRenderer;
import fried.scene.Transform2D;

class Enemy extends Component {
	static inline var BASE_SPEED = 50;
	static inline var SPEED_PER_STEP = 10;
	static inline var MAX_SPEED = 150;
	static inline var MAX_HEALTH = 3;
	static inline var INVINCIBILITY_TIME = 0.5;
	static inline var CONTACT_DAMAGE = 1;
	static inline var BASE_POINTS = 10;
	static inline var POINTS_PER_STEP = 5;

	static var overlapping:Array<Collider2D> = [];

	var target:Player;

	public var collider(default, null):Collider2D;
	public var health(default, null):Health;

	var place:Transform2D;

	public function new(target:Player = null) {
		super();
		this.target = target;
	}

	public static function create(scene:Scene, texture:Texture, target:Player, priority:Int):Enemy {
		var object = new GameObject("Enemy", new Transform2D());
		var sprite = object.addComponent(new SpriteRenderer(texture));
		sprite.priority = priority;
		var enemy = object.addComponent(new Enemy(target));
		child(object, "Hitbox", new Transform2D()).addComponent(new Collider2D(texture.width, texture.height));
		child(object, "Health", null).addComponent(new Health(MAX_HEALTH, INVINCIBILITY_TIME));
		child(object, "Blink", null).addComponent(new InvincibilityBlink());
		scene.add(object);
		return enemy;
	}

	static function child(parent:GameObject, name:String, transform:Transform2D):GameObject {
		var object = new GameObject(name, transform);
		object.transform.setParent(parent.transform);
		return object;
	}

	override function awake():Void {
		place = need(Transform2D);
	}

	override function start():Void {
		collider = gameObject.getComponentInChildren(Collider2D);
		health = gameObject.getComponentInChildren(Health);
		if (gameObject.scene.camera3D != null) {
			gameObject.getComponent(SpriteRenderer).enabled = false;
		}
		MeshMirror.attach(gameObject, VoxelModels.virus(GameMode.step(1, 4)));
		var hitSound = Sound.from(Assets.game("sounds/enemy_hit.wav"));
		var deathSound = Sound.from(Assets.game("sounds/enemy_death.wav"));
		health.onDamage = function(_) {
			if (health.isAlive) {
				hitSound.play();
			}
		};
		health.onDeath = function() {
			deathSound.play();
			GameState.addScore(BASE_POINTS + GameState.difficultyStep() * POINTS_PER_STEP);
			gameObject.destroy();
		};
	}

	override function update(delta:Float):Void {
		if (GameState.isPaused) {
			return;
		}
		var targetCollider = target.collider;
		if (collider.overlaps(targetCollider)) {
			target.health.takeDamage(CONTACT_DAMAGE);
			gameObject.destroy();
			return;
		}

		var dx = targetCollider.centerX - collider.centerX;
		var dy = targetCollider.centerY - collider.centerY;
		var distance = Math.sqrt(dx * dx + dy * dy);
		if (distance > 0) {
			place.rotation = Math.atan2(dy, dx) * 180 / Math.PI + 90;
			var step = Math.min(MAX_SPEED, BASE_SPEED + GameState.difficultyStep() * SPEED_PER_STEP) * delta;
			place.translate(dx / distance * step, dy / distance * step);
		}

		separateFromOtherEnemies();
		World.keepInside(collider);
	}

	function separateFromOtherEnemies():Void {
		Physics2D.overlapBoxAll(gameObject.scene, collider.left, collider.top, collider.right - collider.left, collider.bottom - collider.top,
			overlapping, collider);
		for (other in overlapping) {
			if (other.gameObject.getComponentInParent(Enemy) == null) {
				continue;
			}
			var overlapX = Math.min(collider.right - other.left, other.right - collider.left);
			var overlapY = Math.min(collider.bottom - other.top, other.bottom - collider.top);
			if (overlapX < overlapY) {
				place.x += (collider.centerX < other.centerX ? -overlapX : overlapX) / 2;
			} else {
				place.y += (collider.centerY < other.centerY ? -overlapY : overlapY) / 2;
			}
		}
	}
}
