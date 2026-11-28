package components;

import fried.Application;
import fried.input.Input;
import fried.scene.Label;
import fried.scene.Component;
import game.GameMode;
import game.GameState;

// Keeps the Label it is a child of showing a value of the game. The format has {value} where it goes, and the source is score, highScore, lives, mode or confirmKey, the name of the key that confirms on this platform.
@:serializable
class TextBinding extends Component {
	public var format:String;
	public var source:String;

	var label:Label;
	var shown:String;

	public function new(format:String = "{value}", source:String = "score") {
		super();
		this.format = format;
		this.source = source;
	}

	override function start():Void {
		label = gameObject.getComponentInParent(Label);
		if (label == null) {
			throw 'A TextBinding needs a Label on its object or above it on ${gameObject.name}.';
		}
		refresh();
	}

	override function update(delta:Float):Void {
		refresh();
	}

	function refresh():Void {
		var current = StringTools.replace(format, "{value}", valueOf());
		if (current != shown) {
			shown = current;
			label.text = current;
		}
	}

	function valueOf():String {
		return switch (source) {
			case "score": Std.string(GameState.score);
			case "highScore": Std.string(GameState.highScore);
			case "lives": Std.string(GameState.lives);
				case "mode": GameMode.is3D ? "3D" : "2D";
			case "confirmKey":
				if (Input.isGamepadConnected) "Start" else if (Application.platformName == "cg50") "EXE" else "Space";
			case other: throw 'The TextBinding on ${gameObject.name} has the unknown source "$other".';
		}
	}
}
