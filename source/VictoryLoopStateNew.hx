package;

import flixel.FlxG;
import flixel.FlxObject;
import flixel.FlxSubState;
import flixel.math.FlxPoint;
import flixel.util.FlxColor;
import flixel.util.FlxTimer;
import flixel.text.FlxText;
import flixel.tweens.FlxTween;
import flixel.tweens.FlxEase;
import flixel.group.FlxGroup.FlxTypedGroup;
import lime.system.System;
import flixel.FlxSprite;
import flixel.FlxCamera;
import lime.utils.Assets;
#if sys
import sys.io.File;
import sys.FileSystem;
import haxe.io.Path;
import Song.SwagSong;
import openfl.utils.ByteArray;
import lime.media.AudioBuffer;
import flash.media.Sound;
#end
import haxe.Json;
import tjson.TJSON;
using StringTools;
typedef Results = {
	var score:Int;
	var accuracy:Float;
	var totalNotes:Int;
	var maxCombo:Int;
	var sicks:Int;
	var goods:Int;
	var bads:Int;
	var shits:Int;
	var misses:Int;
}
class VictoryLoopStateNew extends MusicBeatSubstate {
	var bf:Character;
	var camFollow:FlxObject;
	var gf:Character;
	var dad:Character;
	var stageSuffix:String = "";
	var victoryTxt:Alphabet;
	var retryTxt:Alphabet;
	var continueTxt:Alphabet;
	var scoreTxt:Alphabet;
	var rating:Alphabet;
	var selectingRetry:Bool = false;
	var canPlayHey:Bool = true;
	var accuracy:Float;
	var accuracyTxt:FlxText;

	var results:Results;

	var ratingGroup:FlxTypedGroup<Alphabet>;
	var totalNoteCounter:Alphabet;
	var comboCounter:Alphabet;
	var sicksCounter:Alphabet;
	var goodsCounter:Alphabet;
	var badsCounter:Alphabet;
	var shitsCounter:Alphabet;
	var missesCounter:Alphabet;

