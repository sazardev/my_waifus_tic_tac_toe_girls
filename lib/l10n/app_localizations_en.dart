// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appTitle => 'My Waifu Playground';

  @override
  String get cancel => 'Cancel';

  @override
  String get allow => 'Allow';

  @override
  String get ok => 'OK';

  @override
  String get buy => 'Buy';

  @override
  String get save => 'Save';

  @override
  String get share => 'Share';

  @override
  String get continueAction => 'Continue';

  @override
  String get backToMap => 'Back to Map';

  @override
  String get tryAgain => 'Try Again';

  @override
  String get map => 'Map';

  @override
  String get close => 'Close';

  @override
  String errorWith(String error) {
    return 'Error: $error';
  }

  @override
  String errorSaving(String error) {
    return 'Error saving: $error';
  }

  @override
  String errorSharing(String error) {
    return 'Error sharing: $error';
  }

  @override
  String get freeMode => 'Free Mode';

  @override
  String get store => 'Store';

  @override
  String get gallery => 'Gallery';

  @override
  String get backgrounds => 'Backgrounds';

  @override
  String get progress => 'Progress';

  @override
  String get history => 'History';

  @override
  String get myWaifus => 'My Waifus';

  @override
  String get chooseWaifu => 'Choose your waifu';

  @override
  String get chooseRivals => 'Choose your rivals';

  @override
  String get duo => 'Duo';

  @override
  String get gameSetup => 'Game Setup';

  @override
  String get boardSize => 'Board Size';

  @override
  String get boardClassic => 'Classic';

  @override
  String get difficulty => 'Difficulty';

  @override
  String get turnTimer => 'Turn Timer';

  @override
  String get secondsPerTurn => '20 seconds per turn';

  @override
  String get autoMoveHint => 'Auto-moves when time runs out';

  @override
  String get pickAMiniGame => 'Pick a game to play';

  @override
  String get vsLabel => 'VS';

  @override
  String get youWon => 'You Won';

  @override
  String get drawResult => 'Draw';

  @override
  String get youLost => 'You Lost';

  @override
  String winStreak(int count) {
    return '$count Win Streak!';
  }

  @override
  String get coinsWord => 'coins';

  @override
  String get giftEarnedBanner => 'Gift earned — tap Continue';

  @override
  String get yourTurn => 'Your turn';

  @override
  String get swapModeFirst => 'Swap Mode — Tap first cell';

  @override
  String get swapModeSecond => 'Now tap second cell to swap!';

  @override
  String get undoMoveTooltip => 'Undo last move (-5 coins)';

  @override
  String get giftTitle => 'A Gift for You';

  @override
  String giftSubtitle(String name) {
    return '$name prepared something special for you';
  }

  @override
  String get giftTapHint => 'Tap the box to open';

  @override
  String get giftKeepGoing => 'Keep going';

  @override
  String get giftAlmostThere => 'Almost there';

  @override
  String get giftOpening => 'Opening';

  @override
  String get newImageUnlocked => 'New image unlocked';

  @override
  String unlockedImageOf(String name) {
    return '$name\'s new image';
  }

  @override
  String get savedToGallery => 'Saved to gallery';

  @override
  String get galleryPermissionTitle => 'Gallery Permission';

  @override
  String get galleryPermissionBody =>
      'To save this image to your gallery, the app needs permission to write to your photos.';

  @override
  String get galleryAccessDenied =>
      'Gallery access denied. Please allow it in Settings.';

  @override
  String get storyMode => 'Story Mode';

  @override
  String levelsProgress(int done) {
    return '$done / 20 levels';
  }

  @override
  String get playAction => 'PLAY';

  @override
  String get allWaifusConquered => 'You conquered all waifus!';

  @override
  String get trueChampion => 'A true champion of the heart.';

  @override
  String get chapterWord => 'CHAPTER';

  @override
  String get lockedWord => 'LOCKED';

  @override
  String get noGamesYet => 'No games yet';

  @override
  String get playToSeeHistory => 'Play to see your history here!';

  @override
  String get gameDialogues => 'Game dialogues:';

  @override
  String get nextLevel => 'Next level';

  @override
  String winsRemaining(int count) {
    return '$count wins remaining';
  }

  @override
  String gamesPlayed(int count) {
    return '$count games played';
  }

  @override
  String get winsLabel => 'Wins';

  @override
  String get lossesLabel => 'Losses';

  @override
  String get drawsLabel => 'Draws';

  @override
  String levelShort(int level) {
    return 'Lv. $level';
  }

  @override
  String get noImagesAvailable => 'No images available yet.';

  @override
  String get savedBadge => 'Saved';

  @override
  String get unlockImage => 'Unlock Image';

  @override
  String get imageUnlocked => 'Image unlocked!';

  @override
  String get noCoins => 'No coins';

  @override
  String get permissionDenied => 'Permission Denied';

  @override
  String buyConfirmTitle(String name) {
    return 'Buy $name?';
  }

  @override
  String itemUnlocked(String name) {
    return '$name unlocked!';
  }

  @override
  String get notEnoughCoins => 'Not enough coins';

  @override
  String coinsAmount(int count) {
    return '$count coins';
  }

  @override
  String winsRequired(int count) {
    return '$count wins';
  }

  @override
  String get noGalleryUnlocked => 'No gallery images unlocked yet!';

  @override
  String get about => 'About';

  @override
  String get herStory => 'Her Story';

  @override
  String get personalDetails => 'Personal Details';

  @override
  String get likesAndDislikes => 'Likes & Dislikes';

  @override
  String get likes => 'Likes';

  @override
  String get dislikes => 'Dislikes';

  @override
  String bondLevel(int level) {
    return 'Bond Level $level';
  }

  @override
  String bondProgress(int current) {
    return '$current/5 wins';
  }

  @override
  String get visitStore => 'Visit the Store';

  @override
  String get languageTitle => 'Language';

  @override
  String get languageSubtitle => 'Choose your app language';

  @override
  String levelOf(int level, String name) {
    return 'Level $level · $name';
  }

  @override
  String roundOf(int round, int total) {
    return 'Round $round/$total';
  }

  @override
  String movesCount(int count) {
    return '$count moves';
  }

  @override
  String get detailBirthday => 'Birthday';

  @override
  String get detailStarSign => 'Star Sign';

  @override
  String get detailHobbies => 'Hobbies';

  @override
  String get detailFaveFood => 'Fave Food';

  @override
  String get detailFaveGame => 'Fave Game';

  @override
  String get detailSecret => 'Secret';

  @override
  String get completeMoreLevels => 'Complete more levels to meet her';

  @override
  String get unknownWaifu => '??? ???';

  @override
  String get bio0Story =>
      'Sakura grew up surrounded by cherry blossom trees, and her love for art blossomed just as naturally. She fills sketchbooks with botanical illustrations and pressed flowers from every season. On the surface she seems like a gentle, dreamy girl — but sit across from her at a game board and you\'ll discover a quietly competitive strategist who has been studying patterns in petals for years. She keeps a heart-shaped eraser on her desk as a lucky charm, and she will absolutely deny that it has ever worked.\n\nShe first wandered into the game hall on a quiet afternoon, sketchbook tucked under her arm, just to watch the petals drift — and stayed because someone kept looking up at her instead of down at a phone. Now she comes back hoping for a player who will sit still, take his time, and say her name like he means it. At night she replays their last game while chewing her pencil, and falls asleep smiling at a move she still hasn\'t forgiven herself for missing.';

  @override
  String get bio0Tagline =>
      'Come a little closer... I already saved you the seat across from me.';

  @override
  String get bio0Like1 => 'You sitting beside her, unhurried';

  @override
  String get bio0Like2 => 'Compliments on her sketches';

  @override
  String get bio0Like3 => 'You remembering small details';

  @override
  String get bio0Like4 => 'A gentle game she might win';

  @override
  String get bio0Like5 => 'Notes slipped into her sketchbook';

  @override
  String get bio0Like6 => 'You staying a little longer';

  @override
  String get bio0Dislike1 => 'Being ignored mid-sentence';

  @override
  String get bio0Dislike2 => 'Your phone stealing your gaze';

  @override
  String get bio0Dislike3 => 'Rushed moves with no thought';

  @override
  String get bio0Dislike4 => 'Teasing that stops feeling kind';

  @override
  String get bio0Birthday => 'April 1st 🌸';

  @override
  String get bio0StarSign => 'Aries ♈';

  @override
  String get bio0Hobbies => 'Drawing, pressing flowers, stargazing';

  @override
  String get bio0FaveFood => 'Sakura mochi 🍡';

  @override
  String get bio0FaveGame => 'Tic-Tac-Toe (obviously)';

  @override
  String get bio0Secret =>
      'Her lucky charm is a heart-shaped eraser. She denies it.';

  @override
  String get bio1Story =>
      'Yuki was raised on winters so long that she learned to find beauty in stillness. She memorised every constellation before she was twelve — not from a textbook, but from novels where characters looked up at the same stars. She presents herself as cold and logical, but her journal is not \"just notes\", whatever she tells you. Somewhere beneath the ice is someone who very much cares about winning — and even more about playing a perfect game.\n\nShe began stopping by the game hall after the first snow, telling herself she only wanted an opponent who would not give up too soon. Lately she has been waiting for one particular player — the one who argues with her moves, remembers them, and dares to ask for a rematch. She writes every game in her journal before bed, underlines his best move twice, and dreams in constellations: she swears the brightest one is shaped exactly like the winning line he is still trying to find.';

  @override
  String get bio1Tagline =>
      'Don\'t get the wrong idea... I only stay late for players worth beating.';

  @override
  String get bio1Like1 => 'You beating her fair and square';

  @override
  String get bio1Like2 => 'A close game that earns a rematch';

  @override
  String get bio1Like3 => 'Late-night matches, just you two';

  @override
  String get bio1Like4 => 'You noticing her cleverest move';

  @override
  String get bio1Like5 => 'Your full attention, on her moves';

  @override
  String get bio1Like6 => 'Rematches she pretends not to want';

  @override
  String get bio1Dislike1 => 'Losing without asking for a rematch';

  @override
  String get bio1Dislike2 => 'Easy wins that feel like pity';

  @override
  String get bio1Dislike3 => 'You looking away when she speaks';

  @override
  String get bio1Dislike4 => 'Being ignored after a brilliant move';

  @override
  String get bio1Birthday => 'December 21st ❄️';

  @override
  String get bio1StarSign => 'Sagittarius ♐';

  @override
  String get bio1Hobbies => 'Stargazing, reading, strategy puzzles';

  @override
  String get bio1FaveFood => 'Matcha everything 🍵';

  @override
  String get bio1FaveGame => 'Chess (she lets you think Tic-Tac-Toe)';

  @override
  String get bio1Secret => 'Her journal is NOT just notes. Do not ask.';

  @override
  String get bio2Story =>
      'Hana runs a flower shop by day and an anonymous beauty blog by night — ten thousand followers who have no idea she exists in real life. She learned flirting as a form of communication so early that she no longer distinguishes it from regular conversation. She also quietly completed a game-theory course online, citing \"curiosity\". Her strawberry tart recipe has never been shared with anyone. She is waiting for the right moment.\n\nShe slips into the game hall just after locking her shop, apron swapped for her favourite red dress, still humming under her breath. She is not really here for Tic-Tac-Toe — she is waiting for a player who can hold her gaze, tease back without flinching, and make losing feel like a promise. Before sleep she drafts a blog post about a mysterious challenger, deletes his name three times, and goes to bed smiling at the thought of him walking in again tomorrow.';

  @override
  String get bio2Tagline =>
      'Careful, sweetheart... I flirt even harder when I\'m winning.';

  @override
  String get bio2Like1 => 'You holding her gaze over the board';

  @override
  String get bio2Like2 => 'Teasing back between moves';

  @override
  String get bio2Like3 => 'Losing to you, just barely';

  @override
  String get bio2Like4 => 'Compliments she didn\'t fish for';

  @override
  String get bio2Like5 => 'A slow game that stretches to evening';

  @override
  String get bio2Like6 => 'You saving her the good seat';

  @override
  String get bio2Dislike1 => 'You scrolling while she talks';

  @override
  String get bio2Dislike2 => 'Arriving late, pretending otherwise';

  @override
  String get bio2Dislike3 => 'Cheating when she is having fun';

  @override
  String get bio2Dislike4 => 'You watching anyone but her';

  @override
  String get bio2Birthday => 'June 15th 🌺';

  @override
  String get bio2StarSign => 'Gemini ♊';

  @override
  String get bio2Hobbies => 'Cooking, beauty, dancing, game theory';

  @override
  String get bio2FaveFood => 'Strawberry tart 🍓';

  @override
  String get bio2FaveGame => 'Any game she can win while smiling';

  @override
  String get bio2Secret =>
      '10 000 anonymous blog followers. She is very calm about it.';

  @override
  String get bio3Story =>
      'Miku operates at a frequency most people cannot sustain. She adopted a rabbit named Daifuku, hikes trails before sunrise, and has an opinion about every piece of music ever written. She is the kind of person who cries at nature documentaries — every single time, without exception, including episodes she has already seen twice. She does not consider this a weakness. She has excellent taste.\n\nShe burst into the game hall one sunrise, Daifuku\'s photo on her phone and far too much energy for that hour, asking everyone if they played rematches. She keeps coming back for the player who stays for one more game, laughs at her victory bounce, and treats a loss like a story instead of a mood. At night, after Daifuku settles on her feet, she hums a song only she can hear and falls asleep planning a route to walk with someone who can keep up — and get home out of breath, laughing.';

  @override
  String get bio3Tagline =>
      'Stay for one more game... I\'ve been saving you a rematch (and a hug).';

  @override
  String get bio3Like1 => 'One more game, turned into a ritual';

  @override
  String get bio3Like2 => 'You laughing at her victory bounce';

  @override
  String get bio3Like3 => 'You beating her, then hugging it out';

  @override
  String get bio3Like4 => 'Your undivided attention, all game';

  @override
  String get bio3Like5 => 'You asking about Daifuku by name';

  @override
  String get bio3Like6 => 'A goodbye she doesn\'t rush';

  @override
  String get bio3Dislike1 => 'A silent loss with no good-game hug';

  @override
  String get bio3Dislike2 => 'Slipping away without a goodbye';

  @override
  String get bio3Dislike3 => 'You staring at the door, not her';

  @override
  String get bio3Dislike4 => 'Quiet when she tries to cheer you up';

  @override
  String get bio3Birthday => 'March 9th 🌿';

  @override
  String get bio3StarSign => 'Pisces ♓';

  @override
  String get bio3Hobbies => 'Hiking, music, caring for animals';

  @override
  String get bio3FaveFood => 'All sweets, no exceptions 🍬';

  @override
  String get bio3FaveGame => 'Anything with friends and energy';

  @override
  String get bio3Secret =>
      'She cries at nature documentaries. Every time. Still.';

  @override
  String get bio4Story =>
      'Rei has studied astronomy, philosophy, three dead languages, and the complete works of seventeen poets. She lives alone — except for a black cat she insists is nameless. It is not nameless. She named it on the first night. She simply decided that revealing the name would destroy the mystique, and she has been maintaining that boundary for two years. She is an excellent Tic-Tac-Toe player because she plays the board the same way she reads the universe: quietly, completely, a move ahead.\n\nShe arrived at the game hall on a rain-dark night, introduced herself to no one, and asked only for a quiet board. She returns for the player who does not fill every silence, who notices the move she hid in plain sight, and who can surprise her without raising his voice. Before sleep she replays his last three moves beside her cat — whose name she still tells no one — turns them over like stones from a river, and dreams that the universe, politely and just once, let someone stay a little closer than the stars.';

  @override
  String get bio4Tagline =>
      'Stay a little longer. I don\'t share my evenings with just anyone.';

  @override
  String get bio4Like1 => 'A clever move that surprises her';

  @override
  String get bio4Like2 => 'You noticing the move she hid';

  @override
  String get bio4Like3 => 'Winning her rare, quiet smile';

  @override
  String get bio4Like4 => 'An unhurried evening, just two';

  @override
  String get bio4Like5 => 'You staying after the game ends';

  @override
  String get bio4Like6 => 'One question she wants answered';

  @override
  String get bio4Dislike1 => 'Rushed games with no thought';

  @override
  String get bio4Dislike2 => 'Looking away when she looks at you';

  @override
  String get bio4Dislike3 => 'Small talk that wastes the evening';

  @override
  String get bio4Dislike4 => 'Losing to an inattentive player';

  @override
  String get bio4Birthday => 'October 31st 🌙';

  @override
  String get bio4StarSign => 'Scorpio ♏';

  @override
  String get bio4Hobbies => 'Astronomy, philosophy, enjoying silence';

  @override
  String get bio4FaveFood => 'Dark chocolate & black tea 🍫';

  @override
  String get bio4FaveGame => 'The one she has already solved in her head';

  @override
  String get bio4Secret =>
      'She HAS named the cat. She told no one. The cat knows.';

  @override
  String get mg1_memoryPeekHint => 'Express memory! 👀 Memorise these 2 cards…';

  @override
  String mg1_memoryStreakHint(int streak) {
    return 'Tap cards to flip them — 🔥 x$streak streak (+2 s per pair!)';
  }

  @override
  String mg1_memoryHint(int pairs) {
    return 'Tap cards to flip them — match all $pairs pairs!';
  }

  @override
  String get mg1_simonWrong => 'Wrong! 💔';

  @override
  String get mg1_simonReverseYourTurn => 'Now tap in REVERSE! 🔄';

  @override
  String get mg1_simonReverseWatch => 'Watch… then tap in REVERSE! 🔄';

  @override
  String get mg1_simonWatchCarefully => 'Watch carefully…';

  @override
  String get mg1_simonYourTurn => 'Now your turn!';

  @override
  String get mg1_simonGetReady => 'Get ready…';

  @override
  String mg1_simonRoundInfo(int round, int total, int length) {
    return 'Round $round of $total  •  sequence length: $length';
  }

  @override
  String get mg1_simonHintEasyOne =>
      'Watch the sequence, then repeat it. 1 retry left — no farming, replays don\'t grow the sequence.';

  @override
  String mg1_simonHintEasyOther(int count) {
    return 'Watch the sequence, then repeat it. $count retries left — no farming, replays don\'t grow the sequence.';
  }

  @override
  String get mg1_simonHintHard =>
      'Watch the sequence, then repeat it. From round 5 some rounds are reversed — the banner tells you!';

  @override
  String get mg1_simonHintNormal =>
      'Watch the sequence, then repeat it in the same order.';

  @override
  String mg1_heartCatchHint(int target, int seconds) {
    return 'Tap the falling hearts! Catch $target in ${seconds}s.';
  }

  @override
  String mg1_tapRushHint(int maxMisses) {
    return 'Tap circles before they fade! Miss $maxMisses = game over.';
  }

  @override
  String mg1_patternMemoriseHint(String seconds) {
    return 'Memorise the pattern… ⏱ ${seconds}s';
  }

  @override
  String get mg1_patternRecreate => 'Recreate it!';

  @override
  String mg1_patternCorrect(int percent) {
    return '✨ $percent% correct!';
  }

  @override
  String mg1_patternTryAgain(int percent) {
    return '💔 $percent% — try again';
  }

  @override
  String mg1_patternScoreboard(
    int roundsWon,
    int roundsNeeded,
    int fails,
    int maxFails,
    int percent,
  ) {
    return 'Rounds $roundsWon/$roundsNeeded • Misses $fails/$maxFails • need ≥$percent%';
  }

  @override
  String get mg1_patternSubmit => 'Submit';

  @override
  String mg1_patternHint(int roundsNeeded, int percent, int maxMisses) {
    return 'Win $roundsNeeded rounds with ≥$percent% accuracy • $maxMisses misses = lose.';
  }

  @override
  String get mg1_wordCorrect => '✨ Correct!';

  @override
  String mg1_wordCorrectStreak(int streak) {
    return '✨ Correct! 🔥 x$streak';
  }

  @override
  String mg1_wordWrong(String word) {
    return '💔 Nope — $word';
  }

  @override
  String get mg1_wordUndo => 'Undo';

  @override
  String mg1_wordProgress(
    int letters,
    int placed,
    int wordsWon,
    int winTarget,
  ) {
    return 'Spell $letters letters ($placed/$letters placed)  •  $wordsWon/$winTarget words';
  }

  @override
  String mg1_balloonNext(int target) {
    return 'Next: $target';
  }

  @override
  String mg1_balloonNextStreak(int target, int streak) {
    return 'Next: $target 🔥x$streak';
  }

  @override
  String mg1_balloonHint(int total, int maxMisses) {
    return 'Tap balloons 1 → $total in order  •  $maxMisses mistakes = lose';
  }

  @override
  String mg1_balloonHintGold(int total, int maxMisses) {
    return 'Tap balloons 1 → $total in order  •  $maxMisses mistakes = lose  •  ⭐ gold out of order = +1 life';
  }

  @override
  String mg2_colorRememberOrder(int count) {
    return 'Remember the order! ($count colors)';
  }

  @override
  String get mg2_colorReproduceSequence => 'Reproduce the sequence!';

  @override
  String mg2_colorWrongItWas(String color) {
    return 'Wrong! It was $color';
  }

  @override
  String get mg2_colorIceBlue => 'Ice Blue';

  @override
  String get mg2_colorPink => 'Pink';

  @override
  String get mg2_colorGold => 'Gold';

  @override
  String get mg2_colorMint => 'Mint';

  @override
  String get mg2_colorPurple => 'Purple';

  @override
  String get mg2_colorOrange => 'Orange';

  @override
  String mg2_mathGetCorrectToWin(int need, int total) {
    return 'Get $need/$total correct to win';
  }

  @override
  String get mg2_emojiRemember => 'Remember these emojis!';

  @override
  String get mg2_emojiWasInSequence => 'Was this in the sequence?';

  @override
  String get mg2_emojiYes => 'Yes!';

  @override
  String get mg2_emojiNo => 'No';

  @override
  String mg2_emojiRoundWin(int correct, int total) {
    return '$correct/$total — Round win!';
  }

  @override
  String mg2_emojiRoundMissed(int correct, int total) {
    return '$correct/$total — Missed it!';
  }

  @override
  String mg2_emojiWinHint(int rounds, int need, int total) {
    return 'Win $rounds rounds  •  Need $need/$total per round';
  }

  @override
  String mg2_drawTraced(int done, int total) {
    return '$done / $total  traced';
  }

  @override
  String mg2_drawTapDot(int dot) {
    return 'Tap dot  $dot  to trace the heart!';
  }

  @override
  String get mg2_drawPerfectTrace => 'Perfect trace!';

  @override
  String get mg2_puzzleSolved => 'Solved!';

  @override
  String get mg2_puzzleSlideHint => 'Slide tiles to order them 1 → 8';

  @override
  String mg2_puzzleMoves(int count, int total) {
    return 'Moves: $count / $total';
  }

  @override
  String get mg2_puzzleUndo => 'Undo';

  @override
  String get mg2_puzzleTapHint => 'Tap tiles next to the gap to slide them';

  @override
  String mg2_spotFound(int found, int total) {
    return '$found / $total  found';
  }

  @override
  String get mg2_spotOriginal => 'Original';

  @override
  String get mg2_spotFindDiffs => 'Find the differences →';

  @override
  String get mg2_spotTapHint =>
      'Tap the cells on the right that look different!';

  @override
  String get mg3_perfect => 'Perfect!';

  @override
  String get mg3_good => 'Good!';

  @override
  String get mg3_miss => 'Miss!';

  @override
  String get mg3_tooEarly => 'Too early!';

  @override
  String get mg3_tooLate => 'Too late!';

  @override
  String get mg3_rhythmTapInstruction =>
      'Tap when the ring hits the white zone!';

  @override
  String mg3_secondsCount(int count) {
    return '${count}s';
  }

  @override
  String get mg3_correct => 'Correct!';

  @override
  String mg3_itWasEmoji(String emoji) {
    return 'It was $emoji';
  }

  @override
  String get mg3_shadowFinalRound =>
      'Final round! Which emoji is hiding in the shadow?';

  @override
  String get mg3_shadowWhichEmoji => 'Which emoji is hiding in the shadow?';

  @override
  String get mg3_notAMatchTryAgain => 'Not a match — try again!';

  @override
  String get mg3_nowTapMatchingHeart => 'Now tap the matching heart!';

  @override
  String get mg3_tapHeartToStartConnecting => 'Tap a heart to start connecting';

  @override
  String get mg3_colorPink => 'Pink';

  @override
  String get mg3_colorBlue => 'Blue';

  @override
  String get mg3_colorYellow => 'Yellow';

  @override
  String mg3_correctOfTotal(int correct, int total) {
    return '$correct / $total correct';
  }

  @override
  String get mg3_paintEachZoneInstruction =>
      'Paint each zone! 1️⃣ pink · 2️⃣ blue · 3️⃣ yellow';

  @override
  String get mg3_tapToPaint => 'Tap to paint';

  @override
  String mg3_tapStarFirst(int n) {
    return 'Tap ⭐ #$n first!';
  }

  @override
  String mg3_tapStarNext(int n) {
    return 'Tap star #$n next!';
  }

  @override
  String get mg3_complete => 'Complete!';

  @override
  String get mg3_target => 'Target:';

  @override
  String get mg3_nowTapAnotherTileToSwap => 'Now tap another tile to swap!';

  @override
  String get mg3_tapTileToSelectIt => 'Tap a tile to select it';

  @override
  String get mg4_you => 'You';

  @override
  String get mg4_getReady => 'Get ready...';

  @override
  String get mg4_waitForIt => 'Wait for it... 👀';

  @override
  String get mg4_tapNow => 'TAP NOW! ⚡';

  @override
  String get mg4_tooEarlyRound => 'Too early! 😤 Round to waifu';

  @override
  String get mg4_youWinRound => 'You win! 🎉';

  @override
  String mg4_nameWins(String name) {
    return '$name wins! 😏';
  }

  @override
  String mg4_reactionBoth(int playerMs, String name, int waifuMs) {
    return 'You ${playerMs}ms · $name ${waifuMs}ms';
  }

  @override
  String mg4_reactionWaifuNotTapped(String name, int waifuMs) {
    return '$name ${waifuMs}ms · you hadn\'t tapped yet';
  }

  @override
  String mg4_reactionWaifuTooEarly(String name, int waifuMs) {
    return '$name ${waifuMs}ms · too early!';
  }

  @override
  String get mg4_reactionInstruction => 'Tap when you see ⚡ TAP NOW!';

  @override
  String mg4_cardScore(int playerValue, int waifuValue) {
    return '($playerValue vs $waifuValue)';
  }

  @override
  String mg4_cardWaifuWins(String name, int waifuValue, int playerValue) {
    return '$name wins! 😏 ($waifuValue vs $playerValue)';
  }

  @override
  String mg4_cardValue(int value) {
    return '(value: $value)';
  }

  @override
  String mg4_isChoosing(String name) {
    return '$name is choosing... 🤔';
  }

  @override
  String get mg4_pickYourCard => 'Pick your card!';

  @override
  String get mg4_youChose => 'You chose:';

  @override
  String mg4_cellsLeftClaimMore(int count, String name) {
    return '$count cells left · claim more than $name!';
  }

  @override
  String mg4_numberYouGotIt(int ms) {
    return 'You got it! 🎉 ${ms}ms';
  }

  @override
  String mg4_numberWaifuFaster(String name, int ms) {
    return '$name was faster! 😤 ${ms}ms';
  }

  @override
  String mg4_tapTarget(int target) {
    return 'Tap: $target';
  }

  @override
  String get mg4_findTapTarget => 'Find & tap the target number first!';

  @override
  String mg4_tapHeartsBeforeName(String name) {
    return 'Tap hearts before $name does!';
  }

  @override
  String mg4_tapTileNext(int n) {
    return 'Tap tile #$n next!';
  }

  @override
  String get mg4_done => '🎉 Done!';

  @override
  String mg4_finishBeforeName(String name) {
    return 'Finish before $name does!';
  }

  @override
  String mg4_tapTileFirst(int n) {
    return 'Tap #$n first!';
  }

  @override
  String mg4_nextTile(int n) {
    return 'Next: #$n';
  }

  @override
  String mg4_bubbleInstruction(int count) {
    return 'Pop the bubbles in order 1 → $count!';
  }

  @override
  String get profile_bondAndStats => 'Bond & Stats';

  @override
  String get profile_winRate => 'Win Rate';

  @override
  String get profile_totalGames => 'Total Games';

  @override
  String profile_galleryHint(String name) {
    return 'Win games and visit the Store to collect $name\'s images.';
  }

  @override
  String get profile_personalityShy => 'Shy & Sweet';

  @override
  String get profile_personalityTsundere => 'Tsundere';

  @override
  String get profile_personalityFlirty => 'Flirty';

  @override
  String get profile_personalityCheerful => 'Cheerful';

  @override
  String get profile_personalityMysterious => 'Mysterious';

  @override
  String get levelmapFreePlay => 'Free Play';

  @override
  String get selectNext => 'Next ♡';

  @override
  String get selectNextDuoVs1 => 'Next ♡  (2 vs 1)';

  @override
  String get selectNextPickRival => 'Next ♡  (pick rival)';

  @override
  String selectLevelWins(int level, int wins) {
    return 'Lv.$level  •  $wins wins';
  }

  @override
  String get selectPersonalityShy => '🌸 Shy and sweet';

  @override
  String get selectPersonalityTsundere => '❄️ Tsundere';

  @override
  String get selectPersonalityFlirty => '🌺 Flirty';

  @override
  String get selectPersonalityCheerful => '🌿 Cheerful';

  @override
  String get selectPersonalityMysterious => '🌙 Mysterious';

  @override
  String get configTwoVsOne => '2 vs 1 ♡';

  @override
  String get configVsYou => 'vs you ♡';

  @override
  String get configPlay => 'Play!  ♡';

  @override
  String get configDifficultyEasyName => 'Kawaii Easy';

  @override
  String get configDifficultyNormalName => 'Normal';

  @override
  String get configDifficultyHardName => 'Tsundere Hard';

  @override
  String get configDifficultyEasyDesc => 'Relaxed and fun';

  @override
  String get configDifficultyNormalDesc => 'A balanced challenge';

  @override
  String get configDifficultyHardDesc => 'No mercy — dare you?';

  @override
  String get freeMemoryMatch => 'Memory Match';

  @override
  String get freeSimonSays => 'Simon Says';

  @override
  String get freeHeartCatch => 'Heart Catch';

  @override
  String get freeTapRush => 'Tap Rush';

  @override
  String get freePatternMirror => 'Pattern Mirror';

  @override
  String get freeWordScramble => 'Word Scramble';

  @override
  String get freeBalloonPop => 'Balloon Pop';

  @override
  String get freeColorChain => 'Color Chain';

  @override
  String get freeMathSprint => 'Math Sprint';

  @override
  String get freeEmojiSequence => 'Emoji Sequence';

  @override
  String get game_youLabel => 'You';

  @override
  String get game_powerUsed => 'Used';

  @override
  String get game_powerPeek => 'Peek ✨';

  @override
  String get game_powerFreeze => 'Freeze ❄️';

  @override
  String get game_powerSwap => 'Swap ♻️';

  @override
  String get game_powerDouble => 'Double ♡♡';

  @override
  String get game_powerOracle => 'Oracle 🔮';

  @override
  String get game_powerDefault => 'Power ✨';

  @override
  String get game_secondsSuffix => ' s';

  @override
  String result_shareWinText(String name, String emoji) {
    return 'I just beat $name $emoji in My Waifu Playground! ♡';
  }

  @override
  String result_sharePlayText(String name, String emoji) {
    return 'Playing My Waifu Playground with $name $emoji! ♡';
  }

  @override
  String result_fallbackWin(String emoji) {
    return '$emoji You\'re incredible! I\'ll get you next time... ♡';
  }

  @override
  String result_fallbackDraw(String emoji) {
    return '$emoji A draw! We\'re perfectly matched~ ♡';
  }

  @override
  String result_fallbackLose(String emoji) {
    return '$emoji Better luck next time! I\'ll be waiting ♡';
  }

  @override
  String gift_shareUnlocked(String name, String emoji) {
    return 'I just unlocked $name\'s image in My Waifu Playground! $emoji';
  }

  @override
  String get gift_openBoxSemantics => 'Open gift box';

  @override
  String get store_allFilter => 'All';

  @override
  String get store_shareText => '✨ My Waifus Gallery';

  @override
  String get store_permissionDeniedBody =>
      'Gallery access was denied. To save images, please go to:\n\nSettings → Apps → My Waifus TTT → Permissions → Photos / Media\n\nand allow access.';

  @override
  String get store_ownedBadge => '♡ Owned';

  @override
  String get store_freeLabel => 'Free';

  @override
  String get waifus_personalityShy => 'Shy';

  @override
  String get waifus_personalityTsundere => 'Tsundere';

  @override
  String get waifus_personalityFlirty => 'Flirty';

  @override
  String get waifus_personalityCheerful => 'Cheerful';

  @override
  String get waifus_personalityMysterious => 'Mysterious';

  @override
  String get waifus_profile => 'Profile';

  @override
  String get history_win => 'Win';

  @override
  String get history_loss => 'Loss';

  @override
  String history_minutesAgo(int count) {
    return '$count min ago';
  }

  @override
  String history_hoursAgo(int count) {
    return '$count h ago';
  }

  @override
  String history_daysAgo(int count) {
    return '$count days ago';
  }

  @override
  String get history_yesterday => 'Yesterday';

  @override
  String get shell_typeDrawTrace => 'Draw Trace';

  @override
  String get shell_typePuzzleSlide => 'Puzzle Slide';

  @override
  String get shell_typeSpotDiff => 'Spot the Diff';

  @override
  String get shell_typeRhythmTap => 'Rhythm Tap';

  @override
  String get shell_typeShadowMatch => 'Shadow Match';

  @override
  String get shell_typeHeartConnect => 'Heart Connect';

  @override
  String get shell_typeColorPaint => 'Color Paint';

  @override
  String get shell_typeStarTrace => 'Star Trace';

  @override
  String get shell_typeWaifuPuzzle => 'Waifu Puzzle';

  @override
  String get shell_typeBubbleFloat => 'Bubble Float';

  @override
  String get shell_typeReactionDuel => 'Reaction Duel';

  @override
  String get shell_typeColorTerritory => 'Color Territory';

  @override
  String get shell_typeCardBattle => 'Card Battle';

  @override
  String get shell_typeNumberDuel => 'Number Duel';

  @override
  String get shell_typeWhackBattle => 'Whack Battle';

  @override
  String get shell_typeTileRace => 'Tile Race';

  @override
  String get lvlTitle1 => 'Draw Her Heart ✏️';

  @override
  String get lvlTitle2 => 'Memory Petals 🃏';

  @override
  String get lvlTitle3 => 'Star Gazing ⭐';

  @override
  String get lvlTitle4 => 'Cherry Rain ♥';

  @override
  String get lvlTitle5 => 'Spot the Difference 🔍';

  @override
  String get lvlTitle6 => 'Rainbow Blossoms 🎨';

  @override
  String get lvlTitle7 => 'Bubble Garden 🫧';

  @override
  String get lvlTitle8 => 'Petal Storm ⚡';

  @override
  String get lvlTitle9 => 'Waifu Mosaic 🖼️';

  @override
  String get lvlTitle10 => 'Follow Her Beat 🎵';

  @override
  String get lvlTitle11 => 'Faster Than Sakura ⚤️';

  @override
  String get lvlTitle12 => 'Petal Territory 🗺️';

  @override
  String get lvlTitle13 => 'Bloom Battle 🃏';

  @override
  String get lvlTitle14 => 'Petal Count 🔢';

  @override
  String get lvlTitle15 => 'Whack-a-Blossom 🐹';

  @override
  String get lvlTitle16 => 'Blossom Race 🏁';

  @override
  String get lvlTitle17 => 'Cherry Beat 🥁';

  @override
  String get lvlTitle18 => 'Petal Mirror 🔮';

  @override
  String get lvlTitle19 => 'Flower Words 🔤';

  @override
  String get lvlTitle20 => 'Blossom Math 🔢';

  @override
  String get lvlTitle21 => 'Ice Puzzle 🧩';

  @override
  String get lvlTitle22 => 'Frozen Words 🔤';

  @override
  String get lvlTitle23 => 'Shadow Silhouette 🌑';

  @override
  String get lvlTitle24 => 'Cold Calculations 🔢';

  @override
  String get lvlTitle25 => 'Heart Constellation 💕';

  @override
  String get lvlTitle26 => 'Frost Grid 🔮';

  @override
  String get lvlTitle27 => 'Ice Rhythm 🥁';

  @override
  String get lvlTitle28 => 'Winter Emojis 😺';

  @override
  String get lvlTitle29 => 'Ice Canvas 🖌️';

  @override
  String get lvlTitle30 => 'Snowball Pop 🎈';

  @override
  String get lvlTitle31 => 'Ice Reflex ⚤️';

  @override
  String get lvlTitle32 => 'Frozen Turf 🗺️';

  @override
  String get lvlTitle33 => 'Snowflake Duel 🃏';

  @override
  String get lvlTitle34 => 'Frost Numbers 🔢';

  @override
  String get lvlTitle35 => 'Snowball Battle 🐹';

  @override
  String get lvlTitle36 => 'Blizzard Race 🏁';

  @override
  String get lvlTitle37 => 'Crystal Hearts ♥';

  @override
  String get lvlTitle38 => 'Winter Differences 🔍';

  @override
  String get lvlTitle39 => 'Ice Cards 🃏';

  @override
  String get lvlTitle40 => 'Frost Sequence 🎵';

  @override
  String get lvlTitle41 => 'Heart Shower ♥';

  @override
  String get lvlTitle42 => 'Pop Those Balloons 🎈';

  @override
  String get lvlTitle43 => 'Hana\'s Doodle ✏️';

  @override
  String get lvlTitle44 => 'Tap Rush ⚡';

  @override
  String get lvlTitle45 => 'Floral Emojis 😺';

  @override
  String get lvlTitle46 => 'Hana\'s Garden 🃏';

  @override
  String get lvlTitle47 => 'Petal Colors 🎨';

  @override
  String get lvlTitle48 => 'Garden Grid 🔮';

  @override
  String get lvlTitle49 => 'Hana\'s Rhythm 🎵';

  @override
  String get lvlTitle50 => 'Flower Math 🔢';

  @override
  String get lvlTitle51 => 'Petal Reflex ⚤️';

  @override
  String get lvlTitle52 => 'Garden Conquest 🗺️';

  @override
  String get lvlTitle53 => 'Bloom Cards 🃏';

  @override
  String get lvlTitle54 => 'Flower Numbers 🔢';

  @override
  String get lvlTitle55 => 'Garden Whack 🐹';

  @override
  String get lvlTitle56 => 'Flower Race 🏁';

  @override
  String get lvlTitle57 => 'Hana\'s Puzzle 🧩';

  @override
  String get lvlTitle58 => 'Bouquet Words 🔤';

  @override
  String get lvlTitle59 => 'Garden Differences 🔍';

  @override
  String get lvlTitle60 => 'Star Garden ⭐';

  @override
  String get lvlTitle61 => 'Speed Circles ⚡';

  @override
  String get lvlTitle62 => 'Electric Canvas 🖌️';

  @override
  String get lvlTitle63 => 'Rhythm & Sequence 🎵';

  @override
  String get lvlTitle64 => 'Stage Emojis 😺';

  @override
  String get lvlTitle65 => 'Miku\'s Cards 🃏';

  @override
  String get lvlTitle66 => 'Balloon Frenzy 🎈';

  @override
  String get lvlTitle67 => 'Circuit Mirror 🔮';

  @override
  String get lvlTitle68 => 'Fan Hearts ♥';

  @override
  String get lvlTitle69 => 'Stage Math 🔢';

  @override
  String get lvlTitle70 => 'Scrambled Lyrics 🔤';

  @override
  String get lvlTitle71 => 'Stage Reaction ⚤️';

  @override
  String get lvlTitle72 => 'Stage Territory 🗺️';

  @override
  String get lvlTitle73 => 'Fan Card Duel 🃏';

  @override
  String get lvlTitle74 => 'Idol Numbers 🔢';

  @override
  String get lvlTitle75 => 'Concert Whack 🐹';

  @override
  String get lvlTitle76 => 'Setlist Race 🏁';

  @override
  String get lvlTitle77 => 'Stage Bubbles 🪷';

  @override
  String get lvlTitle78 => 'Neon Hearts 💕';

  @override
  String get lvlTitle79 => 'Backstage Shadows 🌑';

  @override
  String get lvlTitle80 => 'Miku\'s Autograph ✏️';

  @override
  String get lvlTitle81 => 'Moon Beat 🥁';

  @override
  String get lvlTitle82 => 'Moonlight Puzzle 🧩';

  @override
  String get lvlTitle83 => 'Spot the Shadow 🔍';

  @override
  String get lvlTitle84 => 'Dark Silhouette 🌑';

  @override
  String get lvlTitle85 => 'Lunar Hearts 💕';

  @override
  String get lvlTitle86 => 'Constellation ⭐';

  @override
  String get lvlTitle87 => 'Rei\'s Portrait 🖼️';

  @override
  String get lvlTitle88 => 'Void Bubbles 🫧';

  @override
  String get lvlTitle89 => 'Moonlit Canvas 🖌️';

  @override
  String get lvlTitle90 => 'Rei\'s Interlude ✏️';

  @override
  String get lvlTitle91 => 'Lunar Reflex ⚤️';

  @override
  String get lvlTitle92 => 'Moonlit Territory 🗺️';

  @override
  String get lvlTitle93 => 'Dark Cards 🃏';

  @override
  String get lvlTitle94 => 'Night Numbers 🔢';

  @override
  String get lvlTitle95 => 'Moonwhack 🐹';

  @override
  String get lvlTitle96 => 'Eclipse Race 🏁';

  @override
  String get lvlTitle97 => 'Moonfall Hearts ♥';

  @override
  String get lvlTitle98 => 'Dark Melody 🎵';

  @override
  String get lvlTitle99 => 'Night Letters 🔤';

  @override
  String get lvlTitle100 => 'Rei\'s Grand Finale 🎈';

  @override
  String get storeItem_sakura_bg_default_name => 'Sakura Garden';

  @override
  String get storeItem_sakura_bg_default_desc =>
      'Soft cherry blossoms falling gently. Unlocked from the start.';

  @override
  String get storeItem_sakura_bg_moon_name => 'Moonlit Petals';

  @override
  String get storeItem_sakura_bg_moon_desc =>
      'Sakura under a soft moonlight. Mysterious and lovely.';

  @override
  String get storeItem_sakura_bg_rainy_name => 'Rainy Blossom';

  @override
  String get storeItem_sakura_bg_rainy_desc =>
      'Petals falling in gentle spring rain. Bittersweet beauty.';

  @override
  String get storeItem_sakura_bg_bedroom_name => 'Sakura\'s Room';

  @override
  String get storeItem_sakura_bg_bedroom_desc =>
      'A peek into her cozy, flower-filled room. Very personal.';

  @override
  String get storeItem_yuki_bg_default_name => 'Frozen Lake';

  @override
  String get storeItem_yuki_bg_default_desc =>
      'A perfectly still frozen lake reflecting the winter sky.';

  @override
  String get storeItem_yuki_bg_snowfall_name => 'Silent Snowfall';

  @override
  String get storeItem_yuki_bg_snowfall_desc =>
      'Snow drifting down in the pale blue twilight.';

  @override
  String get storeItem_yuki_bg_aurora_name => 'Aurora Night';

  @override
  String get storeItem_yuki_bg_aurora_desc =>
      'Northern lights dancing across a dark winter sky. Stunning.';

  @override
  String get storeItem_yuki_bg_secret_name => 'Yuki\'s Secret';

  @override
  String get storeItem_yuki_bg_secret_desc =>
      'A warm, intimate scene she\'d never admit she showed you.';

  @override
  String get storeItem_hana_bg_default_name => 'Tropical Bloom';

  @override
  String get storeItem_hana_bg_default_desc =>
      'Vibrant tropical flowers in warm afternoon light.';

  @override
  String get storeItem_hana_bg_sunset_name => 'Golden Sunset';

  @override
  String get storeItem_hana_bg_sunset_desc =>
      'Warm sunset light, perfect for a romantic evening.';

  @override
  String get storeItem_hana_bg_pool_name => 'Secret Pool';

  @override
  String get storeItem_hana_bg_pool_desc =>
      'A hidden pool surrounded by exotic flowers. Very inviting.';

  @override
  String get storeItem_hana_bg_boudoir_name => 'Hana\'s Boudoir';

  @override
  String get storeItem_hana_bg_boudoir_desc =>
      'Her personal space, full of warmth and mystery.';

  @override
  String get storeItem_miku_bg_default_name => 'Meadow Dreams';

  @override
  String get storeItem_miku_bg_default_desc =>
      'A bright, cheerful meadow bursting with wildflowers.';

  @override
  String get storeItem_miku_bg_festival_name => 'Summer Festival';

  @override
  String get storeItem_miku_bg_festival_desc =>
      'Lanterns and fireworks on a warm summer night.';

  @override
  String get storeItem_miku_bg_rainbows_name => 'Rainbow World';

  @override
  String get storeItem_miku_bg_rainbows_desc =>
      'As bright and colorful as Miku herself.';

  @override
  String get storeItem_miku_bg_cozy_name => 'Cozy Corner';

  @override
  String get storeItem_miku_bg_cozy_desc =>
      'Her happy little corner of the world. Full of joy.';

  @override
  String get storeItem_rei_bg_default_name => 'Violet Dusk';

  @override
  String get storeItem_rei_bg_default_desc =>
      'The transition between day and night, painted in violet.';

  @override
  String get storeItem_rei_bg_stars_name => 'Star Observatory';

  @override
  String get storeItem_rei_bg_stars_desc =>
      'A rooftop view of the cosmos. Contemplative.';

  @override
  String get storeItem_rei_bg_void_name => 'The Void Between';

  @override
  String get storeItem_rei_bg_void_desc =>
      'A liminal space. Beautiful and slightly unsettling.';

  @override
  String get storeItem_rei_bg_sanctum_name => 'Rei\'s Sanctum';

  @override
  String get storeItem_rei_bg_sanctum_desc =>
      'Her most private space. She trusts you with it.';

  @override
  String get settingsTitle => 'Settings';

  @override
  String get settingsMusic => 'Music';

  @override
  String get settingsSoundEffects => 'Sound effects';

  @override
  String get settingsVibration => 'Vibration';

  @override
  String get settingsNotifications => 'Notifications';

  @override
  String get notifPromptTitle => 'Play reminders';

  @override
  String notifPromptBody(String name) {
    return 'Want $name to remind you to come play together?';
  }

  @override
  String get notifEnable => 'Enable';

  @override
  String get notifNotNow => 'Not now';

  @override
  String get notifDeniedBody =>
      'Notifications are off. Allow them in system Settings > Apps > My Waifu Playground > Notifications.';
}
