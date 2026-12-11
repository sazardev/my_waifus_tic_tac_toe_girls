// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for French (`fr`).
class AppLocalizationsFr extends AppLocalizations {
  AppLocalizationsFr([String locale = 'fr']) : super(locale);

  @override
  String get appTitle => 'My Waifu Playground';

  @override
  String get cancel => 'Annuler';

  @override
  String get allow => 'Autoriser';

  @override
  String get ok => 'OK';

  @override
  String get buy => 'Acheter';

  @override
  String get save => 'Enregistrer';

  @override
  String get share => 'Partager';

  @override
  String get continueAction => 'Continuer';

  @override
  String get backToMap => 'Retour à la carte';

  @override
  String get tryAgain => 'Réessayer';

  @override
  String get map => 'Carte';

  @override
  String get close => 'Fermer';

  @override
  String errorWith(String error) {
    return 'Erreur : $error';
  }

  @override
  String errorSaving(String error) {
    return 'Erreur lors de l’enregistrement : $error';
  }

  @override
  String errorSharing(String error) {
    return 'Erreur lors du partage : $error';
  }

  @override
  String get freeMode => 'Mode libre';

  @override
  String get store => 'Boutique';

  @override
  String get gallery => 'Galerie';

  @override
  String get backgrounds => 'Arrière-plans';

  @override
  String get progress => 'Progression';

  @override
  String get history => 'Historique';

  @override
  String get myWaifus => 'Mes waifus';

  @override
  String get chooseWaifu => 'Choisis ta waifu';

  @override
  String get chooseRivals => 'Choisis tes rivales';

  @override
  String get duo => 'Duo';

  @override
  String get gameSetup => 'Configuration de la partie';

  @override
  String get boardSize => 'Taille du plateau';

  @override
  String get boardClassic => 'Classique';

  @override
  String get difficulty => 'Difficulté';

  @override
  String get turnTimer => 'Chronomètre par tour';

  @override
  String get secondsPerTurn => '20 secondes par tour';

  @override
  String get autoMoveHint => 'Coup automatique quand le temps est écoulé';

  @override
  String get pickAMiniGame => 'Choisis un jeu';

  @override
  String get vsLabel => 'VS';

  @override
  String get youWon => 'Tu as gagné';

  @override
  String get drawResult => 'Égalité';

  @override
  String get youLost => 'Tu as perdu';

  @override
  String winStreak(int count) {
    return '$count victoires d’affilée !';
  }

  @override
  String get coinsWord => 'pièces';

  @override
  String get giftEarnedBanner => 'Cadeau gagné — appuie sur Continuer';

  @override
  String get yourTurn => 'À toi de jouer';

  @override
  String get swapModeFirst => 'Mode échange — touche la première case';

  @override
  String get swapModeSecond =>
      'Maintenant, touche la deuxième case pour échanger !';

  @override
  String get undoMoveTooltip => 'Annuler le dernier coup (-5 pièces)';

  @override
  String get giftTitle => 'Un cadeau pour toi';

  @override
  String giftSubtitle(String name) {
    return '$name t’a préparé quelque chose de spécial';
  }

  @override
  String get giftTapHint => 'Touche le coffret pour l’ouvrir';

  @override
  String get giftKeepGoing => 'Continue comme ça';

  @override
  String get giftAlmostThere => 'Encore un effort';

  @override
  String get giftOpening => 'Ouverture';

  @override
  String get newImageUnlocked => 'Nouvelle image débloquée';

  @override
  String unlockedImageOf(String name) {
    return 'Nouvelle image de $name';
  }

  @override
  String get savedToGallery => 'Enregistré dans la galerie';

  @override
  String get galleryPermissionTitle => 'Autorisation pour la galerie';

  @override
  String get galleryPermissionBody =>
      'Pour enregistrer cette image dans ta galerie, l’application a besoin de l’autorisation d’écrire dans tes photos.';

  @override
  String get galleryAccessDenied =>
      'Accès à la galerie refusé. Merci de l’autoriser dans les Paramètres.';

  @override
  String get storyMode => 'Mode Histoire';

  @override
  String levelsProgress(int done) {
    return '$done / 20 niveaux';
  }

  @override
  String get playAction => 'JOUER';

  @override
  String get allWaifusConquered => 'Tu as conquis toutes les waifus !';

  @override
  String get trueChampion => 'Un vrai champion du cœur.';

  @override
  String get chapterWord => 'CHAPITRE';

  @override
  String get lockedWord => 'VERROUILLÉ';

  @override
  String get noGamesYet => 'Aucune partie pour le moment';

  @override
  String get playToSeeHistory => 'Joue pour voir ton historique ici !';

  @override
  String get gameDialogues => 'Dialogues de partie :';

  @override
  String get nextLevel => 'Niveau suivant';

  @override
  String winsRemaining(int count) {
    return '$count victoires restantes';
  }

  @override
  String gamesPlayed(int count) {
    return '$count parties jouées';
  }

  @override
  String get winsLabel => 'Victoires';

  @override
  String get lossesLabel => 'Défaites';

  @override
  String get drawsLabel => 'Égalités';

  @override
  String levelShort(int level) {
    return 'Niv. $level';
  }

  @override
  String get noImagesAvailable => 'Aucune image disponible pour le moment.';

  @override
  String get savedBadge => 'Enregistré';

  @override
  String get unlockImage => 'Débloquer l’image';

  @override
  String get imageUnlocked => 'Image débloquée !';

  @override
  String get noCoins => 'Aucune pièce';

  @override
  String get permissionDenied => 'Autorisation refusée';

  @override
  String buyConfirmTitle(String name) {
    return 'Acheter $name ?';
  }

  @override
  String itemUnlocked(String name) {
    return 'Tu as débloqué $name !';
  }

  @override
  String get notEnoughCoins => 'Pas assez de pièces';

  @override
  String coinsAmount(int count) {
    return '$count pièces';
  }

  @override
  String winsRequired(int count) {
    return '$count victoires';
  }

  @override
  String get noGalleryUnlocked =>
      'Aucune image de la galerie n’a encore été débloquée !';

  @override
  String get about => 'À propos';

  @override
  String get herStory => 'Son histoire';

  @override
  String get personalDetails => 'Détails personnels';

  @override
  String get likesAndDislikes => 'Ce qu’elle aime et déteste';

  @override
  String get likes => 'Ce qu’elle aime';

  @override
  String get dislikes => 'Ce qu’elle déteste';

  @override
  String bondLevel(int level) {
    return 'Niveau de lien $level';
  }

  @override
  String bondProgress(int current) {
    return '$current/5 victoires';
  }

  @override
  String get visitStore => 'Aller à la boutique';

  @override
  String get languageTitle => 'Langue';

  @override
  String get languageSubtitle => 'Choisis la langue de l’application';

