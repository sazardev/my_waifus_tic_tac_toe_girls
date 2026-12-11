// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Spanish Castilian (`es`).
class AppLocalizationsEs extends AppLocalizations {
  AppLocalizationsEs([String locale = 'es']) : super(locale);

  @override
  String get appTitle => 'My Waifu Playground';

  @override
  String get cancel => 'Cancelar';

  @override
  String get allow => 'Permitir';

  @override
  String get ok => 'OK';

  @override
  String get buy => 'Comprar';

  @override
  String get save => 'Guardar';

  @override
  String get share => 'Compartir';

  @override
  String get continueAction => 'Continuar';

  @override
  String get backToMap => 'Volver al mapa';

  @override
  String get tryAgain => 'Intentar de nuevo';

  @override
  String get map => 'Mapa';

  @override
  String get close => 'Cerrar';

  @override
  String errorWith(String error) {
    return 'Error: $error';
  }

  @override
  String errorSaving(String error) {
    return 'Error al guardar: $error';
  }

  @override
  String errorSharing(String error) {
    return 'Error al compartir: $error';
  }

  @override
  String get freeMode => 'Modo libre';

  @override
  String get store => 'Tienda';

  @override
  String get gallery => 'Galería';

  @override
  String get backgrounds => 'Fondos';

  @override
  String get progress => 'Progreso';

  @override
  String get history => 'Historial';

  @override
  String get myWaifus => 'Mis waifus';

  @override
  String get chooseWaifu => 'Elige a tu waifu';

  @override
  String get chooseRivals => 'Elige a tus rivales';

  @override
  String get duo => 'Dúo';

  @override
  String get gameSetup => 'Configuración del juego';

  @override
  String get boardSize => 'Tamaño del tablero';

  @override
  String get boardClassic => 'Clásico';

  @override
  String get difficulty => 'Dificultad';

  @override
  String get turnTimer => 'Temporizador por turno';

  @override
  String get secondsPerTurn => '20 segundos por turno';

  @override
  String get autoMoveHint =>
      'Hace un movimiento automático cuando se acaba el tiempo';

  @override
  String get pickAMiniGame => 'Elige un juego para jugar';

  @override
  String get vsLabel => 'VS';

  @override
  String get youWon => '¡Ganaste!';

  @override
  String get drawResult => 'Empate';

  @override
  String get youLost => 'Perdiste';

  @override
  String winStreak(int count) {
    return '¡Racha de $count victorias!';
  }

  @override
  String get coinsWord => 'monedas';

  @override
  String get giftEarnedBanner => 'Regalo conseguido — toca Continuar';

  @override
  String get yourTurn => 'Tu turno';

  @override
  String get swapModeFirst => 'Modo de intercambio — Toca la primera casilla';

  @override
  String get swapModeSecond =>
      '¡Ahora toca la segunda casilla para intercambiar!';

  @override
  String get undoMoveTooltip => 'Deshacer último movimiento (-5 monedas)';

  @override
  String get giftTitle => 'Un regalo para ti';

  @override
  String giftSubtitle(String name) {
    return '$name preparó algo especial para ti';
  }

  @override
  String get giftTapHint => 'Toca la caja para abrirla';

  @override
  String get giftKeepGoing => 'Sigue así';

  @override
  String get giftAlmostThere => 'Casi llegas';

  @override
  String get giftOpening => 'Abriendo';

  @override
  String get newImageUnlocked => 'Nueva imagen desbloqueada';

  @override
  String unlockedImageOf(String name) {
    return 'Nueva imagen de $name';
  }

  @override
  String get savedToGallery => 'Guardado en la galería';

  @override
  String get galleryPermissionTitle => 'Permiso para la galería';

  @override
  String get galleryPermissionBody =>
      'Para guardar esta imagen en tu galería, la app necesita permiso para escribir en tus fotos.';

  @override
  String get galleryAccessDenied =>
      'Acceso a la galería denegado. Permítelo en Ajustes.';

  @override
  String get storyMode => 'Modo historia';

  @override
  String levelsProgress(int done) {
    return '$done / 20 niveles';
  }

  @override
  String get playAction => 'JUGAR';

  @override
  String get allWaifusConquered => '¡Conquistaste a todas las waifus!';

  @override
  String get trueChampion => 'Un verdadero campeón del corazón.';

  @override
  String get chapterWord => 'CAPÍTULO';

  @override
  String get lockedWord => 'BLOQUEADO';

  @override
  String get noGamesYet => 'Aún no hay juegos';

  @override
  String get playToSeeHistory => '¡Juega para ver tu historial aquí!';

  @override
  String get gameDialogues => 'Diálogos del juego:';

  @override
  String get nextLevel => 'Siguiente nivel';

  @override
  String winsRemaining(int count) {
    return 'Quedan $count victorias';
  }

  @override
  String gamesPlayed(int count) {
    return '$count juegos jugados';
  }

  @override
  String get winsLabel => 'Victorias';

  @override
  String get lossesLabel => 'Derrotas';

  @override
  String get drawsLabel => 'Empates';

  @override
  String levelShort(int level) {
    return 'Nv. $level';
  }

  @override
  String get noImagesAvailable => 'Aún no hay imágenes disponibles.';

  @override
  String get savedBadge => 'Guardado';

  @override
  String get unlockImage => 'Desbloquear imagen';

  @override
  String get imageUnlocked => '¡Imagen desbloqueada!';

  @override
  String get noCoins => 'Sin monedas';

  @override
  String get permissionDenied => 'Permiso denegado';

  @override
  String buyConfirmTitle(String name) {
    return '¿Comprar a $name?';
  }

  @override
  String itemUnlocked(String name) {
    return '¡$name desbloqueado!';
  }

  @override
  String get notEnoughCoins => 'Monedas insuficientes';

  @override
  String coinsAmount(int count) {
    return '$count monedas';
  }

  @override
  String winsRequired(int count) {
    return '$count victorias';
  }

  @override
  String get noGalleryUnlocked =>
      '¡Todavía no has desbloqueado imágenes de la galería!';

  @override
  String get about => 'Acerca de';

  @override
  String get herStory => 'Su historia';

  @override
  String get personalDetails => 'Datos personales';

  @override
  String get likesAndDislikes => 'Gustos y disgustos';

  @override
  String get likes => 'Gustos';

  @override
  String get dislikes => 'Disgustos';

  @override
  String bondLevel(int level) {
    return 'Nivel de vínculo $level';
  }

  @override
  String bondProgress(int current) {
    return '$current/5 victorias';
  }

  @override
  String get visitStore => 'Visita la tienda';

  @override
  String get languageTitle => 'Idioma';

  @override
  String get languageSubtitle => 'Elige el idioma de la app';

