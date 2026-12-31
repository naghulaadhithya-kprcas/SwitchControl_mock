import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

import '../../models/accessibility_models.dart';
import '../../providers/switch_control_controller.dart';
import '../../theme/switch_control_theme.dart';
import '../../widgets/sc_card.dart';
import '../../widgets/sc_icon_helpers.dart';
import '../../widgets/sc_status_pill.dart';

/// Preset and custom accessibility profiles screen.
class ScProfilesScreen extends StatelessWidget {
  const ScProfilesScreen({
    super.key,
    required this.controller,
    required this.onAnnounce,
  });

  final SwitchControlController controller;
  final ValueChanged<String> onAnnounce;

  Future<void> _openCreateProfileSheet(BuildContext context) async {
    final nameController = TextEditingController();
    final descController = TextEditingController();
    String iconKey = 'sparkles';
    ScanMode scanMode = ScanMode.auto;
    double interval = 1.4;
    double dwell = 1.0;
    bool speech = true;
    bool haptics = true;
    String? error;

    const iconChoices = ['sparkles', 'zap', 'feather', 'focus', 'shield', 'eye'];

    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      builder: (sheetContext) => StatefulBuilder(
        builder: (context, setSheetState) {
          final c = context.scColors;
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
                  Text('Create Control Profile', style: textTheme.headlineSmall),
                  const SizedBox(height: 6),
                  Text(
                    'Save a personal combination of scan timing and sensory feedback.',
                    style: textTheme.bodyMedium,
                  ),
                  const SizedBox(height: 18),
                  TextField(
                    controller: nameController,
                    textCapitalization: TextCapitalization.words,
                    decoration: InputDecoration(
                      labelText: 'Profile name',
                      hintText: 'e.g., Morning Reading',
                      errorText: error,
                    ),
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: descController,
                    decoration: const InputDecoration(
                      labelText: 'Description (optional)',
                      hintText: 'e.g., Slow gentle scan with spoken labels',
                    ),
                  ),
                  const SizedBox(height: 16),
                  Text('Icon', style: textTheme.titleSmall),
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      for (final key in iconChoices)
                        InkWell(
                          borderRadius: BorderRadius.circular(14),
                          onTap: () => setSheetState(() => iconKey = key),
                          child: Container(
                            width: 48,
                            height: 48,
                            decoration: BoxDecoration(
                              color: iconKey == key ? c.purple : c.surfaceSubtle,
                              borderRadius: BorderRadius.circular(14),
                              border: Border.all(
                                color: iconKey == key ? c.purple : c.border,
                              ),
                            ),
                            child: Icon(
                              profileIconForKey(key),
                              size: 20,
                              color: iconKey == key ? Colors.white : c.textPrimary,
                            ),
                          ),
                        ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  Text('Scan Mode', style: textTheme.titleSmall),
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 8,
                    children: [
                      for (final mode in ScanMode.values)
                        ChoiceChip(
                          label: Text(mode.label),
                          selected: scanMode == mode,
                          onSelected: (_) => setSheetState(() => scanMode = mode),
                        ),
                    ],
                  ),
                  const SizedBox(height: 14),
                  Row(
                    children: [
                      Text('Scan Interval', style: textTheme.titleSmall),
                      const Spacer(),
                      Text(
                        '${interval.toStringAsFixed(1)}s',
                        style: textTheme.labelLarge?.copyWith(color: c.purple),
                      ),
                    ],
                  ),
                  Slider(
                    value: interval,
                    min: 0.5,
                    max: 4.0,
                    divisions: 35,
                    onChanged: (v) => setSheetState(
                      () => interval = double.parse(v.toStringAsFixed(1)),
                    ),
                  ),
                  SwitchListTile(
                    contentPadding: EdgeInsets.zero,
                    title: const Text('Spoken feedback'),
                    value: speech,
                    onChanged: (v) => setSheetState(() => speech = v),
                  ),
                  SwitchListTile(
                    contentPadding: EdgeInsets.zero,
                    title: const Text('Haptic feedback'),
                    value: haptics,
                    onChanged: (v) => setSheetState(() => haptics = v),
                  ),
                  const SizedBox(height: 14),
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
                                () => error = 'Please enter a profile name',
                              );
                              return;
                            }
                            controller.addProfile(
                              name: nameController.text,
                              description: descController.text,
                              iconKey: iconKey,
                              scanMode: scanMode,
                              scanIntervalSec: interval,
                              dwellSec: dwell,
                              speechEnabled: speech,
                              hapticsEnabled: haptics,
                            );
                            Navigator.of(sheetContext).pop();
                            onAnnounce(
                              'Created and activated "${nameController.text.trim()}"',
                            );
                          },
                          icon: const Icon(LucideIcons.check, size: 18),
                          label: const Text('Create'),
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
    descController.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final settings = controller.settings;
    final c = context.scColors;
    final textTheme = Theme.of(context).textTheme;