	var resultsAnim:FlxSprite;
	var soundSystem:FlxSprite;
	var ratingsPopin:FlxSprite;
	var scorePopin:FlxSprite;
	var camHUD:FlxCamera;
	public function new(daResults:Results) {
		super();

		FlxG.camera.zoom = 0.95;

		var bg = new FlxSprite().makeGraphic(FlxG.width, FlxG.height, 0xFFFEC85C);
		add(bg);

		gf = new Character(450, 80, PlayState.SONG.gf);
		gf.x += gf.gfOffsetX;
		gf.y += gf.gfOffsetY;
		
		if (PlayState.opponentPlayer) {
			bf = new Character(200, 0, PlayState.SONG.player2);
			bf.x += bf.enemyOffsetX;
			bf.y += bf.enemyOffsetY;
		} else {
			bf = new Character(870, 350, PlayState.SONG.player1, true);
			bf.x += bf.playerOffsetX;
			bf.y += bf.playerOffsetY;
		}
		bf.beingControlled = true;
		bf.beNormal = false;

		if (PlayState.duoMode) {
			dad = new Character(200, 0, PlayState.SONG.player2);
			dad.x += dad.enemyOffsetX;
			dad.y += dad.enemyOffsetY;
			dad.beingControlled = true;
			dad.beNormal = false;
		}
		
		add(gf);
		add(bf);
		if (dad != null) add(dad);

		camHUD = new FlxCamera();
		camHUD.bgColor.alpha = 0;
		FlxG.cameras.add(camHUD, true);
		FlxG.cameras.setDefaultDrawTarget(FlxG.camera, false);

		var blackTopBar = new DisSprite().loadGraphic('assets/images/resultScreen/topBarBlack.png');
		blackTopBar.y -= blackTopBar.height;
		FlxTween.tween(blackTopBar, {y: 0}, 7/24, {ease: FlxEase.quartOut, startDelay: 3/24}); // onComplete: _ -> songName.visible = true
		add(blackTopBar);

		resultsAnim = new DisSprite(FlxG.width - 1480, -10).loadSparrow('assets/images/resultScreen/results');
		resultsAnim.animation.addByPrefix('result', 'results instance 1', 24, false);
		resultsAnim.visible = false;
		add(resultsAnim);
		new FlxTimer().start(6/24, _ -> {
			resultsAnim.animation.play('result');
			resultsAnim.visible = true;
		});

		soundSystem = new DisSprite(-15, -180).loadSparrow('assets/images/resultScreen/soundSystem');
		soundSystem.animation.addByPrefix('idle', 'sound system', 24, false);
		soundSystem.visible = false;
		add(soundSystem);
		new FlxTimer().start(8/24, _ -> {
			soundSystem.animation.play('idle');
			soundSystem.visible = true;
		});

		ratingsPopin = new DisSprite(-135, 135).loadSparrow('assets/images/resultScreen/ratingsPopin');
		ratingsPopin.animation.addByPrefix('idle', 'Categories', 24, false);
		ratingsPopin.visible = false;
		ratingsPopin.animation.play('idle');
		add(ratingsPopin);
		new FlxTimer().start(21/24, _ -> {
			ratingsPopin.animation.play('idle');
			ratingsPopin.visible = true;
		});

		scorePopin = new DisSprite(-180, 515).loadSparrow('assets/images/resultScreen/scorePopin');
		scorePopin.animation.addByPrefix("idle", "tally score", 24, false);
		scorePopin.visible = false;
		add(scorePopin);
		new FlxTimer().start(36/24, _ -> {
			scorePopin.visible = true;
			scorePopin.animation.play("idle");
		});

		results = daResults;
		accuracy = results.accuracy;

		ratingGroup = new FlxTypedGroup<Alphabet>();
		add(ratingGroup);

		totalNoteCounter = new Alphabet(375, 50 * 3, Std.string(results.totalNotes), true);
		ratingGroup.add(totalNoteCounter);
		comboCounter = new Alphabet(375, 50 * 4, Std.string(results.maxCombo), true);
		ratingGroup.add(comboCounter);

		if (results.totalNotes >= 1000) {
			totalNoteCounter.x -= 30;
			comboCounter.x -= 30;
		}

		sicksCounter = new Alphabet(230, 54 * 5, Std.string(results.sicks), true);
		ratingGroup.add(sicksCounter);
		goodsCounter = new Alphabet(210, sicksCounter.y + 54, Std.string(results.goods), true);
		ratingGroup.add(goodsCounter);
		badsCounter = new Alphabet(190, goodsCounter.y + 54, Std.string(results.bads), true);
		ratingGroup.add(badsCounter);
		shitsCounter = new Alphabet(220, badsCounter.y + 54, Std.string(results.shits), true);
		ratingGroup.add(shitsCounter);
		missesCounter = new Alphabet(260, shitsCounter.y + 54, Std.string(results.misses), true);
		ratingGroup.add(missesCounter);

		for (ind => rating in ratingGroup.members) {
			rating.visible = false;
			new FlxTimer().start(0.3 * ind + 1.2, _ -> {
				rating.visible = true;
			});
		}

		victoryTxt = new Alphabet(10, 10, "Victory", true);

		scoreTxt = new Alphabet(100, 645, Std.string(results.score), true);
		scoreTxt.visible = false;
		add(scoreTxt);
		new FlxTimer().start(37/24, _ -> {
			scoreTxt.visible = true;
			// animate nums
		});

		rating = new Alphabet(10, FlxG.height / 2, "", true, 90, 0.48, true);
		rating.setGraphicSize(3);
		rating.updateHitbox();
		rating.text = Ratings.GenerateLetterRank(accuracy);
		rating.addText();

		accuracyTxt = new FlxText(scorePopin.x + 750, scorePopin.y, 0, "ACCURACY: " + HelperFunctions.truncateFloat(accuracy, 2) + "%");
		accuracyTxt.setFormat("assets/fonts/vcr.ttf", 20, FlxColor.WHITE, RIGHT);
		accuracyTxt.visible = false;
		add(accuracyTxt);
		new FlxTimer().start(2, _ -> {
			accuracyTxt.visible = true;
		});

		retryTxt = new Alphabet(FlxG.width, FlxG.height, "Replay", true);
		retryTxt.y -= retryTxt.height + 5;
		retryTxt.alpha = 0.6;
		retryTxt.visible = false;
		add(retryTxt);

		continueTxt = new Alphabet(FlxG.width, retryTxt.y - retryTxt.height, "Continue", true);
		continueTxt.visible = false;
		add(continueTxt);
		new FlxTimer().start(3, _ -> {
			retryTxt.visible = true;
			continueTxt.visible = true;
			FlxTween.tween(retryTxt, {x: retryTxt.x - retryTxt.width - 15}, 1.2, {ease: FlxEase.expoOut, startDelay: 0.15});
			FlxTween.tween(continueTxt, {x: continueTxt.x - continueTxt.width - 15}, 1.2, {ease: FlxEase.expoOut});
		});

		Conductor.songPosition = 0;

		if (PlayState.opponentPlayer) {
			camFollow = new FlxObject(dad.getGraphicMidpoint().x, dad.getGraphicMidpoint().y, 1, 1);
		} else {
			camFollow = new FlxObject(bf.getGraphicMidpoint().x, bf.getGraphicMidpoint().y, 1, 1);
		}
		if (PlayState.duoMode) {
			camFollow.x = gf.getGraphicMidpoint().x;
			camFollow.y = gf.getGraphicMidpoint().y;
		}
		add(camFollow);
		//add(victoryTxt);
		add(rating);
		rating.visible = false;
		
		// FlxG.camera.followLerp = 1;
		// FlxG.camera.focusOn(FlxPoint.get(FlxG.width / 2, FlxG.height / 2));
		FlxG.camera.scroll.set();
		FlxG.camera.target = null;
		FlxG.camera.follow(camFollow, LOCKON, 0.01);
		FlxG.camera.x = camFollow.x;
		FlxG.camera.y = camFollow.y;
		bf.playAnim('idle');

		playVictoryMusic();
	}

