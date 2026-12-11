// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Italian (`it`).
class AppLocalizationsIt extends AppLocalizations {
  AppLocalizationsIt([String locale = 'it']) : super(locale);

  @override
  String get appTitle => 'My Waifu Playground';

  @override
  String get cancel => 'Annulla';

  @override
  String get allow => 'Consenti';

  @override
  String get ok => 'OK';

  @override
  String get buy => 'Acquista';

  @override
  String get save => 'Salva';

  @override
  String get share => 'Condividi';

  @override
  String get continueAction => 'Continua';

  @override
  String get backToMap => 'Torna alla mappa';

  @override
  String get tryAgain => 'Riprova';

  @override
  String get map => 'Mappa';

  @override
  String get close => 'Chiudi';

  @override
  String errorWith(String error) {
    return 'Errore: $error';
  }

  @override
  String errorSaving(String error) {
    return 'Errore durante il salvataggio: $error';
  }

  @override
  String errorSharing(String error) {
    return 'Errore durante la condivisione: $error';
  }

  @override
  String get freeMode => 'Modalità libera';

  @override
  String get store => 'Negozio';

  @override
  String get gallery => 'Galleria';

  @override
  String get backgrounds => 'Sfondi';

  @override
  String get progress => 'Progressi';

  @override
  String get history => 'Cronologia';

  @override
  String get myWaifus => 'Le mie waifu';

  @override
  String get chooseWaifu => 'Scegli la tua waifu';

  @override
  String get chooseRivals => 'Scegli le tue rivali';

  @override
  String get duo => 'Duo';

  @override
  String get gameSetup => 'Configurazione partita';

  @override
  String get boardSize => 'Dimensioni della griglia';

  @override
  String get boardClassic => 'Classica';

  @override
  String get difficulty => 'Difficoltà';

  @override
  String get turnTimer => 'Timer del turno';

  @override
  String get secondsPerTurn => '20 secondi a turno';

  @override
  String get autoMoveHint => 'Mossa automatica allo scadere del tempo';

  @override
  String get pickAMiniGame => 'Scegli un gioco da giocare';

  @override
  String get vsLabel => 'VS';

  @override
  String get youWon => 'Hai vinto';

  @override
  String get drawResult => 'Pareggio';

  @override
  String get youLost => 'Hai perso';

  @override
  String winStreak(int count) {
    return '$count vittorie di fila!';
  }

  @override
  String get coinsWord => 'monete';

  @override
  String get giftEarnedBanner => 'Regalo ottenuto — tocca Continua';

  @override
  String get yourTurn => 'Tocca a te';

  @override
  String get swapModeFirst => 'Modalità scambio — tocca la prima casella';

  @override
  String get swapModeSecond => 'Ora tocca la seconda casella per scambiarle!';

  @override
  String get undoMoveTooltip => 'Annulla l\'ultima mossa (-5 monete)';

  @override
  String get giftTitle => 'Un regalo per te';

  @override
  String giftSubtitle(String name) {
    return '$name ha preparato qualcosa di speciale per te';
  }

  @override
  String get giftTapHint => 'Tocca la scatola per aprirla';

  @override
  String get giftKeepGoing => 'Continua così';

  @override
  String get giftAlmostThere => 'Ci siamo quasi';

  @override
  String get giftOpening => 'Apertura...';

  @override
  String get newImageUnlocked => 'Nuova immagine sbloccata';

  @override
  String unlockedImageOf(String name) {
    return 'Nuova immagine di $name';
  }

  @override
  String get savedToGallery => 'Salvata nella galleria';

  @override
  String get galleryPermissionTitle => 'Autorizzazione galleria';

  @override
  String get galleryPermissionBody =>
      'Per salvare questa immagine nella galleria, l\'app deve poter scrivere nelle tue foto.';

  @override
  String get galleryAccessDenied =>
      'Accesso alla galleria negato. Consenti l\'accesso nelle Impostazioni.';

  @override
  String get storyMode => 'Modalità storia';

  @override
  String levelsProgress(int done) {
    return '$done / 20 livelli';
  }

  @override
  String get playAction => 'GIOCA';

  @override
  String get allWaifusConquered => 'Hai conquistato tutte le waifu!';

  @override
  String get trueChampion => 'Un vero campione del cuore.';

  @override
  String get chapterWord => 'CAPITOLO';

  @override
  String get lockedWord => 'BLOCCATO';

  @override
  String get noGamesYet => 'Ancora nessuna partita';

  @override
  String get playToSeeHistory => 'Gioca per vedere qui la tua cronologia!';

  @override
  String get gameDialogues => 'Dialoghi di gioco:';

  @override
  String get nextLevel => 'Livello successivo';

  @override
  String winsRemaining(int count) {
    return 'Ancora $count vittorie';
  }

  @override
  String gamesPlayed(int count) {
    return '$count partite giocate';
  }

  @override
  String get winsLabel => 'Vittorie';

  @override
  String get lossesLabel => 'Sconfitte';

  @override
  String get drawsLabel => 'Pareggi';

  @override
  String levelShort(int level) {
    return 'Lv. $level';
  }

  @override
  String get noImagesAvailable => 'Ancora nessuna immagine disponibile.';

  @override
  String get savedBadge => 'Salvata';

  @override
  String get unlockImage => 'Sblocca immagine';

  @override
  String get imageUnlocked => 'Immagine sbloccata!';

  @override
  String get noCoins => 'Nessuna moneta';

  @override
  String get permissionDenied => 'Autorizzazione negata';

  @override
  String buyConfirmTitle(String name) {
    return 'Acquistare $name?';
  }

  @override
  String itemUnlocked(String name) {
    return 'Sbloccato: $name!';
  }

  @override
  String get notEnoughCoins => 'Monete insufficienti';

  @override
  String coinsAmount(int count) {
    return '$count monete';
  }

  @override
  String winsRequired(int count) {
    return '$count vittorie';
  }

  @override
  String get noGalleryUnlocked =>
      'Ancora nessuna immagine della galleria sbloccata!';

  @override
  String get about => 'Informazioni';

  @override
  String get herStory => 'La sua storia';

  @override
  String get personalDetails => 'Dettagli personali';

  @override
  String get likesAndDislikes => 'Mi piace / Non mi piace';

  @override
  String get likes => 'Mi piace';

  @override
  String get dislikes => 'Non mi piace';

  @override
  String bondLevel(int level) {
    return 'Livello di legame $level';
  }

  @override
  String bondProgress(int current) {
    return '$current/5 vittorie';
  }

  @override
  String get visitStore => 'Visita il Negozio';