  @override
  String levelOf(int level, String name) {
    return 'Niveau $level · $name';
  }

  @override
  String roundOf(int round, int total) {
    return 'Manche $round/$total';
  }

  @override
  String movesCount(int count) {
    return '$count coups';
  }

  @override
  String get detailBirthday => 'Anniversaire';

  @override
  String get detailStarSign => 'Signe astrologique';

  @override
  String get detailHobbies => 'Loisirs';

  @override
  String get detailFaveFood => 'Plat préféré';

  @override
  String get detailFaveGame => 'Jeu préféré';

  @override
  String get detailSecret => 'Secret';

  @override
  String get completeMoreLevels => 'Termine plus de niveaux pour la rencontrer';

  @override
  String get unknownWaifu => '??? ???';

  @override
  String get bio0Story =>
      'Sakura a grandi entourée de cerisiers en fleurs, et son amour pour l’art a fleuri tout aussi naturellement. Elle remplit ses carnets de croquis d’illustrations botaniques et de fleurs pressées de chaque saison. En surface, elle semble être une fille douce et rêveuse — mais assieds-toi face à elle devant un plateau de jeu et tu découvriras une stratège discrètement compétitive qui étudie les motifs des pétales depuis des années. Elle garde une gomme en forme de cœur sur son bureau comme porte-bonheur, et elle niera absolument qu’il ait déjà fonctionné.\n\nElle est d’abord entrée par hasard dans la salle de jeux un après-midi tranquille, son carnet de croquis sous le bras, juste pour regarder les pétales dériver — et elle est restée parce que quelqu’un levait les yeux vers elle au lieu de les baisser sur son téléphone. Maintenant, elle y revient en espérant trouver un joueur qui restera tranquille, prendra son temps et dira son nom comme s’il le pensait vraiment. Le soir, elle rejoue leur dernière partie en mordillant son crayon, et elle s’endort en souriant à cause d’un coup qu’elle ne s’est toujours pas pardonné d’avoir manqué.';

  @override
  String get bio0Tagline =>
      'Approche-toi un peu plus... Je t’ai déjà gardé la place juste en face de moi.';

  @override
  String get bio0Like1 => 'Toi, assis à côté d’elle, sans te presser';

  @override
  String get bio0Like2 => 'Les compliments sur ses croquis';

  @override
  String get bio0Like3 => 'Toi qui te souviens des petits détails';

  @override
  String get bio0Like4 => 'Une partie douce qu’elle pourrait gagner';

  @override
  String get bio0Like5 => 'Des mots glissés dans son carnet de croquis';

  @override
  String get bio0Like6 => 'Toi qui restes un peu plus longtemps';

  @override
  String get bio0Dislike1 => 'Être ignorée au milieu d’une phrase';

  @override
  String get bio0Dislike2 => 'Ton téléphone qui capture ton regard';

  @override
  String get bio0Dislike3 => 'Les coups précipités, sans réfléchir';

  @override
  String get bio0Dislike4 => 'Les taquineries qui cessent d’être gentilles';

  @override
  String get bio0Birthday => '1er avril 🌸';

  @override
  String get bio0StarSign => 'Bélier ♈';

  @override
  String get bio0Hobbies =>
      'Dessiner, presser des fleurs, regarder les étoiles';

  @override
  String get bio0FaveFood => 'Mochi sakura 🍡';

  @override
  String get bio0FaveGame => 'Tic-Tac-Toe (évidemment)';

  @override
  String get bio0Secret =>
      'Son porte-bonheur est une gomme en forme de cœur. Elle le nie.';

  @override
  String get bio1Story =>
      'Yuki a grandi au milieu d’hivers si longs qu’elle a appris à trouver de la beauté dans l’immobilité. Elle avait mémorisé chaque constellation avant ses douze ans — pas dans un manuel, mais dans des romans où les personnages levaient les yeux vers les mêmes étoiles. Elle se présente comme froide et logique, mais son journal n’est pas « juste des notes », quoi qu’elle te dise. Quelque part sous la glace, il y a quelqu’un qui tient énormément à gagner — et encore plus à jouer une partie parfaite.\n\nElle a commencé à passer à la salle de jeux après les premières neiges, en se persuadant qu’elle voulait seulement un adversaire qui n’abandonnerait pas trop vite. Ces derniers temps, elle attend un joueur en particulier — celui qui discute ses coups, s’en souvient et ose lui demander une revanche. Elle écrit chaque partie dans son journal avant de dormir, souligne deux fois son meilleur coup et rêve en constellations : elle jure que la plus brillante a exactement la forme de la ligne gagnante qu’il essaie encore de trouver.';

  @override
  String get bio1Tagline =>
      'Ne te fais pas d’idées... Je ne reste tard que pour les joueurs qui valent la peine d’être battus.';

  @override
  String get bio1Like1 => 'Toi qui la bats loyalement';

  @override
  String get bio1Like2 => 'Une partie serrée qui mérite une revanche';

  @override
  String get bio1Like3 => 'Des parties tard le soir, rien que toi et elle';

  @override
  String get bio1Like4 => 'Toi qui remarques son coup le plus malin';

  @override
  String get bio1Like5 => 'Ton attention totale, portée sur ses coups';

  @override
  String get bio1Like6 => 'Les revanches qu’elle prétend ne pas vouloir';

  @override
  String get bio1Dislike1 => 'Perdre sans demander de revanche';

  @override
  String get bio1Dislike2 =>
      'Des victoires faciles qui ressemblent à de la pitié';

  @override
  String get bio1Dislike3 => 'Toi qui détournes le regard quand elle parle';

  @override
  String get bio1Dislike4 => 'Être ignorée après un coup brillant';

  @override
  String get bio1Birthday => '21 décembre ❄️';

  @override
  String get bio1StarSign => 'Sagittaire ♐';

  @override
  String get bio1Hobbies =>
      'Regarder les étoiles, lire, casse-tête de stratégie';

  @override
  String get bio1FaveFood => 'Tout ce qui est au matcha 🍵';

  @override
  String get bio1FaveGame =>
      'Échecs (elle te laisse croire que c’est Tic-Tac-Toe)';

  @override
  String get bio1Secret =>
      'Son journal n’est PAS juste des notes. N’essaie même pas de demander.';

  @override
  String get bio2Story =>
      'Hana tient une boutique de fleurs le jour et un blog beauté anonyme la nuit — dix mille abonnés qui n’ont aucune idée qu’elle existe dans la vraie vie. Elle a appris à flirter comme une forme de communication si tôt qu’elle ne le distingue plus d’une conversation ordinaire. Elle a aussi terminé en silence un cours en ligne de théorie des jeux, invoquant « la curiosité ». Sa recette de tarte aux fraises n’a jamais été partagée avec personne. Elle attend le bon moment.\n\nElle se glisse dans la salle de jeux juste après avoir fermé sa boutique, son tablier remplacé par sa robe rouge préférée, fredonnant encore doucement. Elle n’est pas vraiment là pour le Tic-Tac-Toe — elle attend un joueur capable de soutenir son regard, de la taquiner en retour sans ciller et de faire de la défaite une promesse. Avant de dormir, elle rédige un article de blog sur un mystérieux challenger, efface son nom trois fois et se couche en souriant à l’idée qu’il franchira encore la porte demain.';

