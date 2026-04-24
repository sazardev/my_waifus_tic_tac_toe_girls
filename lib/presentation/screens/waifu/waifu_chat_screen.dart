import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:my_waifu_playground/core/constants/app_colors.dart';
import 'package:my_waifu_playground/core/constants/waifus.dart';
import 'package:my_waifu_playground/domain/entities/waifu_model.dart';
import 'package:my_waifu_playground/presentation/providers/waifu_chat_provider.dart';
import 'package:my_waifu_playground/presentation/widgets/waifu_portrait.dart';

class WaifuChatScreen extends ConsumerStatefulWidget {
  final int waifuId;

  const WaifuChatScreen({super.key, required this.waifuId});

  @override
  ConsumerState<WaifuChatScreen> createState() => _WaifuChatScreenState();
}

class _WaifuChatScreenState extends ConsumerState<WaifuChatScreen> {
  final TextEditingController _inputController = TextEditingController();
  final ScrollController _scrollController = ScrollController();
  int _prevMessageCount = 0;

  @override
  void dispose() {
    _inputController.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  void _scrollToBottom() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_scrollController.hasClients &&
          _scrollController.position.maxScrollExtent > 0) {
        _scrollController.animateTo(
          _scrollController.position.maxScrollExtent,
          duration: const Duration(milliseconds: 250),
          curve: Curves.easeOut,
        );
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final waifu = getWaifuById(widget.waifuId);
    final chatAsync = ref.watch(waifuChatProvider(widget.waifuId));

    // Scroll to bottom whenever messages are added or updated
    ref.listen(waifuChatProvider(widget.waifuId), (_, next) {
      final count = next.value?.messages.length ?? 0;
      final generating = next.value?.isGenerating ?? false;
      if (count != _prevMessageCount || generating) {
        _prevMessageCount = count;
        _scrollToBottom();
      }
    });

    return Scaffold(
      backgroundColor: AppColors.bgDark,
      appBar: _buildAppBar(context, waifu, chatAsync),
      body: chatAsync.when(
        data: (chatState) => _buildBody(context, waifu, chatState),
        loading: () => const Center(
          child: CircularProgressIndicator(color: AppColors.primary),
        ),
        error: (e, _) => Center(
          child: Text(
            'Failed to load chat.',
            style: GoogleFonts.nunito(color: Colors.white60),
          ),
        ),
      ),
    );
  }

  // ── App Bar ────────────────────────────────────────────────────────────────

