import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

import '../../models/accessibility_models.dart';
import '../../providers/switch_control_controller.dart';
import '../../theme/switch_control_theme.dart';
import '../../widgets/sc_card.dart';
import '../../widgets/sc_icon_helpers.dart';
import '../../widgets/sc_status_pill.dart';

/// Input switches management screen with filters, live test pad, and add dialog.
class ScSwitchesScreen extends StatefulWidget {
  const ScSwitchesScreen({
    super.key,
    required this.controller,
    required this.onAnnounce,
  });

  final SwitchControlController controller;
  final ValueChanged<String> onAnnounce;

  @override
  State<ScSwitchesScreen> createState() => _ScSwitchesScreenState();
}

class _ScSwitchesScreenState extends State<ScSwitchesScreen> {
  String _filter = 'all';
  String? _lastTriggeredId;

  List<AccessibilitySwitch> _filtered(List<AccessibilitySwitch> all) {
    return switch (_filter) {
      'enabled' => all.where((s) => s.enabled).toList(),
      'external' =>
        all.where((s) => s.source == SwitchSourceType.external).toList(),
      'screen' =>
        all.where((s) => s.source == SwitchSourceType.screen).toList(),
      'camera' =>
        all.where((s) => s.source == SwitchSourceType.camera).toList(),
      _ => all,
    };
  }

  void _testSwitch(AccessibilitySwitch sw) {
    widget.controller.triggerSwitch(sw.id);
    setState(() => _lastTriggeredId = sw.id);
    widget.onAnnounce('${sw.name} triggered ${sw.action.label}');
    Future.delayed(const Duration(milliseconds: 650), () {
      if (mounted && _lastTriggeredId == sw.id) {
        setState(() => _lastTriggeredId = null);
      }
    });
  }