  @override
  String get bio2Tagline =>
      'Attention, chéri... Je flirte encore plus quand je gagne.';

  @override
  String get bio2Like1 => 'Toi qui soutiens son regard par-dessus le plateau';

  @override
  String get bio2Like2 => 'Toi qui la taquines en retour entre les coups';

  @override
  String get bio2Like3 => 'Perdre contre toi, mais juste de peu';

  @override
  String get bio2Like4 => 'Des compliments qu’elle n’a pas cherchés';

  @override
  String get bio2Like5 => 'Une partie lente qui s’étire jusqu’au soir';

  @override
  String get bio2Like6 => 'Toi qui lui gardes la meilleure place';

  @override
  String get bio2Dislike1 =>
      'Toi qui fais défiler ton téléphone pendant qu’elle parle';

  @override
  String get bio2Dislike2 => 'Arriver en retard en prétendant le contraire';

  @override
  String get bio2Dislike3 => 'Tricher quand elle s’amuse';

  @override
  String get bio2Dislike4 => 'Toi qui regardes quelqu’un d’autre qu’elle';

  @override
  String get bio2Birthday => '15 juin 🌺';

  @override
  String get bio2StarSign => 'Gémeaux ♊';

  @override
  String get bio2Hobbies => 'Cuisine, beauté, danse, théorie des jeux';

  @override
  String get bio2FaveFood => 'Tarte aux fraises 🍓';

  @override
  String get bio2FaveGame =>
      'N’importe quel jeu qu’elle peut gagner en souriant';

  @override
  String get bio2Secret =>
      '10 000 abonnés anonymes sur son blog. Elle le vit très calmement.';

  @override
  String get bio3Story =>
      'Miku fonctionne à une fréquence que la plupart des gens ne peuvent pas soutenir. Elle a adopté un lapin nommé Daifuku, fait des randonnées avant le lever du soleil et a un avis sur chaque morceau de musique jamais écrit. C’est le genre de personne qui pleure devant les documentaires animaliers — à chaque fois, sans exception, y compris les épisodes qu’elle a déjà vus deux fois. Elle ne considère pas cela comme une faiblesse. Elle a un goût excellent.\n\nElle a débarqué dans la salle de jeux un matin au lever du soleil, la photo de Daifuku sur son téléphone et bien trop d’énergie pour cette heure-là, demandant à tout le monde s’ils jouaient des revanches. Elle revient sans cesse pour le joueur qui reste pour une partie de plus, rit de son petit saut de victoire et prend une défaite comme une histoire plutôt qu’une humeur. Le soir, après que Daifuku s’est installé sur ses pieds, elle fredonne une chanson que seule elle peut entendre et s’endort en planifiant un itinéraire à parcourir avec quelqu’un capable de suivre le rythme — et de rentrer essoufflé, en riant.';

  @override
  String get bio3Tagline =>
      'Reste pour une partie de plus... Je te garde une revanche (et un câlin).';

  @override
  String get bio3Like1 => 'Une partie de plus, devenue un rituel';

  @override
  String get bio3Like2 => 'Toi qui ris de son petit saut de victoire';

  @override
  String get bio3Like3 => 'Que tu la battes, puis un câlin de réconciliation';

  @override
  String get bio3Like4 => 'Ton attention pour elle, pendant toute la partie';

  @override
  String get bio3Like5 =>
      'Toi qui demandes des nouvelles de Daifuku par son nom';

  @override
  String get bio3Like6 => 'Un au revoir qu’elle ne précipite pas';

  @override
  String get bio3Dislike1 =>
      'Une défaite silencieuse, sans câlin de fin de partie';

  @override
  String get bio3Dislike2 => 'Partir sans dire au revoir';

  @override
  String get bio3Dislike3 => 'Toi qui regardes la porte, pas elle';

  @override
  String get bio3Dislike4 =>
      'Le silence quand elle essaie de te remonter le moral';

  @override
  String get bio3Birthday => '9 mars 🌿';

  @override
  String get bio3StarSign => 'Poissons ♓';

  @override
  String get bio3Hobbies => 'Randonnée, musique, prendre soin des animaux';

  @override
  String get bio3FaveFood => 'Tous les sucrés, sans exception 🍬';

  @override
  String get bio3FaveGame =>
      'Tout ce qui se joue entre amis et avec de l’énergie';

  @override
  String get bio3Secret =>
      'Elle pleure devant les documentaires animaliers. À chaque fois. Encore.';

  @override
  String get bio4Story =>
      'Rei a étudié l’astronomie, la philosophie, trois langues mortes et l’œuvre complète de dix-sept poètes. Elle vit seule — à l’exception d’un chat noir qu’elle insiste pour dire sans nom. Il n’est pas sans nom. Elle l’a nommé dès la première nuit. Elle a simplement décidé que révéler son nom détruirait le mystère, et elle maintient cette limite depuis deux ans. C’est une excellente joueuse de Tic-Tac-Toe parce qu’elle lit le plateau comme elle lit l’univers : silencieusement, complètement, un coup d’avance.\n\nElle est arrivée à la salle de jeux une nuit sombre et pluvieuse, ne s’est présentée à personne et n’a demandé qu’un plateau tranquille. Elle y revient pour le joueur qui ne remplit pas chaque silence, qui remarque le coup qu’elle avait caché en pleine vue et qui peut la surprendre sans élever la voix. Avant de dormir, elle rejoue ses trois derniers coups aux côtés de son chat — dont elle ne dit toujours le nom à personne — les retourne comme des pierres de rivière et rêve que l’univers, poliment et juste cette fois, laisse quelqu’un rester un peu plus près que les étoiles.';

  @override
  String get bio4Tagline =>
      'Reste un peu plus longtemps. Je ne partage pas mes soirées avec n’importe qui.';

  @override
  String get bio4Like1 => 'Un coup malin qui la surprend';

  @override
  String get bio4Like2 => 'Toi qui remarques le coup qu’elle avait caché';

  @override
  String get bio4Like3 => 'Son rare sourire discret, rien que pour toi';

  @override
  String get bio4Like4 => 'Une soirée sans hâte, rien que vous deux';

  @override
  String get bio4Like5 => 'Toi qui restes après la partie';

  @override
  String get bio4Like6 => 'Une question à laquelle elle a envie de répondre';

  @override
  String get bio4Dislike1 => 'Des parties précipitées, sans réfléchir';

