import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_en.dart';
import 'app_localizations_es.dart';
import 'app_localizations_fr.dart';
import 'app_localizations_it.dart';
import 'app_localizations_zh.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'l10n/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale)
    : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations? of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations);
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegate, GlobalCupertinoLocalizations.delegate,
  /// and GlobalWidgetsLocalizations.delegate.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('en'),
    Locale('es'),
    Locale('fr'),
    Locale('it'),
    Locale('zh'),
  ];

  /// No description provided for @appTitle.
  ///
  /// In en, this message translates to:
  /// **'My Waifu Playground'**
  String get appTitle;

  /// No description provided for @cancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get cancel;

  /// No description provided for @allow.
  ///
  /// In en, this message translates to:
  /// **'Allow'**
  String get allow;

  /// No description provided for @ok.
  ///
  /// In en, this message translates to:
  /// **'OK'**
  String get ok;

  /// No description provided for @buy.
  ///
  /// In en, this message translates to:
  /// **'Buy'**
  String get buy;

  /// No description provided for @save.
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get save;

  /// No description provided for @share.
  ///
  /// In en, this message translates to:
  /// **'Share'**
  String get share;

  /// No description provided for @continueAction.
  ///
  /// In en, this message translates to:
  /// **'Continue'**
  String get continueAction;

  /// No description provided for @backToMap.
  ///
  /// In en, this message translates to:
  /// **'Back to Map'**
  String get backToMap;

  /// No description provided for @tryAgain.
  ///
  /// In en, this message translates to:
  /// **'Try Again'**
  String get tryAgain;

  /// No description provided for @map.
  ///
  /// In en, this message translates to:
  /// **'Map'**
  String get map;

  /// No description provided for @close.
  ///
  /// In en, this message translates to:
  /// **'Close'**
  String get close;

  /// No description provided for @errorWith.
  ///
  /// In en, this message translates to:
  /// **'Error: {error}'**
  String errorWith(String error);

  /// No description provided for @errorSaving.
  ///
  /// In en, this message translates to:
  /// **'Error saving: {error}'**
  String errorSaving(String error);

  /// No description provided for @errorSharing.
  ///
  /// In en, this message translates to:
  /// **'Error sharing: {error}'**
  String errorSharing(String error);

  /// No description provided for @freeMode.
  ///
  /// In en, this message translates to:
  /// **'Free Mode'**
  String get freeMode;

  /// No description provided for @store.
  ///
  /// In en, this message translates to:
  /// **'Store'**
  String get store;

  /// No description provided for @gallery.
  ///
  /// In en, this message translates to:
  /// **'Gallery'**
  String get gallery;

  /// No description provided for @backgrounds.
  ///
  /// In en, this message translates to:
  /// **'Backgrounds'**
  String get backgrounds;

  /// No description provided for @progress.
  ///
  /// In en, this message translates to:
  /// **'Progress'**
  String get progress;

  /// No description provided for @history.
  ///
  /// In en, this message translates to:
  /// **'History'**
  String get history;

  /// No description provided for @myWaifus.
  ///
  /// In en, this message translates to:
  /// **'My Waifus'**
  String get myWaifus;

  /// No description provided for @chooseWaifu.
  ///
  /// In en, this message translates to:
  /// **'Choose your waifu'**
  String get chooseWaifu;

  /// No description provided for @chooseRivals.
  ///
  /// In en, this message translates to:
  /// **'Choose your rivals'**
  String get chooseRivals;

  /// No description provided for @duo.
  ///
  /// In en, this message translates to:
  /// **'Duo'**
  String get duo;

  /// No description provided for @gameSetup.
  ///
  /// In en, this message translates to:
  /// **'Game Setup'**
  String get gameSetup;

  /// No description provided for @boardSize.
  ///
  /// In en, this message translates to:
  /// **'Board Size'**
  String get boardSize;

  /// No description provided for @boardClassic.
  ///
  /// In en, this message translates to:
  /// **'Classic'**
  String get boardClassic;

  /// No description provided for @difficulty.
  ///
  /// In en, this message translates to:
  /// **'Difficulty'**
  String get difficulty;

  /// No description provided for @turnTimer.
  ///
  /// In en, this message translates to:
  /// **'Turn Timer'**
  String get turnTimer;

  /// No description provided for @secondsPerTurn.
  ///
  /// In en, this message translates to:
  /// **'20 seconds per turn'**
  String get secondsPerTurn;

  /// No description provided for @autoMoveHint.
  ///
  /// In en, this message translates to:
  /// **'Auto-moves when time runs out'**
  String get autoMoveHint;

  /// No description provided for @pickAMiniGame.
  ///
  /// In en, this message translates to:
  /// **'Pick a game to play'**
  String get pickAMiniGame;

  /// No description provided for @vsLabel.
  ///
  /// In en, this message translates to:
  /// **'VS'**
  String get vsLabel;

  /// No description provided for @youWon.
  ///
  /// In en, this message translates to:
  /// **'You Won'**
  String get youWon;

  /// No description provided for @drawResult.
  ///
  /// In en, this message translates to:
  /// **'Draw'**
  String get drawResult;

  /// No description provided for @youLost.
  ///
  /// In en, this message translates to:
  /// **'You Lost'**
  String get youLost;

  /// No description provided for @winStreak.
  ///
  /// In en, this message translates to:
  /// **'{count} Win Streak!'**
  String winStreak(int count);

  /// No description provided for @coinsWord.
  ///
  /// In en, this message translates to:
  /// **'coins'**
  String get coinsWord;

  /// No description provided for @giftEarnedBanner.
  ///
  /// In en, this message translates to:
  /// **'Gift earned — tap Continue'**
  String get giftEarnedBanner;

  /// No description provided for @yourTurn.
  ///
  /// In en, this message translates to:
  /// **'Your turn'**
  String get yourTurn;

  /// No description provided for @swapModeFirst.
  ///
  /// In en, this message translates to:
  /// **'Swap Mode — Tap first cell'**
  String get swapModeFirst;

  /// No description provided for @swapModeSecond.
  ///
  /// In en, this message translates to:
  /// **'Now tap second cell to swap!'**
  String get swapModeSecond;

  /// No description provided for @undoMoveTooltip.
  ///
  /// In en, this message translates to:
  /// **'Undo last move (-5 coins)'**
  String get undoMoveTooltip;

  /// No description provided for @giftTitle.
  ///
  /// In en, this message translates to:
  /// **'A Gift for You'**
  String get giftTitle;

  /// No description provided for @giftSubtitle.
  ///
  /// In en, this message translates to:
  /// **'{name} prepared something special for you'**
  String giftSubtitle(String name);

  /// No description provided for @giftTapHint.
  ///
  /// In en, this message translates to:
  /// **'Tap the box to open'**
  String get giftTapHint;

  /// No description provided for @giftKeepGoing.
  ///
  /// In en, this message translates to:
  /// **'Keep going'**
  String get giftKeepGoing;

  /// No description provided for @giftAlmostThere.
  ///
  /// In en, this message translates to:
  /// **'Almost there'**
  String get giftAlmostThere;

  /// No description provided for @giftOpening.
  ///
  /// In en, this message translates to:
  /// **'Opening'**
  String get giftOpening;

  /// No description provided for @newImageUnlocked.
  ///
  /// In en, this message translates to:
  /// **'New image unlocked'**
  String get newImageUnlocked;

  /// No description provided for @unlockedImageOf.
  ///
  /// In en, this message translates to:
  /// **'{name}\'s new image'**
  String unlockedImageOf(String name);

  /// No description provided for @savedToGallery.
  ///
  /// In en, this message translates to:
  /// **'Saved to gallery'**
  String get savedToGallery;

  /// No description provided for @galleryPermissionTitle.
  ///
  /// In en, this message translates to:
  /// **'Gallery Permission'**
  String get galleryPermissionTitle;

  /// No description provided for @galleryPermissionBody.
  ///
  /// In en, this message translates to:
  /// **'To save this image to your gallery, the app needs permission to write to your photos.'**
  String get galleryPermissionBody;

  /// No description provided for @galleryAccessDenied.
  ///
  /// In en, this message translates to:
  /// **'Gallery access denied. Please allow it in Settings.'**
  String get galleryAccessDenied;

  /// No description provided for @storyMode.
  ///
  /// In en, this message translates to:
  /// **'Story Mode'**
  String get storyMode;

  /// No description provided for @levelsProgress.
  ///
  /// In en, this message translates to:
  /// **'{done} / 20 levels'**
  String levelsProgress(int done);

  /// No description provided for @playAction.
  ///
  /// In en, this message translates to:
  /// **'PLAY'**
  String get playAction;

  /// No description provided for @allWaifusConquered.
  ///
  /// In en, this message translates to:
  /// **'You conquered all waifus!'**
  String get allWaifusConquered;

  /// No description provided for @trueChampion.
  ///
  /// In en, this message translates to:
  /// **'A true champion of the heart.'**
  String get trueChampion;

  /// No description provided for @chapterWord.
  ///
  /// In en, this message translates to:
  /// **'CHAPTER'**
  String get chapterWord;

  /// No description provided for @lockedWord.
  ///
  /// In en, this message translates to:
  /// **'LOCKED'**
  String get lockedWord;

  /// No description provided for @noGamesYet.
  ///
  /// In en, this message translates to:
  /// **'No games yet'**
  String get noGamesYet;

  /// No description provided for @playToSeeHistory.
  ///
  /// In en, this message translates to:
  /// **'Play to see your history here!'**
  String get playToSeeHistory;

  /// No description provided for @gameDialogues.
  ///
  /// In en, this message translates to:
  /// **'Game dialogues:'**
  String get gameDialogues;

  /// No description provided for @nextLevel.
  ///
  /// In en, this message translates to:
  /// **'Next level'**
  String get nextLevel;

  /// No description provided for @winsRemaining.
  ///
  /// In en, this message translates to:
  /// **'{count} wins remaining'**
  String winsRemaining(int count);

  /// No description provided for @gamesPlayed.
  ///
  /// In en, this message translates to:
  /// **'{count} games played'**
  String gamesPlayed(int count);

  /// No description provided for @winsLabel.
  ///
  /// In en, this message translates to:
  /// **'Wins'**
  String get winsLabel;

  /// No description provided for @lossesLabel.
  ///
  /// In en, this message translates to:
  /// **'Losses'**
  String get lossesLabel;

  /// No description provided for @drawsLabel.
  ///
  /// In en, this message translates to:
  /// **'Draws'**
  String get drawsLabel;

  /// No description provided for @levelShort.
  ///
  /// In en, this message translates to:
  /// **'Lv. {level}'**
  String levelShort(int level);

  /// No description provided for @noImagesAvailable.
  ///
  /// In en, this message translates to:
  /// **'No images available yet.'**
  String get noImagesAvailable;

  /// No description provided for @savedBadge.
  ///
  /// In en, this message translates to:
  /// **'Saved'**
  String get savedBadge;

  /// No description provided for @unlockImage.
  ///
  /// In en, this message translates to:
  /// **'Unlock Image'**
  String get unlockImage;

  /// No description provided for @imageUnlocked.
  ///
  /// In en, this message translates to:
  /// **'Image unlocked!'**
  String get imageUnlocked;

  /// No description provided for @noCoins.
  ///
  /// In en, this message translates to:
  /// **'No coins'**
  String get noCoins;

  /// No description provided for @permissionDenied.
  ///
  /// In en, this message translates to:
  /// **'Permission Denied'**
  String get permissionDenied;

  /// No description provided for @buyConfirmTitle.
  ///
  /// In en, this message translates to:
  /// **'Buy {name}?'**
  String buyConfirmTitle(String name);

  /// No description provided for @itemUnlocked.
  ///
  /// In en, this message translates to:
  /// **'{name} unlocked!'**
  String itemUnlocked(String name);

  /// No description provided for @notEnoughCoins.
  ///
  /// In en, this message translates to:
  /// **'Not enough coins'**
  String get notEnoughCoins;

  /// No description provided for @coinsAmount.
  ///
  /// In en, this message translates to:
  /// **'{count} coins'**
  String coinsAmount(int count);

  /// No description provided for @winsRequired.
  ///
  /// In en, this message translates to:
  /// **'{count} wins'**
  String winsRequired(int count);

  /// No description provided for @noGalleryUnlocked.
  ///
  /// In en, this message translates to:
  /// **'No gallery images unlocked yet!'**
  String get noGalleryUnlocked;

  /// No description provided for @about.
  ///
  /// In en, this message translates to:
  /// **'About'**
  String get about;

  /// No description provided for @herStory.
  ///
  /// In en, this message translates to:
  /// **'Her Story'**
  String get herStory;

  /// No description provided for @personalDetails.
  ///
  /// In en, this message translates to:
  /// **'Personal Details'**
  String get personalDetails;

  /// No description provided for @likesAndDislikes.
  ///
  /// In en, this message translates to:
  /// **'Likes & Dislikes'**
  String get likesAndDislikes;

  /// No description provided for @likes.
  ///
  /// In en, this message translates to:
  /// **'Likes'**
  String get likes;

  /// No description provided for @dislikes.
  ///
  /// In en, this message translates to:
  /// **'Dislikes'**
  String get dislikes;

  /// No description provided for @bondLevel.
  ///
  /// In en, this message translates to:
  /// **'Bond Level {level}'**
  String bondLevel(int level);

  /// No description provided for @bondProgress.
  ///
  /// In en, this message translates to:
  /// **'{current}/5 wins'**
  String bondProgress(int current);

  /// No description provided for @visitStore.
  ///
  /// In en, this message translates to:
  /// **'Visit the Store'**
  String get visitStore;

  /// No description provided for @languageTitle.
  ///
  /// In en, this message translates to:
  /// **'Language'**
  String get languageTitle;

  /// No description provided for @languageSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Choose your app language'**
  String get languageSubtitle;

  /// No description provided for @levelOf.
  ///
  /// In en, this message translates to:
  /// **'Level {level} · {name}'**
  String levelOf(int level, String name);

  /// No description provided for @roundOf.
  ///
  /// In en, this message translates to:
  /// **'Round {round}/{total}'**
  String roundOf(int round, int total);

  /// No description provided for @movesCount.
  ///
  /// In en, this message translates to:
  /// **'{count} moves'**
  String movesCount(int count);

  /// No description provided for @detailBirthday.
  ///
  /// In en, this message translates to:
  /// **'Birthday'**
  String get detailBirthday;

  /// No description provided for @detailStarSign.
  ///
  /// In en, this message translates to:
  /// **'Star Sign'**
  String get detailStarSign;

  /// No description provided for @detailHobbies.
  ///
  /// In en, this message translates to:
  /// **'Hobbies'**
  String get detailHobbies;

  /// No description provided for @detailFaveFood.
  ///
  /// In en, this message translates to:
  /// **'Fave Food'**
  String get detailFaveFood;

  /// No description provided for @detailFaveGame.
  ///
  /// In en, this message translates to:
  /// **'Fave Game'**
  String get detailFaveGame;

  /// No description provided for @detailSecret.
  ///
  /// In en, this message translates to:
  /// **'Secret'**
  String get detailSecret;

  /// No description provided for @completeMoreLevels.
  ///
  /// In en, this message translates to:
  /// **'Complete more levels to meet her'**
  String get completeMoreLevels;

  /// No description provided for @unknownWaifu.
  ///
  /// In en, this message translates to:
  /// **'??? ???'**
  String get unknownWaifu;

  /// No description provided for @bio0Story.
  ///
  /// In en, this message translates to:
  /// **'Sakura grew up surrounded by cherry blossom trees, and her love for art blossomed just as naturally. She fills sketchbooks with botanical illustrations and pressed flowers from every season. On the surface she seems like a gentle, dreamy girl — but sit across from her at a game board and you\'ll discover a quietly competitive strategist who has been studying patterns in petals for years. She keeps a heart-shaped eraser on her desk as a lucky charm, and she will absolutely deny that it has ever worked.\n\nShe first wandered into the game hall on a quiet afternoon, sketchbook tucked under her arm, just to watch the petals drift — and stayed because someone kept looking up at her instead of down at a phone. Now she comes back hoping for a player who will sit still, take his time, and say her name like he means it. At night she replays their last game while chewing her pencil, and falls asleep smiling at a move she still hasn\'t forgiven herself for missing.'**
  String get bio0Story;

  /// No description provided for @bio0Tagline.
  ///
  /// In en, this message translates to:
  /// **'Come a little closer... I already saved you the seat across from me.'**
  String get bio0Tagline;

  /// No description provided for @bio0Like1.
  ///
  /// In en, this message translates to:
  /// **'You sitting beside her, unhurried'**
  String get bio0Like1;

  /// No description provided for @bio0Like2.
  ///
  /// In en, this message translates to:
  /// **'Compliments on her sketches'**
  String get bio0Like2;

  /// No description provided for @bio0Like3.
  ///
  /// In en, this message translates to:
  /// **'You remembering small details'**
  String get bio0Like3;

  /// No description provided for @bio0Like4.
  ///
  /// In en, this message translates to:
  /// **'A gentle game she might win'**
  String get bio0Like4;

  /// No description provided for @bio0Like5.
  ///
  /// In en, this message translates to:
  /// **'Notes slipped into her sketchbook'**
  String get bio0Like5;

  /// No description provided for @bio0Like6.
  ///
  /// In en, this message translates to:
  /// **'You staying a little longer'**
  String get bio0Like6;

  /// No description provided for @bio0Dislike1.
  ///
  /// In en, this message translates to:
  /// **'Being ignored mid-sentence'**
  String get bio0Dislike1;

  /// No description provided for @bio0Dislike2.
  ///
  /// In en, this message translates to:
  /// **'Your phone stealing your gaze'**
  String get bio0Dislike2;

  /// No description provided for @bio0Dislike3.
  ///
  /// In en, this message translates to:
  /// **'Rushed moves with no thought'**
  String get bio0Dislike3;

  /// No description provided for @bio0Dislike4.
  ///
  /// In en, this message translates to:
  /// **'Teasing that stops feeling kind'**
  String get bio0Dislike4;

  /// No description provided for @bio0Birthday.
  ///
  /// In en, this message translates to:
  /// **'April 1st 🌸'**
  String get bio0Birthday;

  /// No description provided for @bio0StarSign.
  ///
  /// In en, this message translates to:
  /// **'Aries ♈'**
  String get bio0StarSign;

  /// No description provided for @bio0Hobbies.
  ///
  /// In en, this message translates to:
  /// **'Drawing, pressing flowers, stargazing'**
  String get bio0Hobbies;

  /// No description provided for @bio0FaveFood.
  ///
  /// In en, this message translates to:
  /// **'Sakura mochi 🍡'**
  String get bio0FaveFood;

  /// No description provided for @bio0FaveGame.
  ///
  /// In en, this message translates to:
  /// **'Tic-Tac-Toe (obviously)'**
  String get bio0FaveGame;

  /// No description provided for @bio0Secret.
  ///
  /// In en, this message translates to:
  /// **'Her lucky charm is a heart-shaped eraser. She denies it.'**
  String get bio0Secret;

  /// No description provided for @bio1Story.
  ///
  /// In en, this message translates to:
  /// **'Yuki was raised on winters so long that she learned to find beauty in stillness. She memorised every constellation before she was twelve — not from a textbook, but from novels where characters looked up at the same stars. She presents herself as cold and logical, but her journal is not \"just notes\", whatever she tells you. Somewhere beneath the ice is someone who very much cares about winning — and even more about playing a perfect game.\n\nShe began stopping by the game hall after the first snow, telling herself she only wanted an opponent who would not give up too soon. Lately she has been waiting for one particular player — the one who argues with her moves, remembers them, and dares to ask for a rematch. She writes every game in her journal before bed, underlines his best move twice, and dreams in constellations: she swears the brightest one is shaped exactly like the winning line he is still trying to find.'**
  String get bio1Story;

  /// No description provided for @bio1Tagline.
  ///
  /// In en, this message translates to:
  /// **'Don\'t get the wrong idea... I only stay late for players worth beating.'**
  String get bio1Tagline;

  /// No description provided for @bio1Like1.
  ///
  /// In en, this message translates to:
  /// **'You beating her fair and square'**
  String get bio1Like1;

  /// No description provided for @bio1Like2.
  ///
  /// In en, this message translates to:
  /// **'A close game that earns a rematch'**
  String get bio1Like2;

  /// No description provided for @bio1Like3.
  ///
  /// In en, this message translates to:
  /// **'Late-night matches, just you two'**
  String get bio1Like3;

  /// No description provided for @bio1Like4.
  ///
  /// In en, this message translates to:
  /// **'You noticing her cleverest move'**
  String get bio1Like4;

  /// No description provided for @bio1Like5.
  ///
  /// In en, this message translates to:
  /// **'Your full attention, on her moves'**
  String get bio1Like5;

  /// No description provided for @bio1Like6.
  ///
  /// In en, this message translates to:
  /// **'Rematches she pretends not to want'**
  String get bio1Like6;

  /// No description provided for @bio1Dislike1.
  ///
  /// In en, this message translates to:
  /// **'Losing without asking for a rematch'**
  String get bio1Dislike1;

  /// No description provided for @bio1Dislike2.
  ///
  /// In en, this message translates to:
  /// **'Easy wins that feel like pity'**
  String get bio1Dislike2;

  /// No description provided for @bio1Dislike3.
  ///
  /// In en, this message translates to:
  /// **'You looking away when she speaks'**
  String get bio1Dislike3;

  /// No description provided for @bio1Dislike4.
  ///
  /// In en, this message translates to:
  /// **'Being ignored after a brilliant move'**
  String get bio1Dislike4;

  /// No description provided for @bio1Birthday.
  ///
  /// In en, this message translates to:
  /// **'December 21st ❄️'**
  String get bio1Birthday;

  /// No description provided for @bio1StarSign.
  ///
  /// In en, this message translates to:
  /// **'Sagittarius ♐'**
  String get bio1StarSign;

  /// No description provided for @bio1Hobbies.
  ///
  /// In en, this message translates to:
  /// **'Stargazing, reading, strategy puzzles'**
  String get bio1Hobbies;

  /// No description provided for @bio1FaveFood.
  ///
  /// In en, this message translates to:
  /// **'Matcha everything 🍵'**
  String get bio1FaveFood;

  /// No description provided for @bio1FaveGame.
  ///
  /// In en, this message translates to:
  /// **'Chess (she lets you think Tic-Tac-Toe)'**
  String get bio1FaveGame;

  /// No description provided for @bio1Secret.
  ///
  /// In en, this message translates to:
  /// **'Her journal is NOT just notes. Do not ask.'**
  String get bio1Secret;

  /// No description provided for @bio2Story.
  ///
  /// In en, this message translates to:
  /// **'Hana runs a flower shop by day and an anonymous beauty blog by night — ten thousand followers who have no idea she exists in real life. She learned flirting as a form of communication so early that she no longer distinguishes it from regular conversation. She also quietly completed a game-theory course online, citing \"curiosity\". Her strawberry tart recipe has never been shared with anyone. She is waiting for the right moment.\n\nShe slips into the game hall just after locking her shop, apron swapped for her favourite red dress, still humming under her breath. She is not really here for Tic-Tac-Toe — she is waiting for a player who can hold her gaze, tease back without flinching, and make losing feel like a promise. Before sleep she drafts a blog post about a mysterious challenger, deletes his name three times, and goes to bed smiling at the thought of him walking in again tomorrow.'**
  String get bio2Story;

  /// No description provided for @bio2Tagline.
  ///
  /// In en, this message translates to:
  /// **'Careful, sweetheart... I flirt even harder when I\'m winning.'**
  String get bio2Tagline;

  /// No description provided for @bio2Like1.
  ///
  /// In en, this message translates to:
  /// **'You holding her gaze over the board'**
  String get bio2Like1;

  /// No description provided for @bio2Like2.
  ///
  /// In en, this message translates to:
  /// **'Teasing back between moves'**
  String get bio2Like2;

  /// No description provided for @bio2Like3.
  ///
  /// In en, this message translates to:
  /// **'Losing to you, just barely'**
  String get bio2Like3;

  /// No description provided for @bio2Like4.
  ///
  /// In en, this message translates to:
  /// **'Compliments she didn\'t fish for'**
  String get bio2Like4;

  /// No description provided for @bio2Like5.
  ///
  /// In en, this message translates to:
  /// **'A slow game that stretches to evening'**
  String get bio2Like5;

  /// No description provided for @bio2Like6.
  ///
  /// In en, this message translates to:
  /// **'You saving her the good seat'**
  String get bio2Like6;

  /// No description provided for @bio2Dislike1.
  ///
  /// In en, this message translates to:
  /// **'You scrolling while she talks'**
  String get bio2Dislike1;

  /// No description provided for @bio2Dislike2.
  ///
  /// In en, this message translates to:
  /// **'Arriving late, pretending otherwise'**
  String get bio2Dislike2;

  /// No description provided for @bio2Dislike3.
  ///
  /// In en, this message translates to:
  /// **'Cheating when she is having fun'**
  String get bio2Dislike3;

  /// No description provided for @bio2Dislike4.
  ///
  /// In en, this message translates to:
  /// **'You watching anyone but her'**
  String get bio2Dislike4;

  /// No description provided for @bio2Birthday.
  ///
  /// In en, this message translates to:
  /// **'June 15th 🌺'**
  String get bio2Birthday;

  /// No description provided for @bio2StarSign.
  ///
  /// In en, this message translates to:
  /// **'Gemini ♊'**
  String get bio2StarSign;

  /// No description provided for @bio2Hobbies.
  ///
  /// In en, this message translates to:
  /// **'Cooking, beauty, dancing, game theory'**
  String get bio2Hobbies;

  /// No description provided for @bio2FaveFood.
  ///
  /// In en, this message translates to:
  /// **'Strawberry tart 🍓'**
  String get bio2FaveFood;

  /// No description provided for @bio2FaveGame.
  ///
  /// In en, this message translates to:
  /// **'Any game she can win while smiling'**
  String get bio2FaveGame;

  /// No description provided for @bio2Secret.
  ///
  /// In en, this message translates to:
  /// **'10 000 anonymous blog followers. She is very calm about it.'**
  String get bio2Secret;

  /// No description provided for @bio3Story.
  ///
  /// In en, this message translates to:
  /// **'Miku operates at a frequency most people cannot sustain. She adopted a rabbit named Daifuku, hikes trails before sunrise, and has an opinion about every piece of music ever written. She is the kind of person who cries at nature documentaries — every single time, without exception, including episodes she has already seen twice. She does not consider this a weakness. She has excellent taste.\n\nShe burst into the game hall one sunrise, Daifuku\'s photo on her phone and far too much energy for that hour, asking everyone if they played rematches. She keeps coming back for the player who stays for one more game, laughs at her victory bounce, and treats a loss like a story instead of a mood. At night, after Daifuku settles on her feet, she hums a song only she can hear and falls asleep planning a route to walk with someone who can keep up — and get home out of breath, laughing.'**
  String get bio3Story;

  /// No description provided for @bio3Tagline.
  ///
  /// In en, this message translates to:
  /// **'Stay for one more game... I\'ve been saving you a rematch (and a hug).'**
  String get bio3Tagline;

  /// No description provided for @bio3Like1.
  ///
  /// In en, this message translates to:
  /// **'One more game, turned into a ritual'**
  String get bio3Like1;

  /// No description provided for @bio3Like2.
  ///
  /// In en, this message translates to:
  /// **'You laughing at her victory bounce'**
  String get bio3Like2;

  /// No description provided for @bio3Like3.
  ///
  /// In en, this message translates to:
  /// **'You beating her, then hugging it out'**
  String get bio3Like3;

  /// No description provided for @bio3Like4.
  ///
  /// In en, this message translates to:
  /// **'Your undivided attention, all game'**
  String get bio3Like4;

  /// No description provided for @bio3Like5.
  ///
  /// In en, this message translates to:
  /// **'You asking about Daifuku by name'**
  String get bio3Like5;

  /// No description provided for @bio3Like6.
  ///
  /// In en, this message translates to:
  /// **'A goodbye she doesn\'t rush'**
  String get bio3Like6;

  /// No description provided for @bio3Dislike1.
  ///
  /// In en, this message translates to:
  /// **'A silent loss with no good-game hug'**
  String get bio3Dislike1;

  /// No description provided for @bio3Dislike2.
  ///
  /// In en, this message translates to:
  /// **'Slipping away without a goodbye'**
  String get bio3Dislike2;

  /// No description provided for @bio3Dislike3.
  ///
  /// In en, this message translates to:
  /// **'You staring at the door, not her'**
  String get bio3Dislike3;

  /// No description provided for @bio3Dislike4.
  ///
  /// In en, this message translates to:
  /// **'Quiet when she tries to cheer you up'**
  String get bio3Dislike4;

  /// No description provided for @bio3Birthday.
  ///
  /// In en, this message translates to:
  /// **'March 9th 🌿'**
  String get bio3Birthday;

  /// No description provided for @bio3StarSign.
  ///
  /// In en, this message translates to:
  /// **'Pisces ♓'**
  String get bio3StarSign;

  /// No description provided for @bio3Hobbies.
  ///
  /// In en, this message translates to:
  /// **'Hiking, music, caring for animals'**
  String get bio3Hobbies;

  /// No description provided for @bio3FaveFood.
  ///
  /// In en, this message translates to:
  /// **'All sweets, no exceptions 🍬'**
  String get bio3FaveFood;

  /// No description provided for @bio3FaveGame.
  ///
  /// In en, this message translates to:
  /// **'Anything with friends and energy'**
  String get bio3FaveGame;

  /// No description provided for @bio3Secret.
  ///
  /// In en, this message translates to:
  /// **'She cries at nature documentaries. Every time. Still.'**
  String get bio3Secret;

  /// No description provided for @bio4Story.
  ///
  /// In en, this message translates to:
  /// **'Rei has studied astronomy, philosophy, three dead languages, and the complete works of seventeen poets. She lives alone — except for a black cat she insists is nameless. It is not nameless. She named it on the first night. She simply decided that revealing the name would destroy the mystique, and she has been maintaining that boundary for two years. She is an excellent Tic-Tac-Toe player because she plays the board the same way she reads the universe: quietly, completely, a move ahead.\n\nShe arrived at the game hall on a rain-dark night, introduced herself to no one, and asked only for a quiet board. She returns for the player who does not fill every silence, who notices the move she hid in plain sight, and who can surprise her without raising his voice. Before sleep she replays his last three moves beside her cat — whose name she still tells no one — turns them over like stones from a river, and dreams that the universe, politely and just once, let someone stay a little closer than the stars.'**
  String get bio4Story;

  /// No description provided for @bio4Tagline.
  ///
  /// In en, this message translates to:
  /// **'Stay a little longer. I don\'t share my evenings with just anyone.'**
  String get bio4Tagline;

  /// No description provided for @bio4Like1.
  ///
  /// In en, this message translates to:
  /// **'A clever move that surprises her'**
  String get bio4Like1;

  /// No description provided for @bio4Like2.
  ///
  /// In en, this message translates to:
  /// **'You noticing the move she hid'**
  String get bio4Like2;

  /// No description provided for @bio4Like3.
  ///
  /// In en, this message translates to:
  /// **'Winning her rare, quiet smile'**
  String get bio4Like3;

  /// No description provided for @bio4Like4.
  ///
  /// In en, this message translates to:
  /// **'An unhurried evening, just two'**
  String get bio4Like4;

  /// No description provided for @bio4Like5.
  ///
  /// In en, this message translates to:
  /// **'You staying after the game ends'**
  String get bio4Like5;

  /// No description provided for @bio4Like6.
  ///
  /// In en, this message translates to:
  /// **'One question she wants answered'**
  String get bio4Like6;

  /// No description provided for @bio4Dislike1.
  ///
  /// In en, this message translates to:
  /// **'Rushed games with no thought'**
  String get bio4Dislike1;

  /// No description provided for @bio4Dislike2.
  ///
  /// In en, this message translates to:
  /// **'Looking away when she looks at you'**
  String get bio4Dislike2;

  /// No description provided for @bio4Dislike3.
  ///
  /// In en, this message translates to:
  /// **'Small talk that wastes the evening'**
  String get bio4Dislike3;

  /// No description provided for @bio4Dislike4.
  ///
  /// In en, this message translates to:
  /// **'Losing to an inattentive player'**
  String get bio4Dislike4;

  /// No description provided for @bio4Birthday.
  ///
  /// In en, this message translates to:
  /// **'October 31st 🌙'**
  String get bio4Birthday;

  /// No description provided for @bio4StarSign.
  ///
  /// In en, this message translates to:
  /// **'Scorpio ♏'**
  String get bio4StarSign;

  /// No description provided for @bio4Hobbies.
  ///
  /// In en, this message translates to:
  /// **'Astronomy, philosophy, enjoying silence'**
  String get bio4Hobbies;

  /// No description provided for @bio4FaveFood.
  ///
  /// In en, this message translates to:
  /// **'Dark chocolate & black tea 🍫'**
  String get bio4FaveFood;

  /// No description provided for @bio4FaveGame.
  ///
  /// In en, this message translates to:
  /// **'The one she has already solved in her head'**
  String get bio4FaveGame;

  /// No description provided for @bio4Secret.
  ///
  /// In en, this message translates to:
  /// **'She HAS named the cat. She told no one. The cat knows.'**
  String get bio4Secret;

  /// No description provided for @mg1_memoryPeekHint.
  ///
  /// In en, this message translates to:
  /// **'Express memory! 👀 Memorise these 2 cards…'**
  String get mg1_memoryPeekHint;

  /// No description provided for @mg1_memoryStreakHint.
  ///
  /// In en, this message translates to:
  /// **'Tap cards to flip them — 🔥 x{streak} streak (+2 s per pair!)'**
  String mg1_memoryStreakHint(int streak);

  /// No description provided for @mg1_memoryHint.
  ///
  /// In en, this message translates to:
  /// **'Tap cards to flip them — match all {pairs} pairs!'**
  String mg1_memoryHint(int pairs);

  /// No description provided for @mg1_simonWrong.
  ///
  /// In en, this message translates to:
  /// **'Wrong! 💔'**
  String get mg1_simonWrong;

  /// No description provided for @mg1_simonReverseYourTurn.
  ///
  /// In en, this message translates to:
  /// **'Now tap in REVERSE! 🔄'**
  String get mg1_simonReverseYourTurn;

  /// No description provided for @mg1_simonReverseWatch.
  ///
  /// In en, this message translates to:
  /// **'Watch… then tap in REVERSE! 🔄'**
  String get mg1_simonReverseWatch;

  /// No description provided for @mg1_simonWatchCarefully.
  ///
  /// In en, this message translates to:
  /// **'Watch carefully…'**
  String get mg1_simonWatchCarefully;

  /// No description provided for @mg1_simonYourTurn.
  ///
  /// In en, this message translates to:
  /// **'Now your turn!'**
  String get mg1_simonYourTurn;

  /// No description provided for @mg1_simonGetReady.
  ///
  /// In en, this message translates to:
  /// **'Get ready…'**
  String get mg1_simonGetReady;

  /// No description provided for @mg1_simonRoundInfo.
  ///
  /// In en, this message translates to:
  /// **'Round {round} of {total}  •  sequence length: {length}'**
  String mg1_simonRoundInfo(int round, int total, int length);

  /// No description provided for @mg1_simonHintEasyOne.
  ///
  /// In en, this message translates to:
  /// **'Watch the sequence, then repeat it. 1 retry left — no farming, replays don\'t grow the sequence.'**
  String get mg1_simonHintEasyOne;

  /// No description provided for @mg1_simonHintEasyOther.
  ///
  /// In en, this message translates to:
  /// **'Watch the sequence, then repeat it. {count} retries left — no farming, replays don\'t grow the sequence.'**
  String mg1_simonHintEasyOther(int count);

  /// No description provided for @mg1_simonHintHard.
  ///
  /// In en, this message translates to:
  /// **'Watch the sequence, then repeat it. From round 5 some rounds are reversed — the banner tells you!'**
  String get mg1_simonHintHard;

  /// No description provided for @mg1_simonHintNormal.
  ///
  /// In en, this message translates to:
  /// **'Watch the sequence, then repeat it in the same order.'**
  String get mg1_simonHintNormal;

  /// No description provided for @mg1_heartCatchHint.
  ///
  /// In en, this message translates to:
  /// **'Tap the falling hearts! Catch {target} in {seconds}s.'**
  String mg1_heartCatchHint(int target, int seconds);

  /// No description provided for @mg1_tapRushHint.
  ///
  /// In en, this message translates to:
  /// **'Tap circles before they fade! Miss {maxMisses} = game over.'**
  String mg1_tapRushHint(int maxMisses);

  /// No description provided for @mg1_patternMemoriseHint.
  ///
  /// In en, this message translates to:
  /// **'Memorise the pattern… ⏱ {seconds}s'**
  String mg1_patternMemoriseHint(String seconds);

  /// No description provided for @mg1_patternRecreate.
  ///
  /// In en, this message translates to:
  /// **'Recreate it!'**
  String get mg1_patternRecreate;

  /// No description provided for @mg1_patternCorrect.
  ///
  /// In en, this message translates to:
  /// **'✨ {percent}% correct!'**
  String mg1_patternCorrect(int percent);

  /// No description provided for @mg1_patternTryAgain.
  ///
  /// In en, this message translates to:
  /// **'💔 {percent}% — try again'**
  String mg1_patternTryAgain(int percent);

  /// No description provided for @mg1_patternScoreboard.
  ///
  /// In en, this message translates to:
  /// **'Rounds {roundsWon}/{roundsNeeded} • Misses {fails}/{maxFails} • need ≥{percent}%'**
  String mg1_patternScoreboard(
    int roundsWon,
    int roundsNeeded,
    int fails,
    int maxFails,
    int percent,
  );

  /// No description provided for @mg1_patternSubmit.
  ///
  /// In en, this message translates to:
  /// **'Submit'**
  String get mg1_patternSubmit;

  /// No description provided for @mg1_patternHint.
  ///
  /// In en, this message translates to:
  /// **'Win {roundsNeeded} rounds with ≥{percent}% accuracy • {maxMisses} misses = lose.'**
  String mg1_patternHint(int roundsNeeded, int percent, int maxMisses);

  /// No description provided for @mg1_wordCorrect.
  ///
  /// In en, this message translates to:
  /// **'✨ Correct!'**
  String get mg1_wordCorrect;

  /// No description provided for @mg1_wordCorrectStreak.
  ///
  /// In en, this message translates to:
  /// **'✨ Correct! 🔥 x{streak}'**
  String mg1_wordCorrectStreak(int streak);

  /// No description provided for @mg1_wordWrong.
  ///
  /// In en, this message translates to:
  /// **'💔 Nope — {word}'**
  String mg1_wordWrong(String word);

  /// No description provided for @mg1_wordUndo.
  ///
  /// In en, this message translates to:
  /// **'Undo'**
  String get mg1_wordUndo;

  /// No description provided for @mg1_wordProgress.
  ///
  /// In en, this message translates to:
  /// **'Spell {letters} letters ({placed}/{letters} placed)  •  {wordsWon}/{winTarget} words'**
  String mg1_wordProgress(int letters, int placed, int wordsWon, int winTarget);

  /// No description provided for @mg1_balloonNext.
  ///
  /// In en, this message translates to:
  /// **'Next: {target}'**
  String mg1_balloonNext(int target);

  /// No description provided for @mg1_balloonNextStreak.
  ///
  /// In en, this message translates to:
  /// **'Next: {target} 🔥x{streak}'**
  String mg1_balloonNextStreak(int target, int streak);

  /// No description provided for @mg1_balloonHint.
  ///
  /// In en, this message translates to:
  /// **'Tap balloons 1 → {total} in order  •  {maxMisses} mistakes = lose'**
  String mg1_balloonHint(int total, int maxMisses);

  /// No description provided for @mg1_balloonHintGold.
  ///
  /// In en, this message translates to:
  /// **'Tap balloons 1 → {total} in order  •  {maxMisses} mistakes = lose  •  ⭐ gold out of order = +1 life'**
  String mg1_balloonHintGold(int total, int maxMisses);

  /// No description provided for @mg2_colorRememberOrder.
  ///
  /// In en, this message translates to:
  /// **'Remember the order! ({count} colors)'**
  String mg2_colorRememberOrder(int count);

  /// No description provided for @mg2_colorReproduceSequence.
  ///
  /// In en, this message translates to:
  /// **'Reproduce the sequence!'**
  String get mg2_colorReproduceSequence;

  /// No description provided for @mg2_colorWrongItWas.
  ///
  /// In en, this message translates to:
  /// **'Wrong! It was {color}'**
  String mg2_colorWrongItWas(String color);

  /// No description provided for @mg2_colorIceBlue.
  ///
  /// In en, this message translates to:
  /// **'Ice Blue'**
  String get mg2_colorIceBlue;

  /// No description provided for @mg2_colorPink.
  ///
  /// In en, this message translates to:
  /// **'Pink'**
  String get mg2_colorPink;

  /// No description provided for @mg2_colorGold.
  ///
  /// In en, this message translates to:
  /// **'Gold'**
  String get mg2_colorGold;

  /// No description provided for @mg2_colorMint.
  ///
  /// In en, this message translates to:
  /// **'Mint'**
  String get mg2_colorMint;

  /// No description provided for @mg2_colorPurple.
  ///
  /// In en, this message translates to:
  /// **'Purple'**
  String get mg2_colorPurple;

  /// No description provided for @mg2_colorOrange.
  ///
  /// In en, this message translates to:
  /// **'Orange'**
  String get mg2_colorOrange;

  /// No description provided for @mg2_mathGetCorrectToWin.
  ///
  /// In en, this message translates to:
  /// **'Get {need}/{total} correct to win'**
  String mg2_mathGetCorrectToWin(int need, int total);

  /// No description provided for @mg2_emojiRemember.
  ///
  /// In en, this message translates to:
  /// **'Remember these emojis!'**
  String get mg2_emojiRemember;

  /// No description provided for @mg2_emojiWasInSequence.
  ///
  /// In en, this message translates to:
  /// **'Was this in the sequence?'**
  String get mg2_emojiWasInSequence;

  /// No description provided for @mg2_emojiYes.
  ///
  /// In en, this message translates to:
  /// **'Yes!'**
  String get mg2_emojiYes;

  /// No description provided for @mg2_emojiNo.
  ///
  /// In en, this message translates to:
  /// **'No'**
  String get mg2_emojiNo;

  /// No description provided for @mg2_emojiRoundWin.
  ///
  /// In en, this message translates to:
  /// **'{correct}/{total} — Round win!'**
  String mg2_emojiRoundWin(int correct, int total);

  /// No description provided for @mg2_emojiRoundMissed.
  ///
  /// In en, this message translates to:
  /// **'{correct}/{total} — Missed it!'**
  String mg2_emojiRoundMissed(int correct, int total);

  /// No description provided for @mg2_emojiWinHint.
  ///
  /// In en, this message translates to:
  /// **'Win {rounds} rounds  •  Need {need}/{total} per round'**
  String mg2_emojiWinHint(int rounds, int need, int total);

  /// No description provided for @mg2_drawTraced.
  ///
  /// In en, this message translates to:
  /// **'{done} / {total}  traced'**
  String mg2_drawTraced(int done, int total);

  /// No description provided for @mg2_drawTapDot.
  ///
  /// In en, this message translates to:
  /// **'Tap dot  {dot}  to trace the heart!'**
  String mg2_drawTapDot(int dot);

  /// No description provided for @mg2_drawPerfectTrace.
  ///
  /// In en, this message translates to:
  /// **'Perfect trace!'**
  String get mg2_drawPerfectTrace;

  /// No description provided for @mg2_puzzleSolved.
  ///
  /// In en, this message translates to:
  /// **'Solved!'**
  String get mg2_puzzleSolved;

  /// No description provided for @mg2_puzzleSlideHint.
  ///
  /// In en, this message translates to:
  /// **'Slide tiles to order them 1 → 8'**
  String get mg2_puzzleSlideHint;

  /// No description provided for @mg2_puzzleMoves.
  ///
  /// In en, this message translates to:
  /// **'Moves: {count} / {total}'**
  String mg2_puzzleMoves(int count, int total);

  /// No description provided for @mg2_puzzleUndo.
  ///
  /// In en, this message translates to:
  /// **'Undo'**
  String get mg2_puzzleUndo;

  /// No description provided for @mg2_puzzleTapHint.
  ///
  /// In en, this message translates to:
  /// **'Tap tiles next to the gap to slide them'**
  String get mg2_puzzleTapHint;

  /// No description provided for @mg2_spotFound.
  ///
  /// In en, this message translates to:
  /// **'{found} / {total}  found'**
  String mg2_spotFound(int found, int total);

  /// No description provided for @mg2_spotOriginal.
  ///
  /// In en, this message translates to:
  /// **'Original'**
  String get mg2_spotOriginal;

  /// No description provided for @mg2_spotFindDiffs.
  ///
  /// In en, this message translates to:
  /// **'Find the differences →'**
  String get mg2_spotFindDiffs;

  /// No description provided for @mg2_spotTapHint.
  ///
  /// In en, this message translates to:
  /// **'Tap the cells on the right that look different!'**
  String get mg2_spotTapHint;

  /// No description provided for @mg3_perfect.
  ///
  /// In en, this message translates to:
  /// **'Perfect!'**
  String get mg3_perfect;

  /// No description provided for @mg3_good.
  ///
  /// In en, this message translates to:
  /// **'Good!'**
  String get mg3_good;

  /// No description provided for @mg3_miss.
  ///
  /// In en, this message translates to:
  /// **'Miss!'**
  String get mg3_miss;

  /// No description provided for @mg3_tooEarly.
  ///
  /// In en, this message translates to:
  /// **'Too early!'**
  String get mg3_tooEarly;

  /// No description provided for @mg3_tooLate.
  ///
  /// In en, this message translates to:
  /// **'Too late!'**
  String get mg3_tooLate;

  /// No description provided for @mg3_rhythmTapInstruction.
  ///
  /// In en, this message translates to:
  /// **'Tap when the ring hits the white zone!'**
  String get mg3_rhythmTapInstruction;

  /// No description provided for @mg3_secondsCount.
  ///
  /// In en, this message translates to:
  /// **'{count}s'**
  String mg3_secondsCount(int count);

  /// No description provided for @mg3_correct.
  ///
  /// In en, this message translates to:
  /// **'Correct!'**
  String get mg3_correct;

  /// No description provided for @mg3_itWasEmoji.
  ///
  /// In en, this message translates to:
  /// **'It was {emoji}'**
  String mg3_itWasEmoji(String emoji);

  /// No description provided for @mg3_shadowFinalRound.
  ///
  /// In en, this message translates to:
  /// **'Final round! Which emoji is hiding in the shadow?'**
  String get mg3_shadowFinalRound;

  /// No description provided for @mg3_shadowWhichEmoji.
  ///
  /// In en, this message translates to:
  /// **'Which emoji is hiding in the shadow?'**
  String get mg3_shadowWhichEmoji;

  /// No description provided for @mg3_notAMatchTryAgain.
  ///
  /// In en, this message translates to:
  /// **'Not a match — try again!'**
  String get mg3_notAMatchTryAgain;

  /// No description provided for @mg3_nowTapMatchingHeart.
  ///
  /// In en, this message translates to:
  /// **'Now tap the matching heart!'**
  String get mg3_nowTapMatchingHeart;

  /// No description provided for @mg3_tapHeartToStartConnecting.
  ///
  /// In en, this message translates to:
  /// **'Tap a heart to start connecting'**
  String get mg3_tapHeartToStartConnecting;

  /// No description provided for @mg3_colorPink.
  ///
  /// In en, this message translates to:
  /// **'Pink'**
  String get mg3_colorPink;

  /// No description provided for @mg3_colorBlue.
  ///
  /// In en, this message translates to:
  /// **'Blue'**
  String get mg3_colorBlue;

  /// No description provided for @mg3_colorYellow.
  ///
  /// In en, this message translates to:
  /// **'Yellow'**
  String get mg3_colorYellow;

  /// No description provided for @mg3_correctOfTotal.
  ///
  /// In en, this message translates to:
  /// **'{correct} / {total} correct'**
  String mg3_correctOfTotal(int correct, int total);

  /// No description provided for @mg3_paintEachZoneInstruction.
  ///
  /// In en, this message translates to:
  /// **'Paint each zone! 1️⃣ pink · 2️⃣ blue · 3️⃣ yellow'**
  String get mg3_paintEachZoneInstruction;

  /// No description provided for @mg3_tapToPaint.
  ///
  /// In en, this message translates to:
  /// **'Tap to paint'**
  String get mg3_tapToPaint;

  /// No description provided for @mg3_tapStarFirst.
  ///
  /// In en, this message translates to:
  /// **'Tap ⭐ #{n} first!'**
  String mg3_tapStarFirst(int n);

  /// No description provided for @mg3_tapStarNext.
  ///
  /// In en, this message translates to:
  /// **'Tap star #{n} next!'**
  String mg3_tapStarNext(int n);

  /// No description provided for @mg3_complete.
  ///
  /// In en, this message translates to:
  /// **'Complete!'**
  String get mg3_complete;

  /// No description provided for @mg3_target.
  ///
  /// In en, this message translates to:
  /// **'Target:'**
  String get mg3_target;

  /// No description provided for @mg3_nowTapAnotherTileToSwap.
  ///
  /// In en, this message translates to:
  /// **'Now tap another tile to swap!'**
  String get mg3_nowTapAnotherTileToSwap;

  /// No description provided for @mg3_tapTileToSelectIt.
  ///
  /// In en, this message translates to:
  /// **'Tap a tile to select it'**
  String get mg3_tapTileToSelectIt;

  /// No description provided for @mg4_you.
  ///
  /// In en, this message translates to:
  /// **'You'**
  String get mg4_you;

  /// No description provided for @mg4_getReady.
  ///
  /// In en, this message translates to:
  /// **'Get ready...'**
  String get mg4_getReady;

  /// No description provided for @mg4_waitForIt.
  ///
  /// In en, this message translates to:
  /// **'Wait for it... 👀'**
  String get mg4_waitForIt;

  /// No description provided for @mg4_tapNow.
  ///
  /// In en, this message translates to:
  /// **'TAP NOW! ⚡'**
  String get mg4_tapNow;

  /// No description provided for @mg4_tooEarlyRound.
  ///
  /// In en, this message translates to:
  /// **'Too early! 😤 Round to waifu'**
  String get mg4_tooEarlyRound;

  /// No description provided for @mg4_youWinRound.
  ///
  /// In en, this message translates to:
  /// **'You win! 🎉'**
  String get mg4_youWinRound;

  /// No description provided for @mg4_nameWins.
  ///
  /// In en, this message translates to:
  /// **'{name} wins! 😏'**
  String mg4_nameWins(String name);

  /// No description provided for @mg4_reactionBoth.
  ///
  /// In en, this message translates to:
  /// **'You {playerMs}ms · {name} {waifuMs}ms'**
  String mg4_reactionBoth(int playerMs, String name, int waifuMs);

  /// No description provided for @mg4_reactionWaifuNotTapped.
  ///
  /// In en, this message translates to:
  /// **'{name} {waifuMs}ms · you hadn\'t tapped yet'**
  String mg4_reactionWaifuNotTapped(String name, int waifuMs);

  /// No description provided for @mg4_reactionWaifuTooEarly.
  ///
  /// In en, this message translates to:
  /// **'{name} {waifuMs}ms · too early!'**
  String mg4_reactionWaifuTooEarly(String name, int waifuMs);

  /// No description provided for @mg4_reactionInstruction.
  ///
  /// In en, this message translates to:
  /// **'Tap when you see ⚡ TAP NOW!'**
  String get mg4_reactionInstruction;

  /// No description provided for @mg4_cardScore.
  ///
  /// In en, this message translates to:
  /// **'({playerValue} vs {waifuValue})'**
  String mg4_cardScore(int playerValue, int waifuValue);

  /// No description provided for @mg4_cardWaifuWins.
  ///
  /// In en, this message translates to:
  /// **'{name} wins! 😏 ({waifuValue} vs {playerValue})'**
  String mg4_cardWaifuWins(String name, int waifuValue, int playerValue);

  /// No description provided for @mg4_cardValue.
  ///
  /// In en, this message translates to:
  /// **'(value: {value})'**
  String mg4_cardValue(int value);

  /// No description provided for @mg4_isChoosing.
  ///
  /// In en, this message translates to:
  /// **'{name} is choosing... 🤔'**
  String mg4_isChoosing(String name);

  /// No description provided for @mg4_pickYourCard.
  ///
  /// In en, this message translates to:
  /// **'Pick your card!'**
  String get mg4_pickYourCard;

  /// No description provided for @mg4_youChose.
  ///
  /// In en, this message translates to:
  /// **'You chose:'**
  String get mg4_youChose;

  /// No description provided for @mg4_cellsLeftClaimMore.
  ///
  /// In en, this message translates to:
  /// **'{count} cells left · claim more than {name}!'**
  String mg4_cellsLeftClaimMore(int count, String name);

  /// No description provided for @mg4_numberYouGotIt.
  ///
  /// In en, this message translates to:
  /// **'You got it! 🎉 {ms}ms'**
  String mg4_numberYouGotIt(int ms);

  /// No description provided for @mg4_numberWaifuFaster.
  ///
  /// In en, this message translates to:
  /// **'{name} was faster! 😤 {ms}ms'**
  String mg4_numberWaifuFaster(String name, int ms);

  /// No description provided for @mg4_tapTarget.
  ///
  /// In en, this message translates to:
  /// **'Tap: {target}'**
  String mg4_tapTarget(int target);

  /// No description provided for @mg4_findTapTarget.
  ///
  /// In en, this message translates to:
  /// **'Find & tap the target number first!'**
  String get mg4_findTapTarget;

  /// No description provided for @mg4_tapHeartsBeforeName.
  ///
  /// In en, this message translates to:
  /// **'Tap hearts before {name} does!'**
  String mg4_tapHeartsBeforeName(String name);

  /// No description provided for @mg4_tapTileNext.
  ///
  /// In en, this message translates to:
  /// **'Tap tile #{n} next!'**
  String mg4_tapTileNext(int n);

  /// No description provided for @mg4_done.
  ///
  /// In en, this message translates to:
  /// **'🎉 Done!'**
  String get mg4_done;

  /// No description provided for @mg4_finishBeforeName.
  ///
  /// In en, this message translates to:
  /// **'Finish before {name} does!'**
  String mg4_finishBeforeName(String name);

  /// No description provided for @mg4_tapTileFirst.
  ///
  /// In en, this message translates to:
  /// **'Tap #{n} first!'**
  String mg4_tapTileFirst(int n);

  /// No description provided for @mg4_nextTile.
  ///
  /// In en, this message translates to:
  /// **'Next: #{n}'**
  String mg4_nextTile(int n);

  /// No description provided for @mg4_bubbleInstruction.
  ///
  /// In en, this message translates to:
  /// **'Pop the bubbles in order 1 → {count}!'**
  String mg4_bubbleInstruction(int count);

  /// No description provided for @profile_bondAndStats.
  ///
  /// In en, this message translates to:
  /// **'Bond & Stats'**
  String get profile_bondAndStats;

  /// No description provided for @profile_winRate.
  ///
  /// In en, this message translates to:
  /// **'Win Rate'**
  String get profile_winRate;

  /// No description provided for @profile_totalGames.
  ///
  /// In en, this message translates to:
  /// **'Total Games'**
  String get profile_totalGames;

  /// No description provided for @profile_galleryHint.
  ///
  /// In en, this message translates to:
  /// **'Win games and visit the Store to collect {name}\'s images.'**
  String profile_galleryHint(String name);

  /// No description provided for @profile_personalityShy.
  ///
  /// In en, this message translates to:
  /// **'Shy & Sweet'**
  String get profile_personalityShy;

  /// No description provided for @profile_personalityTsundere.
  ///
  /// In en, this message translates to:
  /// **'Tsundere'**
  String get profile_personalityTsundere;

  /// No description provided for @profile_personalityFlirty.
  ///
  /// In en, this message translates to:
  /// **'Flirty'**
  String get profile_personalityFlirty;

  /// No description provided for @profile_personalityCheerful.
  ///
  /// In en, this message translates to:
  /// **'Cheerful'**
  String get profile_personalityCheerful;

  /// No description provided for @profile_personalityMysterious.
  ///
  /// In en, this message translates to:
  /// **'Mysterious'**
  String get profile_personalityMysterious;

  /// No description provided for @levelmapFreePlay.
  ///
  /// In en, this message translates to:
  /// **'Free Play'**
  String get levelmapFreePlay;

  /// No description provided for @selectNext.
  ///
  /// In en, this message translates to:
  /// **'Next ♡'**
  String get selectNext;

  /// No description provided for @selectNextDuoVs1.
  ///
  /// In en, this message translates to:
  /// **'Next ♡  (2 vs 1)'**
  String get selectNextDuoVs1;

  /// No description provided for @selectNextPickRival.
  ///
  /// In en, this message translates to:
  /// **'Next ♡  (pick rival)'**
  String get selectNextPickRival;

  /// No description provided for @selectLevelWins.
  ///
  /// In en, this message translates to:
  /// **'Lv.{level}  •  {wins} wins'**
  String selectLevelWins(int level, int wins);

  /// No description provided for @selectPersonalityShy.
  ///
  /// In en, this message translates to:
  /// **'🌸 Shy and sweet'**
  String get selectPersonalityShy;

  /// No description provided for @selectPersonalityTsundere.
  ///
  /// In en, this message translates to:
  /// **'❄️ Tsundere'**
  String get selectPersonalityTsundere;

  /// No description provided for @selectPersonalityFlirty.
  ///
  /// In en, this message translates to:
  /// **'🌺 Flirty'**
  String get selectPersonalityFlirty;

  /// No description provided for @selectPersonalityCheerful.
  ///
  /// In en, this message translates to:
  /// **'🌿 Cheerful'**
  String get selectPersonalityCheerful;

  /// No description provided for @selectPersonalityMysterious.
  ///
  /// In en, this message translates to:
  /// **'🌙 Mysterious'**
  String get selectPersonalityMysterious;

  /// No description provided for @configTwoVsOne.
  ///
  /// In en, this message translates to:
  /// **'2 vs 1 ♡'**
  String get configTwoVsOne;

  /// No description provided for @configVsYou.
  ///
  /// In en, this message translates to:
  /// **'vs you ♡'**
  String get configVsYou;

  /// No description provided for @configPlay.
  ///
  /// In en, this message translates to:
  /// **'Play!  ♡'**
  String get configPlay;

  /// No description provided for @configDifficultyEasyName.
  ///
  /// In en, this message translates to:
  /// **'Kawaii Easy'**
  String get configDifficultyEasyName;

  /// No description provided for @configDifficultyNormalName.
  ///
  /// In en, this message translates to:
  /// **'Normal'**
  String get configDifficultyNormalName;

  /// No description provided for @configDifficultyHardName.
  ///
  /// In en, this message translates to:
  /// **'Tsundere Hard'**
  String get configDifficultyHardName;

  /// No description provided for @configDifficultyEasyDesc.
  ///
  /// In en, this message translates to:
  /// **'Relaxed and fun'**
  String get configDifficultyEasyDesc;

  /// No description provided for @configDifficultyNormalDesc.
  ///
  /// In en, this message translates to:
  /// **'A balanced challenge'**
  String get configDifficultyNormalDesc;

  /// No description provided for @configDifficultyHardDesc.
  ///
  /// In en, this message translates to:
  /// **'No mercy — dare you?'**
  String get configDifficultyHardDesc;

  /// No description provided for @freeMemoryMatch.
  ///
  /// In en, this message translates to:
  /// **'Memory Match'**
  String get freeMemoryMatch;

  /// No description provided for @freeSimonSays.
  ///
  /// In en, this message translates to:
  /// **'Simon Says'**
  String get freeSimonSays;

  /// No description provided for @freeHeartCatch.
  ///
  /// In en, this message translates to:
  /// **'Heart Catch'**
  String get freeHeartCatch;

  /// No description provided for @freeTapRush.
  ///
  /// In en, this message translates to:
  /// **'Tap Rush'**
  String get freeTapRush;

  /// No description provided for @freePatternMirror.
  ///
  /// In en, this message translates to:
  /// **'Pattern Mirror'**
  String get freePatternMirror;

  /// No description provided for @freeWordScramble.
  ///
  /// In en, this message translates to:
  /// **'Word Scramble'**
  String get freeWordScramble;

  /// No description provided for @freeBalloonPop.
  ///
  /// In en, this message translates to:
  /// **'Balloon Pop'**
  String get freeBalloonPop;

  /// No description provided for @freeColorChain.
  ///
  /// In en, this message translates to:
  /// **'Color Chain'**
  String get freeColorChain;

  /// No description provided for @freeMathSprint.
  ///
  /// In en, this message translates to:
  /// **'Math Sprint'**
  String get freeMathSprint;

  /// No description provided for @freeEmojiSequence.
  ///
  /// In en, this message translates to:
  /// **'Emoji Sequence'**
  String get freeEmojiSequence;

  /// No description provided for @game_youLabel.
  ///
  /// In en, this message translates to:
  /// **'You'**
  String get game_youLabel;

  /// No description provided for @game_powerUsed.
  ///
  /// In en, this message translates to:
  /// **'Used'**
  String get game_powerUsed;

  /// No description provided for @game_powerPeek.
  ///
  /// In en, this message translates to:
  /// **'Peek ✨'**
  String get game_powerPeek;

  /// No description provided for @game_powerFreeze.
  ///
  /// In en, this message translates to:
  /// **'Freeze ❄️'**
  String get game_powerFreeze;

  /// No description provided for @game_powerSwap.
  ///
  /// In en, this message translates to:
  /// **'Swap ♻️'**
  String get game_powerSwap;

  /// No description provided for @game_powerDouble.
  ///
  /// In en, this message translates to:
  /// **'Double ♡♡'**
  String get game_powerDouble;

  /// No description provided for @game_powerOracle.
  ///
  /// In en, this message translates to:
  /// **'Oracle 🔮'**
  String get game_powerOracle;

  /// No description provided for @game_powerDefault.
  ///
  /// In en, this message translates to:
  /// **'Power ✨'**
  String get game_powerDefault;

  /// No description provided for @game_secondsSuffix.
  ///
  /// In en, this message translates to:
  /// **' s'**
  String get game_secondsSuffix;

  /// No description provided for @result_shareWinText.
  ///
  /// In en, this message translates to:
  /// **'I just beat {name} {emoji} in My Waifu Playground! ♡'**
  String result_shareWinText(String name, String emoji);

  /// No description provided for @result_sharePlayText.
  ///
  /// In en, this message translates to:
  /// **'Playing My Waifu Playground with {name} {emoji}! ♡'**
  String result_sharePlayText(String name, String emoji);

  /// No description provided for @result_fallbackWin.
  ///
  /// In en, this message translates to:
  /// **'{emoji} You\'re incredible! I\'ll get you next time... ♡'**
  String result_fallbackWin(String emoji);

  /// No description provided for @result_fallbackDraw.
  ///
  /// In en, this message translates to:
  /// **'{emoji} A draw! We\'re perfectly matched~ ♡'**
  String result_fallbackDraw(String emoji);

  /// No description provided for @result_fallbackLose.
  ///
  /// In en, this message translates to:
  /// **'{emoji} Better luck next time! I\'ll be waiting ♡'**
  String result_fallbackLose(String emoji);

  /// No description provided for @gift_shareUnlocked.
  ///
  /// In en, this message translates to:
  /// **'I just unlocked {name}\'s image in My Waifu Playground! {emoji}'**
  String gift_shareUnlocked(String name, String emoji);

  /// No description provided for @gift_openBoxSemantics.
  ///
  /// In en, this message translates to:
  /// **'Open gift box'**
  String get gift_openBoxSemantics;

  /// No description provided for @store_allFilter.
  ///
  /// In en, this message translates to:
  /// **'All'**
  String get store_allFilter;

  /// No description provided for @store_shareText.
  ///
  /// In en, this message translates to:
  /// **'✨ My Waifus Gallery'**
  String get store_shareText;

  /// No description provided for @store_permissionDeniedBody.
  ///
  /// In en, this message translates to:
  /// **'Gallery access was denied. To save images, please go to:\n\nSettings → Apps → My Waifus TTT → Permissions → Photos / Media\n\nand allow access.'**
  String get store_permissionDeniedBody;

  /// No description provided for @store_ownedBadge.
  ///
  /// In en, this message translates to:
  /// **'♡ Owned'**
  String get store_ownedBadge;

  /// No description provided for @store_freeLabel.
  ///
  /// In en, this message translates to:
  /// **'Free'**
  String get store_freeLabel;

  /// No description provided for @waifus_personalityShy.
  ///
  /// In en, this message translates to:
  /// **'Shy'**
  String get waifus_personalityShy;

  /// No description provided for @waifus_personalityTsundere.
  ///
  /// In en, this message translates to:
  /// **'Tsundere'**
  String get waifus_personalityTsundere;

  /// No description provided for @waifus_personalityFlirty.
  ///
  /// In en, this message translates to:
  /// **'Flirty'**
  String get waifus_personalityFlirty;

  /// No description provided for @waifus_personalityCheerful.
  ///
  /// In en, this message translates to:
  /// **'Cheerful'**
  String get waifus_personalityCheerful;

  /// No description provided for @waifus_personalityMysterious.
  ///
  /// In en, this message translates to:
  /// **'Mysterious'**
  String get waifus_personalityMysterious;

  /// No description provided for @waifus_profile.
  ///
  /// In en, this message translates to:
  /// **'Profile'**
  String get waifus_profile;

  /// No description provided for @history_win.
  ///
  /// In en, this message translates to:
  /// **'Win'**
  String get history_win;

  /// No description provided for @history_loss.
  ///
  /// In en, this message translates to:
  /// **'Loss'**
  String get history_loss;

  /// No description provided for @history_minutesAgo.
  ///
  /// In en, this message translates to:
  /// **'{count} min ago'**
  String history_minutesAgo(int count);

  /// No description provided for @history_hoursAgo.
  ///
  /// In en, this message translates to:
  /// **'{count} h ago'**
  String history_hoursAgo(int count);

  /// No description provided for @history_daysAgo.
  ///
  /// In en, this message translates to:
  /// **'{count} days ago'**
  String history_daysAgo(int count);

  /// No description provided for @history_yesterday.
  ///
  /// In en, this message translates to:
  /// **'Yesterday'**
  String get history_yesterday;

  /// No description provided for @shell_typeDrawTrace.
  ///
  /// In en, this message translates to:
  /// **'Draw Trace'**
  String get shell_typeDrawTrace;

  /// No description provided for @shell_typePuzzleSlide.
  ///
  /// In en, this message translates to:
  /// **'Puzzle Slide'**
  String get shell_typePuzzleSlide;

  /// No description provided for @shell_typeSpotDiff.
  ///
  /// In en, this message translates to:
  /// **'Spot the Diff'**
  String get shell_typeSpotDiff;

  /// No description provided for @shell_typeRhythmTap.
  ///
  /// In en, this message translates to:
  /// **'Rhythm Tap'**
  String get shell_typeRhythmTap;

  /// No description provided for @shell_typeShadowMatch.
  ///
  /// In en, this message translates to:
  /// **'Shadow Match'**
  String get shell_typeShadowMatch;

  /// No description provided for @shell_typeHeartConnect.
  ///
  /// In en, this message translates to:
  /// **'Heart Connect'**
  String get shell_typeHeartConnect;

  /// No description provided for @shell_typeColorPaint.
  ///
  /// In en, this message translates to:
  /// **'Color Paint'**
  String get shell_typeColorPaint;

  /// No description provided for @shell_typeStarTrace.
  ///
  /// In en, this message translates to:
  /// **'Star Trace'**
  String get shell_typeStarTrace;

  /// No description provided for @shell_typeWaifuPuzzle.
  ///
  /// In en, this message translates to:
  /// **'Waifu Puzzle'**
  String get shell_typeWaifuPuzzle;

  /// No description provided for @shell_typeBubbleFloat.
  ///
  /// In en, this message translates to:
  /// **'Bubble Float'**
  String get shell_typeBubbleFloat;

  /// No description provided for @shell_typeReactionDuel.
  ///
  /// In en, this message translates to:
  /// **'Reaction Duel'**
  String get shell_typeReactionDuel;

  /// No description provided for @shell_typeColorTerritory.
  ///
  /// In en, this message translates to:
  /// **'Color Territory'**
  String get shell_typeColorTerritory;

  /// No description provided for @shell_typeCardBattle.
  ///
  /// In en, this message translates to:
  /// **'Card Battle'**
  String get shell_typeCardBattle;

  /// No description provided for @shell_typeNumberDuel.
  ///
  /// In en, this message translates to:
  /// **'Number Duel'**
  String get shell_typeNumberDuel;

  /// No description provided for @shell_typeWhackBattle.
  ///
  /// In en, this message translates to:
  /// **'Whack Battle'**
  String get shell_typeWhackBattle;

  /// No description provided for @shell_typeTileRace.
  ///
  /// In en, this message translates to:
  /// **'Tile Race'**
  String get shell_typeTileRace;

  /// No description provided for @lvlTitle1.
  ///
  /// In en, this message translates to:
  /// **'Draw Her Heart ✏️'**
  String get lvlTitle1;

  /// No description provided for @lvlTitle2.
  ///
  /// In en, this message translates to:
  /// **'Memory Petals 🃏'**
  String get lvlTitle2;

  /// No description provided for @lvlTitle3.
  ///
  /// In en, this message translates to:
  /// **'Star Gazing ⭐'**
  String get lvlTitle3;

  /// No description provided for @lvlTitle4.
  ///
  /// In en, this message translates to:
  /// **'Cherry Rain ♥'**
  String get lvlTitle4;

  /// No description provided for @lvlTitle5.
  ///
  /// In en, this message translates to:
  /// **'Spot the Difference 🔍'**
  String get lvlTitle5;

  /// No description provided for @lvlTitle6.
  ///
  /// In en, this message translates to:
  /// **'Rainbow Blossoms 🎨'**
  String get lvlTitle6;

  /// No description provided for @lvlTitle7.
  ///
  /// In en, this message translates to:
  /// **'Bubble Garden 🫧'**
  String get lvlTitle7;

  /// No description provided for @lvlTitle8.
  ///
  /// In en, this message translates to:
  /// **'Petal Storm ⚡'**
  String get lvlTitle8;

  /// No description provided for @lvlTitle9.
  ///
  /// In en, this message translates to:
  /// **'Waifu Mosaic 🖼️'**
  String get lvlTitle9;

  /// No description provided for @lvlTitle10.
  ///
  /// In en, this message translates to:
  /// **'Follow Her Beat 🎵'**
  String get lvlTitle10;

  /// No description provided for @lvlTitle11.
  ///
  /// In en, this message translates to:
  /// **'Faster Than Sakura ⚤️'**
  String get lvlTitle11;

  /// No description provided for @lvlTitle12.
  ///
  /// In en, this message translates to:
  /// **'Petal Territory 🗺️'**
  String get lvlTitle12;

  /// No description provided for @lvlTitle13.
  ///
  /// In en, this message translates to:
  /// **'Bloom Battle 🃏'**
  String get lvlTitle13;

  /// No description provided for @lvlTitle14.
  ///
  /// In en, this message translates to:
  /// **'Petal Count 🔢'**
  String get lvlTitle14;

  /// No description provided for @lvlTitle15.
  ///
  /// In en, this message translates to:
  /// **'Whack-a-Blossom 🐹'**
  String get lvlTitle15;

  /// No description provided for @lvlTitle16.
  ///
  /// In en, this message translates to:
  /// **'Blossom Race 🏁'**
  String get lvlTitle16;

  /// No description provided for @lvlTitle17.
  ///
  /// In en, this message translates to:
  /// **'Cherry Beat 🥁'**
  String get lvlTitle17;

  /// No description provided for @lvlTitle18.
  ///
  /// In en, this message translates to:
  /// **'Petal Mirror 🔮'**
  String get lvlTitle18;

  /// No description provided for @lvlTitle19.
  ///
  /// In en, this message translates to:
  /// **'Flower Words 🔤'**
  String get lvlTitle19;

  /// No description provided for @lvlTitle20.
  ///
  /// In en, this message translates to:
  /// **'Blossom Math 🔢'**
  String get lvlTitle20;

  /// No description provided for @lvlTitle21.
  ///
  /// In en, this message translates to:
  /// **'Ice Puzzle 🧩'**
  String get lvlTitle21;

  /// No description provided for @lvlTitle22.
  ///
  /// In en, this message translates to:
  /// **'Frozen Words 🔤'**
  String get lvlTitle22;

  /// No description provided for @lvlTitle23.
  ///
  /// In en, this message translates to:
  /// **'Shadow Silhouette 🌑'**
  String get lvlTitle23;

  /// No description provided for @lvlTitle24.
  ///
  /// In en, this message translates to:
  /// **'Cold Calculations 🔢'**
  String get lvlTitle24;

  /// No description provided for @lvlTitle25.
  ///
  /// In en, this message translates to:
  /// **'Heart Constellation 💕'**
  String get lvlTitle25;

  /// No description provided for @lvlTitle26.
  ///
  /// In en, this message translates to:
  /// **'Frost Grid 🔮'**
  String get lvlTitle26;

  /// No description provided for @lvlTitle27.
  ///
  /// In en, this message translates to:
  /// **'Ice Rhythm 🥁'**
  String get lvlTitle27;

  /// No description provided for @lvlTitle28.
  ///
  /// In en, this message translates to:
  /// **'Winter Emojis 😺'**
  String get lvlTitle28;

  /// No description provided for @lvlTitle29.
  ///
  /// In en, this message translates to:
  /// **'Ice Canvas 🖌️'**
  String get lvlTitle29;

  /// No description provided for @lvlTitle30.
  ///
  /// In en, this message translates to:
  /// **'Snowball Pop 🎈'**
  String get lvlTitle30;

  /// No description provided for @lvlTitle31.
  ///
  /// In en, this message translates to:
  /// **'Ice Reflex ⚤️'**
  String get lvlTitle31;

  /// No description provided for @lvlTitle32.
  ///
  /// In en, this message translates to:
  /// **'Frozen Turf 🗺️'**
  String get lvlTitle32;

  /// No description provided for @lvlTitle33.
  ///
  /// In en, this message translates to:
  /// **'Snowflake Duel 🃏'**
  String get lvlTitle33;

  /// No description provided for @lvlTitle34.
  ///
  /// In en, this message translates to:
  /// **'Frost Numbers 🔢'**
  String get lvlTitle34;

  /// No description provided for @lvlTitle35.
  ///
  /// In en, this message translates to:
  /// **'Snowball Battle 🐹'**
  String get lvlTitle35;

  /// No description provided for @lvlTitle36.
  ///
  /// In en, this message translates to:
  /// **'Blizzard Race 🏁'**
  String get lvlTitle36;

  /// No description provided for @lvlTitle37.
  ///
  /// In en, this message translates to:
  /// **'Crystal Hearts ♥'**
  String get lvlTitle37;

  /// No description provided for @lvlTitle38.
  ///
  /// In en, this message translates to:
  /// **'Winter Differences 🔍'**
  String get lvlTitle38;

  /// No description provided for @lvlTitle39.
  ///
  /// In en, this message translates to:
  /// **'Ice Cards 🃏'**
  String get lvlTitle39;

  /// No description provided for @lvlTitle40.
  ///
  /// In en, this message translates to:
  /// **'Frost Sequence 🎵'**
  String get lvlTitle40;

  /// No description provided for @lvlTitle41.
  ///
  /// In en, this message translates to:
  /// **'Heart Shower ♥'**
  String get lvlTitle41;

  /// No description provided for @lvlTitle42.
  ///
  /// In en, this message translates to:
  /// **'Pop Those Balloons 🎈'**
  String get lvlTitle42;

  /// No description provided for @lvlTitle43.
  ///
  /// In en, this message translates to:
  /// **'Hana\'s Doodle ✏️'**
  String get lvlTitle43;

  /// No description provided for @lvlTitle44.
  ///
  /// In en, this message translates to:
  /// **'Tap Rush ⚡'**
  String get lvlTitle44;

  /// No description provided for @lvlTitle45.
  ///
  /// In en, this message translates to:
  /// **'Floral Emojis 😺'**
  String get lvlTitle45;

  /// No description provided for @lvlTitle46.
  ///
  /// In en, this message translates to:
  /// **'Hana\'s Garden 🃏'**
  String get lvlTitle46;

  /// No description provided for @lvlTitle47.
  ///
  /// In en, this message translates to:
  /// **'Petal Colors 🎨'**
  String get lvlTitle47;

  /// No description provided for @lvlTitle48.
  ///
  /// In en, this message translates to:
  /// **'Garden Grid 🔮'**
  String get lvlTitle48;

  /// No description provided for @lvlTitle49.
  ///
  /// In en, this message translates to:
  /// **'Hana\'s Rhythm 🎵'**
  String get lvlTitle49;

  /// No description provided for @lvlTitle50.
  ///
  /// In en, this message translates to:
  /// **'Flower Math 🔢'**
  String get lvlTitle50;

  /// No description provided for @lvlTitle51.
  ///
  /// In en, this message translates to:
  /// **'Petal Reflex ⚤️'**
  String get lvlTitle51;

  /// No description provided for @lvlTitle52.
  ///
  /// In en, this message translates to:
  /// **'Garden Conquest 🗺️'**
  String get lvlTitle52;

  /// No description provided for @lvlTitle53.
  ///
  /// In en, this message translates to:
  /// **'Bloom Cards 🃏'**
  String get lvlTitle53;

  /// No description provided for @lvlTitle54.
  ///
  /// In en, this message translates to:
  /// **'Flower Numbers 🔢'**
  String get lvlTitle54;

  /// No description provided for @lvlTitle55.
  ///
  /// In en, this message translates to:
  /// **'Garden Whack 🐹'**
  String get lvlTitle55;

  /// No description provided for @lvlTitle56.
  ///
  /// In en, this message translates to:
  /// **'Flower Race 🏁'**
  String get lvlTitle56;

  /// No description provided for @lvlTitle57.
  ///
  /// In en, this message translates to:
  /// **'Hana\'s Puzzle 🧩'**
  String get lvlTitle57;

  /// No description provided for @lvlTitle58.
  ///
  /// In en, this message translates to:
  /// **'Bouquet Words 🔤'**
  String get lvlTitle58;

  /// No description provided for @lvlTitle59.
  ///
  /// In en, this message translates to:
  /// **'Garden Differences 🔍'**
  String get lvlTitle59;

  /// No description provided for @lvlTitle60.
  ///
  /// In en, this message translates to:
  /// **'Star Garden ⭐'**
  String get lvlTitle60;

  /// No description provided for @lvlTitle61.
  ///
  /// In en, this message translates to:
  /// **'Speed Circles ⚡'**
  String get lvlTitle61;

  /// No description provided for @lvlTitle62.
  ///
  /// In en, this message translates to:
  /// **'Electric Canvas 🖌️'**
  String get lvlTitle62;

  /// No description provided for @lvlTitle63.
  ///
  /// In en, this message translates to:
  /// **'Rhythm & Sequence 🎵'**
  String get lvlTitle63;

  /// No description provided for @lvlTitle64.
  ///
  /// In en, this message translates to:
  /// **'Stage Emojis 😺'**
  String get lvlTitle64;

  /// No description provided for @lvlTitle65.
  ///
  /// In en, this message translates to:
  /// **'Miku\'s Cards 🃏'**
  String get lvlTitle65;

  /// No description provided for @lvlTitle66.
  ///
  /// In en, this message translates to:
  /// **'Balloon Frenzy 🎈'**
  String get lvlTitle66;

  /// No description provided for @lvlTitle67.
  ///
  /// In en, this message translates to:
  /// **'Circuit Mirror 🔮'**
  String get lvlTitle67;

  /// No description provided for @lvlTitle68.
  ///
  /// In en, this message translates to:
  /// **'Fan Hearts ♥'**
  String get lvlTitle68;

  /// No description provided for @lvlTitle69.
  ///
  /// In en, this message translates to:
  /// **'Stage Math 🔢'**
  String get lvlTitle69;

  /// No description provided for @lvlTitle70.
  ///
  /// In en, this message translates to:
  /// **'Scrambled Lyrics 🔤'**
  String get lvlTitle70;

  /// No description provided for @lvlTitle71.
  ///
  /// In en, this message translates to:
  /// **'Stage Reaction ⚤️'**
  String get lvlTitle71;

  /// No description provided for @lvlTitle72.
  ///
  /// In en, this message translates to:
  /// **'Stage Territory 🗺️'**
  String get lvlTitle72;

  /// No description provided for @lvlTitle73.
  ///
  /// In en, this message translates to:
  /// **'Fan Card Duel 🃏'**
  String get lvlTitle73;

  /// No description provided for @lvlTitle74.
  ///
  /// In en, this message translates to:
  /// **'Idol Numbers 🔢'**
  String get lvlTitle74;

  /// No description provided for @lvlTitle75.
  ///
  /// In en, this message translates to:
  /// **'Concert Whack 🐹'**
  String get lvlTitle75;

  /// No description provided for @lvlTitle76.
  ///
  /// In en, this message translates to:
  /// **'Setlist Race 🏁'**
  String get lvlTitle76;

  /// No description provided for @lvlTitle77.
  ///
  /// In en, this message translates to:
  /// **'Stage Bubbles 🪷'**
  String get lvlTitle77;

  /// No description provided for @lvlTitle78.
  ///
  /// In en, this message translates to:
  /// **'Neon Hearts 💕'**
  String get lvlTitle78;

  /// No description provided for @lvlTitle79.
  ///
  /// In en, this message translates to:
  /// **'Backstage Shadows 🌑'**
  String get lvlTitle79;

  /// No description provided for @lvlTitle80.
  ///
  /// In en, this message translates to:
  /// **'Miku\'s Autograph ✏️'**
  String get lvlTitle80;

  /// No description provided for @lvlTitle81.
  ///
  /// In en, this message translates to:
  /// **'Moon Beat 🥁'**
  String get lvlTitle81;

  /// No description provided for @lvlTitle82.
  ///
  /// In en, this message translates to:
  /// **'Moonlight Puzzle 🧩'**
  String get lvlTitle82;

  /// No description provided for @lvlTitle83.
  ///
  /// In en, this message translates to:
  /// **'Spot the Shadow 🔍'**
  String get lvlTitle83;

  /// No description provided for @lvlTitle84.
  ///
  /// In en, this message translates to:
  /// **'Dark Silhouette 🌑'**
  String get lvlTitle84;

  /// No description provided for @lvlTitle85.
  ///
  /// In en, this message translates to:
  /// **'Lunar Hearts 💕'**
  String get lvlTitle85;

  /// No description provided for @lvlTitle86.
  ///
  /// In en, this message translates to:
  /// **'Constellation ⭐'**
  String get lvlTitle86;

  /// No description provided for @lvlTitle87.
  ///
  /// In en, this message translates to:
  /// **'Rei\'s Portrait 🖼️'**
  String get lvlTitle87;

  /// No description provided for @lvlTitle88.
  ///
  /// In en, this message translates to:
  /// **'Void Bubbles 🫧'**
  String get lvlTitle88;

  /// No description provided for @lvlTitle89.
  ///
  /// In en, this message translates to:
  /// **'Moonlit Canvas 🖌️'**
  String get lvlTitle89;

  /// No description provided for @lvlTitle90.
  ///
  /// In en, this message translates to:
  /// **'Rei\'s Interlude ✏️'**
  String get lvlTitle90;

  /// No description provided for @lvlTitle91.
  ///
  /// In en, this message translates to:
  /// **'Lunar Reflex ⚤️'**
  String get lvlTitle91;

  /// No description provided for @lvlTitle92.
  ///
  /// In en, this message translates to:
  /// **'Moonlit Territory 🗺️'**
  String get lvlTitle92;

  /// No description provided for @lvlTitle93.
  ///
  /// In en, this message translates to:
  /// **'Dark Cards 🃏'**
  String get lvlTitle93;

  /// No description provided for @lvlTitle94.
  ///
  /// In en, this message translates to:
  /// **'Night Numbers 🔢'**
  String get lvlTitle94;

  /// No description provided for @lvlTitle95.
  ///
  /// In en, this message translates to:
  /// **'Moonwhack 🐹'**
  String get lvlTitle95;

  /// No description provided for @lvlTitle96.
  ///
  /// In en, this message translates to:
  /// **'Eclipse Race 🏁'**
  String get lvlTitle96;

  /// No description provided for @lvlTitle97.
  ///
  /// In en, this message translates to:
  /// **'Moonfall Hearts ♥'**
  String get lvlTitle97;

  /// No description provided for @lvlTitle98.
  ///
  /// In en, this message translates to:
  /// **'Dark Melody 🎵'**
  String get lvlTitle98;

  /// No description provided for @lvlTitle99.
  ///
  /// In en, this message translates to:
  /// **'Night Letters 🔤'**
  String get lvlTitle99;

  /// No description provided for @lvlTitle100.
  ///
  /// In en, this message translates to:
  /// **'Rei\'s Grand Finale 🎈'**
  String get lvlTitle100;

  /// No description provided for @storeItem_sakura_bg_default_name.
  ///
  /// In en, this message translates to:
  /// **'Sakura Garden'**
  String get storeItem_sakura_bg_default_name;

  /// No description provided for @storeItem_sakura_bg_default_desc.
  ///
  /// In en, this message translates to:
  /// **'Soft cherry blossoms falling gently. Unlocked from the start.'**
  String get storeItem_sakura_bg_default_desc;

  /// No description provided for @storeItem_sakura_bg_moon_name.
  ///
  /// In en, this message translates to:
  /// **'Moonlit Petals'**
  String get storeItem_sakura_bg_moon_name;

  /// No description provided for @storeItem_sakura_bg_moon_desc.
  ///
  /// In en, this message translates to:
  /// **'Sakura under a soft moonlight. Mysterious and lovely.'**
  String get storeItem_sakura_bg_moon_desc;

  /// No description provided for @storeItem_sakura_bg_rainy_name.
  ///
  /// In en, this message translates to:
  /// **'Rainy Blossom'**
  String get storeItem_sakura_bg_rainy_name;

  /// No description provided for @storeItem_sakura_bg_rainy_desc.
  ///
  /// In en, this message translates to:
  /// **'Petals falling in gentle spring rain. Bittersweet beauty.'**
  String get storeItem_sakura_bg_rainy_desc;

  /// No description provided for @storeItem_sakura_bg_bedroom_name.
  ///
  /// In en, this message translates to:
  /// **'Sakura\'s Room'**
  String get storeItem_sakura_bg_bedroom_name;

  /// No description provided for @storeItem_sakura_bg_bedroom_desc.
  ///
  /// In en, this message translates to:
  /// **'A peek into her cozy, flower-filled room. Very personal.'**
  String get storeItem_sakura_bg_bedroom_desc;

  /// No description provided for @storeItem_yuki_bg_default_name.
  ///
  /// In en, this message translates to:
  /// **'Frozen Lake'**
  String get storeItem_yuki_bg_default_name;

  /// No description provided for @storeItem_yuki_bg_default_desc.
  ///
  /// In en, this message translates to:
  /// **'A perfectly still frozen lake reflecting the winter sky.'**
  String get storeItem_yuki_bg_default_desc;

  /// No description provided for @storeItem_yuki_bg_snowfall_name.
  ///
  /// In en, this message translates to:
  /// **'Silent Snowfall'**
  String get storeItem_yuki_bg_snowfall_name;

  /// No description provided for @storeItem_yuki_bg_snowfall_desc.
  ///
  /// In en, this message translates to:
  /// **'Snow drifting down in the pale blue twilight.'**
  String get storeItem_yuki_bg_snowfall_desc;

  /// No description provided for @storeItem_yuki_bg_aurora_name.
  ///
  /// In en, this message translates to:
  /// **'Aurora Night'**
  String get storeItem_yuki_bg_aurora_name;

  /// No description provided for @storeItem_yuki_bg_aurora_desc.
  ///
  /// In en, this message translates to:
  /// **'Northern lights dancing across a dark winter sky. Stunning.'**
  String get storeItem_yuki_bg_aurora_desc;

  /// No description provided for @storeItem_yuki_bg_secret_name.
  ///
  /// In en, this message translates to:
  /// **'Yuki\'s Secret'**
  String get storeItem_yuki_bg_secret_name;

  /// No description provided for @storeItem_yuki_bg_secret_desc.
  ///
  /// In en, this message translates to:
  /// **'A warm, intimate scene she\'d never admit she showed you.'**
  String get storeItem_yuki_bg_secret_desc;

  /// No description provided for @storeItem_hana_bg_default_name.
  ///
  /// In en, this message translates to:
  /// **'Tropical Bloom'**
  String get storeItem_hana_bg_default_name;

  /// No description provided for @storeItem_hana_bg_default_desc.
  ///
  /// In en, this message translates to:
  /// **'Vibrant tropical flowers in warm afternoon light.'**
  String get storeItem_hana_bg_default_desc;

  /// No description provided for @storeItem_hana_bg_sunset_name.
  ///
  /// In en, this message translates to:
  /// **'Golden Sunset'**
  String get storeItem_hana_bg_sunset_name;

  /// No description provided for @storeItem_hana_bg_sunset_desc.
  ///
  /// In en, this message translates to:
  /// **'Warm sunset light, perfect for a romantic evening.'**
  String get storeItem_hana_bg_sunset_desc;

  /// No description provided for @storeItem_hana_bg_pool_name.
  ///
  /// In en, this message translates to:
  /// **'Secret Pool'**
  String get storeItem_hana_bg_pool_name;

  /// No description provided for @storeItem_hana_bg_pool_desc.
  ///
  /// In en, this message translates to:
  /// **'A hidden pool surrounded by exotic flowers. Very inviting.'**
  String get storeItem_hana_bg_pool_desc;

  /// No description provided for @storeItem_hana_bg_boudoir_name.
  ///
  /// In en, this message translates to:
  /// **'Hana\'s Boudoir'**
  String get storeItem_hana_bg_boudoir_name;

  /// No description provided for @storeItem_hana_bg_boudoir_desc.
  ///
  /// In en, this message translates to:
  /// **'Her personal space, full of warmth and mystery.'**
  String get storeItem_hana_bg_boudoir_desc;

  /// No description provided for @storeItem_miku_bg_default_name.
  ///
  /// In en, this message translates to:
  /// **'Meadow Dreams'**
  String get storeItem_miku_bg_default_name;

  /// No description provided for @storeItem_miku_bg_default_desc.
  ///
  /// In en, this message translates to:
  /// **'A bright, cheerful meadow bursting with wildflowers.'**
  String get storeItem_miku_bg_default_desc;

  /// No description provided for @storeItem_miku_bg_festival_name.
  ///
  /// In en, this message translates to:
  /// **'Summer Festival'**
  String get storeItem_miku_bg_festival_name;

  /// No description provided for @storeItem_miku_bg_festival_desc.
  ///
  /// In en, this message translates to:
  /// **'Lanterns and fireworks on a warm summer night.'**
  String get storeItem_miku_bg_festival_desc;

  /// No description provided for @storeItem_miku_bg_rainbows_name.
  ///
  /// In en, this message translates to:
  /// **'Rainbow World'**
  String get storeItem_miku_bg_rainbows_name;

  /// No description provided for @storeItem_miku_bg_rainbows_desc.
  ///
  /// In en, this message translates to:
  /// **'As bright and colorful as Miku herself.'**
  String get storeItem_miku_bg_rainbows_desc;

  /// No description provided for @storeItem_miku_bg_cozy_name.
  ///
  /// In en, this message translates to:
  /// **'Cozy Corner'**
  String get storeItem_miku_bg_cozy_name;

  /// No description provided for @storeItem_miku_bg_cozy_desc.
  ///
  /// In en, this message translates to:
  /// **'Her happy little corner of the world. Full of joy.'**
  String get storeItem_miku_bg_cozy_desc;

  /// No description provided for @storeItem_rei_bg_default_name.
  ///
  /// In en, this message translates to:
  /// **'Violet Dusk'**
  String get storeItem_rei_bg_default_name;

  /// No description provided for @storeItem_rei_bg_default_desc.
  ///
  /// In en, this message translates to:
  /// **'The transition between day and night, painted in violet.'**
  String get storeItem_rei_bg_default_desc;

  /// No description provided for @storeItem_rei_bg_stars_name.
  ///
  /// In en, this message translates to:
  /// **'Star Observatory'**
  String get storeItem_rei_bg_stars_name;

  /// No description provided for @storeItem_rei_bg_stars_desc.
  ///
  /// In en, this message translates to:
  /// **'A rooftop view of the cosmos. Contemplative.'**
  String get storeItem_rei_bg_stars_desc;

  /// No description provided for @storeItem_rei_bg_void_name.
  ///
  /// In en, this message translates to:
  /// **'The Void Between'**
  String get storeItem_rei_bg_void_name;

  /// No description provided for @storeItem_rei_bg_void_desc.
  ///
  /// In en, this message translates to:
  /// **'A liminal space. Beautiful and slightly unsettling.'**
  String get storeItem_rei_bg_void_desc;

  /// No description provided for @storeItem_rei_bg_sanctum_name.
  ///
  /// In en, this message translates to:
  /// **'Rei\'s Sanctum'**
  String get storeItem_rei_bg_sanctum_name;

  /// No description provided for @storeItem_rei_bg_sanctum_desc.
  ///
  /// In en, this message translates to:
  /// **'Her most private space. She trusts you with it.'**
  String get storeItem_rei_bg_sanctum_desc;

  /// No description provided for @settingsTitle.
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get settingsTitle;

  /// No description provided for @settingsMusic.
  ///
  /// In en, this message translates to:
  /// **'Music'**
  String get settingsMusic;

  /// No description provided for @settingsSoundEffects.
  ///
  /// In en, this message translates to:
  /// **'Sound effects'**
  String get settingsSoundEffects;

  /// No description provided for @settingsVibration.
  ///
  /// In en, this message translates to:
  /// **'Vibration'**
  String get settingsVibration;

  /// No description provided for @settingsNotifications.
  ///
  /// In en, this message translates to:
  /// **'Notifications'**
  String get settingsNotifications;

  /// No description provided for @notifPromptTitle.
  ///
  /// In en, this message translates to:
  /// **'Play reminders'**
  String get notifPromptTitle;

  /// No description provided for @notifPromptBody.
  ///
  /// In en, this message translates to:
  /// **'Want {name} to remind you to come play together?'**
  String notifPromptBody(String name);

  /// No description provided for @notifEnable.
  ///
  /// In en, this message translates to:
  /// **'Enable'**
  String get notifEnable;

  /// No description provided for @notifNotNow.
  ///
  /// In en, this message translates to:
  /// **'Not now'**
  String get notifNotNow;

  /// No description provided for @notifDeniedBody.
  ///
  /// In en, this message translates to:
  /// **'Notifications are off. Allow them in system Settings > Apps > My Waifu Playground > Notifications.'**
  String get notifDeniedBody;
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['en', 'es', 'fr', 'it', 'zh'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'en':
      return AppLocalizationsEn();
    case 'es':
      return AppLocalizationsEs();
    case 'fr':
      return AppLocalizationsFr();
    case 'it':
      return AppLocalizationsIt();
    case 'zh':
      return AppLocalizationsZh();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
