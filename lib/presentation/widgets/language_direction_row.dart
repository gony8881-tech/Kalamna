import 'package:material_ui/material_ui.dart';

import '../../core/localization/app_localizations.dart';
import '../../domain/entities/supported_language.dart';
import '../state_management/app_state_provider.dart';

/// صف اختيار لغة المصدر ولغة الهدف وزر التبديل مع ضمان الحد الأدنى 48px للأهداف اللمسية
class LanguageDirectionRow extends StatelessWidget {
  final AppLocalizations loc;
  final AppStateProvider state;

  const LanguageDirectionRow({
    super.key,
    required this.loc,
    required this.state,
  });

  @override
  Widget build(BuildContext context) {
    final primary = Theme.of(context).colorScheme.primary;
    return Row(
      children: [
        Expanded(
          child: _LanguageDropdown(
            label: loc.sourceLanguageLabel,
            value: state.sourceLanguage,
            loc: loc,
            onChanged: state.setSourceLanguage,
          ),
        ),
        Padding(
          padding: const EdgeInsets.only(top: 18, left: 6, right: 6),
          child: IconButton(
            tooltip: loc.swapLanguages,
            onPressed: state.swapLanguages,
            icon: Icon(Icons.swap_horiz_rounded, color: primary),
          ),
        ),
        Expanded(
          child: _LanguageDropdown(
            label: loc.targetLanguageLabel,
            value: state.targetLanguage,
            loc: loc,
            onChanged: state.setTargetLanguage,
          ),
        ),
      ],
    );
  }
}

class _LanguageDropdown extends StatelessWidget {
  final String label;
  final SupportedLanguage value;
  final AppLocalizations loc;
  final ValueChanged<SupportedLanguage> onChanged;

  const _LanguageDropdown({
    required this.label,
    required this.value,
    required this.loc,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600),
        ),
        const SizedBox(height: 6),
        DropdownButtonFormField<SupportedLanguage>(
          key: ValueKey('${label}_${value.code}'),
          initialValue: value,
          isExpanded: true,
          decoration: InputDecoration(
            isDense: true,
            constraints: const BoxConstraints(minHeight: 48.0),
            contentPadding:
                const EdgeInsets.symmetric(horizontal: 10, vertical: 12),
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
          ),
          items: SupportedLanguage.values
              .map(
                (lang) => DropdownMenuItem<SupportedLanguage>(
                  value: lang,
                  child: Text(
                    loc.languageName(lang.code),
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              )
              .toList(),
          onChanged: (selected) {
            if (selected != null) onChanged(selected);
          },
        ),
      ],
    );
  }
}
