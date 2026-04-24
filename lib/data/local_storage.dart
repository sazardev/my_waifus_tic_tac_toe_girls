import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';
import 'package:my_waifu_playground/domain/entities/game_session_data.dart';
import 'package:my_waifu_playground/domain/entities/progress_state.dart';

class LocalStorage {
  final SharedPreferences _prefs;

  LocalStorage(this._prefs);

  // ── Coins ──────────────────────────────────────────────────────────────────
  int getCoins() => _prefs.getInt('coins') ?? 0;

  Future<void> setCoins(int coins) => _prefs.setInt('coins', coins);

  // ── Waifu Stats ────────────────────────────────────────────────────────────
  int getWaifuWins(int waifuId) => _prefs.getInt('w${waifuId}_wins') ?? 0;
  Future<void> setWaifuWins(int waifuId, int v) =>
      _prefs.setInt('w${waifuId}_wins', v);

  int getWaifuLosses(int waifuId) => _prefs.getInt('w${waifuId}_losses') ?? 0;
  Future<void> setWaifuLosses(int waifuId, int v) =>
      _prefs.setInt('w${waifuId}_losses', v);

  int getWaifuDraws(int waifuId) => _prefs.getInt('w${waifuId}_draws') ?? 0;
  Future<void> setWaifuDraws(int waifuId, int v) =>
      _prefs.setInt('w${waifuId}_draws', v);

  // ── Unlocked Items ─────────────────────────────────────────────────────────
  List<String> getUnlockedItems() {
    final raw = _prefs.getString('unlocked_items');
    if (raw == null) return [];
    return List<String>.from(jsonDecode(raw) as List);
  }

  Future<void> addUnlockedItem(String key) async {
    final current = getUnlockedItems();
    if (!current.contains(key)) {
      current.add(key);
      await _prefs.setString('unlocked_items', jsonEncode(current));
    }
  }

  Future<void> setUnlockedItems(List<String> items) =>
      _prefs.setString('unlocked_items', jsonEncode(items));

  // ── Game Sessions (History) ────────────────────────────────────────────────
  List<GameSessionData> getGameSessions() {
    final raw = _prefs.getString('game_sessions');
    if (raw == null) return [];
    final list = jsonDecode(raw) as List;
    return list
        .map((e) => GameSessionData.fromJson(e as Map<String, dynamic>))
        .toList()
      ..sort((a, b) => b.timestamp.compareTo(a.timestamp));
  }

  Future<void> addGameSession(GameSessionData session) async {
    final sessions = getGameSessions();
    sessions.insert(0, session);
    // Keep only last 100 sessions
    final trimmed = sessions.take(100).toList();
    await _prefs.setString(
      'game_sessions',
      jsonEncode(trimmed.map((s) => s.toJson()).toList()),
    );
  }

  int getNextSessionId() {
    final id = _prefs.getInt('session_id_counter') ?? 0;
    _prefs.setInt('session_id_counter', id + 1);
    return id;
  }

  // ── Current Game (Continue feature) ───────────────────────────────────────
  Map<String, dynamic>? getCurrentGame() {
    final raw = _prefs.getString('current_game');
    if (raw == null) return null;
    return jsonDecode(raw) as Map<String, dynamic>;
  }

  Future<void> saveCurrentGame(Map<String, dynamic> data) =>
      _prefs.setString('current_game', jsonEncode(data));

  Future<void> clearCurrentGame() => _prefs.remove('current_game');

  bool hasCurrentGame() => _prefs.containsKey('current_game');

  // ── Sound / Music Settings ─────────────────────────────────────────────────
  bool getSoundEnabled() => _prefs.getBool('sound_enabled') ?? true;
  Future<void> setSoundEnabled(bool v) => _prefs.setBool('sound_enabled', v);

  bool getMusicEnabled() => _prefs.getBool('music_enabled') ?? true;
  Future<void> setMusicEnabled(bool v) => _prefs.setBool('music_enabled', v);

  // ── Chat History (per waifu) ───────────────────────────────────────────────
  List<Map<String, String>> getChatHistory(int waifuId) {
    final raw = _prefs.getString('chat_history_$waifuId');
    if (raw == null) return [];
    final list = jsonDecode(raw) as List;
    return list.map((e) => Map<String, String>.from(e as Map)).toList();
  }

  Future<void> saveChatHistory(
    int waifuId,
    List<Map<String, String>> messages,
  ) {
    // Trim to last 50 messages to keep storage bounded
    final trimmed = messages.length > 50
        ? messages.sublist(messages.length - 50)
        : messages;
    return _prefs.setString('chat_history_$waifuId', jsonEncode(trimmed));
  }

  Future<void> clearChatHistory(int waifuId) =>
      _prefs.remove('chat_history_$waifuId');

  // ── Level Completion ────────────────────────────────────────────────────────
  List<int> getCompletedLevels() {
    final raw = _prefs.getStringList('completed_levels') ?? [];
    return raw.map(int.parse).toList();
  }

  Future<void> addCompletedLevel(int levelId) async {
    final current = getCompletedLevels();
    if (!current.contains(levelId)) {
      current.add(levelId);
      await _prefs.setStringList(
        'completed_levels',
        current.map((i) => '$i').toList(),
      );
    }
  }

  // ── Load Full ProgressState ────────────────────────────────────────────────
  ProgressState loadProgressState({required int waifuCount}) {
    final progress = <int, WaifuProgress>{};
    for (int i = 0; i < waifuCount; i++) {
      progress[i] = WaifuProgress(
        waifuId: i,
        wins: getWaifuWins(i),
        losses: getWaifuLosses(i),
        draws: getWaifuDraws(i),
      );
    }
    // Seed free items for new players
    var unlocked = getUnlockedItems();
    final freeItems = [
      'sakura_bg_default',
      'yuki_bg_default',
      'hana_bg_default',
      'miku_bg_default',
      'rei_bg_default',
    ];
    bool changed = false;
    for (final key in freeItems) {
      if (!unlocked.contains(key)) {
        unlocked.add(key);
        changed = true;
      }
    }
    if (changed) setUnlockedItems(unlocked);

    return ProgressState(
      coins: getCoins(),
      waifuProgress: progress,
      unlockedItems: unlocked,
      completedLevels: getCompletedLevels(),
    );
  }
}