  @override
  String levelOf(int level, String name) {
    return 'Nivel $level · $name';
  }

  @override
  String roundOf(int round, int total) {
    return 'Ronda $round/$total';
  }

  @override
  String movesCount(int count) {
    return '$count movimientos';
  }

  @override
  String get detailBirthday => 'Cumpleaños';

  @override
  String get detailStarSign => 'Signo';

  @override
  String get detailHobbies => 'Pasatiempos';

  @override
  String get detailFaveFood => 'Comida favorita';

  @override
  String get detailFaveGame => 'Juego favorito';

  @override
  String get detailSecret => 'Secreto';

  @override
  String get completeMoreLevels => 'Completa más niveles para conocerla';

  @override
  String get unknownWaifu => '??? ???';

  @override
  String get bio0Story =>
      'Sakura creció rodeada de cerezos en flor, y su amor por el arte floreció igual de natural. Llena cuadernos de bocetos con ilustraciones botánicas y flores prensadas de cada estación. A primera vista parece una chica amable y soñadora, pero siéntate frente a ella en un tablero y descubrirás a una estratega discretamente competitiva que lleva años estudiando los patrones de los pétalos. Guarda una goma de borrar con forma de corazón en su escritorio como amuleto de la suerte, y negará con todas sus fuerzas que haya funcionado alguna vez.\n\nEntró por primera vez en la sala de juegos una tarde tranquila, con el cuaderno bajo el brazo, solo para ver caer los pétalos... y se quedó porque alguien seguía mirándola a ella en lugar de mirar su teléfono. Ahora vuelve con la esperanza de encontrar un jugador que se quede quieto, se tome su tiempo y diga su nombre como si de verdad lo sintiera. De noche repite su última partida mientras muerde su lápiz, y se duerme sonriendo por una jugada que todavía no se perdona haber dejado pasar.';

  @override
  String get bio0Tagline =>
      'Ven un poquito más cerca... Ya te guardé el asiento frente a mí.';

  @override
  String get bio0Like1 => 'Que te sientes junto a ella, sin prisa';

  @override
  String get bio0Like2 => 'Cumplidos sobre sus bocetos';

  @override
  String get bio0Like3 => 'Que recuerdes los detalles pequeños';

  @override
  String get bio0Like4 => 'Una partida tranquila que podría ganar';

  @override
  String get bio0Like5 => 'Notas escondidas en su cuaderno de bocetos';

  @override
  String get bio0Like6 => 'Que te quedes un poquito más';

  @override
  String get bio0Dislike1 => 'Que la ignoren a mitad de frase';

  @override
  String get bio0Dislike2 => 'Que tu teléfono te robe la mirada';

  @override
  String get bio0Dislike3 => 'Movimientos apresurados, sin pensar';

  @override
  String get bio0Dislike4 => 'Bromas que dejan de sentirse amables';

  @override
  String get bio0Birthday => '1 de abril 🌸';

  @override
  String get bio0StarSign => 'Aries ♈';

  @override
  String get bio0Hobbies => 'Dibujar, prensar flores, mirar las estrellas';

  @override
  String get bio0FaveFood => 'Mochi de sakura 🍡';

  @override
  String get bio0FaveGame => 'Tic-Tac-Toe (obviamente)';

  @override
  String get bio0Secret =>
      'Su amuleto de la suerte es una goma de borrar con forma de corazón. Lo niega.';

  @override
  String get bio1Story =>
      'Yuki se crio en inviernos tan largos que aprendió a encontrar belleza en la quietud. Memorizó cada constelación antes de cumplir doce años, no en un libro de texto, sino en novelas donde los personajes miraban las mismas estrellas. Se presenta como fría y lógica, pero su diario no son «solo notas», digas lo que digas. En algún lugar bajo el hielo hay alguien a quien de verdad le importa ganar, y todavía más jugar una partida perfecta.\n\nEmpezó a pasar por la sala de juegos después de la primera nevada, diciéndose a sí misma que solo quería un rival que no se rindiera demasiado pronto. Últimamente ha estado esperando a un jugador en particular: el que discute sus jugadas, las recuerda y se atreve a pedir una revancha. Escribe cada partida en su diario antes de dormir, subraya dos veces su mejor jugada y sueña con constelaciones: jura que la más brillante tiene exactamente la forma de la línea ganadora que sigue buscando.';

  @override
  String get bio1Tagline =>
      'No te hagas ideas... Solo me quedo hasta tarde por jugadores a los que vale la pena vencer.';

  @override
  String get bio1Like1 => 'Que le ganes con juego limpio';

  @override
  String get bio1Like2 => 'Una partida reñida que merezca revancha';

  @override
  String get bio1Like3 => 'Partidas nocturnas, solo tú y ella';

  @override
  String get bio1Like4 => 'Que notes su jugada más ingeniosa';

  @override
  String get bio1Like5 => 'Tu atención completa, en sus jugadas';

  @override
  String get bio1Like6 => 'Revanchas que finge no querer';

  @override
  String get bio1Dislike1 => 'Perder sin pedir una revancha';

  @override
  String get bio1Dislike2 => 'Victorias fáciles que se sienten como lástima';

  @override
  String get bio1Dislike3 => 'Que apartes la mirada cuando ella habla';

  @override
  String get bio1Dislike4 => 'Que la ignoren tras una jugada brillante';

  @override
  String get bio1Birthday => '21 de diciembre ❄️';

  @override
  String get bio1StarSign => 'Sagitario ♐';

  @override
  String get bio1Hobbies =>
      'Mirar las estrellas, leer, rompecabezas de estrategia';

  @override
  String get bio1FaveFood => 'Matcha en todo 🍵';

  @override
  String get bio1FaveGame => 'Ajedrez (te deja pensar que es Tic-Tac-Toe)';

  @override
  String get bio1Secret => 'Su diario NO son solo notas. No preguntes.';

  @override
  String get bio2Story =>
      'Hana tiene una floristería de día y un blog anónimo de belleza de noche: diez mil seguidores que no tienen idea de que existe en la vida real. Aprendió a coquetear como forma de comunicación tan pronto que ya no distingue eso de una conversación normal. También completó en silencio un curso en línea de teoría de juegos, citando la «curiosidad». Su receta de tarta de fresa nunca se la ha compartido a nadie. Está esperando el momento adecuado.\n\nSe desliza a la sala de juegos justo después de cerrar su tienda, el delantal cambiado por su vestido rojo favorito, todavía tarareando en voz baja. En realidad no viene por el Tic-Tac-Toe: espera a un jugador capaz de sostenerle la mirada, devolverle las bromas sin pestañear y hacer que perder se sienta como una promesa. Antes de dormir redacta una publicación del blog sobre un misterioso rival, borra su nombre tres veces y se acuesta sonriendo al pensar que mañana volverá a entrar.';

