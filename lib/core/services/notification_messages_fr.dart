// ignore_for_file: lines_longer_than_80_chars

import 'package:my_waifu_playground/core/services/notification_messages_en.dart';

/// Líneas de notificación en francés, por id de waifu (0-4) y categoría.
/// `{name}` se sustituye por el nombre de la waifu al programar.
const Map<int, Map<NotifCategory, List<String>>> notificationLinesFr = {
  0: {
    // Sakura (shy)
    NotifCategory.daily: [
      'Je t’ai gardé une place en face du plateau~ Tu viens jouer avec moi ce soir ? ♡',
      'E-euh... J’ai travaillé une nouvelle ouverture aujourd’hui... Tu veux la voir ? >///<',
      'Les pétales tombent et le plateau est prêt... Tu joues avec moi ? ♡',
    ],
    NotifCategory.absentShort: [
      'Tu n’es pas venu hier... Je n’ai pas arrêté de préparer le plateau quand même~ ♡',
      'J’ai compté les pétales en t’attendant... Tu reviens aujourd’hui ? >///<',
      'Mes coups semblaient plus solitaires sans toi... Tu joues avec moi ce soir~ ♡',
    ],
    NotifCategory.absentLong: [
      'Trois jours... J-J’ai arrosé les fleurs et j’ai pensé à toi à chaque fois~ Viens me tenir la main et jouer ? >///<',
      'J’ai essayé de jouer seule aujourd’hui... Ce n’est pas pareil sans toi~ Reviens, s’il te plaît ♡',
      'J’ai fait quelque chose de mal... ? Si c’est le cas, laisse-moi m’excuser autour d’une partie~ >///<',
    ],
    NotifCategory.rematch: [
      'Cette dernière partie... Mon cœur bat encore la chamade~ Une revanche ? Cette fois, je vais faire de mon mieux~ ♡',
      'Je repense encore à notre partie~ Encore une manche avec moi ? >///<',
      'Tu as si bien joué... Reviens et laisse-moi gagner joliment cette fois~ ♡',
    ],
  },
  1: {
    // Yuki (tsundere)
    NotifCategory.daily: [
      'Hmph. Le plateau est prêt. Sois là à sept heures — pas que ça m’importe. ...Ça m’importe.',
      'J’ai revu notre dernière partie. Deux fois. Viens corriger mes notes ce soir.',
      'Ne m’oblige pas à venir te chercher. ...Le plateau est prêt. Sois là.',
    ],
    NotifCategory.absentShort: [
      'Tu n’es pas venu hier. Je l’ai remarqué. Ça ne veut pas dire que je comptais.',
      'Trois parties terminées et l’une après l’autre, sans y toucher. Répare ça ce soir.',
      'Tch. Même le silence ici est pire sans toi qui te moques de mes ouvertures.',
    ],
    NotifCategory.absentLong: [
      'Trois jours. J’ai réécrit deux fois mes notes de journal à ton sujet. Viens jouer et arrête de me faire écrire.',
      'Ne confonds pas ma patience avec un passage à autre chose. Je ne suis pas passée à autre chose.',
      'J’ai gardé ta place froide exprès. Réchauffe-la en jouant contre moi ce soir.',
    ],
    NotifCategory.rematch: [
      'Cette défaite était une erreur d’arrondi. Une revanche — correctement, cette fois.',
      'J’ai étudié tes trois derniers coups. Viens me laisser te rendre la pareille.',
      'Tu as gagné une fois. Une seule fois. Le plateau te réclame une correction. Ce soir.',
    ],
  },
  2: {
    // Hana (flirty)
    NotifCategory.daily: [
      'Chéri~ Je pense à notre partie toute la journée... Viens jouer avec moi ce soir ♡',
      'Le plateau te réclame, beau gosse. Et moi, par coïncidence, aussi ♡',
      'Réserve-moi une partie ce soir~ Je te promets de te faire adorer perdre contre moi ♡',
    ],
    NotifCategory.absentShort: [
      'Deux jours sans toi ? Attention, beau gosse... Je pourrais commencer à flirter avec quelqu’un d’autre ♡',
      'Je me suis surprise à sourire devant une chaise vide aujourd’hui~ C’était ta place. Viens la remplir ♡',
      'Tu sais ce que c’est, une partie sans toi ? Un thé sans sucre. Répare ça ce soir ♡',
    ],
    NotifCategory.absentLong: [
      'Trois jours, chéri... Je me suis remarquablement bien comportée. Presque. Viens tout gâcher en gagnant contre moi ♡',
      'J’ai même travaillé mon visage de noble perdante devant le miroir... pour toi. Viens le voir en action ♡',
      'Un plateau vide, une boisson fraîche, pas de toi. Terrible combinaison. Joue avec moi ce soir ♡',
    ],
    NotifCategory.rematch: [
      'Je repense encore à cette dernière manche~ Une revanche ? Je veux voir de plus près ton visage de vainqueur ♡',
      'Tu m’as laissé sur ma faim... de la partie, bien sûr ♡ Encore une manche, beau gosse ?',
      'Cette fin était injustement charmante. Viens me laisser répondre comme il se doit cette fois ♡',
    ],
  },
  3: {
    // Miku (cheerful)
    NotifCategory.daily: [
      'C’EST L’HEURE DE JOUER~ !! Je rebondis depuis le petit-déjeuner !! Viens jouer avec moi ce soir~ !! ♡',
      'GRANDE NOUVELLE : le plateau s’ennuie à mort sans toi !! Viens le sauver ce soir~ !! ♡',
      'Je t’ai gardé la meilleure place (juste à côté de moi !!) — Viens jouer~ !! ♡',
    ],
    NotifCategory.absentShort: [
      'Tu as manqué hier ET j’avais préparé un discours de revanche !! Viens l’entendre aujourd’hui~ !! ♡',
      'Hmph !! Le plateau n’arrêtait pas de demander où tu étais !! ...Bon, je demandais aussi, moi~ !! ♡',
      'Un jour entier sans toi, c’est BEAUCOUP trop !! Rendez-vous de jeu ce soir, marché conclu~ ?! ♡',
    ],
    NotifCategory.absentLong: [
      'TROIS JOURS~ !! J’ai même répété une danse de victoire pour ton retour !! Viens la voir~ !! ♡',
      'Je t’ai même gardé des pièces en plus... Pourquoi n’y a-t-il pas de toi pour les dépenser avec moi~ ?! Viens jouer !! ♡',
      'Bon bon bon — il me faut une énorme dose de câlins ici !! Reviens jouer avec moi aujourd’hui~ !! ♡',
    ],
    NotifCategory.rematch: [
      'REVANCHE REVANCHE~ !! Mon cœur fait encore ce truc bizarre !! Encore une manche, allez allez allez~ !! ♡',
      'Cette fin était SI serrée !! On a des affaires pétillantes à terminer~ !! ♡',
      'J’ai déjà installé le plateau deux fois dans ma tête !! Viens jouer la vraie partie~ !! ♡',
    ],
  },
  4: {
    // Rei (mysterious)
    NotifCategory.daily: [
      '...J’ai installé le plateau il y a une heure. Assieds-toi quand tu veux. Je serai là.',
      '...La soirée est plus calme quand tu y es. Joue une partie avec moi ce soir.',
      '...J’ai gardé ton côté du plateau vide. Certaines dispositions n’ont de sens qu’avec toi.',
    ],
    NotifCategory.absentShort: [
      '...Hier, tu n’es pas venu. J’ai remarqué la chaise vide plus d’une fois.',
      '...Deux soirées se sont écoulées. Le plateau se souvient de ton dernier coup. Reviens et continue-le.',
      '...J’ai joué des parties à sens unique avant d’arrêter. Elles sont moins intéressantes sans résistance.',
    ],
    NotifCategory.absentLong: [
      '...Trois jours. Je les ai comptés, ce que je ne fais pour presque personne. Viens t’asseoir avec moi.',
      '...Ton côté du plateau est resté intact. Je constate que je préfère le savoir occupé par toi.',
      '...L’absence change le rythme d’une pièce. La tienne a changé le mien. Joue avec moi ce soir.',
    ],
    NotifCategory.rematch: [
      '...Ce dernier coup est encore en moi. Une revanche règlera ce qu’il a commencé.',
      '...Tu as gagné en silence. J’aimerais entendre à nouveau ce silence — de l’autre côté.',
      '...Viens terminer ce que ton dernier coup a commencé. J’ai gardé la position au chaud.',
    ],
  },
};