    return Align(
      alignment: Alignment.topCenter,
      child: ConstrainedBox(
        constraints:
            const BoxConstraints(maxWidth: SwitchControlTheme.maxContentWidth),
        child: LayoutBuilder(
          builder: (context, constraints) {
            final isWide = constraints.maxWidth >= 860;
            final innerWidth = constraints.maxWidth - (isWide ? 64 : 40);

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
                            Text('Profiles', style: textTheme.headlineMedium),
                            const SizedBox(height: 4),
                            Text(
                              'Switch instantly between tailored timing & feedback presets.',
                              style: textTheme.bodyMedium,
                            ),
                          ],
                        ),
                      ),
                    ),
                    FilledButton.icon(
                      onPressed: () => _openCreateProfileSheet(context),
                      icon: const Icon(LucideIcons.plus, size: 18),
                      label: const Text('New Profile'),
                    ),
                  ],
                ),
                const SizedBox(height: 22),
                Wrap(
                  spacing: 16,
                  runSpacing: 16,
                  children: [
                    for (final profile in controller.profiles)
                      SizedBox(
                        width: isWide
                            ? (innerWidth - 16 - 0.5) / 2
                            : double.infinity,
                        child: _buildProfileCard(
                          context,
                          profile: profile,
                          isActive: profile.id == settings.activeProfileId,
                          highContrast: settings.highContrast,
                          reduceMotion: settings.reduceMotion,
                          c: c,
                        ),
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

  Widget _buildProfileCard(
    BuildContext context, {
    required ControlProfile profile,
    required bool isActive,
    required bool highContrast,
    required bool reduceMotion,
    required SwitchControlColors c,
  }) {
    final textTheme = Theme.of(context).textTheme;

    return ScCard(
      selected: isActive,
      highContrast: highContrast,
      reduceMotion: reduceMotion,
      onTap: isActive
          ? null
          : () {
              controller.activateProfile(profile.id);
              onAnnounce('Activated ${profile.name} profile');
            },
      semanticLabel: isActive
          ? '${profile.name}, active profile'
          : '${profile.name}. Tap to activate.',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 48,
                height: 48,
                decoration: BoxDecoration(
                  gradient: isActive
                      ? LinearGradient(colors: [c.heroMid, c.purple])
                      : null,
                  color: isActive ? null : c.purpleSoft,
                  borderRadius: BorderRadius.circular(15),
                ),
                child: Icon(
                  profileIconForKey(profile.iconKey),
                  color: isActive ? Colors.white : c.purple,
                  size: 22,
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(profile.name, style: textTheme.titleLarge),
                    if (profile.isCustom)
                      Text(
                        'Custom profile',
                        style: textTheme.bodySmall?.copyWith(color: c.purple),
                      ),
                  ],
                ),
              ),
              if (isActive)
                ScStatusPill(
                  icon: LucideIcons.circleCheck,
                  label: 'Active',
                  foreground: c.success,
                  background: c.successSoft,
                ),
            ],
          ),
          const SizedBox(height: 12),
          Text(profile.description, style: textTheme.bodyMedium),
          const SizedBox(height: 14),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              ScStatusPill(
                icon: scanModeIcon(profile.scanMode),
                label: profile.scanMode.label,
                foreground: c.purple,
                background: c.purpleSoft,
              ),
              ScStatusPill(
                icon: LucideIcons.timer,
                label: '${profile.scanIntervalSec.toStringAsFixed(1)}s scan',
                foreground: c.textPrimary,
                background: c.surfaceSubtle,
              ),
              ScStatusPill(
                icon: LucideIcons.focus,
                label: '${profile.dwellSec.toStringAsFixed(1)}s dwell',
                foreground: c.textPrimary,
                background: c.surfaceSubtle,
              ),
            ],
          ),
          const SizedBox(height: 16),
          SizedBox(
            width: double.infinity,
            child: isActive
                ? OutlinedButton.icon(
                    onPressed: null,
                    icon: const Icon(LucideIcons.check, size: 18),
                    label: const Text('Currently Active'),
                  )
                : FilledButton.icon(
                    onPressed: () {
                      controller.activateProfile(profile.id);
                      onAnnounce('Activated ${profile.name} profile');
                    },
                    icon: const Icon(LucideIcons.sparkles, size: 18),
                    label: const Text('Activate Profile'),
                  ),
          ),
        ],
      ),
    );
  }
}
