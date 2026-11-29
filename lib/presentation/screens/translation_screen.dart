import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../ai/translation_engine/stub_translation_engine.dart';
import '../../ai/translation_engine/translation_engine.dart';
import '../../core/localization/app_localizations.dart';
import '../state_management/app_state_provider.dart';
import '../themes/kalamna_theme.dart';
import '../widgets/language_direction_row.dart';

/// شاشة واجهة الترجمة: تدعم حقن محرك الترجمة (Stub / ONNX) وحالة التحميل وزر الميكروفون للمرحلة 3
class TranslationScreen extends StatefulWidget {
  final TranslationEngine? translationEngine;

  const TranslationScreen({
    super.key,
    this.translationEngine,
  });

  @override
  State<TranslationScreen> createState() => _TranslationScreenState();
}

class _TranslationScreenState extends State<TranslationScreen> {
  final TextEditingController _inputController = TextEditingController();
  bool _isTranslating = false;
  String? _translatedText;
  String? _errorMessage;

  @override
  void dispose() {
    _inputController.dispose();
    super.dispose();
  }

  TranslationEngine _resolveEngine(BuildContext context) {
    if (widget.translationEngine != null) {
      return widget.translationEngine!;
    }
    try {
      return context.read<TranslationEngine>();
    } on ProviderNotFoundException {
      return const StubTranslationEngine();
    }
  }

  Future<void> _handleTranslate(
    AppLocalizations loc,
    AppStateProvider state,
  ) async {
    final text = _inputController.text.trim();
    if (text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(loc.translationEmptyInputHint)),
      );
      return;
    }

    final engine = _resolveEngine(context);
    setState(() {
      _isTranslating = true;
      _errorMessage = null;
    });

    try {
      final result = await engine.translate(
        text,
        state.sourceLanguage.code,
        state.targetLanguage.code,
      );
      if (!mounted) return;
      setState(() {
        _translatedText = result;
      });
      await state.saveTranslationToHistory(
        sourceText: text,
        translatedText: result,
        sourceLang: state.sourceLanguage.code,
        targetLang: state.targetLanguage.code,
      );
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _errorMessage = e.toString();
      });
    } finally {
      if (mounted) {
        setState(() {
          _isTranslating = false;
        });
      }
    }
  }

  void _handleMicrophoneTap(AppLocalizations loc) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(loc.voiceInputPhase3Notice)),
    );
  }

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AppStateProvider>();
    final loc = AppLocalizations(state.locale);
    final colorScheme = Theme.of(context).colorScheme;

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Card(
          child: Padding(
            padding: const EdgeInsets.all(14),
            child: Row(
              children: [
                Icon(Icons.translate_rounded, color: colorScheme.primary),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        loc.translationScreenTitle,
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        loc.translationScreenSubtitle,
                        style: TextStyle(
                          fontSize: 12,
                          color: colorScheme.onSurface.withValues(alpha: 0.78),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 16),
        Card(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: LanguageDirectionRow(loc: loc, state: state),
          ),
        ),
        const SizedBox(height: 16),
        Card(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                TextField(
                  controller: _inputController,
                  minLines: 3,
                  maxLines: 5,
                  onChanged: (_) => setState(() {}),
                  decoration: InputDecoration(
                    labelText: loc.translationInputLabel,
                    hintText: loc.translationInputHint,
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                    suffixIcon: _inputController.text.isEmpty
                        ? null
                        : IconButton(
                            tooltip: loc.clearInputTooltip,
                            onPressed: _isTranslating
                                ? null
                                : () {
                                    _inputController.clear();
                                    setState(() {
                                      _translatedText = null;
                                      _errorMessage = null;
                                    });
                                  },
                            icon: const Icon(Icons.clear_rounded),
                          ),
                  ),
                ),
                const SizedBox(height: 14),
                Row(
                  children: [
                    Expanded(
                      child: ElevatedButton.icon(
                        onPressed: _isTranslating
                            ? null
                            : () => _handleTranslate(loc, state),
                        style: ElevatedButton.styleFrom(
                          minimumSize: const Size.fromHeight(48),
                          backgroundColor: KalamnaTheme.sudanGreen,
                          foregroundColor: KalamnaTheme.sudanWhite,
                        ),
                        icon: _isTranslating
                            ? const SizedBox(
                                width: 18,
                                height: 18,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                  color: KalamnaTheme.sudanWhite,
                                ),
                              )
                            : const Icon(Icons.translate_rounded),
                        label: Text(
                          _isTranslating
                              ? loc.translatingLabel
                              : loc.convertButtonLabel,
                        ),
                      ),
                    ),
                    const SizedBox(width: 10),
                    IconButton.outlined(
                      tooltip: loc.voiceInputTooltip,
                      style: IconButton.styleFrom(
                        minimumSize: const Size(48, 48),
                      ),
                      onPressed: _isTranslating
                          ? null
                          : () => _handleMicrophoneTap(loc),
                      icon: const Icon(Icons.mic_none_rounded),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 16),
        Card(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  loc.translationOutputTitle,
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 8),
                if (_isTranslating) ...[
                  const LinearProgressIndicator(),
                  const SizedBox(height: 10),
                  Text(
                    loc.translatingLabel,
                    style: TextStyle(
                      fontSize: 13,
                      color: colorScheme.primary,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ] else if (_errorMessage != null)
                  Text(
                    _errorMessage!,
                    style: TextStyle(
                      fontSize: 13,
                      color: colorScheme.error,
                    ),
                  )
                else
                  Text(
                    _translatedText ?? loc.translationOutputPlaceholder,
                    style: TextStyle(
                      fontSize: 14,
                      color: _translatedText != null
                          ? colorScheme.onSurface
                          : colorScheme.onSurface.withValues(alpha: 0.78),
                      fontWeight: _translatedText != null
                          ? FontWeight.w600
                          : FontWeight.normal,
                    ),
                  ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}