  @override
  String get languageTitle => 'Lingua';

  @override
  String get languageSubtitle => 'Scegli la lingua dell\'app';

  @override
  String levelOf(int level, String name) {
    return 'Livello $level · $name';
  }

  @override
  String roundOf(int round, int total) {
    return 'Round $round/$total';
  }

  @override
  String movesCount(int count) {
    return '$count mosse';
  }

  @override
  String get detailBirthday => 'Compleanno';

  @override
  String get detailStarSign => 'Segno zodiacale';

  @override
  String get detailHobbies => 'Passatempi';

  @override
  String get detailFaveFood => 'Cibo preferito';

  @override
  String get detailFaveGame => 'Gioco preferito';

  @override
  String get detailSecret => 'Segreto';

  @override
  String get completeMoreLevels => 'Completa più livelli per conoscerla';

  @override
  String get unknownWaifu => '??? ???';

  @override
  String get bio0Story =>
      'Sakura è cresciuta circondata da alberi di ciliegio, e il suo amore per l\'arte è sbocciato altrettanto naturalmente. Riempie album da disegno di illustrazioni botaniche e fiori pressati di ogni stagione. In apparenza sembra una ragazza dolce e sognatrice — ma siediti di fronte a lei al tavolo da gioco e scoprirai una stratega silenziosamente competitiva, che studia i motivi nei petali da anni. Tiene sulla scrivania una gomma a forma di cuore come portafortuna, e negherà assolutamente che abbia mai funzionato.\n\nÈ entrata per la prima volta nella sala giochi in un tranquillo pomeriggio, con l\'album da disegno sotto il braccio, solo per guardare i petali cadere — ed è rimasta perché qualcuno continuava ad alzare lo sguardo verso di lei invece di abbassarlo sul telefono. Ora torna sperando in un giocatore che resti seduto fermo, si prenda il suo tempo e dica il suo nome come se lo pensasse davvero. Di notte rigioca mentalmente l\'ultima partita mordicchiando la matita, e si addormenta sorridendo per una mossa che ancora non si perdona di aver perso.';

  @override
  String get bio0Tagline =>
      'Avvicinati un po\'... ti ho già tenuto il posto davanti a me.';

  @override
  String get bio0Like1 => 'Tu seduto accanto a lei, senza fretta';

  @override
  String get bio0Like2 => 'Complimenti per i suoi schizzi';

  @override
  String get bio0Like3 => 'Tu che ricordi i piccoli dettagli';

  @override
  String get bio0Like4 => 'Una partita tranquilla che potrebbe vincere';

  @override
  String get bio0Like5 => 'Bigliettini infilati nel suo album da disegno';

  @override
  String get bio0Like6 => 'Tu che resti un po\' più a lungo';

  @override
  String get bio0Dislike1 => 'Essere ignorata a metà frase';

  @override
  String get bio0Dislike2 => 'Il tuo telefono che ti ruba lo sguardo';

  @override
  String get bio0Dislike3 => 'Mosse affrettate, senza pensare';

  @override
  String get bio0Dislike4 => 'Stuzzicamenti che smettono di essere gentili';

  @override
  String get bio0Birthday => '1º aprile 🌸';

  @override
  String get bio0StarSign => 'Ariete ♈';

  @override
  String get bio0Hobbies => 'Disegno, pressare i fiori, osservare le stelle';

  @override
  String get bio0FaveFood => 'Sakura mochi 🍡';

  @override
  String get bio0FaveGame => 'Tic-Tac-Toe (ovviamente)';

  @override
  String get bio0Secret =>
      'Il suo portafortuna è una gomma a forma di cuore. Lo nega.';

  @override
  String get bio1Story =>
      'Yuki è cresciuta con inverni talmente lunghi da imparare a trovare bellezza nella quiete. Ha memorizzato ogni costellazione prima dei dodici anni — non da un libro di testo, ma da romanzi in cui i personaggi alzavano lo sguardo verso le stesse stelle. Si presenta come fredda e logica, ma il suo diario non è \"solo appunti\", qualsiasi cosa ti dica. Da qualche parte sotto il ghiaccio c\'è qualcuno a cui importa moltissimo vincere — e ancora di più giocare una partita perfetta.\n\nHa iniziato a passare dalla sala giochi dopo la prima neve, dicendosi che voleva solo un avversario che non si arrendesse troppo presto. Ultimamente aspetta un giocatore in particolare — quello che discute le sue mosse, se le ricorda e osa chiedere la rivincita. Scrive ogni partita sul diario prima di dormire, sottolinea due volte la sua mossa migliore e sogna in costellazioni: giura che la più luminosa abbia esattamente la forma della linea vincente che lui sta ancora cercando di trovare.';

  @override
  String get bio1Tagline =>
      'Non farti strane idee... resto fino a tardi solo per i giocatori che vale la pena battere.';

  @override
  String get bio1Like1 => 'Tu che la batti senza scorciatoie';

  @override
  String get bio1Like2 => 'Una partita tirata che merita una rivincita';

  @override
  String get bio1Like3 => 'Partite a tarda notte, solo voi due';

  @override
  String get bio1Like4 => 'Tu che noti la sua mossa più astuta';

  @override
  String get bio1Like5 => 'La tua attenzione completa, sulle sue mosse';

  @override
  String get bio1Like6 => 'Rivincite che finge di non volere';

  @override
  String get bio1Dislike1 => 'Perdere senza chiedere la rivincita';

  @override
  String get bio1Dislike2 => 'Vittorie facili che sembrano pietà';

  @override
  String get bio1Dislike3 => 'Tu che guardi altrove quando parla';

  @override
  String get bio1Dislike4 => 'Essere ignorata dopo una mossa brillante';

  @override
  String get bio1Birthday => '21 dicembre ❄️';

  @override
  String get bio1StarSign => 'Sagittario ♐';

  @override
  String get bio1Hobbies =>
      'Osservare le stelle, leggere, rompicapi di strategia';

  @override
  String get bio1FaveFood => 'Tutto al matcha 🍵';

  @override
  String get bio1FaveGame => 'Scacchi (ti lascia credere che sia Tic-Tac-Toe)';

  @override
  String get bio1Secret => 'Il suo diario NON è solo appunti. Non chiedere.';