  @override
  String get bio4Dislike2 =>
      'Toi qui détournes le regard quand elle te regarde';

  @override
  String get bio4Dislike3 => 'La conversation creuse qui gaspille la soirée';

  @override
  String get bio4Dislike4 => 'Perdre contre un joueur distrait';

  @override
  String get bio4Birthday => '31 octobre 🌙';

  @override
  String get bio4StarSign => 'Scorpion ♏';

  @override
  String get bio4Hobbies => 'Astronomie, philosophie, profiter du silence';

  @override
  String get bio4FaveFood => 'Chocolat noir et thé noir 🍫';

  @override
  String get bio4FaveGame => 'Celui qu’elle a déjà résolu dans sa tête';

  @override
  String get bio4Secret =>
      'Elle A nommé le chat. Elle n’en a rien dit à personne. Le chat le sait.';

  @override
  String get mg1_memoryPeekHint =>
      'Mémoire express ! 👀 Mémorise ces 2 cartes…';

  @override
  String mg1_memoryStreakHint(int streak) {
    return 'Touche les cartes pour les retourner — 🔥 x$streak d’affilée (+2 s par paire !)';
  }

  @override
  String mg1_memoryHint(int pairs) {
    return 'Touche les cartes pour les retourner — trouve les $pairs paires !';
  }

  @override
  String get mg1_simonWrong => 'Raté ! 💔';

  @override
  String get mg1_simonReverseYourTurn =>
      'Maintenant, touche dans le sens INVERSE ! 🔄';

  @override
  String get mg1_simonReverseWatch =>
      'Regarde… puis touche dans le sens INVERSE ! 🔄';

  @override
  String get mg1_simonWatchCarefully => 'Regarde attentivement…';

  @override
  String get mg1_simonYourTurn => 'À toi de jouer !';

  @override
  String get mg1_simonGetReady => 'Prépare-toi…';

  @override
  String mg1_simonRoundInfo(int round, int total, int length) {
    return 'Manche $round sur $total • longueur de la séquence : $length';
  }

  @override
  String get mg1_simonHintEasyOne =>
      'Regarde la séquence, puis répète-la. Il te reste 1 essai — pas de farming, rejouer ne rallonge pas la séquence.';

  @override
  String mg1_simonHintEasyOther(int count) {
    return 'Regarde la séquence, puis répète-la. Il te reste $count essais — pas de farming, rejouer ne rallonge pas la séquence.';
  }

  @override
  String get mg1_simonHintHard =>
      'Regarde la séquence, puis répète-la. À partir de la manche 5, certaines manches se jouent à l’envers — la bannière te le dira !';

  @override
  String get mg1_simonHintNormal =>
      'Regarde la séquence, puis répète-la dans le même ordre.';

  @override
  String mg1_heartCatchHint(int target, int seconds) {
    return 'Touche les cœurs qui tombent ! Attrape-en $target en $seconds s.';
  }

  @override
  String mg1_tapRushHint(int maxMisses) {
    return 'Touche les cercles avant qu’ils ne disparaissent ! $maxMisses ratés = partie terminée.';
  }

  @override
  String mg1_patternMemoriseHint(String seconds) {
    return 'Mémorise le motif… ⏱ $seconds s';
  }

  @override
  String get mg1_patternRecreate => 'Recrée-le !';

  @override
  String mg1_patternCorrect(int percent) {
    return '✨ $percent% correct !';
  }

  @override
  String mg1_patternTryAgain(int percent) {
    return '💔 $percent% — réessaie';
  }

  @override
  String mg1_patternScoreboard(
    int roundsWon,
    int roundsNeeded,
    int fails,
    int maxFails,
    int percent,
  ) {
    return 'Manches $roundsWon/$roundsNeeded • Ratés $fails/$maxFails • il faut ≥$percent%';
  }

  @override
  String get mg1_patternSubmit => 'Valider';

  @override
  String mg1_patternHint(int roundsNeeded, int percent, int maxMisses) {
    return 'Gagne $roundsNeeded manches avec ≥$percent% de précision • $maxMisses ratés = défaite.';
  }

  @override
  String get mg1_wordCorrect => '✨ Correct !';

  @override
  String mg1_wordCorrectStreak(int streak) {
    return '✨ Correct ! 🔥 x$streak';
  }

  @override
  String mg1_wordWrong(String word) {
    return '💔 Raté — $word';
  }

  @override
  String get mg1_wordUndo => 'Annuler';

  @override
  String mg1_wordProgress(
    int letters,
    int placed,
    int wordsWon,
    int winTarget,
  ) {
    return 'Épelle $letters lettres ($placed/$letters placées) • $wordsWon/$winTarget mots';
  }

  @override
  String mg1_balloonNext(int target) {
    return 'Suivant : $target';
  }

  @override
  String mg1_balloonNextStreak(int target, int streak) {
    return 'Suivant : $target 🔥x$streak';
  }

  @override
  String mg1_balloonHint(int total, int maxMisses) {
    return 'Touche les ballons 1 → $total dans l’ordre • $maxMisses erreurs = défaite';
  }

  @override
  String mg1_balloonHintGold(int total, int maxMisses) {
    return 'Touche les ballons 1 → $total dans l’ordre • $maxMisses erreurs = défaite • ⭐ un ballon doré touché dans le désordre = +1 vie';
  }

  @override
  String mg2_colorRememberOrder(int count) {
    return 'Mémorise l’ordre ! ($count couleurs)';
  }

  @override
  String get mg2_colorReproduceSequence => 'Reproduis la séquence !';

  @override
  String mg2_colorWrongItWas(String color) {
    return 'Raté ! C’était $color';
  }

  @override
  String get mg2_colorIceBlue => 'Bleu glace';

  @override
  String get mg2_colorPink => 'Rose';

  @override
  String get mg2_colorGold => 'Doré';

  @override
  String get mg2_colorMint => 'Menthe';

  @override
  String get mg2_colorPurple => 'Violet';

  @override
  String get mg2_colorOrange => 'Orange';

  @override
  String mg2_mathGetCorrectToWin(int need, int total) {
    return '$need/$total bonnes réponses pour gagner';
  }

  @override
  String get mg2_emojiRemember => 'Mémorise ces emojis !';

  @override
  String get mg2_emojiWasInSequence => 'C’était dans la séquence ?';

  @override
  String get mg2_emojiYes => 'Oui !';

  @override
  String get mg2_emojiNo => 'Non';

  @override
  String mg2_emojiRoundWin(int correct, int total) {
    return '$correct/$total — manche gagnée !';
  }

  @override
  String mg2_emojiRoundMissed(int correct, int total) {
    return '$correct/$total — raté !';
  }

  @override
  String mg2_emojiWinHint(int rounds, int need, int total) {
    return 'Gagne $rounds manches • $need/$total par manche';
  }

