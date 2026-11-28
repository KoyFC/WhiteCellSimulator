package components;

import fried.graphics.Color;
import fried.graphics3d.BoxMesh;
import fried.graphics3d.StandardMaterial3D;
import fried.scene.Component;
import fried.scene.GameObject;
import fried.scene.MeshRenderer;
import fried.scene.Transform3D;
import game.GameMode;
import game.VoxelModels;
import game.World;
import game.World3D;

@:serializable
class Scenery3D extends Component {
	static inline var WALL_HEIGHT = 0.6;
	static inline var SINK = 0.5;
	static inline var WALL_THICKNESS = 1.5;
	static inline var SPACING = 7.0;

	var place:Transform3D;
	var boxMesh:BoxMesh = new BoxMesh();

	override function awake():Void {
		place = need(Transform3D);
	}

	override function start():Void {
		var width = World.WIDTH / World3D.UNIT;
		var depth = World.HEIGHT / World3D.UNIT;
		addBox(width / 2, -SINK - 0.05, depth / 2, 140, 0.1, 120, Color.rgb(70, 14, 26));
		addBox(width / 2, (WALL_HEIGHT - SINK) / 2, -WALL_THICKNESS / 2, width + WALL_THICKNESS * 2, WALL_HEIGHT + SINK, WALL_THICKNESS, Color.rgb(120, 30, 44));
		addBox(width / 2, (WALL_HEIGHT - SINK) / 2, depth + WALL_THICKNESS / 2, width + WALL_THICKNESS * 2, WALL_HEIGHT + SINK, WALL_THICKNESS, Color.rgb(120, 30, 44));
		addBox(-WALL_THICKNESS / 2, (WALL_HEIGHT - SINK) / 2, depth / 2, WALL_THICKNESS, WALL_HEIGHT + SINK, depth, Color.rgb(120, 30, 44));
		addBox(width + WALL_THICKNESS / 2, (WALL_HEIGHT - SINK) / 2, depth / 2, WALL_THICKNESS, WALL_HEIGHT + SINK, depth, Color.rgb(120, 30, 44));
		addBox(width / 2, WALL_HEIGHT + 0.1, -WALL_THICKNESS / 2, width + WALL_THICKNESS * 2, 0.2, WALL_THICKNESS, Color.rgb(176, 58, 70));
		addBox(width / 2, WALL_HEIGHT + 0.1, depth + WALL_THICKNESS / 2, width + WALL_THICKNESS * 2, 0.2, WALL_THICKNESS, Color.rgb(176, 58, 70));
		addBox(-WALL_THICKNESS / 2, WALL_HEIGHT + 0.1, depth / 2, WALL_THICKNESS, 0.2, depth, Color.rgb(176, 58, 70));
		addBox(width + WALL_THICKNESS / 2, WALL_HEIGHT + 0.1, depth / 2, WALL_THICKNESS, 0.2, depth, Color.rgb(176, 58, 70));

		if (GameMode.isLite) {
			return;
		}
		var margin = WALL_THICKNESS + 2;
		var index = 0;
		var gridZ = -14.0;
		while (gridZ <= 42) {
			var gridX = -21.0;
			while (gridX <= 56) {
				index++;
				var x = gridX + (random(index, 1) - 0.5) * SPACING * 0.7;
				var z = gridZ + (random(index, 2) - 0.5) * SPACING * 0.7;
				gridX += SPACING;
				if (x > -margin && x < width + margin && z > -margin && z < depth + margin) {
					continue;
				}
				var cell = new GameObject("Blood Cell", new Transform3D());
				cell.addComponent(new MeshRenderer()).mesh = VoxelModels.bloodCell();
				var cellPlace:Transform3D = cast cell.transform;
				cellPlace.x = x;
				cellPlace.y = -SINK;
				cellPlace.z = z;
				cellPlace.rotationY = random(index, 3) * 360;
				cellPlace.setScale(2.5 + random(index, 4) * 2.5);
				cell.transform.setParent(place);
			}
			gridZ += SPACING;
		}
	}

	function addBox(x:Float, y:Float, z:Float, sizeX:Float, sizeY:Float, sizeZ:Float, color:Color):Void {
		var box = new GameObject("Box", new Transform3D());
		var renderer = box.addComponent(new MeshRenderer());
		renderer.mesh = boxMesh;
		var material = new StandardMaterial3D();
		material.albedoColor = color;
		renderer.materialOverride = material;
		var boxPlace:Transform3D = cast box.transform;
		boxPlace.x = x;
		boxPlace.y = y;
		boxPlace.z = z;
		boxPlace.scaleX = sizeX;
		boxPlace.scaleY = sizeY;
		boxPlace.scaleZ = sizeZ;
		box.transform.setParent(place);
	}

	static function random(index:Int, channel:Int):Float {
		var value = Math.sin(index * 12.9898 + channel * 78.233) * 43758.5453;
		return value - Math.floor(value);
	}
}
