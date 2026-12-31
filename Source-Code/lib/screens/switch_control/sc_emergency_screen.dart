import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

import '../../providers/switch_control_controller.dart';
import '../../theme/switch_control_theme.dart';
import '../../widgets/sc_card.dart';
import '../../widgets/sc_section_header.dart';
import '../../widgets/sc_status_pill.dart';

/// Emergency Assistance demo screen with large SOS, Call for Help,
/// predefined emergency messages, and mandatory confirmation dialogs.
class ScEmergencyScreen extends StatefulWidget {
  const ScEmergencyScreen({
    super.key,
    required this.controller,
    required this.onAnnounce,
  });

  final SwitchControlController controller;
  final ValueChanged<String> onAnnounce;

  @override
  State<ScEmergencyScreen> createState() => _ScEmergencyScreenState();
}

class _ScEmergencyScreenState extends State<ScEmergencyScreen> {
  String? _lastDemoEvent;

  static const _emergencyMessages = [
    (
      text: 'I need medical help',
      detail: 'Urgent health support request',
      icon: LucideIcons.shield,
    ),
    (
      text: 'I fell and need assistance',
      detail: 'Mobility support needed now',
      icon: LucideIcons.bell,
    ),
    (
      text: 'Please call my caregiver',
      detail: 'Notify Maya Chen (Primary Contact)',
      icon: LucideIcons.phone,
    ),
    (
      text: 'I am feeling unwell',
      detail: 'Non-critical check-in request',
      icon: LucideIcons.info,
    ),
    (
      text: 'Please come to my room',
      detail: 'In-home assistance alert',
      icon: LucideIcons.house,
    ),
  ];