  @override
  String get bio2Tagline =>
      'Cuidado, cariño... Coqueteo todavía más cuando voy ganando.';

  @override
  String get bio2Like1 => 'Que le sostengas la mirada sobre el tablero';

  @override
  String get bio2Like2 => 'Que le devuelvas las bromas entre jugada y jugada';

  @override
  String get bio2Like3 => 'Perder contigo, por muy poco';

  @override
  String get bio2Like4 => 'Cumplidos que no tuvo que provocar';

  @override
  String get bio2Like5 => 'Una partida lenta que se alargue hasta la tarde';

  @override
  String get bio2Like6 => 'Que le guardes el mejor asiento';

  @override
  String get bio2Dislike1 => 'Que mires el teléfono mientras ella habla';

  @override
  String get bio2Dislike2 => 'Llegar tarde y fingir que no';

  @override
  String get bio2Dislike3 => 'Hacer trampa cuando se está divirtiendo';

  @override
  String get bio2Dislike4 => 'Que mires a cualquiera menos a ella';

  @override
  String get bio2Birthday => '15 de junio 🌺';

  @override
  String get bio2StarSign => 'Géminis ♊';

  @override
  String get bio2Hobbies => 'Cocinar, belleza, bailar, teoría de juegos';

  @override
  String get bio2FaveFood => 'Tarta de fresa 🍓';

  @override
  String get bio2FaveGame => 'Cualquier juego que pueda ganar mientras sonríe';

  @override
  String get bio2Secret =>
      '10 000 seguidores anónimos en el blog. Está muy tranquila al respecto.';

  @override
  String get bio3Story =>
      'Miku funciona a una frecuencia que la mayoría de la gente no puede sostener. Adoptó un conejo llamado Daifuku, hace senderismo antes del amanecer y tiene una opinión sobre cada pieza musical jamás escrita. Es de esas personas que lloran con los documentales de naturaleza: siempre, sin excepción, incluso con episodios que ya ha visto dos veces. No considera eso una debilidad. Tiene un gusto excelente.\n\nIrrumpió en la sala de juegos un amanecer, con la foto de Daifuku en su teléfono y demasiada energía para esa hora, preguntando a todo el mundo si jugaba revanchas. Sigue volviendo por el jugador que se queda para una partida más, se ríe de su baile de la victoria y trata una derrota como una historia en vez de un mal ánimo. De noche, después de que Daifuku se acomode en sus pies, tararea una canción que solo ella puede oír y se duerme planeando una ruta para recorrer con alguien capaz de seguirle el ritmo... y volver a casa sin aliento, riendo.';

  @override
  String get bio3Tagline =>
      'Quédate para una partida más... Te he guardado una revancha (y un abrazo).';

  @override
  String get bio3Like1 => 'Una partida más, convertida en ritual';

  @override
  String get bio3Like2 => 'Que te rías de su baile de la victoria';

  @override
  String get bio3Like3 => 'Que le ganes y lo resuelvan con un abrazo';

  @override
  String get bio3Like4 => 'Tu atención sin dividir, toda la partida';

  @override
  String get bio3Like5 => 'Que preguntes por Daifuku por su nombre';

  @override
  String get bio3Like6 => 'Una despedida que no apresure';

  @override
  String get bio3Dislike1 =>
      'Una derrota en silencio, sin abrazo de buen juego';

  @override
  String get bio3Dislike2 => 'Escabullirse sin despedirse';

  @override
  String get bio3Dislike3 => 'Que mires la puerta, no a ella';

  @override
  String get bio3Dislike4 => 'Silencio cuando intenta animarte';

  @override
  String get bio3Birthday => '9 de marzo 🌿';

  @override
  String get bio3StarSign => 'Piscis ♓';

  @override
  String get bio3Hobbies => 'Senderismo, música, cuidar animales';

  @override
  String get bio3FaveFood => 'Todos los dulces, sin excepciones 🍬';

  @override
  String get bio3FaveGame => 'Cualquier cosa con amigos y energía';

  @override
  String get bio3Secret =>
      'Llora con documentales de naturaleza. Siempre. Todavía.';

  @override
  String get bio4Story =>
      'Rei ha estudiado astronomía, filosofía, tres lenguas muertas y la obra completa de diecisiete poetas. Vive sola, excepto por un gato negro que insiste en que no tiene nombre. Sí tiene nombre. Se lo puso la primera noche. Simplemente decidió que revelar el nombre destruiría el misterio, y lleva dos años manteniendo ese límite. Es una jugadora excelente de Tic-Tac-Toe porque juega el tablero igual que lee el universo: en silencio, por completo, una jugada por delante.\n\nLlegó a la sala de juegos una noche oscura y lluviosa, no se presentó ante nadie y solo pidió un tablero tranquilo. Vuelve por el jugador que no llena cada silencio, que nota la jugada que escondió a plena vista y que puede sorprenderla sin levantar la voz. Antes de dormir repasa las últimas tres jugadas de su rival junto a su gato —cuyo nombre aún no le dice a nadie—, les da vueltas como piedras de un río y sueña que el universo, con educación y solo por una vez, dejó que alguien se quedara un poco más cerca que las estrellas.';

  @override
  String get bio4Tagline =>
      'Quédate un poco más. No comparto mis noches con cualquiera.';

  @override
  String get bio4Like1 => 'Una jugada ingeniosa que la sorprenda';

  @override
  String get bio4Like2 => 'Que notes la jugada que escondió';

  @override
  String get bio4Like3 => 'Conseguir su rara sonrisa tranquila';

  @override
  String get bio4Like4 => 'Una noche sin prisa, solo dos';

  @override
  String get bio4Like5 => 'Que te quedes después de que termine la partida';

  @override
  String get bio4Like6 => 'Una pregunta que quiera responder';

  @override
  String get bio4Dislike1 => 'Partidas apresuradas, sin pensar';

  @override
  String get bio4Dislike2 => 'Apartar la mirada cuando ella te mira';

  @override
  String get bio4Dislike3 => 'Charla trivial que desperdicia la noche';

  @override
  String get bio4Dislike4 => 'Perder contra un jugador distraído';

  @override
  String get bio4Birthday => '31 de octubre 🌙';

  @override
  String get bio4StarSign => 'Escorpio ♏';

  @override
  String get bio4Hobbies => 'Astronomía, filosofía, disfrutar el silencio';

  @override
  String get bio4FaveFood => 'Chocolate oscuro y té negro 🍫';

  @override
  String get bio4FaveGame => 'El que ya ha resuelto en su cabeza';