  AppBar _buildAppBar(
    BuildContext context,
    WaifuModel waifu,
    AsyncValue<WaifuChatState> chatAsync,
  ) {
    return AppBar(
      backgroundColor: AppColors.bgDark,
      elevation: 0,
      surfaceTintColor: Colors.transparent,
      leading: IconButton(
        icon: const Icon(Icons.arrow_back_ios_new_rounded, color: Colors.white),
        onPressed: () => context.pop(),
      ),
      title: Row(
        children: [
          WaifuPortrait(waifu: waifu, size: 34, glowing: false),
          const SizedBox(width: 10),
          Text(
            waifu.name,
            style: GoogleFonts.pacifico(color: Colors.white, fontSize: 18),
          ),
          const SizedBox(width: 8),
          Text(waifu.emoji, style: const TextStyle(fontSize: 16)),
        ],
      ),
      actions: [
        if (chatAsync.value?.messages.isNotEmpty == true)
          PopupMenuButton<String>(
            icon: const Icon(Icons.more_vert, color: Colors.white70),
            color: const Color(0xFF2A1525),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
            onSelected: (value) async {
              if (value == 'clear') {
                final confirmed = await showDialog<bool>(
                  context: context,
                  builder: (ctx) => AlertDialog(
                    backgroundColor: const Color(0xFF2A1525),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16),
                    ),
                    title: Text(
                      'Clear chat history?',
                      style: GoogleFonts.nunito(
                        color: Colors.white,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    content: Text(
                      'All messages with ${waifu.name} will be deleted.',
                      style: GoogleFonts.nunito(color: Colors.white70),
                    ),
                    actions: [
                      TextButton(
                        onPressed: () => Navigator.pop(ctx, false),
                        child: Text(
                          'Cancel',
                          style: GoogleFonts.nunito(color: Colors.white60),
                        ),
                      ),
                      TextButton(
                        onPressed: () => Navigator.pop(ctx, true),
                        child: Text(
                          'Clear',
                          style: GoogleFonts.nunito(
                            color: Colors.redAccent,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                    ],
                  ),
                );
                if (confirmed == true && context.mounted) {
                  await ref
                      .read(waifuChatProvider(widget.waifuId).notifier)
                      .clearHistory();
                }
              }
            },
            itemBuilder: (_) => [
              PopupMenuItem(
                value: 'clear',
                child: Row(
                  children: [
                    const Icon(
                      Icons.delete_outline,
                      color: Colors.redAccent,
                      size: 18,
                    ),
                    const SizedBox(width: 8),
                    Text(
                      'Clear chat history',
                      style: GoogleFonts.nunito(color: Colors.white70),
                    ),
                  ],
                ),
              ),
            ],
          ),
      ],
    );
  }

  // ── Body dispatcher ───────────────────────────────────────────────────────

  Widget _buildBody(
    BuildContext context,
    WaifuModel waifu,
    WaifuChatState chatState,
  ) {
    if (chatState.isDownloading) {
      return _DownloadingView(waifu: waifu, chatState: chatState);
    }
    if (!chatState.isModelInstalled) {
      return _DownloadPromptView(
        waifu: waifu,
        chatState: chatState,
        onDownload: () => ref
            .read(waifuChatProvider(widget.waifuId).notifier)
            .downloadModel(),
      );
    }
    return _buildChatView(context, waifu, chatState);
  }

  // ── Chat view ─────────────────────────────────────────────────────────────

  Widget _buildChatView(
    BuildContext context,
    WaifuModel waifu,
    WaifuChatState chatState,
  ) {
    return Column(
      children: [
        // Error banner
        if (chatState.error != null)
          _ErrorBanner(error: chatState.error!, waifu: waifu),

        // Messages list
        Expanded(
          child: chatState.messages.isEmpty
              ? _EmptyChatHint(waifu: waifu)
              : ListView.builder(
                  controller: _scrollController,
                  padding: const EdgeInsets.fromLTRB(12, 8, 12, 8),
                  itemCount: chatState.messages.length,
                  itemBuilder: (ctx, i) {
                    final msg = chatState.messages[i];
                    final isTyping =
                        i == chatState.messages.length - 1 &&
                        !msg.isUser &&
                        msg.text.isEmpty &&
                        chatState.isGenerating;
                    return _MessageBubble(
                      message: msg,
                      waifu: waifu,
                      isTyping: isTyping,
                    );
                  },
                ),
        ),

        // Input bar
        _InputBar(
          controller: _inputController,
          waifu: waifu,
          isEnabled: !chatState.isGenerating,
          onSend: (text) {
            _inputController.clear();
            ref
                .read(waifuChatProvider(widget.waifuId).notifier)
                .sendMessage(text, waifu);
          },
        ),
      ],
    );
  }
}

// ── Download prompt ───────────────────────────────────────────────────────────

class _DownloadPromptView extends StatelessWidget {
  final WaifuModel waifu;
  final WaifuChatState chatState;
  final VoidCallback onDownload;

  const _DownloadPromptView({
    required this.waifu,
    required this.chatState,
    required this.onDownload,
  });

  @override
  Widget build(BuildContext context) {
    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Container(
          constraints: const BoxConstraints(maxWidth: 360),
          padding: const EdgeInsets.all(28),
          decoration: BoxDecoration(
            color: const Color(0xCC1A0A15),
            borderRadius: BorderRadius.circular(24),
            border: Border.all(
              color: waifu.primaryColor.withAlpha(100),
              width: 1.5,
            ),
          ),
          child: Column(
            children: [
              WaifuPortrait(waifu: waifu, size: 90, glowing: true)
                  .animate()
                  .fadeIn(duration: 500.ms)
                  .scale(begin: const Offset(0.8, 0.8)),
              const SizedBox(height: 20),
              Text(
                'Chat with ${waifu.name}',
                style: GoogleFonts.pacifico(color: Colors.white, fontSize: 22),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 12),
              Text(
                'Download the Qwen3 0.6B AI model once to have real conversations with ${waifu.name} — on-device, fully private.',
                style: GoogleFonts.nunito(
                  color: Colors.white70,
                  fontSize: 13,
                  height: 1.6,
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 16),
              _ModelInfoRow(
                icon: Icons.storage_outlined,
                label: 'Model size',
                value: '~614 MB',
                color: waifu.primaryColor,
              ),
              const SizedBox(height: 8),
              _ModelInfoRow(
                icon: Icons.wifi_outlined,
                label: 'Recommended',
                value: 'Wi-Fi connection',
                color: waifu.accentColor,
              ),
              const SizedBox(height: 8),
              _ModelInfoRow(
                icon: Icons.lock_outline,
                label: 'Privacy',
                value: 'Runs fully on-device',
                color: AppColors.success,
              ),
              if (chatState.error != null) ...[
                const SizedBox(height: 12),
                Text(
                  chatState.error!,
                  style: GoogleFonts.nunito(
                    color: Colors.redAccent,
                    fontSize: 12,
                  ),
                  textAlign: TextAlign.center,
                ),
              ],
              const SizedBox(height: 24),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton.icon(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: waifu.primaryColor,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                  ),
                  onPressed: onDownload,
                  icon: const Icon(Icons.download_rounded, size: 20),
                  label: Text(
                    'Download (614 MB)',
                    style: GoogleFonts.nunito(
                      fontSize: 15,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ModelInfoRow extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;
  final Color color;

  const _ModelInfoRow({
    required this.icon,
    required this.label,
    required this.value,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Icon(icon, color: color, size: 16),
        const SizedBox(width: 8),
        Text(
          label,
          style: GoogleFonts.nunito(color: Colors.white60, fontSize: 12),
        ),
        const Spacer(),
        Text(
          value,
          style: GoogleFonts.nunito(
            color: Colors.white,
            fontSize: 12,
            fontWeight: FontWeight.w700,
          ),
        ),
      ],
    );
  }
}

// ── Downloading view ──────────────────────────────────────────────────────────

class _DownloadingView extends StatelessWidget {
  final WaifuModel waifu;
  final WaifuChatState chatState;

  const _DownloadingView({required this.waifu, required this.chatState});

  @override
  Widget build(BuildContext context) {
    final progress = chatState.downloadProgress;

    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(waifu.emoji, style: const TextStyle(fontSize: 64))
                .animate(onPlay: (c) => c.repeat())
                .shimmer(duration: 1200.ms, color: waifu.primaryColor),
            const SizedBox(height: 24),
            Text(
              'Getting ${waifu.name} ready…',
              style: GoogleFonts.pacifico(color: Colors.white, fontSize: 18),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 8),
            Text(
              'Downloading Qwen3 0.6B model',
              style: GoogleFonts.nunito(color: Colors.white60, fontSize: 13),
            ),
            const SizedBox(height: 24),
            ClipRRect(
              borderRadius: BorderRadius.circular(8),
              child: LinearProgressIndicator(
                value: progress / 100,
                backgroundColor: AppColors.bgMedium,
                valueColor: AlwaysStoppedAnimation<Color>(waifu.primaryColor),
                minHeight: 10,
              ),
            ),
            const SizedBox(height: 10),
            Text(
              '$progress%',
              style: GoogleFonts.nunito(
                color: waifu.primaryColor,
                fontSize: 16,
                fontWeight: FontWeight.w800,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'Keep the app open during download',
              style: GoogleFonts.nunito(color: Colors.white38, fontSize: 11),
            ),
          ],
        ),
      ),
    );
  }
}

// ── Empty chat hint ───────────────────────────────────────────────────────────

class _EmptyChatHint extends StatelessWidget {
  final WaifuModel waifu;

  const _EmptyChatHint({required this.waifu});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            waifu.emoji,
            style: const TextStyle(fontSize: 64),
          ).animate().fadeIn(duration: 600.ms).scale(),
          const SizedBox(height: 16),
          Text(
            'Say something to ${waifu.name}!',
            style: GoogleFonts.nunito(
              color: Colors.white60,
              fontSize: 15,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}

// ── Message bubble ────────────────────────────────────────────────────────────

class _MessageBubble extends StatelessWidget {
  final WaifuChatMessage message;
  final WaifuModel waifu;
  final bool isTyping;

  const _MessageBubble({
    required this.message,
    required this.waifu,
    this.isTyping = false,
  });

  @override
  Widget build(BuildContext context) {
    final isUser = message.isUser;

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        mainAxisAlignment: isUser
            ? MainAxisAlignment.end
            : MainAxisAlignment.start,
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          if (!isUser) ...[
            WaifuPortrait(waifu: waifu, size: 28, glowing: false),
            const SizedBox(width: 6),
          ],
          Flexible(
            child: Container(
              constraints: BoxConstraints(
                maxWidth: MediaQuery.of(context).size.width * 0.72,
              ),
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
              decoration: BoxDecoration(
                color: isUser
                    ? AppColors.primary.withAlpha(220)
                    : waifu.primaryColor.withAlpha(35),
                borderRadius: BorderRadius.only(
                  topLeft: const Radius.circular(18),
                  topRight: const Radius.circular(18),
                  bottomLeft: Radius.circular(isUser ? 18 : 4),
                  bottomRight: Radius.circular(isUser ? 4 : 18),
                ),
                border: isUser
                    ? null
                    : Border.all(
                        color: waifu.primaryColor.withAlpha(70),
                        width: 1,
                      ),
              ),
              child: isTyping
                  ? _TypingIndicator(color: waifu.primaryColor)
                  : isUser
                  ? Text(
                      message.text,
                      style: GoogleFonts.nunito(
                        color: Colors.white,
                        fontSize: 14,
                        height: 1.45,
                      ),
                    )
                  : _WaifuMessageText(
                      text: message.text,
                      primaryColor: waifu.primaryColor,
                    ),
            ),
          ),
          if (isUser) const SizedBox(width: 4),
        ],
      ),
    );
  }
}

// ── Waifu message text (renders *thoughts* in italic) ─────────────────────────

class _WaifuMessageText extends StatelessWidget {
  final String text;
  final Color primaryColor;

  const _WaifuMessageText({required this.text, required this.primaryColor});

  List<TextSpan> _parseSpans() {
    final spans = <TextSpan>[];
    final regex = RegExp(r'\*([^*]+)\*');
    int cursor = 0;
    for (final match in regex.allMatches(text)) {
      if (match.start > cursor) {
        spans.add(TextSpan(text: text.substring(cursor, match.start)));
      }
      spans.add(
        TextSpan(
          text: match.group(1),
          style: TextStyle(
            fontStyle: FontStyle.italic,
            color: primaryColor.withAlpha(200),
            fontSize: 13,
          ),
        ),
      );
      cursor = match.end;
    }
    if (cursor < text.length) {
      spans.add(TextSpan(text: text.substring(cursor)));
    }
    return spans;
  }

  @override
  Widget build(BuildContext context) {
    return RichText(
      text: TextSpan(
        style: GoogleFonts.nunito(
          color: Colors.white.withAlpha(230),
          fontSize: 14,
          height: 1.5,
        ),
        children: _parseSpans(),
      ),
    );
  }
}

// ── Typing indicator ──────────────────────────────────────────────────────────

class _TypingIndicator extends StatelessWidget {
  final Color color;

  const _TypingIndicator({required this.color});

  @override
  Widget build(BuildContext context) {
    const hearts = ['♡', '♥', '♡'];
    return Row(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        ...List.generate(3, (i) {
          return Padding(
            padding: EdgeInsets.only(right: i < 2 ? 5 : 0),
            child: Text(hearts[i], style: TextStyle(color: color, fontSize: 13))
                .animate(onPlay: (c) => c.repeat(reverse: true))
                .moveY(
                  begin: 0,
                  end: -4,
                  delay: Duration(milliseconds: i * 160),
                  duration: 380.ms,
                  curve: Curves.easeInOut,
                )
                .fade(
                  begin: 0.4,
                  end: 1.0,
                  delay: Duration(milliseconds: i * 160),
                  duration: 380.ms,
                ),
          );
        }),
        const SizedBox(width: 6),
        Text(
              'thinking...',
              style: GoogleFonts.nunito(
                color: color.withAlpha(130),
                fontSize: 11,
                fontStyle: FontStyle.italic,
              ),
            )
            .animate(onPlay: (c) => c.repeat(reverse: true))
            .fade(begin: 0.3, end: 0.8, duration: 900.ms),
      ],
    );
  }
}

// ── Error banner ──────────────────────────────────────────────────────────────

class _ErrorBanner extends StatelessWidget {
  final String error;
  final WaifuModel waifu;

  const _ErrorBanner({required this.error, required this.waifu});

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.fromLTRB(12, 8, 12, 0),
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      decoration: BoxDecoration(
        color: Colors.redAccent.withAlpha(30),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.redAccent.withAlpha(80)),
      ),
      child: Row(
        children: [
          const Icon(
            Icons.error_outline_rounded,
            color: Colors.redAccent,
            size: 16,
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              error,
              style: GoogleFonts.nunito(color: Colors.redAccent, fontSize: 12),
            ),
          ),
        ],
      ),
    );
  }
}