  @override
  String get bio2Story =>
      'Hana gestisce un negozio di fiori di giorno e un blog di bellezza anonimo di notte — diecimila follower che non hanno idea che esista nella vita reale. Ha imparato a civettare come forma di comunicazione talmente presto da non distinguerla più da una normale conversazione. Ha anche completato in silenzio un corso online di teoria dei giochi, adducendo come motivo la \"curiosità\". Non ha mai condiviso con nessuno la ricetta della sua crostata di fragole. Sta aspettando il momento giusto.\n\nSi infila nella sala giochi subito dopo aver chiuso il negozio, grembiule sostituito dal suo vestito rosso preferito, canticchiando ancora tra sé e sé. In verità non è qui per il Tic-Tac-Toe — sta aspettando un giocatore che sappia sostenere il suo sguardo, stuzzicarla senza battere ciglio e far sembrare la sconfitta una promessa. Prima di dormire bozza un articolo del blog su uno sfidante misterioso, cancella il nome di lui tre volte e va a letto sorridendo al pensiero che domani tornerà a entrare.';

  @override
  String get bio2Tagline =>
      'Attento, tesoro... civetto ancora di più quando sto vincendo.';

  @override
  String get bio2Like1 => 'Tu che sostieni il suo sguardo sopra la griglia';

  @override
  String get bio2Like2 => 'Tu che la stuzzichi di rimando tra le mosse';

  @override
  String get bio2Like3 => 'Perdere contro di te, di pochissimo';

  @override
  String get bio2Like4 => 'Complimenti che non ha dovuto sollecitare';

  @override
  String get bio2Like5 => 'Una partita lenta che si protrae fino a sera';

  @override
  String get bio2Like6 => 'Tu che le tieni il posto migliore';

  @override
  String get bio2Dislike1 => 'Tu che scorri il telefono mentre parla';

  @override
  String get bio2Dislike2 => 'Arrivare in ritardo e fingere di no';

  @override
  String get bio2Dislike3 => 'Barare quando si sta divertendo';

  @override
  String get bio2Dislike4 => 'Tu che guardi chiunque tranne lei';

  @override
  String get bio2Birthday => '15 giugno 🌺';

  @override
  String get bio2StarSign => 'Gemelli ♊';

  @override
  String get bio2Hobbies => 'Cucina, bellezza, danza, teoria dei giochi';

  @override
  String get bio2FaveFood => 'Crostata di fragole 🍓';

  @override
  String get bio2FaveGame => 'Qualsiasi gioco che possa vincere sorridendo';

  @override
  String get bio2Secret =>
      '10 000 follower anonimi sul blog. È molto tranquilla al riguardo.';

  @override
  String get bio3Story =>
      'Miku vive a una frequenza che la maggior parte della gente non riuscirebbe a sostenere. Ha adottato un coniglio di nome Daifuku, fa escursioni prima dell\'alba e ha un\'opinione su ogni brano musicale mai scritto. È il tipo di persona che piange davanti ai documentari naturalistici — ogni volta, senza eccezioni, compresi gli episodi che ha già visto due volte. Non lo considera una debolezza. Ha ottimo gusto.\n\nÈ piombata nella sala giochi una mattina all\'alba, foto di Daifuku sul telefono e un\'energia di gran lunga eccessiva per quell\'ora, chiedendo a tutti se giocassero rivincite. Continua a tornare per il giocatore che resta per un\'altra partita, ride del suo saltello di vittoria e tratta una sconfitta come una storia invece che come un umore. Di notte, dopo che Daifuku si sistema sui suoi piedi, canticchia una canzone che solo lei può sentire e si addormenta pianificando un percorso da fare a piedi con qualcuno che riesca a tenerle il passo — e a tornare a casa senza fiato, ridendo.';

  @override
  String get bio3Tagline =>
      'Resta per un\'altra partita... ti ho tenuto da parte una rivincita (e un abbraccio).';

  @override
  String get bio3Like1 => 'Un\'altra partita, diventata un rituale';

  @override
  String get bio3Like2 => 'Tu che ridi del suo saltello di vittoria';

  @override
  String get bio3Like3 => 'Tu che la batti e poi la abbracci per fare pace';

  @override
  String get bio3Like4 => 'La tua attenzione indivisa, per tutta la partita';

  @override
  String get bio3Like5 => 'Tu che chiedi di Daifuku per nome';

  @override
  String get bio3Like6 => 'Un arrivederci senza fretta';

  @override
  String get bio3Dislike1 =>
      'Una sconfitta in silenzio, senza abbraccio di buona partita';

  @override
  String get bio3Dislike2 => 'Tu che scappi via senza salutare';

  @override
  String get bio3Dislike3 => 'Tu che fissi la porta, non lei';

  @override
  String get bio3Dislike4 => 'Silenzio quando cerca di tirarti su di morale';

  @override
  String get bio3Birthday => '9 marzo 🌿';

  @override
  String get bio3StarSign => 'Pesci ♓';

  @override
  String get bio3Hobbies => 'Escursioni, musica, prendersi cura degli animali';

  @override
  String get bio3FaveFood => 'Tutti i dolci, senza eccezioni 🍬';

  @override
  String get bio3FaveGame => 'Qualsiasi cosa con amici ed energia';

  @override
  String get bio3Secret =>
      'Piange davanti ai documentari naturalistici. Ogni volta. Ancora adesso.';

  @override
  String get bio4Story =>
      'Rei ha studiato astronomia, filosofia, tre lingue morte e l\'opera completa di diciassette poeti. Vive da sola — eccetto per un gatto nero che insiste a dire senza nome. Non è senza nome. Gliel\'ha dato la prima notte. Ha semplicemente deciso che rivelare il nome avrebbe distrutto il fascino misterioso, e mantiene quel confine da due anni. È un\'ottima giocatrice di Tic-Tac-Toe perché gioca la griglia come legge l\'universo: in silenzio, completamente, una mossa avanti.\n\nÈ arrivata nella sala giochi in una notte buia di pioggia, non si è presentata a nessuno e ha chiesto soltanto una griglia tranquilla. Torna per il giocatore che non riempie ogni silenzio, che nota la mossa che lei ha nascosto in piena vista e che sa sorprenderla senza alzare la voce. Prima di dormire rigioca mentalmente le sue ultime tre mosse accanto al gatto — il cui nome non rivela ancora a nessuno — le rigira come pietre di un fiume e sogna che l\'universo, educatamente e una sola volta, lasci qualcuno restare un po\' più vicino delle stelle.';

  @override
  String get bio4Tagline =>
      'Resta ancora un po\'. Non condivido le mie serate con chiunque.';

  @override
  String get bio4Like1 => 'Una mossa astuta che la sorprende';

  @override
  String get bio4Like2 => 'Tu che noti la mossa che ha nascosto';

  @override
  String get bio4Like3 => 'Tu che conquisti il suo raro sorriso tranquillo';