  @override
  String get bio4Secret =>
      'SÍ le puso nombre al gato. No se lo dijo a nadie. El gato lo sabe.';

  @override
  String get mg1_memoryPeekHint =>
      '¡Memoria exprés! 👀 Memoriza estas 2 cartas…';

  @override
  String mg1_memoryStreakHint(int streak) {
    return 'Toca las cartas para voltearlas — 🔥 racha x$streak (+2 s por pareja)';
  }

  @override
  String mg1_memoryHint(int pairs) {
    return 'Toca las cartas para voltearlas — ¡combina las $pairs parejas!';
  }

  @override
  String get mg1_simonWrong => '¡Mal! 💔';

  @override
  String get mg1_simonReverseYourTurn => '¡Ahora toca en ORDEN INVERSO! 🔄';

  @override
  String get mg1_simonReverseWatch =>
      'Mira… ¡y luego toca en ORDEN INVERSO! 🔄';

  @override
  String get mg1_simonWatchCarefully => 'Mira con atención…';

  @override
  String get mg1_simonYourTurn => '¡Ahora tu turno!';

  @override
  String get mg1_simonGetReady => 'Prepárate…';

  @override
  String mg1_simonRoundInfo(int round, int total, int length) {
    return 'Ronda $round de $total • longitud de la secuencia: $length';
  }

  @override
  String get mg1_simonHintEasyOne =>
      'Mira la secuencia y luego repítela. Queda 1 intento — sin farmear, repetirla no alarga la secuencia.';

  @override
  String mg1_simonHintEasyOther(int count) {
    return 'Mira la secuencia y luego repítela. Quedan $count intentos — sin farmear, repetirla no alarga la secuencia.';
  }

  @override
  String get mg1_simonHintHard =>
      'Mira la secuencia y luego repítela. Desde la ronda 5 algunas rondas van al revés: ¡el cartel te lo dirá!';

  @override
  String get mg1_simonHintNormal =>
      'Mira la secuencia y luego repítela en el mismo orden.';

  @override
  String mg1_heartCatchHint(int target, int seconds) {
    return '¡Toca los corazones que caen! Atrapa $target en ${seconds}s.';
  }

  @override
  String mg1_tapRushHint(int maxMisses) {
    return '¡Toca los círculos antes de que se desvanezcan! Fallar $maxMisses = fin del juego.';
  }

  @override
  String mg1_patternMemoriseHint(String seconds) {
    return 'Memoriza el patrón… ⏱ ${seconds}s';
  }

  @override
  String get mg1_patternRecreate => '¡Recréalo!';

  @override
  String mg1_patternCorrect(int percent) {
    return '✨ ¡$percent% correcto!';
  }

  @override
  String mg1_patternTryAgain(int percent) {
    return '💔 $percent% — inténtalo otra vez';
  }

  @override
  String mg1_patternScoreboard(
    int roundsWon,
    int roundsNeeded,
    int fails,
    int maxFails,
    int percent,
  ) {
    return 'Rondas $roundsWon/$roundsNeeded • Fallos $fails/$maxFails • necesitas ≥$percent%';
  }

  @override
  String get mg1_patternSubmit => 'Enviar';

  @override
  String mg1_patternHint(int roundsNeeded, int percent, int maxMisses) {
    return 'Gana $roundsNeeded rondas con ≥$percent% de precisión • $maxMisses fallos = perder.';
  }

  @override
  String get mg1_wordCorrect => '✨ ¡Correcto!';

  @override
  String mg1_wordCorrectStreak(int streak) {
    return '✨ ¡Correcto! 🔥 x$streak';
  }

  @override
  String mg1_wordWrong(String word) {
    return '💔 No — $word';
  }

  @override
  String get mg1_wordUndo => 'Deshacer';

  @override
  String mg1_wordProgress(
    int letters,
    int placed,
    int wordsWon,
    int winTarget,
  ) {
    return 'Forma $letters letras ($placed/$letters colocadas) • $wordsWon/$winTarget palabras';
  }

  @override
  String mg1_balloonNext(int target) {
    return 'Siguiente: $target';
  }

  @override
  String mg1_balloonNextStreak(int target, int streak) {
    return 'Siguiente: $target 🔥x$streak';
  }

  @override
  String mg1_balloonHint(int total, int maxMisses) {
    return 'Toca los globos en orden 1 → $total • $maxMisses errores = perder';
  }

  @override
  String mg1_balloonHintGold(int total, int maxMisses) {
    return 'Toca los globos en orden 1 → $total • $maxMisses errores = perder • ⭐ globo dorado fuera de orden = +1 vida';
  }

  @override
  String mg2_colorRememberOrder(int count) {
    return '¡Recuerda el orden! ($count colores)';
  }

  @override
  String get mg2_colorReproduceSequence => '¡Reproduce la secuencia!';

  @override
  String mg2_colorWrongItWas(String color) {
    return '¡Mal! Era $color';
  }

  @override
  String get mg2_colorIceBlue => 'Azul hielo';

  @override
  String get mg2_colorPink => 'Rosa';

  @override
  String get mg2_colorGold => 'Dorado';

  @override
  String get mg2_colorMint => 'Menta';

  @override
  String get mg2_colorPurple => 'Morado';

  @override
  String get mg2_colorOrange => 'Naranja';

  @override
  String mg2_mathGetCorrectToWin(int need, int total) {
    return 'Acierta $need/$total para ganar';
  }

  @override
  String get mg2_emojiRemember => '¡Recuerda estos emojis!';

  @override
  String get mg2_emojiWasInSequence => '¿Estaba en la secuencia?';

  @override
  String get mg2_emojiYes => '¡Sí!';

  @override
  String get mg2_emojiNo => 'No';

  @override
  String mg2_emojiRoundWin(int correct, int total) {
    return '$correct/$total — ¡Ronda ganada!';
  }

  @override
  String mg2_emojiRoundMissed(int correct, int total) {
    return '$correct/$total — ¡Fallaste!';
  }

  @override
  String mg2_emojiWinHint(int rounds, int need, int total) {
    return 'Gana $rounds rondas • Necesitas $need/$total por ronda';
  }

  @override
  String mg2_drawTraced(int done, int total) {
    return '$done / $total trazados';
  }

  @override
  String mg2_drawTapDot(int dot) {
    return 'Toca el punto $dot para trazar el corazón';
  }

  @override
  String get mg2_drawPerfectTrace => '¡Trazo perfecto!';

  @override
  String get mg2_puzzleSolved => '¡Resuelto!';

  @override
  String get mg2_puzzleSlideHint =>
      'Desliza las fichas para ordenarlas del 1 → 8';

