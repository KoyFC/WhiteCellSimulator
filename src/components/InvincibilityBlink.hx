package components;

import fried.scene.Component;
import fried.scene.SpriteRenderer;
import game.GameState;

// Blinks the SpriteRenderer above it while the Health below that object is invincible.
@:serializable
class InvincibilityBlink extends Component {
	static inline var BLINKS_PER_SECOND = 10;

	var sprite:SpriteRenderer;
	var health:Health;

	public function new() {
		super();
	}

	override function start():Void {
		sprite = gameObject.getComponentInParent(SpriteRenderer);
		health = sprite == null ? null : sprite.gameObject.getComponentInChildren(Health);
		if (sprite == null || health == null) {
			throw 'An InvincibilityBlink needs a SpriteRenderer above it and a Health below that object on ${gameObject.name}.';
		}
	}

	override function update(delta:Float):Void {
		if (GameState.isPaused) {
			return;
		}
		sprite.enabled = !health.isInvincible || Std.int(health.invincibilityTimer * BLINKS_PER_SECOND) % 2 == 1;
	}
}