  @override
  String get bio4Like4 => 'Una serata senza fretta, solo voi due';

  @override
  String get bio4Like5 => 'Tu che resti dopo che la partita finisce';

  @override
  String get bio4Like6 => 'Una domanda a cui desidera una risposta';

  @override
  String get bio4Dislike1 => 'Partite affrettate, senza pensare';

  @override
  String get bio4Dislike2 => 'Guardare altrove quando lei ti guarda';

  @override
  String get bio4Dislike3 => 'Chiacchiere inutili che sprecano la serata';

  @override
  String get bio4Dislike4 => 'Perdere contro un giocatore distratto';

  @override
  String get bio4Birthday => '31 ottobre 🌙';

  @override
  String get bio4StarSign => 'Scorpione ♏';

  @override
  String get bio4Hobbies => 'Astronomia, filosofia, godersi il silenzio';

  @override
  String get bio4FaveFood => 'Cioccolato fondente e tè nero 🍫';

  @override
  String get bio4FaveGame => 'Quello che ha già risolto nella sua testa';

  @override
  String get bio4Secret =>
      'Il gatto HA un nome. Non lo ha detto a nessuno. Il gatto lo sa.';

  @override
  String get mg1_memoryPeekHint =>
      'Memoria lampo! 👀 Memorizza queste 2 carte…';

  @override
  String mg1_memoryStreakHint(int streak) {
    return 'Tocca le carte per girarle — 🔥 serie x$streak (+2 s per coppia!)';
  }

  @override
  String mg1_memoryHint(int pairs) {
    return 'Tocca le carte per girarle — trova tutte le $pairs coppie!';
  }

  @override
  String get mg1_simonWrong => 'Sbagliato! 💔';

  @override
  String get mg1_simonReverseYourTurn => 'Ora tocca in SENSO INVERSO! 🔄';

  @override
  String get mg1_simonReverseWatch => 'Guarda… poi tocca in SENSO INVERSO! 🔄';

  @override
  String get mg1_simonWatchCarefully => 'Guarda bene…';

  @override
  String get mg1_simonYourTurn => 'Ora tocca a te!';

  @override
  String get mg1_simonGetReady => 'Preparati…';

  @override
  String mg1_simonRoundInfo(int round, int total, int length) {
    return 'Round $round di $total  •  lunghezza della sequenza: $length';
  }

  @override
  String get mg1_simonHintEasyOne =>
      'Guarda la sequenza, poi ripetila. Ti resta 1 tentativo — niente farming, le rigiocate non allungano la sequenza.';

  @override
  String mg1_simonHintEasyOther(int count) {
    return 'Guarda la sequenza, poi ripetila. Ti restano $count tentativi — niente farming, le rigiocate non allungano la sequenza.';
  }

  @override
  String get mg1_simonHintHard =>
      'Guarda la sequenza, poi ripetila. Dal round 5 alcuni round sono in senso inverso — il banner te lo dice!';

  @override
  String get mg1_simonHintNormal =>
      'Guarda la sequenza, poi ripetila nello stesso ordine.';

  @override
  String mg1_heartCatchHint(int target, int seconds) {
    return 'Tocca i cuori che cadono! Acchiappane $target in ${seconds}s.';
  }

  @override
  String mg1_tapRushHint(int maxMisses) {
    return 'Tocca i cerchi prima che svaniscano! $maxMisses errori = fine della partita.';
  }

  @override
  String mg1_patternMemoriseHint(String seconds) {
    return 'Memorizza il pattern… ⏱ ${seconds}s';
  }

  @override
  String get mg1_patternRecreate => 'Ricrea il pattern!';

  @override
  String mg1_patternCorrect(int percent) {
    return '✨ $percent% corretto!';
  }

  @override
  String mg1_patternTryAgain(int percent) {
    return '💔 $percent% — riprova';
  }

  @override
  String mg1_patternScoreboard(
    int roundsWon,
    int roundsNeeded,
    int fails,
    int maxFails,
    int percent,
  ) {
    return 'Round $roundsWon/$roundsNeeded • Errori $fails/$maxFails • serve ≥$percent%';
  }

  @override
  String get mg1_patternSubmit => 'Invia';

  @override
  String mg1_patternHint(int roundsNeeded, int percent, int maxMisses) {
    return 'Vinci $roundsNeeded round con una precisione di almeno $percent% • $maxMisses errori = sconfitta.';
  }

  @override
  String get mg1_wordCorrect => '✨ Corretto!';

  @override
  String mg1_wordCorrectStreak(int streak) {
    return '✨ Corretto! 🔥 x$streak';
  }

  @override
  String mg1_wordWrong(String word) {
    return '💔 Sbagliato — $word';
  }

  @override
  String get mg1_wordUndo => 'Annulla';

  @override
  String mg1_wordProgress(
    int letters,
    int placed,
    int wordsWon,
    int winTarget,
  ) {
    return 'Scrivi $letters lettere ($placed/$letters inserite)  •  $wordsWon/$winTarget parole';
  }

  @override
  String mg1_balloonNext(int target) {
    return 'Prossimo: $target';
  }

  @override
  String mg1_balloonNextStreak(int target, int streak) {
    return 'Prossimo: $target 🔥x$streak';
  }

  @override
  String mg1_balloonHint(int total, int maxMisses) {
    return 'Tocca i palloncini in ordine da 1 → $total  •  $maxMisses errori = sconfitta';
  }

  @override
  String mg1_balloonHintGold(int total, int maxMisses) {
    return 'Tocca i palloncini in ordine da 1 → $total  •  $maxMisses errori = sconfitta  •  ⭐ palloncino dorato fuori ordine = +1 vita';
  }

  @override
  String mg2_colorRememberOrder(int count) {
    return 'Ricorda l\'ordine! ($count colori)';
  }

  @override
  String get mg2_colorReproduceSequence => 'Riproduci la sequenza!';

  @override
  String mg2_colorWrongItWas(String color) {
    return 'Sbagliato! Era $color';
  }

  @override
  String get mg2_colorIceBlue => 'Blu ghiaccio';

  @override
  String get mg2_colorPink => 'Rosa';

  @override
  String get mg2_colorGold => 'Oro';

  @override
  String get mg2_colorMint => 'Menta';

  @override
  String get mg2_colorPurple => 'Viola';

  @override
  String get mg2_colorOrange => 'Arancione';

  @override
  String mg2_mathGetCorrectToWin(int need, int total) {
    return 'Rispondi correttamente a $need/$total per vincere';
  }

  @override
  String get mg2_emojiRemember => 'Ricorda questi emoji!';

