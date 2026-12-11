/// Categorías de mensajes de notificación por waifu.
enum NotifCategory {
  /// Invitación diaria a jugar.
  daily,

  /// Ausencia corta (1-2 días sin jugar).
  absentShort,

  /// Ausencia larga (3+ días).
  absentLong,

  /// Revancha tras una sesión reciente.
  rematch,
}

/// Líneas de notificación en inglés, por id de waifu (0-4) y categoría.
/// `{name}` se sustituye por el nombre de la waifu al programar.
const Map<int, Map<NotifCategory, List<String>>> notificationLinesEn = {
  0: {
    // Sakura (shy)
    NotifCategory.daily: [
      'I saved you a seat across the board~ Come play with me tonight? ♡',
      'U-um... I practiced a new opening today... Want to see it? >///<',
      'The petals are falling and the board is ready... Play with me? ♡',
    ],
    NotifCategory.absentShort: [
      'You did not come yesterday... I kept setting up the board anyway~ ♡',
      'I counted the petals while waiting for you... Come back today? >///<',
      'My moves felt lonelier without you... Play with me tonight~ ♡',
    ],
    NotifCategory.absentLong: [
      'Three days... I-I watered the blossoms and thought of you every time~ Come hold my hand and play? >///<',
      'I tried playing alone today... it is not the same without you~ Please come back ♡',
      'Did I do something wrong...? If I did, let me apologize over a game~ >///<',
    ],
    NotifCategory.rematch: [
      'That last game... my heart is still racing~ Rematch? This time I will try harder~ ♡',
      'Leftovers from our game are still on my mind~ One more round with me? >///<',
      'You played so well... come back and let me win beautifully this time~ ♡',
    ],
  },
  1: {
    // Yuki (tsundere)
    NotifCategory.daily: [
      'Hmph. The board is set. Be here at seven — not that I care. ...I care.',
      'I reviewed our last game. Twice. Come correct my notes tonight.',
      'Do not make me come find you. ...The board is ready. Be here.',
    ],
    NotifCategory.absentShort: [
      'You missed yesterday. I noticed. That does not mean I counted.',
      'Three games sat finished and untouched. Fix that tonight.',
      'Tch. Even the silence here is worse without you mocking my openings.',
    ],
    NotifCategory.absentLong: [
      'Three days. I rewrote my journal entries about you twice. Come play and stop making me write.',
      'Do not mistake my patience for having moved on. I have not.',
      'I kept your seat cold on purpose. Warm it up by playing me tonight.',
    ],
    NotifCategory.rematch: [
      'That loss was a rounding error. Rematch — properly this time.',
      'I have studied your last three moves. Come let me return the favour.',
      'You won once. Once. The board misses the correction. Tonight.',
    ],
  },
  2: {
    // Hana (flirty)
    NotifCategory.daily: [
      'Darling~ I have been thinking about our game all day... Come play with me tonight ♡',
      'The board misses you, handsome. And so, coincidentally, do I ♡',
      'Save me a game tonight~ I promise to make losing to me feel wonderful ♡',
    ],
    NotifCategory.absentShort: [
      'Two days without you? Careful, handsome... I might start flirting with someone else ♡',
      'I caught myself smiling at an empty chair today~ That was your seat. Come fill it ♡',
      'You know what a game without you feels like? Tea without sugar. Fix it tonight ♡',
    ],
    NotifCategory.absentLong: [
      'Three days, darling... I have been remarkably good. Almost. Come ruin it by winning against me ♡',
      'I even practiced my graceful-loser face in the mirror... for you. Come see it in action ♡',
      'An empty board, a cold drink, no you. Terrible combination. Play with me tonight ♡',
    ],
    NotifCategory.rematch: [
      'Still thinking about that last round~ Rematch? I want a closer look at your winning face ♡',
      'You left me wanting more... of the game, naturally ♡ One more round, handsome?',
      'That finish was unfairly charming. Come let me answer properly this time ♡',
    ],
  },
  3: {
    // Miku (cheerful)
    NotifCategory.daily: [
      'PLAY TIME~!! I have been bouncing since breakfast!! Come play with me tonight~!! ♡',
      'BIG NEWS: the board looks super bored without you!! Rescue it tonight~!! ♡',
      'I saved you the best seat (right next to me!!) — come play~!! ♡',
    ],
    NotifCategory.absentShort: [
      'You missed yesterday AND I had a rematch speech ready!! Come hear it today~!! ♡',
      'Hmph!! The board kept asking where you were!! ...Fine, I was asking too~!! ♡',
      'One whole day without you is WAY too many!! Play date tonight, deal~?! ♡',
    ],
    NotifCategory.absentLong: [
      'THREE DAYS~!! I practiced a welcome-back victory dance and everything!! Come see it~!! ♡',
      'I even saved you extra coins... why is there no you to spend them with~?! Come play!! ♡',
      'Okay okay okay — BIG hug energy needed here!! Come back and play with me today~!! ♡',
    ],
    NotifCategory.rematch: [
      'REMATCH REMATCH~!! My heart is still doing the thing!! One more round, go go go~!! ♡',
      'That finish was SO close!! We have unfinished sparkling business~!! ♡',
      'I already set the board up twice in my head!! Come play the real one~!! ♡',
    ],
  },
  4: {
    // Rei (mysterious)
    NotifCategory.daily: [
      '...I set the board an hour ago. Sit whenever you are ready. I will be here.',
      '...Evening is quieter with you in it. Play a game with me tonight.',
      '...I kept your side of the board empty. Some arrangements only make sense with you.',
    ],
    NotifCategory.absentShort: [
      '...Yesterday you did not come. I noticed the empty chair more than once.',
      '...Two evenings passed. The board remembers your last move. Return and continue it.',
      '...I played one-sided games and stopped. They are less interesting without resistance.',
    ],
    NotifCategory.absentLong: [
      '...Three days. I counted them, which I do not do for most people. Come sit with me.',
      '...Your side of the board has stayed untouched. I find I prefer it occupied by you.',
      '...Absence changes the rhythm of a room. Yours changed mine. Play with me tonight.',
    ],
    NotifCategory.rematch: [
      '...That final move is still with me. A rematch will settle what it started.',
      '...You won quietly. I would like to hear that silence again — from the other side.',
      '...Come finish what your last move began. I have kept the position warm.',
    ],
  },
};
