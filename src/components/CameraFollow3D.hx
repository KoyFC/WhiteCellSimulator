package components;

import fried.physics.Collider;
import fried.scene.Camera3D;
import fried.scene.Component;
import fried.scene.Transform3D;
import game.GameState;
import game.World3D;

@:serializable
class CameraFollow3D extends Component {
	public var target:Collider;
	public var height:Float;
	public var distance:Float;

	var camera:Camera3D;
	var cameraPlace:Transform3D;

	public function new(target:Collider = null, height:Float = 14.0, distance:Float = 9.0) {
		super();
		this.target = target;
		this.height = height;
		this.distance = distance;
	}

	override function start():Void {
		camera = gameObject.getComponentInParent(Camera3D);
		if (camera == null || target == null) {
			throw 'A CameraFollow3D needs a Camera3D on its object or above it and a target Collider on ${gameObject.name}.';
		}
		cameraPlace = cast camera.transform;
		follow();
	}

	override function update(delta:Float):Void {
		if (GameState.isPaused) {
			return;
		}
		if (target.gameObject.isDestroyed) {
			return;
		}
		follow();
	}

	function follow():Void {
		var focusX = World3D.toX(target.centerX);
		var focusZ = World3D.toZ(target.centerY);
		cameraPlace.x = focusX;
		cameraPlace.y = height;
		cameraPlace.z = focusZ - distance;
		camera.lookAt(focusX, 0, focusZ);
	}
}