  @override
  String mg2_puzzleMoves(int count, int total) {
    return 'Movimientos: $count / $total';
  }

  @override
  String get mg2_puzzleUndo => 'Deshacer';

  @override
  String get mg2_puzzleTapHint =>
      'Toca las fichas junto al hueco para deslizarlas';

  @override
  String mg2_spotFound(int found, int total) {
    return '$found / $total encontrados';
  }

  @override
  String get mg2_spotOriginal => 'Original';

  @override
  String get mg2_spotFindDiffs => 'Encuentra las diferencias →';

  @override
  String get mg2_spotTapHint =>
      '¡Toca las celdas de la derecha que se vean distintas!';

  @override
  String get mg3_perfect => '¡Perfecto!';

  @override
  String get mg3_good => '¡Bien!';

  @override
  String get mg3_miss => '¡Fallaste!';

  @override
  String get mg3_tooEarly => '¡Demasiado temprano!';

  @override
  String get mg3_tooLate => '¡Demasiado tarde!';

  @override
  String get mg3_rhythmTapInstruction =>
      '¡Toca cuando el anillo llegue a la zona blanca!';

  @override
  String mg3_secondsCount(int count) {
    return '${count}s';
  }

  @override
  String get mg3_correct => '¡Correcto!';

  @override
  String mg3_itWasEmoji(String emoji) {
    return 'Era $emoji';
  }

  @override
  String get mg3_shadowFinalRound =>
      '¡Ronda final! ¿Qué emoji se esconde en la sombra?';

  @override
  String get mg3_shadowWhichEmoji => '¿Qué emoji se esconde en la sombra?';

  @override
  String get mg3_notAMatchTryAgain => 'No coinciden — ¡inténtalo otra vez!';

  @override
  String get mg3_nowTapMatchingHeart => '¡Ahora toca el corazón que coincide!';

  @override
  String get mg3_tapHeartToStartConnecting =>
      'Toca un corazón para empezar a conectar';

  @override
  String get mg3_colorPink => 'Rosa';

  @override
  String get mg3_colorBlue => 'Azul';

  @override
  String get mg3_colorYellow => 'Amarillo';

  @override
  String mg3_correctOfTotal(int correct, int total) {
    return '$correct / $total correctos';
  }

  @override
  String get mg3_paintEachZoneInstruction =>
      '¡Pinta cada zona! 1️⃣ rosa · 2️⃣ azul · 3️⃣ amarillo';

  @override
  String get mg3_tapToPaint => 'Toca para pintar';

  @override
  String mg3_tapStarFirst(int n) {
    return '¡Toca primero la estrella ⭐ #$n!';
  }

  @override
  String mg3_tapStarNext(int n) {
    return '¡Toca ahora la estrella #$n!';
  }

  @override
  String get mg3_complete => '¡Completo!';

  @override
  String get mg3_target => 'Objetivo:';

  @override
  String get mg3_nowTapAnotherTileToSwap =>
      '¡Ahora toca otra ficha para intercambiar!';

  @override
  String get mg3_tapTileToSelectIt => 'Toca una ficha para seleccionarla';

  @override
  String get mg4_you => 'Tú';

  @override
  String get mg4_getReady => 'Prepárate...';

  @override
  String get mg4_waitForIt => 'Espera... 👀';

  @override
  String get mg4_tapNow => '¡TOCA YA! ⚡';

  @override
  String get mg4_tooEarlyRound => '¡Muy pronto! 😤 Ronda para la waifu';

  @override
  String get mg4_youWinRound => '¡Ganaste! 🎉';

  @override
  String mg4_nameWins(String name) {
    return '¡$name gana! 😏';
  }

  @override
  String mg4_reactionBoth(int playerMs, String name, int waifuMs) {
    return 'Tú ${playerMs}ms · $name ${waifuMs}ms';
  }

  @override
  String mg4_reactionWaifuNotTapped(String name, int waifuMs) {
    return '$name ${waifuMs}ms · aún no habías tocado';
  }

  @override
  String mg4_reactionWaifuTooEarly(String name, int waifuMs) {
    return '$name ${waifuMs}ms · ¡muy pronto!';
  }

  @override
  String get mg4_reactionInstruction => 'Toca cuando veas ⚡ ¡TOCA YA!';

  @override
  String mg4_cardScore(int playerValue, int waifuValue) {
    return '($playerValue vs $waifuValue)';
  }

  @override
  String mg4_cardWaifuWins(String name, int waifuValue, int playerValue) {
    return '¡$name gana! 😏 ($waifuValue vs $playerValue)';
  }

  @override
  String mg4_cardValue(int value) {
    return '(valor: $value)';
  }

  @override
  String mg4_isChoosing(String name) {
    return '$name está eligiendo... 🤔';
  }

  @override
  String get mg4_pickYourCard => '¡Elige tu carta!';

  @override
  String get mg4_youChose => 'Elegiste:';

  @override
  String mg4_cellsLeftClaimMore(int count, String name) {
    return 'Quedan $count celdas · ¡reclama más que $name!';
  }

  @override
  String mg4_numberYouGotIt(int ms) {
    return '¡Lo lograste! 🎉 ${ms}ms';
  }

  @override
  String mg4_numberWaifuFaster(String name, int ms) {
    return '¡$name fue más rápida! 😤 ${ms}ms';
  }

  @override
  String mg4_tapTarget(int target) {
    return 'Toca: $target';
  }

  @override
  String get mg4_findTapTarget =>
      '¡Encuentra y toca primero el número objetivo!';

  @override
  String mg4_tapHeartsBeforeName(String name) {
    return '¡Toca los corazones antes que $name!';
  }

  @override
  String mg4_tapTileNext(int n) {
    return '¡Toca ahora la ficha #$n!';
  }

  @override
  String get mg4_done => '🎉 ¡Listo!';

  @override
  String mg4_finishBeforeName(String name) {
    return '¡Termina antes que $name!';
  }

  @override
  String mg4_tapTileFirst(int n) {
    return '¡Toca primero el #$n!';
  }

  @override
  String mg4_nextTile(int n) {
    return 'Siguiente: #$n';
  }

  @override
  String mg4_bubbleInstruction(int count) {
    return '¡Revienta las burbujas en orden del 1 → $count!';
  }

  @override
  String get profile_bondAndStats => 'Vínculo y estadísticas';

  @override
  String get profile_winRate => 'Tasa de victorias';

  @override
  String get profile_totalGames => 'Partidas totales';

  @override
  String profile_galleryHint(String name) {
    return 'Gana partidas y visita la tienda para coleccionar las imágenes de $name.';
  }

  @override
  String get profile_personalityShy => 'Tímida y dulce';

  @override
  String get profile_personalityTsundere => 'Tsundere';

