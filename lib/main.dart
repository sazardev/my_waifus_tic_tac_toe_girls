import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:my_waifus_tic_tac_toe_girls/app/router.dart';
import 'package:my_waifus_tic_tac_toe_girls/app/theme.dart';
import 'package:my_waifus_tic_tac_toe_girls/core/services/sound_service.dart';
import 'package:my_waifus_tic_tac_toe_girls/presentation/providers/storage_provider.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final prefs = await SharedPreferences.getInstance();
  runApp(
    ProviderScope(
      overrides: [sharedPrefsProvider.overrideWithValue(prefs)],
      child: const MyApp(),
    ),
  );
}

class MyApp extends ConsumerWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // Eagerly create the music service so BGM starts as soon as the app opens.
    ref.read(musicProvider);
    return MaterialApp.router(
      title: 'My Waifus Tic Tac Toe',
      theme: AppTheme.dark,
      routerConfig: appRouter,
      debugShowCheckedModeBanner: false,
    );
  }
}
