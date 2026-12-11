import 'package:my_waifu_playground/core/constants/waifus/hana.dart';
import 'package:my_waifu_playground/core/constants/waifus/miku.dart';
import 'package:my_waifu_playground/core/constants/waifus/rei.dart';
import 'package:my_waifu_playground/core/constants/waifus/sakura.dart';
import 'package:my_waifu_playground/core/constants/waifus/yuki.dart';
import 'package:my_waifu_playground/core/constants/waifus/dialogues/hana_es.dart';
import 'package:my_waifu_playground/core/constants/waifus/dialogues/hana_fr.dart';
import 'package:my_waifu_playground/core/constants/waifus/dialogues/hana_it.dart';
import 'package:my_waifu_playground/core/constants/waifus/dialogues/hana_zh.dart';
import 'package:my_waifu_playground/core/constants/waifus/dialogues/miku_es.dart';
import 'package:my_waifu_playground/core/constants/waifus/dialogues/miku_fr.dart';
import 'package:my_waifu_playground/core/constants/waifus/dialogues/miku_it.dart';
import 'package:my_waifu_playground/core/constants/waifus/dialogues/miku_zh.dart';
import 'package:my_waifu_playground/core/constants/waifus/dialogues/rei_es.dart';
import 'package:my_waifu_playground/core/constants/waifus/dialogues/rei_fr.dart';
import 'package:my_waifu_playground/core/constants/waifus/dialogues/rei_it.dart';
import 'package:my_waifu_playground/core/constants/waifus/dialogues/rei_zh.dart';
import 'package:my_waifu_playground/core/constants/waifus/dialogues/sakura_es.dart';
import 'package:my_waifu_playground/core/constants/waifus/dialogues/sakura_fr.dart';
import 'package:my_waifu_playground/core/constants/waifus/dialogues/sakura_it.dart';
import 'package:my_waifu_playground/core/constants/waifus/dialogues/sakura_zh.dart';
import 'package:my_waifu_playground/core/constants/waifus/dialogues/yuki_es.dart';
import 'package:my_waifu_playground/core/constants/waifus/dialogues/yuki_fr.dart';
import 'package:my_waifu_playground/core/constants/waifus/dialogues/yuki_it.dart';
import 'package:my_waifu_playground/core/constants/waifus/dialogues/yuki_zh.dart';
import 'package:my_waifu_playground/domain/entities/waifu_model.dart';

export 'package:my_waifu_playground/core/constants/waifus/hana.dart';
export 'package:my_waifu_playground/core/constants/waifus/miku.dart';
export 'package:my_waifu_playground/core/constants/waifus/rei.dart';
export 'package:my_waifu_playground/core/constants/waifus/sakura.dart';
export 'package:my_waifu_playground/core/constants/waifus/yuki.dart';

/// Todas las waifus del juego, en el mismo orden que sus [WaifuModel.id].
/// Versión base en inglés; usa [getWaifuById] con idioma para localizar.
const List<WaifuModel> allWaifus = [sakura, yuki, hana, miku, rei];

/// Textos localizados por waifu e idioma: (diálogos, descripción).
/// Si el mapa está vacío en ese idioma, se usan los textos base.
({Map<DialogueTrigger, List<String>> dialogues, String description})
_localizedTexts(int id, String lang) {
  return switch ((id, lang)) {
    (0, 'es') => (
      dialogues: sakuraDialoguesEs,
      description: sakuraDescriptionEs,
    ),
    (0, 'fr') => (
      dialogues: sakuraDialoguesFr,
      description: sakuraDescriptionFr,
    ),
    (0, 'it') => (
      dialogues: sakuraDialoguesIt,
      description: sakuraDescriptionIt,
    ),
    (0, 'zh') => (
      dialogues: sakuraDialoguesZh,
      description: sakuraDescriptionZh,
    ),
    (1, 'es') => (dialogues: yukiDialoguesEs, description: yukiDescriptionEs),
    (1, 'fr') => (dialogues: yukiDialoguesFr, description: yukiDescriptionFr),
    (1, 'it') => (dialogues: yukiDialoguesIt, description: yukiDescriptionIt),
    (1, 'zh') => (dialogues: yukiDialoguesZh, description: yukiDescriptionZh),
    (2, 'es') => (dialogues: hanaDialoguesEs, description: hanaDescriptionEs),
    (2, 'fr') => (dialogues: hanaDialoguesFr, description: hanaDescriptionFr),
    (2, 'it') => (dialogues: hanaDialoguesIt, description: hanaDescriptionIt),
    (2, 'zh') => (dialogues: hanaDialoguesZh, description: hanaDescriptionZh),
    (3, 'es') => (dialogues: mikuDialoguesEs, description: mikuDescriptionEs),
    (3, 'fr') => (dialogues: mikuDialoguesFr, description: mikuDescriptionFr),
    (3, 'it') => (dialogues: mikuDialoguesIt, description: mikuDescriptionIt),
    (3, 'zh') => (dialogues: mikuDialoguesZh, description: mikuDescriptionZh),
    (4, 'es') => (dialogues: reiDialoguesEs, description: reiDescriptionEs),
    (4, 'fr') => (dialogues: reiDialoguesFr, description: reiDescriptionFr),
    (4, 'it') => (dialogues: reiDialoguesIt, description: reiDescriptionIt),
    (4, 'zh') => (dialogues: reiDialoguesZh, description: reiDescriptionZh),
    _ => (dialogues: const {}, description: ''),
  };
}

/// Waifu por id, localizada en [langCode] si hay traducción disponible
/// ('en' por defecto = textos base). Firma compatible con llamadas
/// anteriores de un solo argumento.
WaifuModel getWaifuById(int id, [String langCode = 'en']) {
  final base = allWaifus.firstWhere((w) => w.id == id, orElse: () => sakura);
  if (langCode == 'en') return base;
  final texts = _localizedTexts(base.id, langCode);
  return base.copyWith(
    dialogues: texts.dialogues.isEmpty ? null : texts.dialogues,
    description: texts.description.isEmpty ? null : texts.description,
  );
}
