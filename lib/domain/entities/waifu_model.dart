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
}