  @override
  String mg2_drawTraced(int done, int total) {
    return '$done / $total tracés';
  }

  @override
  String mg2_drawTapDot(int dot) {
    return 'Touche le point $dot pour tracer le cœur !';
  }

  @override
  String get mg2_drawPerfectTrace => 'Traçage parfait !';

  @override
  String get mg2_puzzleSolved => 'Résolu !';

  @override
  String get mg2_puzzleSlideHint =>
      'Fais glisser les tuiles pour les ranger 1 → 8';

  @override
  String mg2_puzzleMoves(int count, int total) {
    return 'Coups : $count / $total';
  }

  @override
  String get mg2_puzzleUndo => 'Annuler';

  @override
  String get mg2_puzzleTapHint =>
      'Touche les tuiles à côté du vide pour les faire glisser';

  @override
  String mg2_spotFound(int found, int total) {
    return '$found / $total trouvées';
  }

  @override
  String get mg2_spotOriginal => 'Original';

  @override
  String get mg2_spotFindDiffs => 'Trouve les différences →';

  @override
  String get mg2_spotTapHint =>
      'Touche les cases de droite qui semblent différentes !';

  @override
  String get mg3_perfect => 'Parfait !';

  @override
  String get mg3_good => 'Bien !';

  @override
  String get mg3_miss => 'Raté !';

  @override
  String get mg3_tooEarly => 'Trop tôt !';

  @override
  String get mg3_tooLate => 'Trop tard !';

  @override
  String get mg3_rhythmTapInstruction =>
      'Touche quand l’anneau atteint la zone blanche !';

  @override
  String mg3_secondsCount(int count) {
    return '$count s';
  }

  @override
  String get mg3_correct => 'Correct !';

  @override
  String mg3_itWasEmoji(String emoji) {
    return 'C’était $emoji';
  }

  @override
  String get mg3_shadowFinalRound =>
      'Manche finale ! Quel emoji se cache dans l’ombre ?';

  @override
  String get mg3_shadowWhichEmoji => 'Quel emoji se cache dans l’ombre ?';

  @override
  String get mg3_notAMatchTryAgain => 'Ce n’est pas une paire — réessaie !';

  @override
  String get mg3_nowTapMatchingHeart =>
      'Maintenant, touche le cœur identique !';

  @override
  String get mg3_tapHeartToStartConnecting =>
      'Touche un cœur pour commencer à relier';

  @override
  String get mg3_colorPink => 'Rose';

  @override
  String get mg3_colorBlue => 'Bleu';

  @override
  String get mg3_colorYellow => 'Jaune';

  @override
  String mg3_correctOfTotal(int correct, int total) {
    return '$correct / $total bonnes réponses';
  }

  @override
  String get mg3_paintEachZoneInstruction =>
      'Peins chaque zone ! 1️⃣ rose · 2️⃣ bleu · 3️⃣ jaune';

  @override
  String get mg3_tapToPaint => 'Touche pour peindre';

  @override
  String mg3_tapStarFirst(int n) {
    return 'Touche ⭐ #$n en premier !';
  }

  @override
  String mg3_tapStarNext(int n) {
    return 'Touche l’étoile #$n ensuite !';
  }

  @override
  String get mg3_complete => 'Terminé !';

  @override
  String get mg3_target => 'Cible :';

  @override
  String get mg3_nowTapAnotherTileToSwap =>
      'Maintenant, touche une autre tuile pour échanger !';

  @override
  String get mg3_tapTileToSelectIt => 'Touche une tuile pour la sélectionner';

  @override
  String get mg4_you => 'Toi';

  @override
  String get mg4_getReady => 'Prépare-toi...';

  @override
  String get mg4_waitForIt => 'Attends... 👀';

  @override
  String get mg4_tapNow => 'TOUCHE MAINTENANT ! ⚡';

  @override
  String get mg4_tooEarlyRound => 'Trop tôt ! 😤 Manche remportée par ta waifu';

  @override
  String get mg4_youWinRound => 'Manche pour toi ! 🎉';

  @override
  String mg4_nameWins(String name) {
    return '$name gagne ! 😏';
  }

  @override
  String mg4_reactionBoth(int playerMs, String name, int waifuMs) {
    return 'Toi $playerMs ms · $name $waifuMs ms';
  }

  @override
  String mg4_reactionWaifuNotTapped(String name, int waifuMs) {
    return '$name $waifuMs ms · tu n’avais pas encore touché';
  }

  @override
  String mg4_reactionWaifuTooEarly(String name, int waifuMs) {
    return '$name $waifuMs ms · trop tôt !';
  }

  @override
  String get mg4_reactionInstruction =>
      'Touche dès que tu vois ⚡ TOUCHE MAINTENANT !';

  @override
  String mg4_cardScore(int playerValue, int waifuValue) {
    return '($playerValue contre $waifuValue)';
  }

  @override
  String mg4_cardWaifuWins(String name, int waifuValue, int playerValue) {
    return '$name gagne ! 😏 ($waifuValue contre $playerValue)';
  }

  @override
  String mg4_cardValue(int value) {
    return '(valeur : $value)';
  }

  @override
  String mg4_isChoosing(String name) {
    return '$name choisit... 🤔';
  }

  @override
  String get mg4_pickYourCard => 'Choisis ta carte !';

  @override
  String get mg4_youChose => 'Tu as choisi :';

  @override
  String mg4_cellsLeftClaimMore(int count, String name) {
    return '$count cases restantes · prends-en plus que $name !';
  }

  @override
  String mg4_numberYouGotIt(int ms) {
    return 'Tu l’as eu ! 🎉 $ms ms';
  }

  @override
  String mg4_numberWaifuFaster(String name, int ms) {
    return '$name a été plus rapide ! 😤 $ms ms';
  }

  @override
  String mg4_tapTarget(int target) {
    return 'Touche : $target';
  }

  @override
  String get mg4_findTapTarget =>
      'Trouve et touche le nombre cible en premier !';

  @override
  String mg4_tapHeartsBeforeName(String name) {
    return 'Touche les cœurs avant $name !';
  }

  @override
  String mg4_tapTileNext(int n) {
    return 'Touche la tuile #$n ensuite !';
  }

  @override
  String get mg4_done => '🎉 Terminé !';

  @override
  String mg4_finishBeforeName(String name) {
    return 'Termine avant $name !';
  }

  @override
  String mg4_tapTileFirst(int n) {
    return 'Touche #$n en premier !';
  }

  @override
  String mg4_nextTile(int n) {
    return 'Suivant : #$n';
  }

  @override
  String mg4_bubbleInstruction(int count) {
    return 'Éclate les bulles dans l’ordre 1 → $count !';
  }

  @override
  String get profile_bondAndStats => 'Lien et statistiques';

  @override
  String get profile_winRate => 'Taux de victoire';