  @override
  String get mg2_emojiWasInSequence => 'Era nella sequenza?';

  @override
  String get mg2_emojiYes => 'Sì!';

  @override
  String get mg2_emojiNo => 'No';

  @override
  String mg2_emojiRoundWin(int correct, int total) {
    return '$correct/$total — Round vinto!';
  }

  @override
  String mg2_emojiRoundMissed(int correct, int total) {
    return '$correct/$total — Sbagliato!';
  }

  @override
  String mg2_emojiWinHint(int rounds, int need, int total) {
    return 'Vinci $rounds round  •  Servono $need/$total per round';
  }

  @override
  String mg2_drawTraced(int done, int total) {
    return '$done / $total  tracciati';
  }

  @override
  String mg2_drawTapDot(int dot) {
    return 'Tocca il punto  $dot  per tracciare il cuore!';
  }

  @override
  String get mg2_drawPerfectTrace => 'Tracciato perfetto!';

  @override
  String get mg2_puzzleSolved => 'Risolto!';

  @override
  String get mg2_puzzleSlideHint =>
      'Fai scorrere le tessere per metterle in ordine da 1 → 8';

  @override
  String mg2_puzzleMoves(int count, int total) {
    return 'Mosse: $count / $total';
  }

  @override
  String get mg2_puzzleUndo => 'Annulla';

  @override
  String get mg2_puzzleTapHint =>
      'Tocca le tessere accanto allo spazio vuoto per farle scorrere';

  @override
  String mg2_spotFound(int found, int total) {
    return '$found / $total  trovate';
  }

  @override
  String get mg2_spotOriginal => 'Originale';

  @override
  String get mg2_spotFindDiffs => 'Trova le differenze →';

  @override
  String get mg2_spotTapHint =>
      'Tocca le caselle a destra che sembrano diverse!';

  @override
  String get mg3_perfect => 'Perfetto!';

  @override
  String get mg3_good => 'Ottimo!';

  @override
  String get mg3_miss => 'Errore!';

  @override
  String get mg3_tooEarly => 'Troppo presto!';

  @override
  String get mg3_tooLate => 'Troppo tardi!';

  @override
  String get mg3_rhythmTapInstruction =>
      'Tocca quando l\'anello colpisce la zona bianca!';

  @override
  String mg3_secondsCount(int count) {
    return '${count}s';
  }

  @override
  String get mg3_correct => 'Corretto!';

  @override
  String mg3_itWasEmoji(String emoji) {
    return 'Era $emoji';
  }

  @override
  String get mg3_shadowFinalRound =>
      'Round finale! Quale emoji si nasconde nell\'ombra?';

  @override
  String get mg3_shadowWhichEmoji => 'Quale emoji si nasconde nell\'ombra?';

  @override
  String get mg3_notAMatchTryAgain => 'Nessuna corrispondenza — riprova!';

  @override
  String get mg3_nowTapMatchingHeart => 'Ora tocca il cuore corrispondente!';

  @override
  String get mg3_tapHeartToStartConnecting =>
      'Tocca un cuore per iniziare a collegare';

  @override
  String get mg3_colorPink => 'Rosa';

  @override
  String get mg3_colorBlue => 'Blu';

  @override
  String get mg3_colorYellow => 'Giallo';

  @override
  String mg3_correctOfTotal(int correct, int total) {
    return '$correct / $total esatte';
  }

  @override
  String get mg3_paintEachZoneInstruction =>
      'Dipingi ogni zona! 1️⃣ rosa · 2️⃣ blu · 3️⃣ giallo';

  @override
  String get mg3_tapToPaint => 'Tocca per dipingere';

  @override
  String mg3_tapStarFirst(int n) {
    return 'Tocca prima ⭐ #$n!';
  }

  @override
  String mg3_tapStarNext(int n) {
    return 'Tocca ora la stella #$n!';
  }

  @override
  String get mg3_complete => 'Completato!';

  @override
  String get mg3_target => 'Obiettivo:';

  @override
  String get mg3_nowTapAnotherTileToSwap =>
      'Ora tocca un\'altra tessera per scambiarla!';

  @override
  String get mg3_tapTileToSelectIt => 'Tocca una tessera per selezionarla';

  @override
  String get mg4_you => 'Tu';

  @override
  String get mg4_getReady => 'Preparati...';

  @override
  String get mg4_waitForIt => 'Aspetta... 👀';

  @override
  String get mg4_tapNow => 'TOCCA ORA! ⚡';

  @override
  String get mg4_tooEarlyRound => 'Troppo presto! 😤 Round alla waifu';

  @override
  String get mg4_youWinRound => 'Hai vinto! 🎉';

  @override
  String mg4_nameWins(String name) {
    return '$name vince! 😏';
  }

  @override
  String mg4_reactionBoth(int playerMs, String name, int waifuMs) {
    return 'Tu ${playerMs}ms · $name ${waifuMs}ms';
  }

  @override
  String mg4_reactionWaifuNotTapped(String name, int waifuMs) {
    return '$name ${waifuMs}ms · non avevi ancora toccato';
  }

  @override
  String mg4_reactionWaifuTooEarly(String name, int waifuMs) {
    return '$name ${waifuMs}ms · troppo presto!';
  }

  @override
  String get mg4_reactionInstruction => 'Tocca quando vedi ⚡ TOCCA ORA!';

  @override
  String mg4_cardScore(int playerValue, int waifuValue) {
    return '($playerValue vs $waifuValue)';
  }

  @override
  String mg4_cardWaifuWins(String name, int waifuValue, int playerValue) {
    return '$name vince! 😏 ($waifuValue vs $playerValue)';
  }

  @override
  String mg4_cardValue(int value) {
    return '(valore: $value)';
  }

  @override
  String mg4_isChoosing(String name) {
    return '$name sta scegliendo... 🤔';
  }

  @override
  String get mg4_pickYourCard => 'Scegli la tua carta!';

  @override
  String get mg4_youChose => 'Hai scelto:';

  @override
  String mg4_cellsLeftClaimMore(int count, String name) {
    return '$count caselle rimaste · conquistane più di $name!';
  }

  @override
  String mg4_numberYouGotIt(int ms) {
    return 'Ce l\'hai fatta! 🎉 ${ms}ms';
  }

  @override
  String mg4_numberWaifuFaster(String name, int ms) {
    return '$name è stata più veloce! 😤 ${ms}ms';
  }

  @override
  String mg4_tapTarget(int target) {
    return 'Tocca: $target';
  }

  @override
  String get mg4_findTapTarget =>
      'Trova e tocca per primo il numero obiettivo!';

