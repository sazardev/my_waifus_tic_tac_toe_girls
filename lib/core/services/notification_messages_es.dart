import 'package:my_waifu_playground/core/services/notification_messages_en.dart';

/// Líneas de notificación en español, por id de waifu (0-4) y categoría.
const Map<int, Map<NotifCategory, List<String>>> notificationLinesEs = {
  0: {
    // Sakura (shy)
    NotifCategory.daily: [
      'Te guardé un sitio frente al tablero~ ¿Vienes a jugar conmigo esta noche? ♡',
      'E-em... hoy practiqué una apertura nueva... ¿Quieres verla? >///<',
      'Caen los pétalos y el tablero está listo... ¿Juegas conmigo? ♡',
    ],
    NotifCategory.absentShort: [
      'Ayer no viniste... igual dejé el tablero preparado para ti~ ♡',
      'Conté los pétalos mientras te esperaba... ¿Vuelves hoy? >///<',
      'Mis jugadas se sentían más solas sin ti... Juega conmigo esta noche~ ♡',
    ],
    NotifCategory.absentLong: [
      'Tres días... regaba las flores pensando en ti cada vez~ Ven, dame la mano y juguemos >///<',
      'Hoy intenté jugar sola... no es lo mismo sin ti~ ¿Vuelves? ♡',
      '¿Hice algo mal...? Si es así, déjame disculparme en una partida~ >///<',
    ],
    NotifCategory.rematch: [
      'Esa última partida... mi corazón sigue acelerado~ ¿Revancha? Esta vez lo intentaré con más fuerza~ ♡',
      'Sigo pensando en nuestra partida~ ¿Una ronda más conmigo? >///<',
      'Jugaste tan bien... vuelve y déjame ganar bonito esta vez~ ♡',
    ],
  },
  1: {
    // Yuki (tsundere)
    NotifCategory.daily: [
      'Hmph. El tablero está listo. A las siete — no es que me importe. ...Me importa.',
      'Revisé nuestra última partida. Dos veces. Ven a corregir mis notas esta noche.',
      'No me hagas ir por ti. ...El tablero está listo. Ven.',
    ],
    NotifCategory.absentShort: [
      'Ayer no viniste. Lo noté. Eso no significa que contara los días.',
      'Tres partidas terminadas y sin tocar. Arrélalo esta noche.',
      'Tch. Hasta el silencio aquí es peor sin que te burles de mis aperturas.',
    ],
    NotifCategory.absentLong: [
      'Tres días. Reescribí dos veces mis notas sobre ti. Ven a jugar y deja de hacerme escribir.',
      'No confundas mi paciencia con haber pasado página. No lo he hecho.',
      'Te dejé el sitio frío a propósito. Entra en calor jugando contra mí esta noche.',
    ],
    NotifCategory.rematch: [
      'Esa derrota fue un error de redondeo. Revancha — pero en serio esta vez.',
      'He estudiado tus tres últimas jugadas. Ven a que te devuelva el favor.',
      'Ganaste una vez. Una. El tablero echa de menos la corrección. Esta noche.',
    ],
  },
  2: {
    // Hana (flirty)
    NotifCategory.daily: [
      'Cariño~ he pensado en nuestra partida todo el día... Ven a jugar conmigo esta noche ♡',
      'El tablero te echa de menos, guapo. Y yo, casualmente, también ♡',
      'Guárdame una partida para esta noche~ prometo que perder contra mí se sentirá maravilloso ♡',
    ],
    NotifCategory.absentShort: [
      '¿Dos días sin ti? Cuidado, guapo... podría empezar a coquetear con otra persona ♡',
      'Hoy me pillé sonriendo a una silla vacía~ Era tu sitio. Ven a ocuparlo ♡',
      '¿Sabes a qué sabe una partida sin ti? A té sin azúcar. Arrélalo esta noche ♡',
    ],
    NotifCategory.absentLong: [
      'Tres días, cariño... me he portado rematadamente bien. Casi. Ven a arruinarlo ganándome ♡',
      'Hasta practiqué en el espejo mi cara de buena perdedora... para ti. Ven a verla en acción ♡',
      'Un tablero vacío, una bebida fría, sin ti. Pésima combinación. Juega conmigo esta noche ♡',
    ],
    NotifCategory.rematch: [
      'Sigo pensando en esa última ronda~ ¿Revancha? Quiero ver más de cerca tu cara de ganador ♡',
      'Me dejaste con ganas de más... de la partida, naturalmente ♡ ¿Una ronda más, guapo?',
      'Ese final fue injustamente encantador. Ven a que responda como es debido esta vez ♡',
    ],
  },
  3: {
    // Miku (cheerful)
    NotifCategory.daily: [
      '¡¡HORA DE JUGAR~!! ¡Estoy botando desde el desayuno!! Ven a jugar conmigo esta noche~!! ♡',
      '¡¡GRAN NOTICIA: el tablero se aburre muchísimo sin ti!! ¡Rescátalo esta noche~!! ♡',
      '¡Te guardé el mejor sitio (¡justo a mi lado!!) — ven a jugar~!! ♡',
    ],
    NotifCategory.absentShort: [
      '¡¡Te perdiste ayer Y tenía un discurso de revancha preparado!! ¡Ven a escucharlo hoy~!! ♡',
      '¡¡Hmph!! ¡El tablero no paraba de preguntar por ti!! ...Vale, yo también preguntaba~!! ♡',
      '¡¡Un día entero sin ti es DEMASIADO!! ¡Cita de juego esta noche, ¿trato~?! ♡',
    ],
    NotifCategory.absentLong: [
      '¡¡TRES DÍAS~!! ¡¡Hasta practiqué una danza de bienvenida!! ¡Ven a verla~!! ♡',
      '¡¡Hasta te ahorré monedas extra... y no hay nadie contigo para gastarlas~?! ¡Ven a jugar!! ♡',
      '¡¡Vale, vale, vale — hace falta un ABRAZO enorme aquí!! ¡Vuelve y juega conmigo hoy~!! ♡',
    ],
    NotifCategory.rematch: [
      '¡¡REVANCHA, REVANCHA~!! ¡Mi corazón sigue haciendo eso!! ¡Una ronda más, venga, venga~!! ♡',
      '¡¡Ese final estuvo TAN cerca!! ¡Tenemos asuntos brillantes sin terminar~!! ♡',
      '¡¡Ya monté el tablero dos veces en mi cabeza!! ¡Ven a jugar la versión real~!! ♡',
    ],
  },
  4: {
    // Rei (mysterious)
    NotifCategory.daily: [
      '...Monté el tablero hace una hora. Siéntate cuando estés listo. Estaré aquí.',
      '...La noche es más tranquila contigo dentro. Juega una partida conmigo esta noche.',
      '...Dejé tu lado del tablero vacío. Algunas disposiciones solo tienen sentido contigo.',
    ],
    NotifCategory.absentShort: [
      '...Ayer no viniste. Noté la silla vacía más de una vez.',
      '...Pasaron dos noches. El tablero recuerda tu última jugada. Vuelve y continúa.',
      '...Jugué partidas de un solo lado y paré. Son menos interesantes sin resistencia.',
    ],
    NotifCategory.absentLong: [
      '...Tres días. Los conté, algo que no hago por casi nadie. Ven a sentarte conmigo.',
      '...Tu lado del tablero sigue intacto. Prefiero que lo ocupes tú.',
      '...La ausencia cambia el ritmo de una habitación. La tuya cambió el mío. Juega conmigo esta noche.',
    ],
    NotifCategory.rematch: [
      '...Esa última jugada sigue conmigo. Una revancha zanjará lo que empezó.',
      '...Ganaste en silencio. Quisiera oír ese silencio otra vez — desde el otro lado.',
      '...Ven a terminar lo que tu última jugada empezó. He mantenido la posición caliente.',
    ],
  },
};