  @override
  String get profile_totalGames => 'Parties jouées au total';

  @override
  String profile_galleryHint(String name) {
    return 'Gagne des parties et visite la Boutique pour collectionner les images de $name.';
  }

  @override
  String get profile_personalityShy => 'Timide et douce';

  @override
  String get profile_personalityTsundere => 'Tsundere';

  @override
  String get profile_personalityFlirty => 'Flirteuse';

  @override
  String get profile_personalityCheerful => 'Joyeuse';

  @override
  String get profile_personalityMysterious => 'Mystérieuse';

  @override
  String get levelmapFreePlay => 'Jeu libre';

  @override
  String get selectNext => 'Suivant ♡';

  @override
  String get selectNextDuoVs1 => 'Suivant ♡  (2 contre 1)';

  @override
  String get selectNextPickRival => 'Suivant ♡  (choisis ta rivale)';

  @override
  String selectLevelWins(int level, int wins) {
    return 'Niv.$level  •  $wins victoires';
  }

  @override
  String get selectPersonalityShy => '🌸 Timide et douce';

  @override
  String get selectPersonalityTsundere => '❄️ Tsundere';

  @override
  String get selectPersonalityFlirty => '🌺 Flirteuse';

  @override
  String get selectPersonalityCheerful => '🌿 Joyeuse';

  @override
  String get selectPersonalityMysterious => '🌙 Mystérieuse';

  @override
  String get configTwoVsOne => '2 contre 1 ♡';

  @override
  String get configVsYou => 'contre toi ♡';

  @override
  String get configPlay => 'Jouer !  ♡';

  @override
  String get configDifficultyEasyName => 'Kawaii Facile';

  @override
  String get configDifficultyNormalName => 'Normal';

  @override
  String get configDifficultyHardName => 'Tsundere — Difficile';

  @override
  String get configDifficultyEasyDesc => 'Détendu et amusant';

  @override
  String get configDifficultyNormalDesc => 'Un défi équilibré';

  @override
  String get configDifficultyHardDesc => 'Sans pitié — tu oses ?';

  @override
  String get freeMemoryMatch => 'Jeu de mémoire';

  @override
  String get freeSimonSays => 'Simon';

  @override
  String get freeHeartCatch => 'Attrape-cœurs';

  @override
  String get freeTapRush => 'Tap Rush';

  @override
  String get freePatternMirror => 'Miroir de motifs';

  @override
  String get freeWordScramble => 'Mots mélangés';

  @override
  String get freeBalloonPop => 'Ballons à éclater';

  @override
  String get freeColorChain => 'Chaîne de couleurs';

  @override
  String get freeMathSprint => 'Sprint maths';

  @override
  String get freeEmojiSequence => 'Séquence d’emojis';

  @override
  String get game_youLabel => 'Toi';

  @override
  String get game_powerUsed => 'Utilisé';

  @override
  String get game_powerPeek => 'Jeter un œil ✨';

  @override
  String get game_powerFreeze => 'Gel ❄️';

  @override
  String get game_powerSwap => 'Échange ♻️';

  @override
  String get game_powerDouble => 'Double ♡♡';

  @override
  String get game_powerOracle => 'Oracle 🔮';

  @override
  String get game_powerDefault => 'Pouvoir ✨';

  @override
  String get game_secondsSuffix => ' s';

  @override
  String result_shareWinText(String name, String emoji) {
    return 'Je viens de battre $name $emoji dans My Waifu Playground ! ♡';
  }

  @override
  String result_sharePlayText(String name, String emoji) {
    return 'Je joue à My Waifu Playground avec $name $emoji ! ♡';
  }

  @override
  String result_fallbackWin(String emoji) {
    return '$emoji Tu es incroyable ! Je te battrai la prochaine fois... ♡';
  }

  @override
  String result_fallbackDraw(String emoji) {
    return '$emoji Égalité ! On est parfaitement assortis~ ♡';
  }

  @override
  String result_fallbackLose(String emoji) {
    return '$emoji Meilleure chance la prochaine fois ! Je serai là à t’attendre ♡';
  }

  @override
  String gift_shareUnlocked(String name, String emoji) {
    return 'Je viens de débloquer une image de $name dans My Waifu Playground ! $emoji';
  }

  @override
  String get gift_openBoxSemantics => 'Ouvrir le coffret cadeau';

  @override
  String get store_allFilter => 'Tout';

  @override
  String get store_shareText => '✨ Galerie de mes waifus';

  @override
  String get store_permissionDeniedBody =>
      'L’accès à la galerie a été refusé. Pour enregistrer des images, va dans :\n\nParamètres → Applications → My Waifus TTT → Autorisations → Photos / Médias\n\net autorise l’accès.';

  @override
  String get store_ownedBadge => '♡ À toi';

  @override
  String get store_freeLabel => 'Gratuit';

  @override
  String get waifus_personalityShy => 'Timide';

  @override
  String get waifus_personalityTsundere => 'Tsundere';

  @override
  String get waifus_personalityFlirty => 'Flirteuse';

  @override
  String get waifus_personalityCheerful => 'Joyeuse';

  @override
  String get waifus_personalityMysterious => 'Mystérieuse';

  @override
  String get waifus_profile => 'Profil';

  @override
  String get history_win => 'Victoire';

  @override
  String get history_loss => 'Défaite';

  @override
  String history_minutesAgo(int count) {
    return 'il y a $count min';
  }

  @override
  String history_hoursAgo(int count) {
    return 'il y a $count h';
  }

  @override
  String history_daysAgo(int count) {
    return 'il y a $count jours';
  }

  @override
  String get history_yesterday => 'Hier';

  @override
  String get shell_typeDrawTrace => 'Traçage';

  @override
  String get shell_typePuzzleSlide => 'Puzzle coulissant';

  @override
  String get shell_typeSpotDiff => 'Trouve les différences';

  @override
  String get shell_typeRhythmTap => 'Rythme';

  @override
  String get shell_typeShadowMatch => 'Appariement d’ombres';

  @override
  String get shell_typeHeartConnect => 'Cœurs à relier';

  @override
  String get shell_typeColorPaint => 'Peinture de couleurs';

  @override
  String get shell_typeStarTrace => 'Étoiles à tracer';

  @override
  String get shell_typeWaifuPuzzle => 'Puzzle waifu';

  @override
  String get shell_typeBubbleFloat => 'Bulles flottantes';

  @override
  String get shell_typeReactionDuel => 'Duel de réflexes';

  @override
  String get shell_typeColorTerritory => 'Territoire de couleurs';

  @override
  String get shell_typeCardBattle => 'Bataille de cartes';

  @override
  String get shell_typeNumberDuel => 'Duel de nombres';

  @override
  String get shell_typeWhackBattle => 'Frappes express';

  @override
  String get shell_typeTileRace => 'Course de tuiles';