  @override
  String mg4_tapHeartsBeforeName(String name) {
    return 'Tocca i cuori prima che lo faccia $name!';
  }

  @override
  String mg4_tapTileNext(int n) {
    return 'Tocca ora la tessera #$n!';
  }

  @override
  String get mg4_done => '🎉 Fatto!';

  @override
  String mg4_finishBeforeName(String name) {
    return 'Finisci prima che lo faccia $name!';
  }

  @override
  String mg4_tapTileFirst(int n) {
    return 'Tocca prima #$n!';
  }

  @override
  String mg4_nextTile(int n) {
    return 'Prossima: #$n';
  }

  @override
  String mg4_bubbleInstruction(int count) {
    return 'Scoppia le bolle in ordine da 1 → $count!';
  }

  @override
  String get profile_bondAndStats => 'Legame e statistiche';

  @override
  String get profile_winRate => 'Percentuale di vittorie';

  @override
  String get profile_totalGames => 'Partite totali';

  @override
  String profile_galleryHint(String name) {
    return 'Vinci partite e visita il Negozio per collezionare le immagini di $name.';
  }

  @override
  String get profile_personalityShy => 'Timida e dolce';

  @override
  String get profile_personalityTsundere => 'Tsundere';

  @override
  String get profile_personalityFlirty => 'Civettuola';

  @override
  String get profile_personalityCheerful => 'Allegra';

  @override
  String get profile_personalityMysterious => 'Misteriosa';

  @override
  String get levelmapFreePlay => 'Gioco libero';

  @override
  String get selectNext => 'Avanti ♡';

  @override
  String get selectNextDuoVs1 => 'Avanti ♡  (2 vs 1)';

  @override
  String get selectNextPickRival => 'Avanti ♡  (scegli la rivale)';

  @override
  String selectLevelWins(int level, int wins) {
    return 'Lv.$level  •  $wins vittorie';
  }

  @override
  String get selectPersonalityShy => '🌸 Timida e dolce';

  @override
  String get selectPersonalityTsundere => '❄️ Tsundere';

  @override
  String get selectPersonalityFlirty => '🌺 Civettuola';

  @override
  String get selectPersonalityCheerful => '🌿 Allegra';

  @override
  String get selectPersonalityMysterious => '🌙 Misteriosa';

  @override
  String get configTwoVsOne => '2 vs 1 ♡';

  @override
  String get configVsYou => 'vs te ♡';

  @override
  String get configPlay => 'Gioca!  ♡';

  @override
  String get configDifficultyEasyName => 'Kawaii Facile';

  @override
  String get configDifficultyNormalName => 'Normale';

  @override
  String get configDifficultyHardName => 'Tsundere Difficile';

  @override
  String get configDifficultyEasyDesc => 'Rilassata e divertente';

  @override
  String get configDifficultyNormalDesc => 'Una sfida equilibrata';

  @override
  String get configDifficultyHardDesc => 'Senza pietà — osi?';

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
  String get game_youLabel => 'Tu';

  @override
  String get game_powerUsed => 'Usato';

  @override
  String get game_powerPeek => 'Sbirciatina ✨';

  @override
  String get game_powerFreeze => 'Congela ❄️';

  @override
  String get game_powerSwap => 'Scambia ♻️';

  @override
  String get game_powerDouble => 'Doppio ♡♡';

  @override
  String get game_powerOracle => 'Oracolo 🔮';

  @override
  String get game_powerDefault => 'Potere ✨';

  @override
  String get game_secondsSuffix => ' s';

  @override
  String result_shareWinText(String name, String emoji) {
    return 'Ho appena battuto $name $emoji in My Waifu Playground! ♡';
  }

  @override
  String result_sharePlayText(String name, String emoji) {
    return 'Sto giocando a My Waifu Playground con $name $emoji! ♡';
  }

  @override
  String result_fallbackWin(String emoji) {
    return '$emoji Sei incredibile! Ti batterò la prossima volta... ♡';
  }

  @override
  String result_fallbackDraw(String emoji) {
    return '$emoji Pareggio! Siamo perfettamente alla pari~ ♡';
  }

  @override
  String result_fallbackLose(String emoji) {
    return '$emoji Meglio alla prossima! Ti aspetto ♡';
  }

  @override
  String gift_shareUnlocked(String name, String emoji) {
    return 'Ho appena sbloccato l\'immagine di $name in My Waifu Playground! $emoji';
  }

  @override
  String get gift_openBoxSemantics => 'Apri la scatola regalo';

  @override
  String get store_allFilter => 'Tutte';

  @override
  String get store_shareText => '✨ Galleria delle mie waifu';

  @override
  String get store_permissionDeniedBody =>
      'L\'accesso alla galleria è stato negato. Per salvare le immagini, vai in:\n\nImpostazioni → App → My Waifus TTT → Autorizzazioni → Foto / Media\n\ne consenti l\'accesso.';

  @override
  String get store_ownedBadge => '♡ Già ottenuta';

  @override
  String get store_freeLabel => 'Gratis';

  @override
  String get waifus_personalityShy => 'Timida';

  @override
  String get waifus_personalityTsundere => 'Tsundere';

  @override
  String get waifus_personalityFlirty => 'Civettuola';

  @override
  String get waifus_personalityCheerful => 'Allegra';

  @override
  String get waifus_personalityMysterious => 'Misteriosa';

  @override
  String get waifus_profile => 'Profilo';

  @override
  String get history_win => 'Vittoria';

  @override
  String get history_loss => 'Sconfitta';

  @override
  String history_minutesAgo(int count) {
    return '$count min fa';
  }

  @override
  String history_hoursAgo(int count) {
    return '$count h fa';
  }

  @override
  String history_daysAgo(int count) {
    return '$count giorni fa';
  }

  @override
  String get history_yesterday => 'Ieri';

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
  String get lvlTitle1 => 'Disegna il Suo Cuore ✏️';

  @override
  String get lvlTitle2 => 'Petali della Memoria 🃏';

  @override
  String get lvlTitle3 => 'Osservare le Stelle ⭐';

  @override
  String get lvlTitle4 => 'Pioggia di Ciliegi ♥';

  @override
  String get lvlTitle5 => 'Trova le Differenze 🔍';

  @override
  String get lvlTitle6 => 'Fiori Arcobaleno 🎨';

  @override
  String get lvlTitle7 => 'Giardino di Bolle 🫧';

  @override
  String get lvlTitle8 => 'Tempesta di Petali ⚡';

  @override
  String get lvlTitle9 => 'Mosaico Waifu 🖼️';

