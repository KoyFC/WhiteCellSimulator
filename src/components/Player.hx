package components;

import fried.Application;
import fried.audio.Sound;
import fried.input.GamepadAxis;
import fried.input.GamepadButton;
import fried.input.Input;
import fried.input.Key;
import fried.input.MouseButton;
import fried.io.Assets;
import fried.physics2d.Collider2D;
import fried.scene.Camera;
import fried.scene.Component;
import fried.scene.SpriteRenderer;
import fried.scene.Transform2D;
import game.GameState;
import game.TouchPad;
import game.World;
import game.World3D;
import game.GameMode;
import game.VoxelModels;

// Twin stick controls: WASD, the left stick or the d-pad move, and the arrows,
// the face buttons, the right stick, a touch or the mouse aim. With
// useDigitKeys, which is the calculator's and is set there by itself, the arrows move instead and the
// digits 1 to 9 aim the way they sit around 5, 9 up and right and 1 down and left.
// Aiming with a key, a stick or a touch fires on its own, the mouse fires while
// its left button is held, and either way the player moves at half speed while
// shooting. With a touch pad, a touch aims from the pad's center rather than at
// the point of the world it lands on, which is how the 3DS aims from its bottom
// screen.
@:serializable
class Player extends Component {
	static inline var SHOOT_COOLDOWN = 0.1;
	static inline var SHOOTING_SPEED_FACTOR = 0.5;
	static inline var PROJECTILE_SPEED = 500;

	public var speed:Float;

	// The pool shots come from.
	public var projectilePool:ProjectilePool;

	public var useDigitKeys:Bool;

	var camera:Camera;
	var place:Transform2D;

	var shootSound:Sound;

	public var collider(default, null):Collider2D;
	public var health(default, null):Health;

	var shootCooldown:Float = 0;
	var aimX:Float = 0;
	var aimY:Float = -1;
	var isAimingWithPointer:Bool = false;
	var lastMouseX:Int;
	var lastMouseY:Int;

	public function new(speed:Float = 0.0, projectilePool:ProjectilePool = null, useDigitKeys:Bool = false) {
		super();
		this.speed = speed;
		this.projectilePool = projectilePool;
		// The calculator has no WASD, so the platform decides this and not the scene.
		this.useDigitKeys = useDigitKeys || Application.platformName == "cg50";
	}

	override function awake():Void {
		place = need(Transform2D);
	}

	override function start():Void {
		var scene = gameObject.scene;
		camera = scene.camera;
		collider = gameObject.getComponentInChildren(Collider2D);
		health = gameObject.getComponentInChildren(Health);
		if ((camera == null && scene.camera3D == null) || projectilePool == null || collider == null || health == null) {
			throw 'A Player needs a scene camera, a projectile pool, and a Collider2D and a Health child on ${gameObject.name}.';
		}
		if (camera == null) {
			gameObject.getComponent(SpriteRenderer).enabled = false;
		}
		MeshMirror.attach(gameObject, VoxelModels.cell(GameMode.step(1, 3)));
		GameState.lives = health.maxHealth;
		shootSound = Sound.from(Assets.game("sounds/shoot.wav"));
		var hurtSound = Sound.from(Assets.game("sounds/player_hurt.wav"));
		health.onDamage = function(_) {
			GameState.lives = health.current;
			hurtSound.play();
		};
		lastMouseX = Input.mouseX;
		lastMouseY = Input.mouseY;
	}

