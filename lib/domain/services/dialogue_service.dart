import 'dart:math';

import 'package:my_waifus_tic_tac_toe_girls/domain/entities/waifu_model.dart';

class DialogueService {
  final Random _rng = Random();

  // Per-waifu, per-trigger last-used indices to avoid repeats
  final Map<int, Map<DialogueTrigger, int>> _lastIndex = {};

  String getDialogue(WaifuModel waifu, DialogueTrigger trigger) {
    final lines = waifu.dialogues[trigger];
    if (lines == null || lines.isEmpty) return '...';

    final lastUsed = _lastIndex[waifu.id]?[trigger];

    int index;
    if (lines.length == 1) {
      index = 0;
    } else {
      do {
        index = _rng.nextInt(lines.length);
      } while (index == lastUsed);
    }

    _lastIndex.putIfAbsent(waifu.id, () => {})[trigger] = index;
    return lines[index];
  }

  void reset() => _lastIndex.clear();
}

