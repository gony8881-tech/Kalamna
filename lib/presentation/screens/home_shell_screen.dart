import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../core/localization/app_localizations.dart';
import '../../domain/entities/supported_language.dart';
import '../state_management/app_state_provider.dart';
import '../themes/kalamna_theme.dart';
import '../widgets/sudan_emblem_badge.dart';

/// الشاشة التأسيسية للمرحلة 0 — تعرض الهوية والاتجاهات الستة ووحدات النظام الجاهزة للربط
class HomeShellScreen extends StatelessWidget {
  const HomeShellScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AppStateProvider>();
    final loc = AppLocalizations(state.locale);
    final colorScheme = Theme.of(context).colorScheme;
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      appBar: AppBar(
        title: Row(
          children: [
            SudanEmblemBadge(
              size: 36,
              semanticsLabel: loc.emblemSemanticsLabel,
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    loc.appTitle,
                    style: const TextStyle(
                      fontSize: 17,
                      fontWeight: FontWeight.bold,
                    ),
                    overflow: TextOverflow.ellipsis,
                  ),
                  Text(
                    loc.slogan,
                    style: TextStyle(
                      fontSize: 11,
                      color: colorScheme.onSurface.withValues(alpha: 0.72),
                    ),
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: state.toggleLocale,
            child: Text(loc.switchLocaleButton),
          ),
          IconButton(
            tooltip: loc.toggleThemeTooltip,
            onPressed: state.toggleThemeMode,
            icon: Icon(
              isDark ? Icons.light_mode_outlined : Icons.dark_mode_outlined,
            ),
          ),
        ],
      ),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            if (state.isBootstrapping) ...[
              const LinearProgressIndicator(),
              const SizedBox(height: 12),
            ],
            if (state.foundationError != null) ...[
              _FoundationErrorBanner(
                errorMessage: state.foundationError!,
                retryLabel: loc.retryLabel,
                onRetry: state.initializeFoundation,
              ),
              const SizedBox(height: 12),
            ],
            _PhaseStatusBanner(
              badgeText: loc.offlineBadge,
              phaseText: loc.phaseBanner,
            ),
            const SizedBox(height: 16),
            _LanguageDirectionCard(loc: loc, state: state),
            const SizedBox(height: 16),
            _SupportedDirectionsCard(loc: loc),
            const SizedBox(height: 16),
            _ModulesOverviewGrid(loc: loc, state: state),
          ],
        ),
      ),
    );
  }
}

class _FoundationErrorBanner extends StatelessWidget {
  final String errorMessage;
  final String retryLabel;
  final VoidCallback onRetry;

  const _FoundationErrorBanner({
    required this.errorMessage,
    required this.retryLabel,
    required this.onRetry,
  });

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Row(
          children: [
            Icon(Icons.error_outline_rounded, color: colorScheme.secondary),
            const SizedBox(width: 10),
            Expanded(
              child: Text(errorMessage, style: const TextStyle(fontSize: 13)),
            ),
            TextButton(onPressed: onRetry, child: Text(retryLabel)),
          ],
        ),
      ),
    );
  }
}

class _PhaseStatusBanner extends StatelessWidget {
  final String badgeText;
  final String phaseText;

  const _PhaseStatusBanner({
    required this.badgeText,
    required this.phaseText,
  });

  @override
  Widget build(BuildContext context) {
    final primary = Theme.of(context).colorScheme.primary;
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(Icons.offline_pin_rounded, color: primary, size: 20),
                const SizedBox(width: 8),
                Text(
                  badgeText,
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    color: primary,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Text(phaseText, style: const TextStyle(fontSize: 13)),
          ],
        ),
      ),
    );
  }
}

class _LanguageDirectionCard extends StatelessWidget {
  final AppLocalizations loc;
  final AppStateProvider state;

  const _LanguageDirectionCard({
    required this.loc,
    required this.state,
  });

  @override
  Widget build(BuildContext context) {
    final primary = Theme.of(context).colorScheme.primary;
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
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
            ),
            const SizedBox(height: 14),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: () => _showPhase0Notice(context, loc),
                    icon: const Icon(Icons.mic_none_rounded),
                    label: Text(loc.voiceModeTitle),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: ElevatedButton.icon(
                    onPressed: () => _showPhase0Notice(context, loc),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: KalamnaTheme.sudanGreen,
                      foregroundColor: KalamnaTheme.sudanWhite,
                    ),
                    icon: const Icon(Icons.translate_rounded),
                    label: Text(loc.textModeTitle),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  void _showPhase0Notice(BuildContext context, AppLocalizations loc) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(loc.phase0StubNotice)),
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

class _SupportedDirectionsCard extends StatelessWidget {
  final AppLocalizations loc;

  const _SupportedDirectionsCard({required this.loc});

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              loc.supportedDirectionsTitle,
              style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
            ),
            const SizedBox(height: 10),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: TranslationDirection.supportedDirections.map((dir) {
                return Chip(
                  label: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        loc.languageName(dir.source.code),
                        style: const TextStyle(fontSize: 12),
                      ),
                      const SizedBox(width: 4),
                      // ينعكس تلقائياً بين RTL وLTR حسب لغة الواجهة
                      const Icon(Icons.arrow_forward_rounded, size: 14),
                      const SizedBox(width: 4),
                      Text(
                        loc.languageName(dir.target.code),
                        style: const TextStyle(fontSize: 12),
                      ),
                    ],
                  ),
                );
              }).toList(),
            ),
          ],
        ),
      ),
    );
  }
}

class _ModulesOverviewGrid extends StatelessWidget {
  final AppLocalizations loc;
  final AppStateProvider state;

  const _ModulesOverviewGrid({
    required this.loc,
    required this.state,
  });

  @override
  Widget build(BuildContext context) {
    final primary = Theme.of(context).colorScheme.primary;
    final items = [
      (Icons.history_rounded, loc.historyTitle, loc.historySubtitle()),
      (
        Icons.menu_book_rounded,
        loc.dictionaryTitle,
        loc.dictionarySubtitle(state.dictionaryCount),
      ),
      (Icons.edit_note_rounded, loc.correctionsTitle, loc.correctionsSubtitle()),
      (Icons.tune_rounded, loc.settingsTitle, loc.settingsSubtitle()),
      (Icons.dataset_rounded, loc.datasetTitle, loc.datasetSubtitle()),
      (
        Icons.memory_rounded,
        loc.modelManagerTitle,
        loc.modelManagerSubtitle(state.installedModelCount),
      ),
    ];

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              loc.modulesOverviewTitle,
              style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
            ),
            const SizedBox(height: 10),
            ...items.map(
              (item) => ListTile(
                dense: true,
                contentPadding: EdgeInsets.zero,
                leading: Icon(item.$1, color: primary),
                title: Text(item.$2, style: const TextStyle(fontSize: 13)),
                subtitle: Text(item.$3, style: const TextStyle(fontSize: 11)),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
