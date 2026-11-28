package components;

import fried.graphics3d.Mesh;
import fried.physics2d.Collider2D;
import fried.scene.Component;
import fried.scene.GameObject;
import fried.scene.MeshRenderer;
import fried.scene.Transform2D;
import fried.scene.Transform3D;
import game.World3D;

// The 3D model that stands for a 2D object in a scene with a 3D camera, following the object's Collider2D.
class MeshMirror extends Component {
	static inline var LIFT = 0.15;

	var source:Transform2D;
	var collider:Collider2D;
	var place:Transform3D;

	public static function attach(owner:GameObject, model:Mesh):Void {
		if (owner.scene == null || owner.scene.camera3D == null) {
			return;
		}
		var object = new GameObject("MeshMirror", new Transform3D());
		object.addComponent(new MeshRenderer()).mesh = model;
		object.addComponent(new MeshMirror());
		object.transform.setParent(owner.transform);
	}

	override function awake():Void {
		place = need(Transform3D);
	}

	override function start():Void {
		var parent = gameObject.transform.parent;
		source = Std.downcast(parent, Transform2D);
		collider = parent == null ? null : parent.gameObject.getComponentInChildren(Collider2D);
		if (source == null || collider == null) {
			throw 'A MeshMirror needs an object with a Transform2D and a Collider2D below it as its parent on ${gameObject.name}.';
		}
		sync();
	}

	override function update(delta:Float):Void {
		sync();
	}

	function sync():Void {
		var size = (collider.right - collider.left) / World3D.UNIT;
		place.x = World3D.toX(collider.centerX);
		place.z = World3D.toZ(collider.centerY);
		place.y = LIFT;
		place.rotationY = source.rotation;
		place.setScale(size);
	}
}