	function playVictoryMusic() {
		if (accuracy >= 65) {
			Conductor.changeBPM(150);
			FlxG.sound.playMusic('assets/music/goodScore' + TitleState.soundExt);
		} else if (accuracy >= 50) {
			Conductor.changeBPM(100);
			FlxG.sound.playMusic('assets/music/mehScore' + TitleState.soundExt);
		} else {
			Conductor.changeBPM(100);
			FlxG.sound.playMusic('assets/music/badScore' + TitleState.soundExt);
		}
	}

	override function update(elapsed:Float) {
		super.update(elapsed);

		if (controls.ACCEPT) {
			if (selectingRetry && !PlayState.isStoryMode) {
				endBullshit();
			} else {
				FlxG.sound.music.stop();

				if (PlayState.isStoryMode)
					LoadingState.loadAndSwitchState(new StoryMenuState());
				else
					LoadingState.loadAndSwitchState(new FreeplayState());
			}
		}

		if ((controls.UP_MENU || controls.DOWN_MENU)) {
			selectingRetry = !selectingRetry;
			if (selectingRetry) {
				retryTxt.alpha = 1;
				continueTxt.alpha = 0.6;
			} else {
				retryTxt.alpha = 0.6;
				continueTxt.alpha = 1;
			}
		}
		if (FlxG.sound.music.playing)
			Conductor.songPosition = FlxG.sound.music.time;
	}

	var singNum:Int = 1;
	override function beatHit() {
		super.beatHit();
		/*switch(curBeat) {
			case 3:
				scoreTxt.visible = true;
			case 5:
				rating.visible = true;
				accuracyTxt.visible = true;
			case 8:
				retryTxt.visible = true;
				continueTxt.visible = true;
		}*/
		if (accuracy >= 0.65) {
			gf.dance();
		} else {
			gf.playAnim('sad');
			if (gf.animation.curAnim.name != 'sad') {
				// boogie if no sad anim, looks kinda silly
				gf.dance();
			}
		}

		FlxG.log.add('beat');
		if (curBeat % 2 == 0) {
			singNum = (singNum + 1) % 4;
			if (singNum == 0)
				bf.sing(1, accuracy < 65);
			else if (singNum == 1)
				bf.sing(0, accuracy < 65);
			else
				bf.sing(singNum, accuracy < 65);
		}
	}

	/*override function stepHit() {
		super.stepHit();
		switch(curStep) {
			case 4:
				resultsAnim.animation.play('result');
				resultsAnim.visible = true;
			case 6:
				soundSystem.animation.play('idle');
				soundSystem.visible = true;
			case 9:
				ratingsPopin.animation.play('idle');
				ratingsPopin.visible = true;
		}
	}*/

	var isEnding:Bool = false;

	function endBullshit():Void {
		if (!isEnding) {
			isEnding = true;
			FlxG.sound.music.stop();
			FlxG.sound.play('assets/music/gameOverEnd' + stageSuffix + TitleState.soundExt);
			if (PlayState.isStoryMode) {
				// most variables should already be set?
				PlayState.storyPlaylist = StoryMenuState.storySongPlaylist;
				trace(PlayState.storyPlaylist);
				var diffic = DifficultyIcons.getEndingFP(PlayState.storyDifficulty);
				for (peckUpAblePath in PlayState.storyPlaylist) {
					if (!FNFAssets.exists('assets/data/'+peckUpAblePath.toLowerCase()+'/'+peckUpAblePath.toLowerCase() + diffic+'.json')) {
						// probably messed up difficulty
						trace("UH OH DIFFICULTY DOESN'T EXIST FOR A SONG");
						trace("CHANGING TO DEFAULT DIFFICULTY");
						diffic = "";
						PlayState.storyDifficulty = DifficultyIcons.getDefaultDiffFP();
					}
				}
				PlayState.SONG = Song.loadFromJson(StoryMenuState.storySongPlaylist[0].toLowerCase() + diffic, StoryMenuState.storySongPlaylist[0].toLowerCase());
				PlayState.campaignScore = 0;
				PlayState.campaignAccuracy = 0;
			}
			new FlxTimer().start(0.7, function(tmr:FlxTimer) {
				camHUD.fade(FlxColor.BLACK, 2, false, function() {
					/*if (PlayState.forceReload || PlayState.isStoryMode) {
						FlxG.resetState();
					} else {
						PlayState.needsReset = true;
						close();
						camHUD.fade(FlxColor.BLACK, 0.4, true);
					}*/
					LoadingState.loadAndSwitchState(new PlayState());
				});
			});
		}
	}
}
