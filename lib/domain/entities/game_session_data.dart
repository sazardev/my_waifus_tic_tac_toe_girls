class GameSessionData {
  final int id;
  final int waifuId;
  final int? secondWaifuId;
  final int gridSize;
  final String difficulty;
  final bool playerWon;
  final bool draw;
  final DateTime timestamp;
  final int coinsEarned;
  final List<String> dialogueLog;

  const GameSessionData({
    required this.id,
    required this.waifuId,
    this.secondWaifuId,
    required this.gridSize,
    required this.difficulty,
    required this.playerWon,
    required this.draw,
    required this.timestamp,
    required this.coinsEarned,
    required this.dialogueLog,
  });

  Map<String, dynamic> toJson() => {
        'id': id,
        'waifuId': waifuId,
        'secondWaifuId': secondWaifuId,
        'gridSize': gridSize,
        'difficulty': difficulty,
        'playerWon': playerWon,
        'draw': draw,
        'timestamp': timestamp.toIso8601String(),
        'coinsEarned': coinsEarned,
        'dialogueLog': dialogueLog,
      };

  factory GameSessionData.fromJson(Map<String, dynamic> json) =>
      GameSessionData(
        id: (json['id'] as num).toInt(),
        waifuId: (json['waifuId'] as num).toInt(),
        secondWaifuId: json['secondWaifuId'] != null
            ? (json['secondWaifuId'] as num).toInt()
            : null,
        gridSize: (json['gridSize'] as num).toInt(),
        difficulty: json['difficulty'] as String,
        playerWon: json['playerWon'] as bool,
        draw: json['draw'] as bool,
        timestamp: DateTime.parse(json['timestamp'] as String),
        coinsEarned: (json['coinsEarned'] as num).toInt(),
        dialogueLog: List<String>.from(json['dialogueLog'] as List),
      );
}