  Future<void> _openAddSheet() async {
    final nameController = TextEditingController();
    final hintController = TextEditingController();
    SwitchSourceType source = SwitchSourceType.external;
    SwitchActionType action = SwitchActionType.selectItem;
    String? error;

    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      builder: (sheetContext) => StatefulBuilder(
        builder: (context, setSheetState) {
          final textTheme = Theme.of(context).textTheme;
          return Padding(
            padding: EdgeInsets.fromLTRB(
              24,
              8,
              24,
              MediaQuery.viewInsetsOf(context).bottom + 24,
            ),
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Add Accessibility Switch', style: textTheme.headlineSmall),
                  const SizedBox(height: 6),
                  Text(
                    'Bind a hardware key, touch surface, or camera gesture to an action.',
                    style: textTheme.bodyMedium,
                  ),
                  const SizedBox(height: 20),
                  TextField(
                    controller: nameController,
                    textCapitalization: TextCapitalization.words,
                    decoration: InputDecoration(
                      labelText: 'Switch name',
                      hintText: 'e.g., Left Cheek Tap',
                      errorText: error,
                      prefixIcon: const Icon(LucideIcons.keyboard, size: 18),
                    ),
                  ),
                  const SizedBox(height: 14),
                  TextField(
                    controller: hintController,
                    decoration: const InputDecoration(
                      labelText: 'Trigger description (optional)',
                      hintText: 'e.g., Single press • USB adapter',
                      prefixIcon: Icon(LucideIcons.info, size: 18),
                    ),
                  ),
                  const SizedBox(height: 18),
                  Text('Input Source', style: textTheme.titleSmall),
                  const SizedBox(height: 10),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      for (final s in SwitchSourceType.values)
                        ChoiceChip(
                          avatar: Icon(switchSourceIcon(s), size: 16),
                          label: Text(s.label),
                          selected: source == s,
                          onSelected: (_) => setSheetState(() => source = s),
                        ),
                    ],
                  ),
                  const SizedBox(height: 18),
                  Text('Assigned Action', style: textTheme.titleSmall),
                  const SizedBox(height: 10),
                  DropdownButtonFormField<SwitchActionType>(
                    initialValue: action,
                    decoration: const InputDecoration(
                      prefixIcon: Icon(LucideIcons.zap, size: 18),
                    ),
                    items: [
                      for (final a in SwitchActionType.values)
                        DropdownMenuItem(value: a, child: Text(a.label)),
                    ],
                    onChanged: (value) {
                      if (value != null) setSheetState(() => action = value);
                    },
                  ),
                  const SizedBox(height: 24),
                  Row(
                    children: [
                      Expanded(
                        child: OutlinedButton(
                          onPressed: () => Navigator.of(sheetContext).pop(),
                          child: const Text('Cancel'),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: FilledButton.icon(
                          onPressed: () {
                            if (nameController.text.trim().isEmpty) {
                              setSheetState(
                                () => error = 'Please enter a switch name',
                              );
                              return;
                            }
                            widget.controller.addSwitch(
                              name: nameController.text,
                              triggerHint: hintController.text,
                              source: source,
                              action: action,
                            );
                            Navigator.of(sheetContext).pop();
                            widget.onAnnounce(
                              'Added "${nameController.text.trim()}"',
                            );
                          },
                          icon: const Icon(LucideIcons.plus, size: 18),
                          label: const Text('Save Switch'),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
    nameController.dispose();
    hintController.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final controller = widget.controller;
    final settings = controller.settings;
    final c = context.scColors;
    final textTheme = Theme.of(context).textTheme;
    final items = _filtered(controller.switches);

    final filters = [
      ('all', 'All'),
      ('enabled', 'Enabled'),
      ('external', 'External'),
      ('screen', 'Screen'),
      ('camera', 'Camera'),
    ];

    return Align(
      alignment: Alignment.topCenter,
      child: ConstrainedBox(
        constraints:
            const BoxConstraints(maxWidth: SwitchControlTheme.maxContentWidth),
        child: LayoutBuilder(
          builder: (context, constraints) {
            final isWide = constraints.maxWidth >= 860;
            return ListView(
              padding: EdgeInsets.fromLTRB(
                isWide ? 32 : 20,
                isWide ? 28 : 18,
                isWide ? 32 : 20,
                32,
              ),
              children: [
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      child: Semantics(
                        header: true,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text('Switches', style: textTheme.headlineMedium),
                            const SizedBox(height: 4),
                            Text(
                              '${controller.enabledSwitchCount} of ${controller.switches.length} inputs active',
                              style: textTheme.bodyMedium,
                            ),
                          ],
                        ),
                      ),
                    ),
                    FilledButton.icon(
                      onPressed: _openAddSheet,
                      icon: const Icon(LucideIcons.plus, size: 18),
                      label: const Text('Add Switch'),
                    ),
                  ],
                ),
                const SizedBox(height: 20),
                ScCard(
                  highContrast: settings.highContrast,
                  padding: const EdgeInsets.all(18),
                  gradient: LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [c.heroStart, c.heroMid],
                  ),
                  child: Row(
                    children: [
                      Container(
                        width: 48,
                        height: 48,
                        decoration: BoxDecoration(
                          color: Colors.white.withValues(alpha: 0.14),
                          borderRadius: BorderRadius.circular(14),
                        ),
                        child: const Icon(
                          LucideIcons.hand,
                          color: Colors.white,
                          size: 22,
                        ),
                      ),
                      const SizedBox(width: 16),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Test any input live',
                              style: textTheme.titleMedium?.copyWith(
                                color: Colors.white,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              'Tap "Test" on any switch below to confirm its mapped action.',
                              style: textTheme.bodySmall?.copyWith(
                                color: Colors.white.withValues(alpha: 0.8),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 20),
                SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Row(
                    children: [
                      for (final f in filters) ...[
                        ChoiceChip(
                          label: Text(f.$2),
                          selected: _filter == f.$1,
                          onSelected: (_) => setState(() => _filter = f.$1),
                        ),
                        const SizedBox(width: 8),
                      ],
                    ],
                  ),
                ),
                const SizedBox(height: 18),
                if (items.isEmpty)
                  ScCard(
                    highContrast: settings.highContrast,
                    padding: const EdgeInsets.symmetric(
                      horizontal: 24,
                      vertical: 40,
                    ),
                    child: Column(
                      children: [
                        Icon(
                          LucideIcons.slidersHorizontal,
                          size: 36,
                          color: c.textSecondary,
                        ),
                        const SizedBox(height: 12),
                        Text(
                          'No switches match this filter',
                          style: textTheme.titleMedium,
                        ),
                        const SizedBox(height: 4),
                        Text(
                          'Switch the filter to "All" or add a new input trigger.',
                          textAlign: TextAlign.center,
                          style: textTheme.bodyMedium,
                        ),
                      ],
                    ),
                  )
                else
                  Wrap(
                    spacing: 14,
                    runSpacing: 14,
                    children: [
                      for (final sw in items)
                        SizedBox(
                          width: isWide
                              ? (constraints.maxWidth - 64 - 14 - 0.5) / 2
                              : double.infinity,
                          child: _buildSwitchCard(context, sw),
                        ),
                    ],
                  ),
              ],
            );
          },
        ),
      ),
    );
  }

  Widget _buildSwitchCard(BuildContext context, AccessibilitySwitch sw) {
    final c = context.scColors;
    final textTheme = Theme.of(context).textTheme;
    final settings = widget.controller.settings;
    final isFlashing = _lastTriggeredId == sw.id;

    return ScCard(
      selected: isFlashing,
      highContrast: settings.highContrast,
      reduceMotion: settings.reduceMotion,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 46,
                height: 46,
                decoration: BoxDecoration(
                  color: sw.enabled ? c.purpleSoft : c.surfaceSubtle,
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Icon(
                  switchSourceIcon(sw.source),
                  size: 21,
                  color: sw.enabled ? c.purple : c.textSecondary,
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      sw.name,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      sw.triggerHint,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: textTheme.bodySmall,
                    ),
                  ],
                ),
              ),
              Semantics(
                label: 'Enable ${sw.name}',
                toggled: sw.enabled,
                child: Switch(
                  value: sw.enabled,
                  onChanged: (value) {
                    widget.controller.toggleSwitch(sw.id, value);
                    widget.onAnnounce(
                      value ? '${sw.name} enabled' : '${sw.name} disabled',
                    );
                  },
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              ScStatusPill(
                label: sw.source.label,
                icon: switchSourceIcon(sw.source),
                foreground: c.textPrimary,
                background: c.surfaceSubtle,
              ),
              ScStatusPill(
                label: sw.action.label,
                icon: switchActionIcon(sw.action),
                foreground: c.purple,
                background: c.purpleSoft,
              ),
              ScStatusPill(
                label: '${sw.triggerCount} hits',
                foreground: c.success,
                background: c.successSoft,
              ),
            ],
          ),
          const SizedBox(height: 14),
          Row(
            children: [
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: sw.enabled ? () => _testSwitch(sw) : null,
                  icon: Icon(
                    isFlashing ? LucideIcons.circleCheck : LucideIcons.zap,
                    size: 17,
                  ),
                  label: Text(isFlashing ? 'Triggered!' : 'Test Trigger'),
                ),
              ),
              const SizedBox(width: 8),
              Semantics(
                button: true,
                label: 'Remove ${sw.name}',
                child: Tooltip(
                  message: 'Remove switch',
                  child: Material(
                    color: c.errorSoft,
                    borderRadius: BorderRadius.circular(14),
                    child: InkWell(
                      borderRadius: BorderRadius.circular(14),
                      onTap: () {
                        widget.controller.removeSwitch(sw.id);
                        widget.onAnnounce('Removed ${sw.name}');
                      },
                      child: SizedBox(
                        width: 48,
                        height: 48,
                        child: Icon(
                          LucideIcons.trash2,
                          size: 18,
                          color: c.error,
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