  @override
  String get profile_personalityFlirty => 'Coqueta';

  @override
  String get profile_personalityCheerful => 'Alegre';

  @override
  String get profile_personalityMysterious => 'Misteriosa';

  @override
  String get levelmapFreePlay => 'Juego libre';

  @override
  String get selectNext => 'Siguiente ♡';

  @override
  String get selectNextDuoVs1 => 'Siguiente ♡  (2 vs 1)';

  @override
  String get selectNextPickRival => 'Siguiente ♡  (elige rival)';

  @override
  String selectLevelWins(int level, int wins) {
    return 'Nv.$level  •  $wins victorias';
  }

  @override
  String get selectPersonalityShy => '🌸 Tímida y dulce';

  @override
  String get selectPersonalityTsundere => '❄️ Tsundere';

  @override
  String get selectPersonalityFlirty => '🌺 Coqueta';

  @override
  String get selectPersonalityCheerful => '🌿 Alegre';

  @override
  String get selectPersonalityMysterious => '🌙 Misteriosa';

  @override
  String get configTwoVsOne => '2 vs 1 ♡';

  @override
  String get configVsYou => 'vs ti ♡';

  @override
  String get configPlay => '¡Jugar!  ♡';

  @override
  String get configDifficultyEasyName => 'Kawaii Fácil';

  @override
  String get configDifficultyNormalName => 'Normal';

  @override
  String get configDifficultyHardName => 'Tsundere Difícil';

  @override
  String get configDifficultyEasyDesc => 'Relajado y divertido';

  @override
  String get configDifficultyNormalDesc => 'Un desafío equilibrado';

  @override
  String get configDifficultyHardDesc => 'Sin piedad — ¿te atreves?';

  @override
  String get freeMemoryMatch => 'Memoria';

  @override
  String get freeSimonSays => 'Simón dice';

  @override
  String get freeHeartCatch => 'Atrapa corazones';

  @override
  String get freeTapRush => 'Toques rápidos';

  @override
  String get freePatternMirror => 'Espejo de patrones';

  @override
  String get freeWordScramble => 'Palabras revueltas';

  @override
  String get freeBalloonPop => 'Explota globos';

  @override
  String get freeColorChain => 'Cadena de colores';

  @override
  String get freeMathSprint => 'Sprint de matemáticas';

  @override
  String get freeEmojiSequence => 'Secuencia de emojis';

  @override
  String get game_youLabel => 'Tú';

  @override
  String get game_powerUsed => 'Usado';

  @override
  String get game_powerPeek => 'Espiar ✨';

  @override
  String get game_powerFreeze => 'Congelar ❄️';

  @override
  String get game_powerSwap => 'Intercambiar ♻️';

  @override
  String get game_powerDouble => 'Doble ♡♡';

  @override
  String get game_powerOracle => 'Oráculo 🔮';

  @override
  String get game_powerDefault => 'Poder ✨';

  @override
  String get game_secondsSuffix => ' s';

  @override
  String result_shareWinText(String name, String emoji) {
    return '¡Acabo de vencer a $name $emoji en My Waifu Playground! ♡';
  }

  @override
  String result_sharePlayText(String name, String emoji) {
    return '¡Jugando a My Waifu Playground con $name $emoji! ♡';
  }

  @override
  String result_fallbackWin(String emoji) {
    return '$emoji ¡Eres increíble! La próxima vez te gano... ♡';
  }

  @override
  String result_fallbackDraw(String emoji) {
    return '$emoji ¡Empate! Estamos perfectamente a la par~ ♡';
  }

  @override
  String result_fallbackLose(String emoji) {
    return '$emoji ¡Mejor suerte la próxima vez! Te estaré esperando ♡';
  }

  @override
  String gift_shareUnlocked(String name, String emoji) {
    return '¡Acabo de desbloquear una imagen de $name en My Waifu Playground! $emoji';
  }

  @override
  String get gift_openBoxSemantics => 'Abrir la caja de regalo';

  @override
  String get store_allFilter => 'Todo';

  @override
  String get store_shareText => '✨ Galería de mis waifus';

  @override
  String get store_permissionDeniedBody =>
      'Se denegó el acceso a la galería. Para guardar imágenes, ve a:\n\nAjustes → Apps → My Waifus TTT → Permisos → Fotos / Medios\n\ny permite el acceso.';

  @override
  String get store_ownedBadge => '♡ Obtenido';

  @override
  String get store_freeLabel => 'Gratis';

  @override
  String get waifus_personalityShy => 'Tímida';

  @override
  String get waifus_personalityTsundere => 'Tsundere';

  @override
  String get waifus_personalityFlirty => 'Coqueta';

  @override
  String get waifus_personalityCheerful => 'Alegre';

  @override
  String get waifus_personalityMysterious => 'Misteriosa';

  @override
  String get waifus_profile => 'Perfil';

  @override
  String get history_win => 'Victoria';

  @override
  String get history_loss => 'Derrota';

  @override
  String history_minutesAgo(int count) {
    return 'hace $count min';
  }

  @override
  String history_hoursAgo(int count) {
    return 'hace $count h';
  }

  @override
  String history_daysAgo(int count) {
    return 'hace $count días';
  }

  @override
  String get history_yesterday => 'Ayer';

  @override
  String get shell_typeDrawTrace => 'Trazo dibujado';

  @override
  String get shell_typePuzzleSlide => 'Rompecabezas deslizante';

  @override
  String get shell_typeSpotDiff => 'Encuentra las diferencias';

  @override
  String get shell_typeRhythmTap => 'Toques de ritmo';

  @override
  String get shell_typeShadowMatch => 'Combinación de sombras';

  @override
  String get shell_typeHeartConnect => 'Conecta corazones';

  @override
  String get shell_typeColorPaint => 'Pinta por colores';

  @override
  String get shell_typeStarTrace => 'Traza la estrella';

  @override
  String get shell_typeWaifuPuzzle => 'Rompecabezas waifu';

  @override
  String get shell_typeBubbleFloat => 'Burbujas flotantes';

  @override
  String get shell_typeReactionDuel => 'Duelo de reflejos';

  @override
  String get shell_typeColorTerritory => 'Territorio de color';

  @override
  String get shell_typeCardBattle => 'Batalla de cartas';

  @override
  String get shell_typeNumberDuel => 'Duelo de números';

  @override
  String get shell_typeWhackBattle => 'Batalla de golpes';

  @override
  String get shell_typeTileRace => 'Carrera de fichas';

  @override
  String get lvlTitle1 => 'Dibuja su corazón ✏️';

  @override
  String get lvlTitle2 => 'Pétalos de la memoria 🃏';

