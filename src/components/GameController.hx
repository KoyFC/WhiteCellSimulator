package components;

import fried.Log;
import fried.audio.Sound;
import fried.io.Assets;
import fried.scene.Component;
import fried.scene.SceneManager;
import game.GameAudio;
import game.GameState;

// Runs one game: the music while it lasts, and the way out to the game over scene when the player dies.
@:serializable
class GameController extends Component {
	public var gameOverScene:String;
	public var player:Player;

	var isGameOver:Bool = false;

	public function new(gameOverScene:String = "", player:Player = null) {
		super();
		this.gameOverScene = gameOverScene;
		this.player = player;
	}

	override function start():Void {
		var health = player == null ? null : player.gameObject.getComponentInChildren(Health);
		if (health == null) {
			throw 'A GameController needs a player with a Health child.';
		}
		health.onDeath = function() {
			isGameOver = true;
		};
		GameState.reset();
		GameState.inGame = true;
		GameState.lives = health.maxHealth;
		GameAudio.music.play();
	}

	override function update(delta:Float):Void {
		if (!isGameOver) {
			return;
		}
		isGameOver = false;
		GameState.inGame = false;
		Log.info('Game over with ${GameState.score} points, high score ${GameState.highScore}');
		GameState.saveHighScore();
		GameAudio.music.stop();
		Sound.from(Assets.game("sounds/game_over.wav")).play();
		SceneManager.load(gameOverScene);
	}
}