  @override
  String get lvlTitle1 => 'Dessine son cœur ✏️';

  @override
  String get lvlTitle2 => 'Pétales mémoire 🃏';

  @override
  String get lvlTitle3 => 'Observation d\'étoiles ⭐';

  @override
  String get lvlTitle4 => 'Pluie de cerisiers ♥';

  @override
  String get lvlTitle5 => 'Trouve les différences 🔍';

  @override
  String get lvlTitle6 => 'Fleurs arc-en-ciel 🎨';

  @override
  String get lvlTitle7 => 'Jardin de bulles 🫧';

  @override
  String get lvlTitle8 => 'Tempête de pétales ⚡';

  @override
  String get lvlTitle9 => 'Mosaïque waifu 🖼️';

  @override
  String get lvlTitle10 => 'Suis son rythme 🎵';

  @override
  String get lvlTitle11 => 'Plus rapide que Sakura ⚤️';

  @override
  String get lvlTitle12 => 'Territoire de pétales 🗺️';

  @override
  String get lvlTitle13 => 'Bataille fleurie 🃏';

  @override
  String get lvlTitle14 => 'Compte les pétales 🔢';

  @override
  String get lvlTitle15 => 'Tape la fleur 🐹';

  @override
  String get lvlTitle16 => 'Course aux fleurs 🏁';

  @override
  String get lvlTitle17 => 'Rythme cerisier 🥁';

  @override
  String get lvlTitle18 => 'Miroir de pétales 🔮';

  @override
  String get lvlTitle19 => 'Mots en fleurs 🔤';

  @override
  String get lvlTitle20 => 'Maths fleuries 🔢';

  @override
  String get lvlTitle21 => 'Puzzle de glace 🧩';

  @override
  String get lvlTitle22 => 'Mots gelés 🔤';

  @override
  String get lvlTitle23 => 'Silhouette d\'ombre 🌑';

  @override
  String get lvlTitle24 => 'Calculs glacés 🔢';

  @override
  String get lvlTitle25 => 'Constellation de cœurs 💕';

  @override
  String get lvlTitle26 => 'Grille de givre 🔮';

  @override
  String get lvlTitle27 => 'Rythme de glace 🥁';

  @override
  String get lvlTitle28 => 'Émojis d\'hiver 😺';

  @override
  String get lvlTitle29 => 'Toile de glace 🖌️';

  @override
  String get lvlTitle30 => 'Éclate les boules de neige 🎈';

  @override
  String get lvlTitle31 => 'Réflexe glacé ⚤️';

  @override
  String get lvlTitle32 => 'Territoire gelé 🗺️';

  @override
  String get lvlTitle33 => 'Duel de flocons 🃏';

  @override
  String get lvlTitle34 => 'Chiffres de givre 🔢';

  @override
  String get lvlTitle35 => 'Bataille de boules de neige 🐹';

  @override
  String get lvlTitle36 => 'Course dans le blizzard 🏁';

  @override
  String get lvlTitle37 => 'Cœurs de cristal ♥';

  @override
  String get lvlTitle38 => 'Différences d\'hiver 🔍';

  @override
  String get lvlTitle39 => 'Cartes de glace 🃏';

  @override
  String get lvlTitle40 => 'Séquence de givre 🎵';

  @override
  String get lvlTitle41 => 'Pluie de cœurs ♥';

  @override
  String get lvlTitle42 => 'Éclate les ballons 🎈';

  @override
  String get lvlTitle43 => 'Le gribouillis d\'Hana ✏️';

  @override
  String get lvlTitle44 => 'Taps éclair ⚡';

  @override
  String get lvlTitle45 => 'Émojis fleuris 😺';

  @override
  String get lvlTitle46 => 'Le jardin d\'Hana 🃏';

  @override
  String get lvlTitle47 => 'Couleurs de pétales 🎨';

  @override
  String get lvlTitle48 => 'Grille du jardin 🔮';

  @override
  String get lvlTitle49 => 'Le rythme d\'Hana 🎵';

  @override
  String get lvlTitle50 => 'Maths des fleurs 🔢';

  @override
  String get lvlTitle51 => 'Réflexe pétales ⚤️';

  @override
  String get lvlTitle52 => 'Conquête du jardin 🗺️';

  @override
  String get lvlTitle53 => 'Cartes fleuries 🃏';

  @override
  String get lvlTitle54 => 'Chiffres des fleurs 🔢';

  @override
  String get lvlTitle55 => 'Tape dans le jardin 🐹';

  @override
  String get lvlTitle56 => 'Course fleurie 🏁';

  @override
  String get lvlTitle57 => 'Le puzzle d\'Hana 🧩';

  @override
  String get lvlTitle58 => 'Mots en bouquet 🔤';

  @override
  String get lvlTitle59 => 'Différences du jardin 🔍';

  @override
  String get lvlTitle60 => 'Jardin d\'étoiles ⭐';

  @override
  String get lvlTitle61 => 'Cercles éclair ⚡';

  @override
  String get lvlTitle62 => 'Toile électrique 🖌️';

  @override
  String get lvlTitle63 => 'Rythme et séquence 🎵';

  @override
  String get lvlTitle64 => 'Émojis de scène 😺';

  @override
  String get lvlTitle65 => 'Les cartes de Miku 🃏';

  @override
  String get lvlTitle66 => 'Folies de ballons 🎈';

  @override
  String get lvlTitle67 => 'Miroir en circuit 🔮';

  @override
  String get lvlTitle68 => 'Cœurs des fans ♥';

  @override
  String get lvlTitle69 => 'Maths de scène 🔢';

  @override
  String get lvlTitle70 => 'Paroles mélangées 🔤';

  @override
  String get lvlTitle71 => 'Réaction sur scène ⚤️';

  @override
  String get lvlTitle72 => 'Territoire de la scène 🗺️';

  @override
  String get lvlTitle73 => 'Duel de cartes des fans 🃏';

  @override
  String get lvlTitle74 => 'Chiffres d\'idole 🔢';

  @override
  String get lvlTitle75 => 'Frappe au concert 🐹';

  @override
  String get lvlTitle76 => 'Course de setlist 🏁';

  @override
  String get lvlTitle77 => 'Bulles de scène 🪷';

  @override
  String get lvlTitle78 => 'Cœurs néon 💕';

  @override
  String get lvlTitle79 => 'Ombres des coulisses 🌑';

  @override
  String get lvlTitle80 => 'L\'autographe de Miku ✏️';

  @override
  String get lvlTitle81 => 'Rythme lunaire 🥁';

  @override
  String get lvlTitle82 => 'Puzzle au clair de lune 🧩';

  @override
  String get lvlTitle83 => 'Trouve l\'ombre 🔍';

  @override
  String get lvlTitle84 => 'Silhouette sombre 🌑';

  @override
  String get lvlTitle85 => 'Cœurs lunaires 💕';

