import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

import '../models/accessibility_models.dart';
import '../theme/switch_control_theme.dart';
import 'sc_card.dart';

/// Recent activity timeline card with full history bottom sheet.
class ScRecentActivityCard extends StatelessWidget {
  const ScRecentActivityCard({
    super.key,
    required this.entries,
    required this.highContrast,
    required this.onClear,
  });

  final List<ActionLogEntry> entries;
  final bool highContrast;
  final VoidCallback onClear;

  IconData _iconForSource(String source) {
    final lower = source.toLowerCase();
    if (lower.contains('pedal') || lower.contains('key') || lower.contains('external')) {
      return LucideIcons.keyboard;
    }
    if (lower.contains('camera') || lower.contains('smile') || lower.contains('head')) {
      return LucideIcons.camera;
    }
    if (lower.contains('scan')) return LucideIcons.scan;
    if (lower.contains('profile')) return LucideIcons.layers;
    if (lower.contains('setting')) return LucideIcons.settings;
    return LucideIcons.zap;
  }

  String _formatRelative(DateTime timestamp) {
    final diff = DateTime.now().difference(timestamp);
    if (diff.inSeconds < 45) return 'just now';
    if (diff.inMinutes < 60) return '${diff.inMinutes}m ago';
    if (diff.inHours < 24) return '${diff.inHours}h ago';
    return '${diff.inDays}d ago';
  }

  void _openAllSheet(BuildContext context) {
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      builder: (sheetContext) {
        final c = context.scColors;
        final textTheme = Theme.of(context).textTheme;
        return SafeArea(
          child: ConstrainedBox(
            constraints: BoxConstraints(
              maxHeight: MediaQuery.sizeOf(context).height * 0.72,
            ),
            child: Padding(
              padding: const EdgeInsets.fromLTRB(24, 8, 24, 20),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          'Activity History',
                          style: textTheme.headlineSmall,
                        ),
                      ),
                      if (entries.isNotEmpty)
                        TextButton.icon(
                          onPressed: () {
                            onClear();
                            Navigator.of(sheetContext).pop();
                          },
                          icon: const Icon(LucideIcons.trash2, size: 16),
                          label: const Text('Clear'),
                        ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Flexible(
                    child: entries.isEmpty
                        ? Padding(
                            padding: const EdgeInsets.symmetric(vertical: 32),
                            child: Text(
                              'No activity logged yet.',
                              style: textTheme.bodyMedium,
                            ),
                          )
                        : ListView.separated(
                            shrinkWrap: true,
                            itemCount: entries.length,
                            separatorBuilder: (_, _) =>
                                Divider(height: 16, color: c.border),
                            itemBuilder: (_, index) => _ActivityRow(
                              entry: entries[index],
                              icon: _iconForSource(entries[index].sourceLabel),
                              timeLabel: _formatRelative(entries[index].timestamp),
                              highlight: index == 0,
                            ),
                          ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final c = context.scColors;
    final textTheme = Theme.of(context).textTheme;
    final preview = entries.take(5).toList();

    return ScCard(
      highContrast: highContrast,
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(
                  color: c.purpleSoft,
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Icon(LucideIcons.clock, size: 20, color: c.purple),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Recent Activities', style: textTheme.titleLarge),
                    Text(
                      'Latest switch triggers & profile events',
                      style: textTheme.bodySmall,
                    ),
                  ],
                ),
              ),
              TextButton(
                onPressed: () => _openAllSheet(context),
                child: const Text('View All'),
              ),
            ],
          ),
          const SizedBox(height: 14),
          if (preview.isEmpty)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 16),
              child: Text(
                'No actions recorded yet. Try a Quick Action or test a switch.',
                style: textTheme.bodyMedium,
              ),
            )
          else
            for (var i = 0; i < preview.length; i++) ...[
              if (i > 0) Divider(height: 18, color: c.border),
              _ActivityRow(
                entry: preview[i],
                icon: _iconForSource(preview[i].sourceLabel),
                timeLabel: _formatRelative(preview[i].timestamp),
                highlight: i == 0,
              ),
            ],
        ],
      ),
    );
  }
}

class _ActivityRow extends StatelessWidget {
  const _ActivityRow({
    required this.entry,
    required this.icon,
    required this.timeLabel,
    required this.highlight,
  });

  final ActionLogEntry entry;
  final IconData icon;
  final String timeLabel;
  final bool highlight;

  @override
  Widget build(BuildContext context) {
    final c = context.scColors;
    final textTheme = Theme.of(context).textTheme;

    return Row(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        Container(
          width: 36,
          height: 36,
          decoration: BoxDecoration(
            color: highlight ? c.purpleSoft : c.surfaceSubtle,
            borderRadius: BorderRadius.circular(11),
          ),
          child: Icon(
            icon,
            size: 16,
            color: highlight ? c.purple : c.textSecondary,
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                entry.title,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: textTheme.titleSmall?.copyWith(
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                '${entry.sourceLabel} • $timeLabel',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: textTheme.bodySmall,
              ),
            ],
          ),
        ),
      ],
    );
  }
}
