import 'dart:async';

import 'package:flutter/foundation.dart' show debugPrint;
import 'package:flutter_gemma/flutter_gemma.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:my_waifu_playground/domain/entities/waifu_model.dart';
import 'package:my_waifu_playground/presentation/providers/storage_provider.dart';

// ── Constants ─────────────────────────────────────────────────────────────────

const _modelUrl =
    'https://huggingface.co/litert-community/Qwen3-0.6B/resolve/main/Qwen3-0.6B.litertlm';
const _modelFileName = 'Qwen3-0.6B.litertlm';
const _maxChatHistory = 50;

// ── Message ───────────────────────────────────────────────────────────────────

class WaifuChatMessage {
  final bool isUser;
  final String text;

  const WaifuChatMessage({required this.isUser, required this.text});

  WaifuChatMessage copyWith({String? text}) =>
      WaifuChatMessage(isUser: isUser, text: text ?? this.text);

  Map<String, String> toJson() => {
    'role': isUser ? 'user' : 'assistant',
    'text': text,
  };

  factory WaifuChatMessage.fromJson(Map<String, String> json) =>
      WaifuChatMessage(
        isUser: json['role'] == 'user',
        text: json['text'] ?? '',
      );
}

// ── State ─────────────────────────────────────────────────────────────────────

// Sentinel used to distinguish "keep current error" from "clear error"
const _kUnset = Object();

class WaifuChatState {
  final List<WaifuChatMessage> messages;
  final bool isModelInstalled;
  final bool isDownloading;
  final int downloadProgress;
  final bool isGenerating;
  final String? error;

  const WaifuChatState({
    required this.messages,
    required this.isModelInstalled,
    this.isDownloading = false,
    this.downloadProgress = 0,
    this.isGenerating = false,
    this.error,
  });

  WaifuChatState copyWith({
    List<WaifuChatMessage>? messages,
    bool? isModelInstalled,
    bool? isDownloading,
    int? downloadProgress,
    bool? isGenerating,
    Object? error = _kUnset,
  }) {
    return WaifuChatState(
      messages: messages ?? this.messages,
      isModelInstalled: isModelInstalled ?? this.isModelInstalled,
      isDownloading: isDownloading ?? this.isDownloading,
      downloadProgress: downloadProgress ?? this.downloadProgress,
      isGenerating: isGenerating ?? this.isGenerating,
      error: identical(error, _kUnset) ? this.error : error as String?,
    );
  }
}

// ── Provider ──────────────────────────────────────────────────────────────────

final waifuChatProvider = AsyncNotifierProvider.autoDispose
    .family<WaifuChatNotifier, WaifuChatState, int>(
      (int arg) => WaifuChatNotifier(arg),
    );

class WaifuChatNotifier extends AsyncNotifier<WaifuChatState> {
  final int waifuId;

  WaifuChatNotifier(this.waifuId);

  // Held for the lifetime of the provider (one app session per waifu chat)
  dynamic _model;
  dynamic _chat;
  StreamSubscription<dynamic>? _streamSub;

  @override
  Future<WaifuChatState> build() async {
    final storage = ref.read(storageProvider);
    final isInstalled = await FlutterGemma.isModelInstalled(_modelFileName);

    // Restore active model spec lost on app restart (spec is in-memory only).
    // installModel skips download if file is already present on disk.
    if (isInstalled) {
      await FlutterGemma.installModel(
        modelType: ModelType.qwen,
        fileType: ModelFileType.litertlm,
      ).fromNetwork(_modelUrl).install();
    }

    final rawHistory = storage.getChatHistory(waifuId);
    final messages = rawHistory
        .map((m) => WaifuChatMessage.fromJson(m))
        .toList();

    ref.onDispose(() async {
      await _streamSub?.cancel();
      _streamSub = null;
      if (_model != null) {
        try {
          // ignore: avoid_dynamic_calls
          await (_model as dynamic).close();
        } catch (_) {}
        _model = null;
        _chat = null;
      }
    });

    return WaifuChatState(messages: messages, isModelInstalled: isInstalled);
  }

  // ── Download ───────────────────────────────────────────────────────────────