  @override
  String get lvlTitle10 => 'Segui il Suo Ritmo 🎵';

  @override
  String get lvlTitle11 => 'Più Veloce di Sakura ⚤️';

  @override
  String get lvlTitle12 => 'Territorio di Petali 🗺️';

  @override
  String get lvlTitle13 => 'Battaglia in Fiore 🃏';

  @override
  String get lvlTitle14 => 'Conta i Petali 🔢';

  @override
  String get lvlTitle15 => 'Colpisci il Fiore 🐹';

  @override
  String get lvlTitle16 => 'Corsa in Fiore 🏁';

  @override
  String get lvlTitle17 => 'Ritmo di Ciliegio 🥁';

  @override
  String get lvlTitle18 => 'Specchio di Petali 🔮';

  @override
  String get lvlTitle19 => 'Parole in Fiore 🔤';

  @override
  String get lvlTitle20 => 'Matematica in Fiore 🔢';

  @override
  String get lvlTitle21 => 'Puzzle di Ghiaccio 🧩';

  @override
  String get lvlTitle22 => 'Parole Gelate 🔤';

  @override
  String get lvlTitle23 => 'Sagoma d\'Ombra 🌑';

  @override
  String get lvlTitle24 => 'Calcoli Gelidi 🔢';

  @override
  String get lvlTitle25 => 'Costellazione di Cuori 💕';

  @override
  String get lvlTitle26 => 'Griglia di Brina 🔮';

  @override
  String get lvlTitle27 => 'Ritmo di Ghiaccio 🥁';

  @override
  String get lvlTitle28 => 'Emoji Invernali 😺';

  @override
  String get lvlTitle29 => 'Tela di Ghiaccio 🖌️';

  @override
  String get lvlTitle30 => 'Scoppia le Palle di Neve 🎈';

  @override
  String get lvlTitle31 => 'Riflessi di Ghiaccio ⚤️';

  @override
  String get lvlTitle32 => 'Territorio Gelato 🗺️';

  @override
  String get lvlTitle33 => 'Duello di Fiocchi di Neve 🃏';

  @override
  String get lvlTitle34 => 'Numeri di Brina 🔢';

  @override
  String get lvlTitle35 => 'Battaglia di Palle di Neve 🐹';

  @override
  String get lvlTitle36 => 'Corsa nella Bufera 🏁';

  @override
  String get lvlTitle37 => 'Cuori di Cristallo ♥';

  @override
  String get lvlTitle38 => 'Differenze Invernali 🔍';

  @override
  String get lvlTitle39 => 'Carte di Ghiaccio 🃏';

  @override
  String get lvlTitle40 => 'Sequenza di Brina 🎵';

  @override
  String get lvlTitle41 => 'Pioggia di Cuori ♥';

  @override
  String get lvlTitle42 => 'Scoppia quei Palloncini 🎈';

  @override
  String get lvlTitle43 => 'Scarabocchio di Hana ✏️';

  @override
  String get lvlTitle44 => 'Corsa ai Tocchi ⚡';

  @override
  String get lvlTitle45 => 'Emoji Floreali 😺';

  @override
  String get lvlTitle46 => 'Giardino di Hana 🃏';

  @override
  String get lvlTitle47 => 'Colori dei Petali 🎨';

  @override
  String get lvlTitle48 => 'Griglia del Giardino 🔮';

  @override
  String get lvlTitle49 => 'Ritmo di Hana 🎵';

  @override
  String get lvlTitle50 => 'Matematica dei Fiori 🔢';

  @override
  String get lvlTitle51 => 'Riflessi di Petali ⚤️';

  @override
  String get lvlTitle52 => 'Conquista del Giardino 🗺️';

  @override
  String get lvlTitle53 => 'Carte in Fiore 🃏';

  @override
  String get lvlTitle54 => 'Numeri dei Fiori 🔢';

  @override
  String get lvlTitle55 => 'Colpisci nel Giardino 🐹';

  @override
  String get lvlTitle56 => 'Corsa dei Fiori 🏁';

  @override
  String get lvlTitle57 => 'Puzzle di Hana 🧩';

  @override
  String get lvlTitle58 => 'Parole del Bouquet 🔤';

  @override
  String get lvlTitle59 => 'Differenze del Giardino 🔍';

  @override
  String get lvlTitle60 => 'Giardino Stellato ⭐';

  @override
  String get lvlTitle61 => 'Cerchi di Velocità ⚡';

  @override
  String get lvlTitle62 => 'Tela Elettrica 🖌️';

  @override
  String get lvlTitle63 => 'Ritmo e Sequenza 🎵';

  @override
  String get lvlTitle64 => 'Emoji da Palco 😺';

  @override
  String get lvlTitle65 => 'Carte di Miku 🃏';

  @override
  String get lvlTitle66 => 'Follia di Palloncini 🎈';

  @override
  String get lvlTitle67 => 'Specchio del Circuito 🔮';

  @override
  String get lvlTitle68 => 'Cuori dei Fan ♥';

  @override
  String get lvlTitle69 => 'Matematica da Palco 🔢';

  @override
  String get lvlTitle70 => 'Testi Mescolati 🔤';

  @override
  String get lvlTitle71 => 'Reazione da Palco ⚤️';

  @override
  String get lvlTitle72 => 'Territorio del Palco 🗺️';

  @override
  String get lvlTitle73 => 'Duello di Carte dei Fan 🃏';

  @override
  String get lvlTitle74 => 'Numeri da Idol 🔢';

  @override
  String get lvlTitle75 => 'Colpisci al Concerto 🐹';

  @override
  String get lvlTitle76 => 'Corsa della Scaletta 🏁';

  @override
  String get lvlTitle77 => 'Bolle del Palco 🪷';

  @override
  String get lvlTitle78 => 'Cuori al Neon 💕';

  @override
  String get lvlTitle79 => 'Ombre nel Backstage 🌑';

  @override
  String get lvlTitle80 => 'Autografo di Miku ✏️';

  @override
  String get lvlTitle81 => 'Ritmo Lunare 🥁';

  @override
  String get lvlTitle82 => 'Puzzle al Chiaro di Luna 🧩';

  @override
  String get lvlTitle83 => 'Trova l\'Ombra 🔍';

  @override
  String get lvlTitle84 => 'Sagoma Oscura 🌑';

  @override
  String get lvlTitle85 => 'Cuori Lunari 💕';

  @override
  String get lvlTitle86 => 'Costellazione ⭐';

  @override
  String get lvlTitle87 => 'Ritratto di Rei 🖼️';

  @override
  String get lvlTitle88 => 'Bolle del Vuoto 🫧';

