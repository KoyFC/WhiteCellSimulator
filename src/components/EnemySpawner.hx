package components;

import fried.graphics.Texture;
import game.GameState;
import game.World;
import fried.physics2d.Collider2D;
import fried.scene.Component;
import fried.scene.GameObject;
import fried.scene.SpriteRenderer;
import fried.scene.Transform2D;

@:serializable
class EnemySpawner extends Component {
	static inline var INITIAL_ENEMIES = 4;
	static inline var MAX_ENEMIES = 20;
	static inline var SAFE_RADIUS = 200;
	static inline var BASE_INTERVAL = 2.0;
	static inline var INTERVAL_PER_STEP = 0.25;
	static inline var MIN_INTERVAL = 0.5;
	static inline var SCALE = 2;
	static inline var PRIORITY = 8;

	public var texture:Texture;

	// The Player that enemies come for.
	public var target:Player;

	var targetCollider:Collider2D;
	var enemies:Array<Enemy> = [];
	var spawnTimer:Float = BASE_INTERVAL;

	public function new(texture:Texture = null, target:Player = null) {
		super();
		this.texture = texture;
		this.target = target;
	}

	override function start():Void {
		targetCollider = target == null ? null : target.gameObject.getComponentInChildren(Collider2D);
		if (targetCollider == null) {
			throw 'An EnemySpawner needs a target Player with a Collider2D child.';
		}
		for (i in 0...INITIAL_ENEMIES) {
			spawn();
		}
	}

	override function update(delta:Float):Void {
		if (GameState.isPaused) {
			return;
		}
		var index = enemies.length;
		while (index-- > 0) {
			var enemy = enemies[index];
			if (enemy.gameObject.isDestroyed) {
				enemies.splice(index, 1);
			}
		}
		if (enemies.length >= MAX_ENEMIES) {
			return;
		}
		spawnTimer -= delta;
		if (spawnTimer <= 0) {
			spawnTimer = Math.max(MIN_INTERVAL, BASE_INTERVAL - GameState.difficultyStep() * INTERVAL_PER_STEP);
			spawn();
		}
	}

	function spawn():Void {
		var width = texture.width * SCALE;
		var height = texture.height * SCALE;
		var x:Float;
		var y:Float;
		do {
			x = Math.random() * (World.WIDTH - width);
			y = Math.random() * (World.HEIGHT - height);
		} while (distanceToTarget(x + width / 2, y + height / 2) <= SAFE_RADIUS);

		var enemy = Enemy.create(gameObject.scene, texture, target, PRIORITY);
		var place:Transform2D = cast enemy.gameObject.transform;
		place.x = x;
		place.y = y;
		place.setScale(SCALE);
		enemies.push(enemy);
	}

	function distanceToTarget(x:Float, y:Float):Float {
		var dx = x - targetCollider.centerX;
		var dy = y - targetCollider.centerY;
		return Math.sqrt(dx * dx + dy * dy);
	}
}