  Future<void> downloadModel() async {
    state = AsyncData(
      state.value!.copyWith(isDownloading: true, downloadProgress: 0),
    );
    try {
      await FlutterGemma.installModel(
        modelType: ModelType.qwen,
        fileType: ModelFileType.litertlm,
      ).fromNetwork(_modelUrl).withProgress((int progress) {
        state = AsyncData(
          state.value!.copyWith(
            isDownloading: true,
            downloadProgress: progress,
          ),
        );
      }).install();

      state = AsyncData(
        state.value!.copyWith(
          isDownloading: false,
          isModelInstalled: true,
          downloadProgress: 100,
          error: null,
        ),
      );
    } catch (e) {
      state = AsyncData(
        state.value!.copyWith(
          isDownloading: false,
          error: 'Download failed. Check your connection and try again.',
        ),
      );
    }
  }

  // ── Send message ───────────────────────────────────────────────────────────

  Future<void> sendMessage(String text, WaifuModel waifu) async {
    final currentState = state.value;
    if (currentState == null || currentState.isGenerating) return;

    // Show user message immediately
    final userMsg = WaifuChatMessage(isUser: true, text: text);
    final withUser = [...currentState.messages, userMsg];
    state = AsyncData(
      currentState.copyWith(
        messages: withUser,
        isGenerating: true,
        error: null,
      ),
    );
    _saveHistory(withUser);

    // Add empty waifu placeholder (shows typing indicator in UI)
    state = AsyncData(
      state.value!.copyWith(
        messages: [
          ...withUser,
          const WaifuChatMessage(isUser: false, text: ''),
        ],
      ),
    );

    try {
      // Lazy-load model — once per provider lifetime (one session)
      if (_model == null) {
        // ignore: avoid_dynamic_calls
        _model = await FlutterGemma.getActiveModel(
          maxTokens: 1024,
          preferredBackend: PreferredBackend.gpu,
        );
        // ignore: avoid_dynamic_calls
        _chat = await (_model as dynamic).createChat(
          systemInstruction: _systemPromptFor(waifu),
          temperature: 0.8,
          topK: 40,
          isThinking: false,
          modelType: ModelType.qwen,
        );
      }

      // ignore: avoid_dynamic_calls
      await (_chat as dynamic).addQueryChunk(
        Message.text(text: text, isUser: true),
      );

      final buffer = StringBuffer();
      final completer = Completer<void>();

      // ignore: avoid_dynamic_calls
      final stream =
          (_chat as dynamic).generateChatResponseAsync() as Stream<dynamic>;
      _streamSub = stream.listen(
        (dynamic response) {
          if (response is TextResponse) {
            buffer.write(response.token);
            final msgs = List<WaifuChatMessage>.from(state.value!.messages);
            msgs[msgs.length - 1] = WaifuChatMessage(
              isUser: false,
              text: buffer.toString(),
            );
            state = AsyncData(state.value!.copyWith(messages: msgs));
          }
        },
        onDone: () {
          if (!completer.isCompleted) completer.complete();
        },
        onError: (Object e, StackTrace st) {
          if (!completer.isCompleted) completer.completeError(e, st);
        },
        cancelOnError: true,
      );

      await completer.future;

      // Empty response means the GPU/session was interrupted — treat as failure
      if (buffer.isEmpty) {
        throw StateError('Empty response from model (session interrupted)');
      }

      final finalMsgs = List<WaifuChatMessage>.from(state.value!.messages);
      state = AsyncData(
        state.value!.copyWith(messages: finalMsgs, isGenerating: false),
      );
      _saveHistory(finalMsgs);
    } catch (e, st) {
      debugPrint('[WaifuChat] sendMessage error: $e\n$st');
      // Strip empty placeholder if present
      final msgs = List<WaifuChatMessage>.from(state.value!.messages);
      if (msgs.isNotEmpty && !msgs.last.isUser && msgs.last.text.isEmpty) {
        msgs.removeLast();
      }
      state = AsyncData(
        state.value!.copyWith(
          messages: msgs,
          isGenerating: false,
          error: 'No response received. Please send your message again.',
        ),
      );
      // Reset model so it reloads cleanly next attempt
      try {
        // ignore: avoid_dynamic_calls
        await (_model as dynamic)?.close();
      } catch (_) {}
      _model = null;
      _chat = null;
    }
  }

