import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../core/localization/app_localizations.dart';
import '../../domain/entities/translation_record.dart';
import '../state_management/app_state_provider.dart';
import '../themes/kalamna_theme.dart';

/// شاشة إدارة سجل الترجمات (المرحلة 1): عرض السجلات من جدول translations مع الحذف ومسح الكل
class HistoryScreen extends StatelessWidget {
  const HistoryScreen({super.key});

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
                Icon(Icons.history_rounded, color: colorScheme.primary),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        loc.historyTitle,
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        loc.historyScreenSubtitle,
                        style: TextStyle(
                          fontSize: 12,
                          color: colorScheme.onSurface.withValues(alpha: 0.78),
                        ),
                      ),
                    ],
                  ),
                ),
                IconButton(
                  tooltip: loc.refreshHistoryTooltip,
                  onPressed: state.loadHistory,
                  icon: const Icon(Icons.refresh_rounded),
                ),
                OutlinedButton.icon(
                  onPressed: state.history.isEmpty
                      ? null
                      : () => _confirmClearAll(context, state, loc),
                  style: OutlinedButton.styleFrom(
                    minimumSize: const Size(48, 48),
                  ),
                  icon: const Icon(Icons.delete_sweep_outlined),
                  label: Text(loc.clearAllButton),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 12),
        if (state.isLoadingHistory) ...[
          const LinearProgressIndicator(),
          const SizedBox(height: 12),
        ],
        if (state.historyError != null) ...[
          Card(
            child: Padding(
              padding: const EdgeInsets.all(14),
              child: Row(
                children: [
                  Icon(Icons.error_outline_rounded, color: colorScheme.error),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      state.historyError!,
                      style: const TextStyle(fontSize: 13),
                    ),
                  ),
                  TextButton(
                    onPressed: state.loadHistory,
                    style: TextButton.styleFrom(
                      minimumSize: const Size(48, 48),
                    ),
                    child: Text(loc.retryLabel),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 12),
        ],
        if (state.history.isEmpty && !state.isLoadingHistory)
          _EmptyHistoryCard(loc: loc, colorScheme: colorScheme)
        else
          ...state.history.map(
            (record) => Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: _HistoryRecordCard(
                record: record,
                loc: loc,
                colorScheme: colorScheme,
                onToggleFavorite: () => state.toggleHistoryFavorite(record),
                onDelete: record.id == null
                    ? null
                    : () => _deleteRecord(context, state, loc, record.id!),
              ),
            ),
          ),
      ],
    );
  }

  Future<void> _deleteRecord(
    BuildContext context,
    AppStateProvider state,
    AppLocalizations loc,
    int id,
  ) async {
    await state.deleteHistoryItem(id);
    if (!context.mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(loc.historyDeletedNotice)),
    );
  }

  Future<void> _confirmClearAll(
    BuildContext context,
    AppStateProvider state,
    AppLocalizations loc,
  ) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(loc.clearAllDialogTitle),
        content: Text(loc.clearAllDialogMessage),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            style: TextButton.styleFrom(minimumSize: const Size(48, 48)),
            child: Text(loc.cancelButton),
          ),
          FilledButton(
            onPressed: () => Navigator.of(dialogContext).pop(true),
            style: FilledButton.styleFrom(
              minimumSize: const Size(48, 48),
              backgroundColor: KalamnaTheme.sudanRed,
              foregroundColor: KalamnaTheme.sudanWhite,
            ),
            child: Text(loc.confirmClearButton),
          ),
        ],
      ),
    );
    if (confirmed == true) {
      await state.clearAllHistory();
      if (!context.mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(loc.historyClearedNotice)),
      );
    }
  }
}

class _EmptyHistoryCard extends StatelessWidget {
  final AppLocalizations loc;
  final ColorScheme colorScheme;

  const _EmptyHistoryCard({
    required this.loc,
    required this.colorScheme,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 32),
        child: Column(
          children: [
            Icon(
              Icons.history_toggle_off_rounded,
              size: 44,
              color: colorScheme.primary,
            ),
            const SizedBox(height: 12),
            Text(
              loc.historyEmptyTitle,
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontSize: 15,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 6),
            Text(
              loc.historyEmptySubtitle,
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 13,
                color: colorScheme.onSurface.withValues(alpha: 0.78),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _HistoryRecordCard extends StatelessWidget {
  final TranslationRecord record;
  final AppLocalizations loc;
  final ColorScheme colorScheme;
  final VoidCallback onToggleFavorite;
  final VoidCallback? onDelete;

  const _HistoryRecordCard({
    required this.record,
    required this.loc,
    required this.colorScheme,
    required this.onToggleFavorite,
    required this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Wrap(
                    crossAxisAlignment: WrapCrossAlignment.center,
                    spacing: 6,
                    children: [
                      Text(
                        loc.languageName(record.sourceLang),
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                          color: colorScheme.primary,
                        ),
                      ),
                      Icon(
                        Icons.arrow_forward_rounded,
                        size: 14,
                        color: colorScheme.primary,
                      ),
                      Text(
                        loc.languageName(record.targetLang),
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                          color: colorScheme.primary,
                        ),
                      ),
                    ],
                  ),
                ),
                IconButton(
                  tooltip: loc.toggleFavoriteTooltip,
                  onPressed: onToggleFavorite,
                  icon: Icon(
                    record.isFavorite
                        ? Icons.star_rounded
                        : Icons.star_outline_rounded,
                    color: record.isFavorite ? colorScheme.primary : null,
                  ),
                ),
                IconButton(
                  tooltip: loc.deleteRecordTooltip,
                  onPressed: onDelete,
                  icon: const Icon(Icons.delete_outline_rounded),
                ),
              ],
            ),
            const SizedBox(height: 6),
            Text(
              record.sourceText,
              style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600),
            ),
            const SizedBox(height: 4),
            Text(
              record.translatedText,
              style: TextStyle(
                fontSize: 14,
                color: colorScheme.onSurface.withValues(alpha: 0.85),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