  @override
  String get lvlTitle89 => 'Tela al Chiaro di Luna 🖌️';

  @override
  String get lvlTitle90 => 'Intermezzo di Rei ✏️';

  @override
  String get lvlTitle91 => 'Riflessi Lunari ⚤️';

  @override
  String get lvlTitle92 => 'Territorio al Chiaro di Luna 🗺️';

  @override
  String get lvlTitle93 => 'Carte Oscure 🃏';

  @override
  String get lvlTitle94 => 'Numeri Notturni 🔢';

  @override
  String get lvlTitle95 => 'Colpisci la Luna 🐹';

  @override
  String get lvlTitle96 => 'Corsa dell\'Eclissi 🏁';

  @override
  String get lvlTitle97 => 'Cuori al Calar della Luna ♥';

  @override
  String get lvlTitle98 => 'Melodia Oscura 🎵';

  @override
  String get lvlTitle99 => 'Lettere Notturne 🔤';

  @override
  String get lvlTitle100 => 'Gran Finale di Rei 🎈';

  @override
  String get storeItem_sakura_bg_default_name => 'Giardino di Sakura';

  @override
  String get storeItem_sakura_bg_default_desc =>
      'Petali di ciliegio soffici che cadono dolcemente. Sbloccato dall\'inizio.';

  @override
  String get storeItem_sakura_bg_moon_name => 'Petali al Chiaro di Luna';

  @override
  String get storeItem_sakura_bg_moon_desc =>
      'Sakura sotto una morbida luce lunare. Misteriosa e incantevole.';

  @override
  String get storeItem_sakura_bg_rainy_name => 'Fioritura sotto la Pioggia';

  @override
  String get storeItem_sakura_bg_rainy_desc =>
      'Petali che cadono sotto una dolce pioggia primaverile. Bellezza agrodolce.';

  @override
  String get storeItem_sakura_bg_bedroom_name => 'Stanza di Sakura';

  @override
  String get storeItem_sakura_bg_bedroom_desc =>
      'Uno sguardo nella sua stanza accogliente piena di fiori. Molto personale.';

  @override
  String get storeItem_yuki_bg_default_name => 'Lago Ghiacciato';

  @override
  String get storeItem_yuki_bg_default_desc =>
      'Un lago ghiacciato perfettamente fermo che riflette il cielo invernale.';

  @override
  String get storeItem_yuki_bg_snowfall_name => 'Nevicata Silenziosa';

  @override
  String get storeItem_yuki_bg_snowfall_desc =>
      'Neve che scende dolcemente nel crepuscolo azzurro pallido.';

  @override
  String get storeItem_yuki_bg_aurora_name => 'Notte dell\'Aurora';

  @override
  String get storeItem_yuki_bg_aurora_desc =>
      'Aurore boreali che danzano nel cielo invernale scuro. Mozzafiato.';

  @override
  String get storeItem_yuki_bg_secret_name => 'Segreto di Yuki';

  @override
  String get storeItem_yuki_bg_secret_desc =>
      'Una scena calda e intima che non ammetterebbe mai di averti mostrato.';

  @override
  String get storeItem_hana_bg_default_name => 'Fioritura Tropicale';

  @override
  String get storeItem_hana_bg_default_desc =>
      'Fiori tropicali vivaci nella calda luce del pomeriggio.';

  @override
  String get storeItem_hana_bg_sunset_name => 'Tramonto Dorato';

  @override
  String get storeItem_hana_bg_sunset_desc =>
      'Calda luce del tramonto, perfetta per una serata romantica.';

  @override
  String get storeItem_hana_bg_pool_name => 'Piscina Segreta';

  @override
  String get storeItem_hana_bg_pool_desc =>
      'Una piscina nascosta circondata da fiori esotici. Molto invitante.';

  @override
  String get storeItem_hana_bg_boudoir_name => 'Boudoir di Hana';

  @override
  String get storeItem_hana_bg_boudoir_desc =>
      'Il suo spazio personale, pieno di calore e mistero.';

  @override
  String get storeItem_miku_bg_default_name => 'Sogni del Prato';

  @override
  String get storeItem_miku_bg_default_desc =>
      'Un prato luminoso e allegro pieno di fiori selvatici.';

  @override
  String get storeItem_miku_bg_festival_name => 'Festival Estivo';

  @override
  String get storeItem_miku_bg_festival_desc =>
      'Lanterni e fuochi d\'artificio in una calda notte d\'estate.';

  @override
  String get storeItem_miku_bg_rainbows_name => 'Mondo Arcobaleno';

  @override
  String get storeItem_miku_bg_rainbows_desc =>
      'Luminoso e colorato quanto Miku stessa.';

  @override
  String get storeItem_miku_bg_cozy_name => 'Angolo Accogliente';

  @override
  String get storeItem_miku_bg_cozy_desc =>
      'Il suo piccolo angolo felice di mondo. Pieno di gioia.';

  @override
  String get storeItem_rei_bg_default_name => 'Crepuscolo Viola';

  @override
  String get storeItem_rei_bg_default_desc =>
      'Il passaggio tra giorno e notte, dipinto di viola.';

  @override
  String get storeItem_rei_bg_stars_name => 'Osservatorio Stellare';

  @override
  String get storeItem_rei_bg_stars_desc =>
      'Vista del cosmo da un tetto. Contemplativa.';

  @override
  String get storeItem_rei_bg_void_name => 'Il Vuoto in Mezzo';

  @override
  String get storeItem_rei_bg_void_desc =>
      'Uno spazio liminale. Bellissimo e leggermente inquietante.';

  @override
  String get storeItem_rei_bg_sanctum_name => 'Santuario di Rei';

  @override
  String get storeItem_rei_bg_sanctum_desc =>
      'Il suo spazio più privato. Si fida di te e te lo mostra.';

  @override
  String get settingsTitle => 'Impostazioni';

  @override
  String get settingsMusic => 'Musica';

  @override
  String get settingsSoundEffects => 'Effetti sonori';

  @override
  String get settingsVibration => 'Vibrazione';

  @override
  String get settingsNotifications => 'Notifiche';

  @override
  String get notifPromptTitle => 'Promemoria di gioco';

  @override
  String notifPromptBody(String name) {
    return 'Vuoi che $name ti ricordi di venire a giocare?';
  }

  @override
  String get notifEnable => 'Attiva';

  @override
  String get notifNotNow => 'Non ora';

  @override
  String get notifDeniedBody =>
      'Le notifiche sono disattivate. Abilitale in Impostazioni > App > My Waifu Playground > Notifiche.';
}