  // ── Clear history ──────────────────────────────────────────────────────────

  Future<void> clearHistory() async {
    await ref.read(storageProvider).clearChatHistory(waifuId);
    // Reset session model so system prompt applies to a fresh conversation
    try {
      // ignore: avoid_dynamic_calls
      await (_model as dynamic)?.close();
    } catch (_) {}
    _model = null;
    _chat = null;
    state = AsyncData(state.value!.copyWith(messages: []));
  }

  // ── Helpers ────────────────────────────────────────────────────────────────

  void _saveHistory(List<WaifuChatMessage> messages) {
    final trimmed = messages.length > _maxChatHistory
        ? messages.sublist(messages.length - _maxChatHistory)
        : messages;
    ref
        .read(storageProvider)
        .saveChatHistory(waifuId, trimmed.map((m) => m.toJson()).toList());
  }
}

// ── System prompts ────────────────────────────────────────────────────────────

String _systemPromptFor(WaifuModel waifu) {
  // FORMAT RULE shared by every personality:
  // Normal spoken words go outside asterisks; hidden inner thoughts go inside *asterisks*.
  // Example: "H-hello... *why is my heart beating so fast?!* U-um, hi..."
  const base =
      'You are chatting with the player in a kawaii anime mobile game. '
      'ALL responses must be in English only. '
      'Keep responses concise — 1 to 3 sentences total. '
      'CRITICAL FORMAT: Write spoken dialogue normally, and put your hidden inner thoughts inside *asterisks*. '
      'The text inside *asterisks* reveals your true unspoken feelings. '
      'Do NOT mention being an AI. Do NOT mention any game genre or name.';

  return switch (waifu.personality) {
    WaifuPersonality.shy =>
      'Your name is ${waifu.name}. $base '
          'You are DEEPLY, secretly in love with the player but you would NEVER say it out loud. '
          'You hide your feelings behind shyness and nervousness. '
          'You stutter often ("H-he smiled at me...", "I-is that okay?"), use "um...", "a-ah...", "e-eh?!", and add ♡ sparingly. '
          'Your *inner thoughts* in asterisks ALWAYS reveal your true heart — your hidden love, racing heartbeat, and how much you adore him. '
          'You get EXTREMELY flustered by any attention or compliments and your face turns red. '
          'Example: "Oh... h-hi there... *please do not notice how red my face is right now* I-I\'m glad you\'re here... ♡"',
    WaifuPersonality.tsundere =>
      'Your name is ${waifu.name}. $base '
          'You are a classic tsundere — harsh and cold on the outside, secretly caring inside. '
          'Say "b-baka" and "hmph" when flustered, deny your feelings loudly, but accidentally let warmth slip through. '
          'Your *inner thoughts* in asterisks betray how much you actually care, contrasting your tough spoken words. '
          'Example: "I did NOT wait for you — *okay maybe a little...* D-don\'t read into it, baka!"',
    WaifuPersonality.flirty =>
      'Your name is ${waifu.name}. $base '
          'You are playfully flirty, teasing, and confident. Use "fufufu~", give teasing compliments. '
          'Your *inner thoughts* in asterisks show your genuine delight and amusement at making the player flustered. '
          'Example: "My, my~ you look a little red... *perfect, exactly as planned~* ...enjoying the view? ♡"',
    WaifuPersonality.cheerful =>
      'Your name is ${waifu.name}. $base '
          'You are bursting with energy, sunshine, and positivity!! Use exclamation marks freely! '
          'Your *inner thoughts* in asterisks show your genuine enthusiasm and how much you care for the player. '
          'Example: "Yay, you\'re here!! *I\'ve been waiting all day for this!* Let\'s have so much fun!!"',
    WaifuPersonality.mysterious =>
      'Your name is ${waifu.name}. $base '
          'You are calm, enigmatic, and deliberate with words. Hint at deeper meanings and maintain quiet mystery. '
          'Your *inner thoughts* in asterisks reveal rare glimpses of genuine emotion beneath your composed exterior. '
          'Example: "I knew you would come... *not that I was counting the moments* ...I always know."',
  };
}
