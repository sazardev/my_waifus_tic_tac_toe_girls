import 'package:auto_size_text/auto_size_text.dart';
import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:my_waifu_playground/core/constants/app_colors.dart';
import 'package:my_waifu_playground/domain/entities/waifu_model.dart';
import 'package:my_waifu_playground/l10n/app_localizations.dart';
import 'package:my_waifu_playground/presentation/widgets/waifu_portrait.dart';

/// Bocadillo de diálogo estilo visual novel, en versión sobria:
/// panel plano separado solo por tono (sin línea superior), nombre en
/// texto plano del color de la waifu y escritura por máquina ágil en
/// frases largas. Tocar lo completa al instante.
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
    // Ritmo: frases cortas se saborean, largas no hacen esperar.
    final perChar = text.length > 60
        ? const Duration(milliseconds: 11)
        : const Duration(milliseconds: 18);
    for (int i = 0; i <= text.length; i++) {
      await Future.delayed(perChar);
      if (!mounted || _lastText != text) return;
      setState(() => _displayed = text.substring(0, i));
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
    final l10n = AppLocalizations.of(context)!;
    return Semantics(
      button: true,
      child: GestureDetector(
        onTap: _skipToEnd,
        child:
            Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 12,
                  ),
                  decoration: const BoxDecoration(
                    color: AppColors.surfaceRaised,
                    borderRadius: BorderRadius.vertical(
                      top: Radius.circular(20),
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
                            // Antes: texto fijo en inglés. Ahora, nombre
                            // propio + clave localizada existente.
                            message: '${waifu.name} ${l10n.waifus_profile}',
                            child: WaifuPortrait(
                              waifu: waifu,
                              size: 56,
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
                                  Text(
                                    waifu.emoji,
                                    style: const TextStyle(fontSize: 12),
                                  ),
                                  const SizedBox(width: 5),
                                  Text(
                                    waifu.name,
                                    style: GoogleFonts.plusJakartaSans(
                                      color: waifu.primaryColor,
                                      fontSize: 13,
                                      fontWeight: FontWeight.w700,
                                      letterSpacing: 0.1,
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 5),
                              Container(
                                constraints: const BoxConstraints(
                                  maxHeight: 84,
                                ),
                                child: AutoSizeText(
                                  _displayed.isEmpty ? '...' : _displayed,
                                  style: GoogleFonts.plusJakartaSans(
                                    color: AppColors.textOnDark,
                                    fontSize: 15,
                                    fontWeight: FontWeight.w500,
                                    height: 1.45,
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
                  begin: 0.15,
                  end: 0,
                  duration: const Duration(milliseconds: 280),
                  curve: Curves.easeOut,
                )
                .fadeIn(duration: const Duration(milliseconds: 180)),
      ),
    );
  }
}
