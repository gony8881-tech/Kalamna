import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../core/localization/app_localizations.dart';
import '../state_management/app_state_provider.dart';
import '../themes/kalamna_theme.dart';
import '../widgets/language_direction_row.dart';

/// شاشة واجهة الترجمة (المرحلة 1): تصميم الواجهة مع Stub مؤقت بدون تنفيذ ترجمة فعلية
class TranslationScreen extends StatefulWidget {
  const TranslationScreen({super.key});

  @override
  State<TranslationScreen> createState() => _TranslationScreenState();
}

class _TranslationScreenState extends State<TranslationScreen> {
  final TextEditingController _inputController = TextEditingController();
  bool _showStubStatus = false;

  @override
  void dispose() {
    _inputController.dispose();
    super.dispose();
  }

  void _handleConvert(AppLocalizations loc) {
    final hasText = _inputController.text.trim().isNotEmpty;
    if (!hasText) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(loc.translationEmptyInputHint)),
      );
      return;
    }

    setState(() {
      _showStubStatus = true;
    });
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(loc.translationStubMessage)),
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
                            onPressed: () {
                              _inputController.clear();
                              setState(() {
                                _showStubStatus = false;
                              });
                            },
                            icon: const Icon(Icons.clear_rounded),
                          ),
                  ),
                ),
                const SizedBox(height: 14),
                ElevatedButton.icon(
                  onPressed: () => _handleConvert(loc),
                  style: ElevatedButton.styleFrom(
                    minimumSize: const Size.fromHeight(48),
                    backgroundColor: KalamnaTheme.sudanGreen,
                    foregroundColor: KalamnaTheme.sudanWhite,
                  ),
                  icon: const Icon(Icons.swap_calls_rounded),
                  label: Text(loc.convertButtonLabel),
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
                Text(
                  _showStubStatus
                      ? loc.translationStubMessage
                      : loc.translationOutputPlaceholder,
                  style: TextStyle(
                    fontSize: 13,
                    color: _showStubStatus
                        ? colorScheme.primary
                        : colorScheme.onSurface.withValues(alpha: 0.78),
                    fontWeight:
                        _showStubStatus ? FontWeight.w600 : FontWeight.normal,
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