  @override
  String get lvlTitle3 => 'Mirando las estrellas ⭐';

  @override
  String get lvlTitle4 => 'Lluvia de cerezas ♥';

  @override
  String get lvlTitle5 => 'Encuentra la diferencia 🔍';

  @override
  String get lvlTitle6 => 'Flores arcoíris 🎨';

  @override
  String get lvlTitle7 => 'Jardín de burbujas 🫧';

  @override
  String get lvlTitle8 => 'Tormenta de pétalos ⚡';

  @override
  String get lvlTitle9 => 'Mosaico waifu 🖼️';

  @override
  String get lvlTitle10 => 'Sigue su ritmo 🎵';

  @override
  String get lvlTitle11 => 'Más rápida que Sakura ⚤️';

  @override
  String get lvlTitle12 => 'Territorio de pétalos 🗺️';

  @override
  String get lvlTitle13 => 'Batalla floral 🃏';

  @override
  String get lvlTitle14 => 'Conteo de pétalos 🔢';

  @override
  String get lvlTitle15 => 'Golpea la flor 🐹';

  @override
  String get lvlTitle16 => 'Carrera floral 🏁';

  @override
  String get lvlTitle17 => 'Ritmo de cereza 🥁';

  @override
  String get lvlTitle18 => 'Espejo de pétalos 🔮';

  @override
  String get lvlTitle19 => 'Palabras florales 🔤';

  @override
  String get lvlTitle20 => 'Matemáticas florales 🔢';

  @override
  String get lvlTitle21 => 'Rompecabezas de hielo 🧩';

  @override
  String get lvlTitle22 => 'Palabras congeladas 🔤';

  @override
  String get lvlTitle23 => 'Silueta de sombra 🌑';

  @override
  String get lvlTitle24 => 'Cálculos helados 🔢';

  @override
  String get lvlTitle25 => 'Constelación de corazones 💕';

  @override
  String get lvlTitle26 => 'Cuadrícula de escarcha 🔮';

  @override
  String get lvlTitle27 => 'Ritmo de hielo 🥁';

  @override
  String get lvlTitle28 => 'Emojis de invierno 😺';

  @override
  String get lvlTitle29 => 'Lienzo de hielo 🖌️';

  @override
  String get lvlTitle30 => 'Explota la bola de nieve 🎈';

  @override
  String get lvlTitle31 => 'Reflejos de hielo ⚤️';

  @override
  String get lvlTitle32 => 'Territorio congelado 🗺️';

  @override
  String get lvlTitle33 => 'Duelo de copos de nieve 🃏';

  @override
  String get lvlTitle34 => 'Números de escarcha 🔢';

  @override
  String get lvlTitle35 => 'Batalla de bolas de nieve 🐹';

  @override
  String get lvlTitle36 => 'Carrera de ventisca 🏁';

  @override
  String get lvlTitle37 => 'Corazones de cristal ♥';

  @override
  String get lvlTitle38 => 'Diferencias de invierno 🔍';

  @override
  String get lvlTitle39 => 'Cartas de hielo 🃏';

  @override
  String get lvlTitle40 => 'Secuencia de escarcha 🎵';

  @override
  String get lvlTitle41 => 'Lluvia de corazones ♥';

  @override
  String get lvlTitle42 => 'Revienta esos globos 🎈';

  @override
  String get lvlTitle43 => 'Garabato de Hana ✏️';

  @override
  String get lvlTitle44 => 'Ráfaga de toques ⚡';

  @override
  String get lvlTitle45 => 'Emojis florales 😺';

  @override
  String get lvlTitle46 => 'El jardín de Hana 🃏';

  @override
  String get lvlTitle47 => 'Colores de pétalos 🎨';

  @override
  String get lvlTitle48 => 'Cuadrícula del jardín 🔮';

  @override
  String get lvlTitle49 => 'El ritmo de Hana 🎵';

  @override
  String get lvlTitle50 => 'Matemáticas con flores 🔢';

  @override
  String get lvlTitle51 => 'Reflejos de pétalos ⚤️';

  @override
  String get lvlTitle52 => 'Conquista del jardín 🗺️';

  @override
  String get lvlTitle53 => 'Cartas florales 🃏';

  @override
  String get lvlTitle54 => 'Números de flores 🔢';

  @override
  String get lvlTitle55 => 'Golpe en el jardín 🐹';

  @override
  String get lvlTitle56 => 'Carrera de flores 🏁';

  @override
  String get lvlTitle57 => 'Rompecabezas de Hana 🧩';

  @override
  String get lvlTitle58 => 'Palabras de ramo 🔤';

  @override
  String get lvlTitle59 => 'Diferencias en el jardín 🔍';

  @override
  String get lvlTitle60 => 'Jardín estrellado ⭐';

  @override
  String get lvlTitle61 => 'Círculos veloces ⚡';

  @override
  String get lvlTitle62 => 'Lienzo eléctrico 🖌️';

  @override
  String get lvlTitle63 => 'Ritmo y secuencia 🎵';

  @override
  String get lvlTitle64 => 'Emojis del escenario 😺';

  @override
  String get lvlTitle65 => 'Cartas de Miku 🃏';

  @override
  String get lvlTitle66 => 'Frenesí de globos 🎈';

  @override
  String get lvlTitle67 => 'Espejo de circuitos 🔮';

  @override
  String get lvlTitle68 => 'Corazones de fans ♥';

  @override
  String get lvlTitle69 => 'Matemáticas del escenario 🔢';

  @override
  String get lvlTitle70 => 'Letras revueltas 🔤';

  @override
  String get lvlTitle71 => 'Reacción en el escenario ⚤️';

  @override
  String get lvlTitle72 => 'Territorio del escenario 🗺️';

  @override
  String get lvlTitle73 => 'Duelo de cartas de fans 🃏';

  @override
  String get lvlTitle74 => 'Números de ídolo 🔢';

  @override
  String get lvlTitle75 => '¡Golpea en el concierto! 🐹';

  @override
  String get lvlTitle76 => 'Carrera de setlist 🏁';

  @override
  String get lvlTitle77 => 'Burbujas del escenario 🪷';

  @override
  String get lvlTitle78 => 'Corazones de neón 💕';

  @override
  String get lvlTitle79 => 'Sombras tras bambalinas 🌑';

  @override
  String get lvlTitle80 => 'Autógrafo de Miku ✏️';

  @override
  String get lvlTitle81 => 'Ritmo lunar 🥁';

  @override
  String get lvlTitle82 => 'Rompecabezas a la luz de la luna 🧩';

  @override
  String get lvlTitle83 => 'Encuentra la sombra 🔍';

  @override
  String get lvlTitle84 => 'Silueta oscura 🌑';