	override function update(delta:Float):Void {
		if (GameState.isPaused) {
			return;
		}
		if (shootCooldown > 0) {
			shootCooldown -= delta;
		}

		var shootX = Input.getGamepadAxis(GamepadAxis.RightX);
		var shootY = Input.getGamepadAxis(GamepadAxis.RightY);
		if (shootX == 0 && shootY == 0 && useDigitKeys) {
			shootX = keyAxis(Key.Num7, Key.Num9) + keyAxis(Key.Num4, Key.Num6) + keyAxis(Key.Num1, Key.Num3);
			shootY = keyAxis(Key.Num7, Key.Num1) + keyAxis(Key.Num8, Key.Num2) + keyAxis(Key.Num9, Key.Num3);
		} else if (shootX == 0 && shootY == 0) {
			shootX = keyAxis(Key.Left, Key.Right) + buttonAxis(GamepadButton.West, GamepadButton.East);
			shootY = keyAxis(Key.Up, Key.Down) + buttonAxis(GamepadButton.North, GamepadButton.South);
		}
		var isAimingWithStick = shootX != 0 || shootY != 0;
		var isAimingWithTouch = !isAimingWithStick && Input.getTouchCount() > 0;

		var mouseMoved = Input.mouseX != lastMouseX || Input.mouseY != lastMouseY;
		lastMouseX = Input.mouseX;
		lastMouseY = Input.mouseY;
		if (isAimingWithStick || isAimingWithTouch) {
			isAimingWithPointer = false;
		} else if (mouseMoved || Input.isButtonPressed(MouseButton.Left)) {
			isAimingWithPointer = true;
		}

		var isShootingWithMouse = isAimingWithPointer && Input.isButtonPressed(MouseButton.Left);
		var isShooting = isAimingWithStick || isAimingWithTouch || isShootingWithMouse;

		move(isShooting ? speed * SHOOTING_SPEED_FACTOR : speed, delta);

		if (isAimingWithStick) {
			aimX = shootX;
			aimY = shootY;
		} else if (isAimingWithTouch) {
			aimAtTouch();
		} else if (isAimingWithPointer) {
			// Recomputed every frame rather than when the mouse moves, since the
			// camera moving under a still pointer changes what it points at.
			aimAtPoint(Input.mouseX, Input.mouseY);
		}
		if (aimX != 0 || aimY != 0) {
			place.rotation = Math.atan2(aimY, aimX) * 180 / Math.PI + 90;
		}

		if (isShooting && shootCooldown <= 0 && (aimX != 0 || aimY != 0)) {
			projectilePool.fire(collider.centerX, collider.centerY, aimX, aimY, PROJECTILE_SPEED);
			shootCooldown = SHOOT_COOLDOWN;
			shootSound.play();
		}
	}

	function aimAtTouch():Void {
		var touchX = Input.getTouchX(0);
		var touchY = Input.getTouchY(0);
		if (TouchPad.isAvailable) {
			aimX = touchX - TouchPad.width / 2;
			aimY = touchY - TouchPad.height / 2;
			return;
		}
		aimAtPoint(touchX, touchY);
	}

	function aimAtPoint(screenX:Float, screenY:Float):Void {
		if (camera != null) {
			aimX = camera.screenToWorldX(screenX) - collider.centerX;
			aimY = camera.screenToWorldY(screenY) - collider.centerY;
		} else if (World3D.screenToWorld(gameObject.scene.camera3D, screenX, screenY, gameObject.scene.viewWidth, gameObject.scene.viewHeight)) {
			aimX = World3D.resultX - collider.centerX;
			aimY = World3D.resultY - collider.centerY;
		}
	}

	function move(currentSpeed:Float, delta:Float):Void {
		var dx = Input.getGamepadAxis(GamepadAxis.LeftX);
		var dy = Input.getGamepadAxis(GamepadAxis.LeftY);
		if (Input.isKeyPressed(Key.A)) {
			dx -= 1;
		}
		if (Input.isKeyPressed(Key.D)) {
			dx += 1;
		}
		if (Input.isKeyPressed(Key.W)) {
			dy -= 1;
		}
		if (Input.isKeyPressed(Key.S)) {
			dy += 1;
		}
		dx += buttonAxis(GamepadButton.DpadLeft, GamepadButton.DpadRight);
		dy += buttonAxis(GamepadButton.DpadUp, GamepadButton.DpadDown);
		if (useDigitKeys) {
			dx += keyAxis(Key.Left, Key.Right);
			dy += keyAxis(Key.Up, Key.Down);
		}

		// Normalized only past unit length, so a stick held halfway still walks
		// at half speed while a diagonal on the keys is no faster than a straight line.
		var length = Math.sqrt(dx * dx + dy * dy);
		if (length > 1) {
			dx /= length;
			dy /= length;
		}

		place.translate(dx * currentSpeed * delta, dy * currentSpeed * delta);
		World.keepInside(collider);
	}

	static function keyAxis(negativeKey:Key, positiveKey:Key):Float {
		var value:Float = 0;
		if (Input.isKeyPressed(negativeKey)) {
			value -= 1;
		}
		if (Input.isKeyPressed(positiveKey)) {
			value += 1;
		}
		return value;
	}

	static function buttonAxis(negativeButton:GamepadButton, positiveButton:GamepadButton):Float {
		var value:Float = 0;
		if (Input.isGamepadButtonPressed(negativeButton)) {
			value -= 1;
		}
		if (Input.isGamepadButtonPressed(positiveButton)) {
			value += 1;
		}
		return value;
	}
}
