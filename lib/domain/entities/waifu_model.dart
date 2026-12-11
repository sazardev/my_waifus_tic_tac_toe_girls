import 'package:flutter/material.dart';

enum WaifuPersonality { shy, tsundere, flirty, cheerful, mysterious }

enum DialogueTrigger {
  onGameStart,
  onPlayerTurn,
  onAITurn,
  onPlayerWin,
  onAIWin,
  onDraw,
  onTrick,
  onIdle,
  onPowerActivate,
  onMiniGameStart,
  onMiniGameWin,
  onMiniGameLose,
  onMiniGameIdle,
  onPlayerThreat, // Player is one move from winning
  onAIThreat, // AI (waifu) is one move from winning
  onMidGame, // Mid-game commentary (board ~40%+ filled)
}

class WaifuModel {
  final int id;
  final String name;
  final WaifuPersonality personality;
  final Color primaryColor;
  final Color secondaryColor;
  final Color accentColor;
  final String portraitPath;
  final Map<DialogueTrigger, List<String>> dialogues;
  final String emoji;
  final String description;

  const WaifuModel({
    required this.id,
    required this.name,
    required this.personality,
    required this.primaryColor,
    required this.secondaryColor,
    required this.accentColor,
    required this.portraitPath,
    required this.dialogues,
    required this.emoji,
    required this.description,
  });

  /// Copia con los textos localizados (diálogos/descripción) de otro idioma.
  WaifuModel copyWith({
    Map<DialogueTrigger, List<String>>? dialogues,
    String? description,
  }) {
    return WaifuModel(
      id: id,
      name: name,
      personality: personality,
      primaryColor: primaryColor,
      secondaryColor: secondaryColor,
      accentColor: accentColor,
      portraitPath: portraitPath,
      dialogues: dialogues ?? this.dialogues,
      emoji: emoji,
      description: description ?? this.description,
    );
  }
}