  @override
  String get lvlTitle85 => 'Corazones lunares 💕';

  @override
  String get lvlTitle86 => 'Constelación ⭐';

  @override
  String get lvlTitle87 => 'Retrato de Rei 🖼️';

  @override
  String get lvlTitle88 => 'Burbujas del vacío 🫧';

  @override
  String get lvlTitle89 => 'Lienzo a la luz de la luna 🖌️';

  @override
  String get lvlTitle90 => 'Interludio de Rei ✏️';

  @override
  String get lvlTitle91 => 'Reflejos lunares ⚤️';

  @override
  String get lvlTitle92 => 'Territorio iluminado por la luna 🗺️';

  @override
  String get lvlTitle93 => 'Cartas oscuras 🃏';

  @override
  String get lvlTitle94 => 'Números nocturnos 🔢';

  @override
  String get lvlTitle95 => 'Golpe lunar 🐹';

  @override
  String get lvlTitle96 => 'Carrera del eclipse 🏁';

  @override
  String get lvlTitle97 => 'Corazones al caer la luna ♥';

  @override
  String get lvlTitle98 => 'Melodía oscura 🎵';

  @override
  String get lvlTitle99 => 'Letras nocturnas 🔤';

  @override
  String get lvlTitle100 => 'La gran final de Rei 🎈';

  @override
  String get storeItem_sakura_bg_default_name => 'Jardín de Sakura';

  @override
  String get storeItem_sakura_bg_default_desc =>
      'Pétalos de cerezo cayendo suavemente. Desbloqueado desde el inicio.';

  @override
  String get storeItem_sakura_bg_moon_name => 'Pétalos a la luz de la luna';

  @override
  String get storeItem_sakura_bg_moon_desc =>
      'Sakura bajo la suave luz de la luna. Misteriosa y encantadora.';

  @override
  String get storeItem_sakura_bg_rainy_name => 'Floración bajo la lluvia';

  @override
  String get storeItem_sakura_bg_rainy_desc =>
      'Pétalos cayendo bajo una suave lluvia primaveral. Belleza agridulce.';

  @override
  String get storeItem_sakura_bg_bedroom_name => 'La habitación de Sakura';

  @override
  String get storeItem_sakura_bg_bedroom_desc =>
      'Un vistazo a su acogedora habitación llena de flores. Muy personal.';

  @override
  String get storeItem_yuki_bg_default_name => 'Lago congelado';

  @override
  String get storeItem_yuki_bg_default_desc =>
      'Un lago congelado completamente quieto que refleja el cielo de invierno.';

  @override
  String get storeItem_yuki_bg_snowfall_name => 'Nevada silenciosa';

  @override
  String get storeItem_yuki_bg_snowfall_desc =>
      'Nieve cayendo suavemente en el crepúsculo azul pálido.';

  @override
  String get storeItem_yuki_bg_aurora_name => 'Noche de auroras';

  @override
  String get storeItem_yuki_bg_aurora_desc =>
      'Auroras boreales danzando en un oscuro cielo de invierno. Impresionante.';

  @override
  String get storeItem_yuki_bg_secret_name => 'El secreto de Yuki';

  @override
  String get storeItem_yuki_bg_secret_desc =>
      'Una escena cálida e íntima que jamás admitiría haberte mostrado.';

  @override
  String get storeItem_hana_bg_default_name => 'Floración tropical';

  @override
  String get storeItem_hana_bg_default_desc =>
      'Flores tropicales vibrantes bajo la cálida luz de la tarde.';

  @override
  String get storeItem_hana_bg_sunset_name => 'Atardecer dorado';

  @override
  String get storeItem_hana_bg_sunset_desc =>
      'La cálida luz del atardecer, perfecta para una noche romántica.';

  @override
  String get storeItem_hana_bg_pool_name => 'Piscina secreta';

  @override
  String get storeItem_hana_bg_pool_desc =>
      'Una piscina oculta rodeada de flores exóticas. Muy tentadora.';

  @override
  String get storeItem_hana_bg_boudoir_name => 'El boudoir de Hana';

  @override
  String get storeItem_hana_bg_boudoir_desc =>
      'Su espacio personal, lleno de calidez y misterio.';

  @override
  String get storeItem_miku_bg_default_name => 'Sueños de pradera';

  @override
  String get storeItem_miku_bg_default_desc =>
      'Una pradera luminosa y alegre rebosante de flores silvestres.';

  @override
  String get storeItem_miku_bg_festival_name => 'Festival de verano';

  @override
  String get storeItem_miku_bg_festival_desc =>
      'Faroles y fuegos artificiales en una cálida noche de verano.';

  @override
  String get storeItem_miku_bg_rainbows_name => 'Mundo arcoíris';

  @override
  String get storeItem_miku_bg_rainbows_desc =>
      'Tan brillante y colorida como la propia Miku.';

  @override
  String get storeItem_miku_bg_cozy_name => 'Rincón acogedor';

  @override
  String get storeItem_miku_bg_cozy_desc =>
      'Su rinconcito feliz del mundo. Lleno de alegría.';

  @override
  String get storeItem_rei_bg_default_name => 'Crepúsculo violeta';

  @override
  String get storeItem_rei_bg_default_desc =>
      'La transición entre el día y la noche, pintada de violeta.';

  @override
  String get storeItem_rei_bg_stars_name => 'Observatorio estelar';

  @override
  String get storeItem_rei_bg_stars_desc =>
      'Una vista del cosmos desde la azotea. Contemplativa.';

  @override
  String get storeItem_rei_bg_void_name => 'El vacío entre ambos';

  @override
  String get storeItem_rei_bg_void_desc =>
      'Un espacio liminal. Hermoso y ligeramente inquietante.';

  @override
  String get storeItem_rei_bg_sanctum_name => 'El santuario de Rei';

  @override
  String get storeItem_rei_bg_sanctum_desc =>
      'Su espacio más privado. Te lo confía a ti.';

  @override
  String get settingsTitle => 'Ajustes';

  @override
  String get settingsMusic => 'Música';

  @override
  String get settingsSoundEffects => 'Efectos de sonido';

  @override
  String get settingsVibration => 'Vibración';

  @override
  String get settingsNotifications => 'Notificaciones';

  @override
  String get notifPromptTitle => 'Recordatorios de juego';

  @override
  String notifPromptBody(String name) {
    return '¿Quieres que $name te recuerde venir a jugar?';
  }

  @override
  String get notifEnable => 'Activar';

  @override
  String get notifNotNow => 'Ahora no';

  @override
  String get notifDeniedBody =>
      'Las notificaciones están desactivadas. Permítelas en Ajustes del sistema > Apps > My Waifu Playground > Notificaciones.';
}