  @override
  String get lvlTitle86 => 'Constellation ⭐';

  @override
  String get lvlTitle87 => 'Le portrait de Rei 🖼️';

  @override
  String get lvlTitle88 => 'Bulles du vide 🫧';

  @override
  String get lvlTitle89 => 'Toile au clair de lune 🖌️';

  @override
  String get lvlTitle90 => 'L\'interlude de Rei ✏️';

  @override
  String get lvlTitle91 => 'Réflexe lunaire ⚤️';

  @override
  String get lvlTitle92 => 'Territoire au clair de lune 🗺️';

  @override
  String get lvlTitle93 => 'Cartes sombres 🃏';

  @override
  String get lvlTitle94 => 'Chiffres de nuit 🔢';

  @override
  String get lvlTitle95 => 'Frappe lunaire 🐹';

  @override
  String get lvlTitle96 => 'Course de l\'éclipse 🏁';

  @override
  String get lvlTitle97 => 'Cœurs lunaires tombants ♥';

  @override
  String get lvlTitle98 => 'Mélodie sombre 🎵';

  @override
  String get lvlTitle99 => 'Lettres de nuit 🔤';

  @override
  String get lvlTitle100 => 'La grande finale de Rei 🎈';

  @override
  String get storeItem_sakura_bg_default_name => 'Jardin de Sakura';

  @override
  String get storeItem_sakura_bg_default_desc =>
      'De douces fleurs de cerisier qui tombent lentement. Déverrouillé dès le départ.';

  @override
  String get storeItem_sakura_bg_moon_name => 'Pétales au clair de lune';

  @override
  String get storeItem_sakura_bg_moon_desc =>
      'Sakura sous un doux clair de lune. Mystérieuse et adorable.';

  @override
  String get storeItem_sakura_bg_rainy_name => 'Floraison sous la pluie';

  @override
  String get storeItem_sakura_bg_rainy_desc =>
      'Des pétales qui tombent dans une douce pluie de printemps. Une beauté douce-amère.';

  @override
  String get storeItem_sakura_bg_bedroom_name => 'La chambre de Sakura';

  @override
  String get storeItem_sakura_bg_bedroom_desc =>
      'Un aperçu de sa chambre douillette pleine de fleurs. Très personnel.';

  @override
  String get storeItem_yuki_bg_default_name => 'Lac gelé';

  @override
  String get storeItem_yuki_bg_default_desc =>
      'Un lac gelé parfaitement immobile qui reflète le ciel d\'hiver.';

  @override
  String get storeItem_yuki_bg_snowfall_name => 'Chute de neige silencieuse';

  @override
  String get storeItem_yuki_bg_snowfall_desc =>
      'La neige qui tombe doucement dans le crépuscule bleu pâle.';

  @override
  String get storeItem_yuki_bg_aurora_name => 'Nuit d\'aurore';

  @override
  String get storeItem_yuki_bg_aurora_desc =>
      'Des aurores boréales qui dansent dans le ciel sombre de l\'hiver. Époustouflant.';

  @override
  String get storeItem_yuki_bg_secret_name => 'Le secret de Yuki';

  @override
  String get storeItem_yuki_bg_secret_desc =>
      'Une scène chaleureuse et intime qu\'elle n\'admettrait jamais de t\'avoir montrée.';

  @override
  String get storeItem_hana_bg_default_name => 'Floraison tropicale';

  @override
  String get storeItem_hana_bg_default_desc =>
      'Des fleurs tropicales éclatantes sous la douce lumière de l\'après-midi.';

  @override
  String get storeItem_hana_bg_sunset_name => 'Coucher de soleil doré';

  @override
  String get storeItem_hana_bg_sunset_desc =>
      'La douce lueur du coucher de soleil, parfaite pour une soirée romantique.';

  @override
  String get storeItem_hana_bg_pool_name => 'Piscine secrète';

  @override
  String get storeItem_hana_bg_pool_desc =>
      'Une piscine cachée entourée de fleurs exotiques. Très invitante.';

  @override
  String get storeItem_hana_bg_boudoir_name => 'Le boudoir d\'Hana';

  @override
  String get storeItem_hana_bg_boudoir_desc =>
      'Son espace rien qu\'à elle, plein de chaleur et de mystère.';

  @override
  String get storeItem_miku_bg_default_name => 'Rêves de pré';

  @override
  String get storeItem_miku_bg_default_desc =>
      'Un pré lumineux et joyeux débordant de fleurs sauvages.';

  @override
  String get storeItem_miku_bg_festival_name => 'Festival d\'été';

  @override
  String get storeItem_miku_bg_festival_desc =>
      'Lanternes et feux d\'artifice par une chaude nuit d\'été.';

  @override
  String get storeItem_miku_bg_rainbows_name => 'Monde arc-en-ciel';

  @override
  String get storeItem_miku_bg_rainbows_desc =>
      'Aussi éclatant et coloré que Miku elle-même.';

  @override
  String get storeItem_miku_bg_cozy_name => 'Coin douillet';

  @override
  String get storeItem_miku_bg_cozy_desc =>
      'Son petit coin joyeux du monde. Plein de bonne humeur.';

  @override
  String get storeItem_rei_bg_default_name => 'Crépuscule violet';

  @override
  String get storeItem_rei_bg_default_desc =>
      'La transition entre le jour et la nuit, peinte en violet.';

  @override
  String get storeItem_rei_bg_stars_name => 'Observatoire d\'étoiles';

  @override
  String get storeItem_rei_bg_stars_desc =>
      'Une vue du cosmos depuis un toit. Contemplatif.';

  @override
  String get storeItem_rei_bg_void_name => 'Le Vide intermédiaire';

  @override
  String get storeItem_rei_bg_void_desc =>
      'Un espace liminal. Beau et légèrement troublant.';

  @override
  String get storeItem_rei_bg_sanctum_name => 'Le sanctuaire de Rei';

  @override
  String get storeItem_rei_bg_sanctum_desc =>
      'Son espace le plus privé. Elle te fait confiance pour y entrer.';

  @override
  String get settingsTitle => 'Réglages';

  @override
  String get settingsMusic => 'Musique';

  @override
  String get settingsSoundEffects => 'Effets sonores';

  @override
  String get settingsVibration => 'Vibration';

  @override
  String get settingsNotifications => 'Notifications';

  @override
  String get notifPromptTitle => 'Rappels de jeu';

  @override
  String notifPromptBody(String name) {
    return 'Veux-tu que $name te rappelle de venir jouer ?';
  }

  @override
  String get notifEnable => 'Activer';

  @override
  String get notifNotNow => 'Pas maintenant';

  @override
  String get notifDeniedBody =>
      'Les notifications sont désactivées. Autorise-les dans Réglages > Apps > My Waifu Playground > Notifications.';
}
