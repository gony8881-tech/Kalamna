import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../ai/model_manager/local_model_manager.dart';
import '../../core/localization/app_localizations.dart';
import '../state_management/app_state_provider.dart';

/// شاشة إعدادات التطبيق (المرحلة 1): اللغة والمظهر وتفضيلات السجل المحفوظة في user_settings
class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AppStateProvider>();
    final loc = AppLocalizations(state.locale);
    final colorScheme = Theme.of(context).colorScheme;

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        _SettingsHeaderCard(loc: loc, colorScheme: colorScheme),
        const SizedBox(height: 16),
        Card(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  loc.appLanguageTitle,
                  style: const TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 12),
                SegmentedButton<String>(
                  style: SegmentedButton.styleFrom(
                    minimumSize: const Size(48, 48),
                  ),
                  segments: [
                    ButtonSegment<String>(
                      value: 'ar',
                      icon: const Icon(Icons.language_rounded),
                      label: Text(loc.appLanguageArabic),
                    ),
                    ButtonSegment<String>(
                      value: 'en',
                      icon: const Icon(Icons.translate_rounded),
                      label: Text(loc.appLanguageEnglish),
                    ),
                  ],
                  selected: {state.locale.languageCode},
                  onSelectionChanged: (selection) {
                    if (selection.isNotEmpty) {
                      state.setLocale(Locale(selection.first));
                    }
                  },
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
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  loc.appearanceTitle,
                  style: const TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 12),
                SegmentedButton<ThemeMode>(
                  style: SegmentedButton.styleFrom(
                    minimumSize: const Size(48, 48),
                  ),
                  segments: [
                    ButtonSegment<ThemeMode>(
                      value: ThemeMode.light,
                      icon: const Icon(Icons.light_mode_outlined),
                      label: Text(loc.themeLight),
                    ),
                    ButtonSegment<ThemeMode>(
                      value: ThemeMode.dark,
                      icon: const Icon(Icons.dark_mode_outlined),
                      label: Text(loc.themeDark),
                    ),
                    ButtonSegment<ThemeMode>(
                      value: ThemeMode.system,
                      icon: const Icon(Icons.brightness_auto_outlined),
                      label: Text(loc.themeSystem),
                    ),
                  ],
                  selected: {state.themeMode},
                  onSelectionChanged: (selection) {
                    if (selection.isNotEmpty) {
                      state.setThemeMode(selection.first);
                    }
                  },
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
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  loc.translationEngineTitle,
                  style: const TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  loc.translationEngineSubtitle,
                  style: TextStyle(
                    fontSize: 12,
                    color: colorScheme.onSurface.withValues(alpha: 0.78),
                  ),
                ),
                const SizedBox(height: 12),
                DropdownButtonFormField<String>(
                  key: ValueKey(
                    'translation_engine_${state.activeTranslationModelKey}',
                  ),
                  initialValue: state.activeTranslationModelKey,
                  isExpanded: true,
                  decoration: InputDecoration(
                    labelText: loc.translationEngineLabel,
                    isDense: true,
                    constraints: const BoxConstraints(minHeight: 48.0),
                    contentPadding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 12,
                    ),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  items: [
                    DropdownMenuItem<String>(
                      value: LocalModelManager.stubTranslationModelKey,
                      child: Text(
                        loc.modelOptionStub,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    DropdownMenuItem<String>(
                      value: LocalModelManager.sudaneseOnnxModelKey,
                      child: Text(
                        loc.modelOptionSudanese,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ],
                  onChanged: (selected) {
                    if (selected != null) {
                      state.selectTranslationModel(selected);
                    }
                  },
                ),
                const SizedBox(height: 10),
                Text(
                  state.activeTranslationModelKey ==
                          LocalModelManager.stubTranslationModelKey
                      ? loc.modelStatusBuiltin
                      : (state.isSelectedModelOnDisk
                          ? loc.modelStatusOnDisk
                          : loc.modelStatusNotDownloaded),
                  style: TextStyle(
                    fontSize: 12,
                    color: colorScheme.primary,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 16),
        Card(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 16, 16, 4),
                child: Text(
                  loc.preferencesTitle,
                  style: const TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
              SwitchListTile(
                title: Text(loc.autoSaveHistoryTitle),
                subtitle: Text(
                  loc.autoSaveHistorySubtitle,
                  style: TextStyle(
                    fontSize: 12,
                    color: colorScheme.onSurface.withValues(alpha: 0.78),
                  ),
                ),
                value: state.autoSaveHistory,
                onChanged: state.setAutoSaveHistory,
              ),
              const Divider(height: 1),
              SwitchListTile(
                title: Text(loc.allowDatasetTitle),
                subtitle: Text(
                  loc.allowDatasetSubtitle,
                  style: TextStyle(
                    fontSize: 12,
                    color: colorScheme.onSurface.withValues(alpha: 0.78),
                  ),
                ),
                value: state.allowDatasetCollection,
                onChanged: state.setAllowDatasetCollection,
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _SettingsHeaderCard extends StatelessWidget {
  final AppLocalizations loc;
  final ColorScheme colorScheme;

  const _SettingsHeaderCard({
    required this.loc,
    required this.colorScheme,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Row(
          children: [
            Icon(Icons.tune_rounded, color: colorScheme.primary),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    loc.settingsTitle,
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    loc.settingsScreenSubtitle,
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
    );
  }
}
