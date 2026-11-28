package components;

import fried.graphics.Color;
import fried.graphics.DrawQueue;
import fried.graphics.Rect;
import fried.scene.Label;
import fried.scene.RectTransform;
import fried.scene.Renderer2D;

// A filled box with padding behind the Label on its object. With a maxViewFraction the label shrinks, and never grows, until the line fits in that fraction of the view's width, so a line is not cut off by a screen narrower than the one the scene was made for. The padding keeps its size while the text is scaled.
@:serializable
class HudLabel extends Renderer2D {
	public var backgroundColor:Color;
	public var paddingX:Int;
	public var paddingY:Int;
	public var maxViewFraction:Float;

	var rect:Rect = new Rect(0, 0, 0, 0);
	var label:Label;
	var place:RectTransform;

	public function new(backgroundColor:Color = null, paddingX:Int = 0, paddingY:Int = 0, maxViewFraction:Float = 0.0) {
		super();
		this.backgroundColor = backgroundColor != null ? backgroundColor : Color.rgb(0, 0, 0);
		this.paddingX = paddingX;
		this.paddingY = paddingY;
		this.maxViewFraction = maxViewFraction;
	}

	override function awake():Void {
		place = need(RectTransform);
	}

	override function update(delta:Float):Void {
		fit();
	}

	function findLabel():Bool {
		if (label == null) {
			label = gameObject.getComponent(Label);
		}
		return label != null;
	}

	function fit():Void {
		if (!findLabel()) {
			return;
		}
		var scene = gameObject.scene;
		if (maxViewFraction > 0 && scene != null) {
			var width = label.textWidth + paddingX * 2;
			var scale = width > 0 ? Math.min(1, scene.viewWidth * maxViewFraction / width) : 1;
			if (scale != place.scaleX || scale != place.scaleY) {
				place.scaleX = scale;
				place.scaleY = scale;
			}
		}
	}

	override function draw():Void {
		if (!findLabel()) {
			return;
		}
		fit();
		rect.x = Std.int(place.worldX) - paddingX;
		rect.y = Std.int(place.worldY) - paddingY;
		rect.width = Std.int(place.rectWidth) + paddingX * 2;
		rect.height = Std.int(place.rectHeight) + paddingY * 2;
		DrawQueue.submitFillRect(label.priority - 1, rect, backgroundColor);
	}
}