// ── Input bar ─────────────────────────────────────────────────────────────────

class _InputBar extends StatelessWidget {
  final TextEditingController controller;
  final WaifuModel waifu;
  final bool isEnabled;
  final void Function(String) onSend;

  const _InputBar({
    required this.controller,
    required this.waifu,
    required this.isEnabled,
    required this.onSend,
  });

  void _handleSend() {
    final text = controller.text.trim();
    if (text.isNotEmpty && isEnabled) {
      onSend(text);
    }
  }

  @override
  Widget build(BuildContext context) {
    final bottomInset = MediaQuery.of(context).viewInsets.bottom;

    return Container(
      padding: EdgeInsets.fromLTRB(12, 8, 12, 12 + bottomInset),
      decoration: BoxDecoration(
        color: AppColors.bgDark,
        border: Border(
          top: BorderSide(color: waifu.primaryColor.withAlpha(40), width: 1),
        ),
      ),
      child: Row(
        children: [
          Expanded(
            child: TextField(
              controller: controller,
              enabled: isEnabled,
              maxLines: 3,
              minLines: 1,
              textCapitalization: TextCapitalization.sentences,
              style: GoogleFonts.nunito(color: Colors.white, fontSize: 14),
              decoration: InputDecoration(
                hintText: isEnabled
                    ? 'Say something to ${waifu.name}…'
                    : '${waifu.name} is typing…',
                hintStyle: GoogleFonts.nunito(
                  color: Colors.white38,
                  fontSize: 14,
                ),
                filled: true,
                fillColor: const Color(0xFF2A1525),
                contentPadding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 10,
                ),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(20),
                  borderSide: BorderSide(
                    color: waifu.primaryColor.withAlpha(60),
                  ),
                ),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(20),
                  borderSide: BorderSide(
                    color: waifu.primaryColor.withAlpha(60),
                  ),
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(20),
                  borderSide: BorderSide(color: waifu.primaryColor, width: 1.5),
                ),
                disabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(20),
                  borderSide: BorderSide(color: Colors.white.withAlpha(20)),
                ),
              ),
              onSubmitted: (_) => _handleSend(),
            ),
          ),
          const SizedBox(width: 8),
          AnimatedContainer(
            duration: const Duration(milliseconds: 200),
            decoration: BoxDecoration(
              color: isEnabled
                  ? waifu.primaryColor
                  : waifu.primaryColor.withAlpha(60),
              shape: BoxShape.circle,
            ),
            child: IconButton(
              onPressed: isEnabled ? _handleSend : null,
              icon: const Icon(Icons.send_rounded, size: 20),
              color: Colors.white,
              tooltip: 'Send',
            ),
          ),
        ],
      ),
    );
  }
}
