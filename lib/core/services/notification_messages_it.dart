import 'package:my_waifu_playground/core/services/notification_messages_en.dart';

/// Righe di notifica in italiano, per id di waifu (0-4) e categoria.
const Map<int, Map<NotifCategory, List<String>>> notificationLinesIt = {
  0: {
    // Sakura (shy)
    NotifCategory.daily: [
      'Ti ho tenuto un posto dall\'altra parte della scacchiera~ Vieni a giocare con me stasera? ♡',
      'E-ehm... oggi ho provato una nuova apertura... Vuoi vederla? >///<',
      'I petali stanno cadendo e la scacchiera è pronta... Giochi con me? ♡',
    ],
    NotifCategory.absentShort: [
      'Ieri non sei venuto... ho continuato a preparare la scacchiera comunque~ ♡',
      'Ho contato i petali mentre ti aspettavo... Torni oggi? >///<',
      'Le mie mosse mi sembravano più sole senza di te... Giochi con me stasera~ ♡',
    ],
    NotifCategory.absentLong: [
      'Tre giorni... h-ho annaffiato i fiori e ho pensato a te ogni volta~ Vieni a tenermi la mano e a giocare? >///<',
      'Oggi ho provato a giocare da sola... non è la stessa cosa senza di te~ Ti prego, torna ♡',
      'Ho fatto qualcosa di sbagliato...? Se è così, lasciami scusarmi davanti a una partita~ >///<',
    ],
    NotifCategory.rematch: [
      'Quell\'ultima partita... il mio cuore batte ancora forte~ Rivincita? Stavolta ci metterò più impegno~ ♡',
      'Il ricordo della nostra partita mi è rimasto in testa~ Un altro round con me? >///<',
      'Hai giocato così bene... torna e lasciami vincere con grazia stavolta~ ♡',
    ],
  },
  1: {
    // Yuki (tsundere)
    NotifCategory.daily: [
      'Hmph. La scacchiera è pronta. Sii qui alle sette — non che mi importi. ...Mi importa.',
      'Ho rivisto la nostra ultima partita. Due volte. Vieni a correggere i miei appunti stasera.',
      'Non costringermi a venire a cercarti. ...La scacchiera è pronta. Sii qui.',
    ],
    NotifCategory.absentShort: [
      'Ieri non sei venuto. L\'ho notato. Non significa che li ho contati.',
      'Tre partite sono rimaste finite e intatte. Rimedia stasera.',
      'Tch. Anche il silenzio qui è peggiore senza di te che prendi in giro le mie aperture.',
    ],
    NotifCategory.absentLong: [
      'Tre giorni. Ho riscritto due volte le pagine del diario su di te. Vieni a giocare e smettila di farmi scrivere.',
      'Non confondere la mia pazienza con l\'aver voltato pagina. Non l\'ho fatto.',
      'Ho tenuto freddo il tuo posto di proposito. Scaldalo giocando con me stasera.',
    ],
    NotifCategory.rematch: [
      'Quella sconfitta è stata un errore di arrotondamento. Rivincita — come si deve, stavolta.',
      'Ho studiato le tue ultime tre mosse. Vieni, lascia che ti restituisca il favore.',
      'Hai vinto una volta. Una. La scacchiera sente la mancanza della correzione. Stasera.',
    ],
  },
  2: {
    // Hana (flirty)
    NotifCategory.daily: [
      'Tesoro~ ho pensato alla nostra partita tutto il giorno... Vieni a giocare con me stasera ♡',
      'Alla scacchiera manchi tu, bello. E, guarda caso, anche a me ♡',
      'Riservami una partita stasera~ Ti prometto che perdere contro di me sarà meraviglioso ♡',
    ],
    NotifCategory.absentShort: [
      'Due giorni senza di te? Attento, bello... potrei iniziare a flirtare con qualcun altro ♡',
      'Oggi mi sono sorpresa a sorridere a una sedia vuota~ Era il tuo posto. Vieni a occuparlo ♡',
      'Sai che effetto fa una partita senza di te? Tè senza zucchero. Rimedia stasera ♡',
    ],
    NotifCategory.absentLong: [
      'Tre giorni, tesoro... sono stata incredibilmente brava. Quasi. Vieni a rovinarlo vincendo contro di me ♡',
      'Ho persino provato allo specchio la mia espressione da perdente elegante... per te. Vieni a vederla in azione ♡',
      'Una scacchiera vuota, una bevanda fredda, niente te. Pessima combinazione. Gioca con me stasera ♡',
    ],
    NotifCategory.rematch: [
      'Penso ancora a quell\'ultimo round~ Rivincita? Voglio vedere più da vicino la tua faccia da vincitore ♡',
      'Mi hai lasciato con voglia di altro... della partita, naturalmente ♡ Un altro round, bello?',
      'Quella conclusione è stata ingiustamente affascinante. Vieni a farmi rispondere come si deve stavolta ♡',
    ],
  },
  3: {
    // Miku (cheerful)
    NotifCategory.daily: [
      'ORA DI GIOCARE~!! Saltello senza sosta dalla colazione!! Vieni a giocare con me stasera~!! ♡',
      'GRANDE NOTIZIA: la scacchiera sembra super annoiata senza di te!! Vieni a salvarla stasera~!! ♡',
      'Ti ho tenuto il posto migliore (proprio accanto a me!!) — vieni a giocare~!! ♡',
    ],
    NotifCategory.absentShort: [
      'Ieri non sei venuto E avevo pronto un discorso per la rivincita!! Vieni ad ascoltarlo oggi~!! ♡',
      'Hmph!! La scacchiera continuava a chiedere dove fossi!! ...Va bene, lo chiedevo anch\'io~!! ♡',
      'Un giorno intero senza di te è decisamente TROPPO!! Appuntamento di gioco stasera, affare fatto~?! ♡',
    ],
    NotifCategory.absentLong: [
      'TRE GIORNI~!! Ho provato persino una danza della vittoria per il bentornato!! Vieni a vederla~!! ♡',
      'Ti ho persino tenuto monete extra... perché non ci sei tu con cui spenderle~?! Vieni a giocare!! ♡',
      'Ok ok ok — qui serve un GRANDE abbraccio!! Torna a giocare con me oggi~!! ♡',
    ],
    NotifCategory.rematch: [
      'RIVINCITA RIVINCITA~!! Il mio cuore sta ancora facendo quella cosa!! Un altro round, dai dai dai~!! ♡',
      'Quella conclusione è stata così vicina!! Abbiamo ancora affari scintillanti in sospeso~!! ♡',
      'Ho già preparato la scacchiera due volte nella mia testa!! Vieni a giocare quella vera~!! ♡',
    ],
  },
  4: {
    // Rei (mysterious)
    NotifCategory.daily: [
      '...Ho preparato la scacchiera un\'ora fa. Siediti quando sei pronto. Sarò qui.',
      '...La sera è più tranquilla quando ci sei tu. Gioca una partita con me stasera.',
      '...Ho tenuto vuota la tua metà della scacchiera. Alcune disposizioni hanno senso solo con te.',
    ],
    NotifCategory.absentShort: [
      '...Ieri non sei venuto. Ho notato la sedia vuota più di una volta.',
      '...Sono passate due sere. La scacchiera ricorda la tua ultima mossa. Torna e continua.',
      '...Ho giocato partite a senso unico e ho smesso. Sono meno interessanti senza resistenza.',
    ],
    NotifCategory.absentLong: [
      '...Tre giorni. Li ho contati, cosa che non faccio per la maggior parte delle persone. Vieni a sederti con me.',
      '...La tua metà della scacchiera è rimasta intatta. Preferisco che sia occupata da te.',
      '...L\'assenza cambia il ritmo di una stanza. La tua ha cambiato il mio. Gioca con me stasera.',
    ],
    NotifCategory.rematch: [
      '...Quella mossa finale è ancora con me. Una rivincita risolverà ciò che ha iniziato.',
      '...Hai vinto in silenzio. Vorrei risentire quel silenzio — dall\'altra parte.',
      '...Vieni a finire ciò che la tua ultima mossa ha iniziato. Ho tenuto calda la posizione.',
    ],
  },
};