  Future<void> _confirmAndTrigger({
    required String actionTitle,
    required String description,
    required String speakText,
    bool isCritical = false,
  }) async {
    final c = context.scColors;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Row(
          children: [
            Icon(
              LucideIcons.shield,
              color: isCritical ? c.error : c.warning,
              size: 22,
            ),
            const SizedBox(width: 10),
            Expanded(child: Text('Confirm: $actionTitle')),
          ],
        ),
        content: Text(
          '$description\n\n'
          'DEMO NOTICE: This is a simulated demo action only. No real emergency call, SMS, or external dispatch will be sent.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            style: isCritical
                ? FilledButton.styleFrom(
                    backgroundColor: c.error,
                    foregroundColor: Colors.white,
                  )
                : null,
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: const Text('Confirm Demo Action'),
          ),
        ],
      ),
    );

    if (confirmed != true || !mounted) return;

    final summary = 'DEMO ONLY: "$actionTitle" simulated (no real call sent)';
    setState(() => _lastDemoEvent = summary);
    widget.controller.speakText(speakText);
    widget.controller.triggerQuickAction(
      summary,
      source: 'Emergency Demo',
    );
    widget.onAnnounce(summary);
  }

  @override
  Widget build(BuildContext context) {
    final settings = widget.controller.settings;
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
            final cols = isWide ? 2 : 1;
            final innerWidth = constraints.maxWidth - (isWide ? 64 : 40);

            return ListView(
              padding: EdgeInsets.fromLTRB(
                isWide ? 32 : 20,
                isWide ? 28 : 18,
                isWide ? 32 : 20,
                32,
              ),
              children: [
                Semantics(
                  header: true,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Emergency Assistance',
                        style: textTheme.headlineMedium,
                      ),
                      const SizedBox(height: 4),
                      Text(
                        'Large confirmation-protected SOS, help call, and urgent messages.',
                        style: textTheme.bodyMedium,
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 16),
                ScCard(
                  highContrast: settings.highContrast,
                  backgroundColor: c.warningSoft,
                  borderColor: c.warning,
                  padding: const EdgeInsets.all(16),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Icon(LucideIcons.info, color: c.warning, size: 22),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'DEMO MODE — SIMULATED ACTIONS ONLY',
                              style: textTheme.labelLarge?.copyWith(
                                color: c.warning,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              'Buttons on this screen demonstrate the confirmation and alert workflow. No real emergency call or message is ever completed.',
                              style: textTheme.bodySmall?.copyWith(
                                color: c.textPrimary,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                if (_lastDemoEvent != null) ...[
                  const SizedBox(height: 14),
                  ScStatusPill(
                    icon: LucideIcons.circleCheck,
                    label: _lastDemoEvent!,
                    foreground: c.warning,
                    background: c.warningSoft,
                    borderColor: c.warning,
                  ),
                ],
                const SizedBox(height: 22),
                Wrap(
                  spacing: 14,
                  runSpacing: 14,
                  children: [
                    SizedBox(
                      width: isWide
                          ? (innerWidth - 14 - 0.5) / 2
                          : double.infinity,
                      child: Semantics(
                        button: true,
                        label: 'SOS emergency demo button',
                        child: SizedBox(
                          height: 104,
                          child: FilledButton.icon(
                            style: FilledButton.styleFrom(
                              backgroundColor: c.error,
                              foregroundColor: Colors.white,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(24),
                              ),
                            ),
                            onPressed: () => _confirmAndTrigger(
                              actionTitle: 'SOS Alert (Demo)',
                              description:
                                  'Trigger a simulated SOS alert with spoken readout.',
                              speakText:
                                  'Demo SOS alert activated. This is a simulation only.',
                              isCritical: true,
                            ),
                            icon: const Icon(LucideIcons.bell, size: 28),
                            label: const Text(
                              'SOS ALERT (DEMO)',
                              style: TextStyle(
                                fontSize: 20,
                                fontWeight: FontWeight.w800,
                                letterSpacing: 0.4,
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                    SizedBox(
                      width: isWide
                          ? (innerWidth - 14 - 0.5) / 2
                          : double.infinity,
                      child: Semantics(
                        button: true,
                        label: 'Call for help demo button',
                        child: SizedBox(
                          height: 104,
                          child: FilledButton.icon(
                            style: FilledButton.styleFrom(
                              backgroundColor: c.indigo,
                              foregroundColor: Colors.white,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(24),
                              ),
                            ),
                            onPressed: () => _confirmAndTrigger(
                              actionTitle: 'Call for Help (Demo)',
                              description:
                                  'Simulate calling your primary caregiver (Maya Chen).',
                              speakText:
                                  'Demo call for help requested. No real call was placed.',
                            ),
                            icon: const Icon(LucideIcons.phone, size: 26),
                            label: const Text(
                              'CALL FOR HELP (DEMO)',
                              style: TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.w800,
                                letterSpacing: 0.3,
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 28),
                const ScSectionHeader(
                  title: 'Predefined Emergency Messages',
                  subtitle: 'Each option asks for confirmation before running (demo)',
                ),
                const SizedBox(height: 12),
                Wrap(
                  spacing: 12,
                  runSpacing: 12,
                  children: [
                    for (final msg in _emergencyMessages)
                      SizedBox(
                        width: cols == 2
                            ? (innerWidth - 12 - 0.5) / 2
                            : double.infinity,
                        child: ScCard(
                          highContrast: settings.highContrast,
                          reduceMotion: settings.reduceMotion,
                          onTap: () => _confirmAndTrigger(
                            actionTitle: 'Send Message (Demo)',
                            description: 'Message: "${msg.text}"',
                            speakText: msg.text,
                          ),
                          child: Row(
                            children: [
                              Container(
                                width: 48,
                                height: 48,
                                decoration: BoxDecoration(
                                  color: c.errorSoft,
                                  borderRadius: BorderRadius.circular(14),
                                ),
                                child: Icon(msg.icon, color: c.error, size: 21),
                              ),
                              const SizedBox(width: 14),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      msg.text,
                                      style: textTheme.titleMedium?.copyWith(
                                        fontWeight: FontWeight.w700,
                                      ),
                                    ),
                                    const SizedBox(height: 2),
                                    Text(
                                      '${msg.detail} • Demo only',
                                      style: textTheme.bodySmall,
                                    ),
                                  ],
                                ),
                              ),
                              Icon(
                                LucideIcons.chevronRight,
                                color: c.textSecondary,
                                size: 19,
                              ),
                            ],
                          ),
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
}
