package components;

import fried.physics2d.Collider2D;
import fried.scene.Camera;
import fried.scene.Component;
import game.GameState;
import game.World;

// Keeps the Collider2D it follows in view, inside the world. On the Camera it moves, or below it.
@:serializable
class CameraFollow extends Component {
	public var target:Collider2D;

	var camera:Camera;

	public function new(target:Collider2D = null) {
		super();
		this.target = target;
	}

	override function start():Void {
		camera = gameObject.getComponentInParent(Camera);
		if (camera == null || target == null) {
			throw 'A CameraFollow needs a Camera on its object or above it and a target Collider2D on ${gameObject.name}.';
		}
	}

	override function update(delta:Float):Void {
		if (GameState.isPaused) {
			return;
		}
		if (target.gameObject.isDestroyed) {
			return;
		}
		var scene = gameObject.scene;
		var halfViewWidth = scene.viewWidth / camera.zoom / 2;
		var halfViewHeight = scene.viewHeight / camera.zoom / 2;
		camera.lookAt(follow(target.centerX, halfViewWidth, World.WIDTH), follow(target.centerY, halfViewHeight, World.HEIGHT));
	}

	static function follow(position:Float, halfView:Float, worldSize:Float):Float {
		if (halfView * 2 >= worldSize) {
			return worldSize / 2;
		}
		return World.clamp(position, halfView, worldSize - halfView);
	}
}
