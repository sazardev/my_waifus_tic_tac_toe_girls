import 'package:auto_size_text/auto_size_text.dart';
import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:my_waifus_tic_tac_toe_girls/domain/entities/waifu_model.dart';
import 'package:my_waifus_tic_tac_toe_girls/presentation/widgets/waifu_portrait.dart';

class DialogueBubble extends StatefulWidget {
  final WaifuModel waifu;
  final String text;
  final VoidCallback? onDone;
  final VoidCallback? onCharTyped;

  const DialogueBubble({
    super.key,
    required this.waifu,
    required this.text,
    this.onDone,
    this.onCharTyped,
  });

  @override
  State<DialogueBubble> createState() => _DialogueBubbleState();
}

class _DialogueBubbleState extends State<DialogueBubble> {
  String _displayed = '';
  String _lastText = '';
  bool _isDone = false;

  @override
  void initState() {
    super.initState();
    _startTypewriter(widget.text);
  }

  @override
  void didUpdateWidget(DialogueBubble old) {
    super.didUpdateWidget(old);
    if (widget.text != old.text) {
      _startTypewriter(widget.text);
    }
  }

  void _startTypewriter(String text) {
    if (text == _lastText) return;
    _lastText = text;
    _isDone = false;
    _displayed = '';
    _animateText(text);
  }

  Future<void> _animateText(String text) async {
    for (int i = 0; i <= text.length; i++) {
      await Future.delayed(const Duration(milliseconds: 22));
      if (!mounted || _lastText != text) return;
      setState(() => _displayed = text.substring(0, i));
      // Fire tick every 3rd visible character
      if (i > 0 && i % 3 == 0) widget.onCharTyped?.call();
    }
    if (mounted && _lastText == text && !_isDone) {
      _isDone = true;
      widget.onDone?.call();
    }
  }

  void _skipToEnd() {
    if (_isDone) return;
    _isDone = true;
    setState(() => _displayed = _lastText);
    widget.onDone?.call();
  }

  @override
  Widget build(BuildContext context) {
    final waifu = widget.waifu;
    return GestureDetector(
      onTap: _skipToEnd,
      child:
          Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 12,
                ),
                decoration: BoxDecoration(
                  color: const Color(0xCC1A0A15),
                  borderRadius: const BorderRadius.vertical(
                    top: Radius.circular(24),
                  ),
                  border: Border(
                    top: BorderSide(
                      color: waifu.primaryColor.withAlpha(120),
                      width: 1.5,
                    ),
                  ),
                ),
                child: SafeArea(
                  top: false,
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      GestureDetector(
                        onTap: () => context.push('/waifu/${waifu.id}'),
                        child: Tooltip(
                          message: '${waifu.name}\'s Profile',
                          child: WaifuPortrait(
                            waifu: waifu,
                            size: 64,
                            speaking: _displayed.isNotEmpty,
                          ),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Row(
                              children: [
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 10,
                                    vertical: 3,
                                  ),
                                  decoration: BoxDecoration(
                                    color: waifu.primaryColor,
                                    borderRadius: BorderRadius.circular(12),
                                  ),
                                  child: Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      Text(
                                        waifu.emoji,
                                        style: const TextStyle(fontSize: 12),
                                      ),
                                      const SizedBox(width: 4),
                                      Text(
                                        waifu.name,
                                        style: GoogleFonts.nunito(
                                          color: Colors.white,
                                          fontSize: 12,
                                          fontWeight: FontWeight.w800,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 6),
                            Container(
                              constraints: const BoxConstraints(maxHeight: 80),
                              child: AutoSizeText(
                                _displayed.isEmpty ? '...' : _displayed,
                                style: GoogleFonts.nunito(
                                  color: const Color(0xFFFFF0F5),
                                  fontSize: 15,
                                  fontWeight: FontWeight.w600,
                                  height: 1.4,
                                ),
                                maxLines: 3,
                                minFontSize: 11,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              )
              .animate()
              .slideY(
                begin: 0.2,
                end: 0,
                duration: const Duration(milliseconds: 300),
                curve: Curves.easeOut,
              )
              .fadeIn(duration: const Duration(milliseconds: 200)),
    );
  }
}
