import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:my_waifus_tic_tac_toe_girls/data/local_storage.dart';
import 'package:my_waifus_tic_tac_toe_girls/domain/services/dialogue_service.dart';

/// Override this provider in main.dart with a real SharedPreferences instance.
final sharedPrefsProvider = Provider<SharedPreferences>(
  (_) => throw UnimplementedError('sharedPrefsProvider must be overridden'),
);

final storageProvider = Provider<LocalStorage>((ref) {
  final prefs = ref.watch(sharedPrefsProvider);
  return LocalStorage(prefs);
});

final dialogueServiceProvider = Provider<DialogueService>(
  (_) => DialogueService(),
);

/// Holds the current story level ID when playing from the level map.
/// Null means it's a free-play session.
final currentStoryLevelProvider =
    NotifierProvider<CurrentStoryLevelNotifier, int?>(
      CurrentStoryLevelNotifier.new,
    );

class CurrentStoryLevelNotifier extends Notifier<int?> {
  @override
  int? build() => null;

  void set(int? id) => state = id;
}
