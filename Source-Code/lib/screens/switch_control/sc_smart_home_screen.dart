import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

import '../../providers/switch_control_controller.dart';
import '../../theme/switch_control_theme.dart';
import '../../widgets/sc_card.dart';
import '../../widgets/sc_section_header.dart';
import '../../widgets/sc_status_pill.dart';

class _SmartDevice {
  _SmartDevice({
    required this.id,
    required this.name,
    required this.room,
    required this.detail,
    required this.icon,
    required this.isOn,
  });

  final String id;
  final String name;
  final String room;
  final String detail;
  final IconData icon;
  bool isOn;
}

/// Accessible Smart Home control hub with room filters, scenes, and device toggles.
class ScSmartHomeScreen extends StatefulWidget {
  const ScSmartHomeScreen({
    super.key,
    required this.controller,
    required this.onAnnounce,
  });

  final SwitchControlController controller;
  final ValueChanged<String> onAnnounce;

  @override
  State<ScSmartHomeScreen> createState() => _ScSmartHomeScreenState();
}

class _ScSmartHomeScreenState extends State<ScSmartHomeScreen> {
  String _selectedRoom = 'All Rooms';

  late final List<_SmartDevice> _devices = [
    _SmartDevice(
      id: 'light_living',
      name: 'Living Room Lamp',
      room: 'Living Room',
      detail: 'Warm white • 75%',
      icon: LucideIcons.lamp,
      isOn: true,
    ),
    _SmartDevice(
      id: 'tv_living',
      name: 'Smart TV',
      room: 'Living Room',
      detail: 'Caption mode ready',
      icon: LucideIcons.tv,
      isOn: false,
    ),
    _SmartDevice(
      id: 'fan_bed',
      name: 'Ceiling Fan',
      room: 'Bedroom',
      detail: 'Speed 2 • Quiet',
      icon: LucideIcons.wind,
      isOn: true,
    ),
    _SmartDevice(
      id: 'light_bed',
      name: 'Bedside Light',
      room: 'Bedroom',
      detail: 'Night glow • 35%',
      icon: LucideIcons.lightbulb,
      isOn: false,
    ),
    _SmartDevice(
      id: 'climate_all',
      name: 'Thermostat',
      room: 'Living Room',
      detail: 'Target 22°C • Auto',
      icon: LucideIcons.thermometer,
      isOn: true,
    ),
    _SmartDevice(
      id: 'lock_entry',
      name: 'Front Door Lock',
      room: 'Entrance',
      detail: 'Security latch engaged',
      icon: LucideIcons.lock,
      isOn: true,
    ),
  ];

  void _toggleDevice(_SmartDevice device, bool next) {
    setState(() => device.isOn = next);
    widget.controller.triggerQuickAction(
      '${device.name} turned ${next ? 'ON' : 'OFF'}',
      source: 'Smart Home',
    );
    widget.onAnnounce('${device.name} is now ${next ? 'on' : 'off'}');
  }

  void _applyScene(String name, bool Function(_SmartDevice) rule) {
    setState(() {
      for (final d in _devices) {
        d.isOn = rule(d);
      }
    });
    widget.controller.triggerQuickAction(
      'Applied "$name" scene',
      source: 'Smart Home',
    );
    widget.onAnnounce('Activated $name scene');
  }

  @override
  Widget build(BuildContext context) {
    final settings = widget.controller.settings;
    final c = context.scColors;
    final textTheme = Theme.of(context).textTheme;
    final rooms = ['All Rooms', 'Living Room', 'Bedroom', 'Entrance'];
    final visible = _selectedRoom == 'All Rooms'
        ? _devices
        : _devices.where((d) => d.room == _selectedRoom).toList();
    final activeCount = _devices.where((d) => d.isOn).length;

    return Align(
      alignment: Alignment.topCenter,
      child: ConstrainedBox(
        constraints:
            const BoxConstraints(maxWidth: SwitchControlTheme.maxContentWidth),
        child: LayoutBuilder(
          builder: (context, constraints) {
            final isWide = constraints.maxWidth >= 860;
            final cols = isWide ? 3 : 2;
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
                  children: [
                    Expanded(
                      child: Semantics(
                        header: true,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text('Smart Home', style: textTheme.headlineMedium),
                            const SizedBox(height: 4),
                            Text(
                              '$activeCount of ${_devices.length} devices currently active',
                              style: textTheme.bodyMedium,
                            ),
                          ],
                        ),
                      ),
                    ),
                    ScStatusPill(
                      icon: LucideIcons.circleCheck,
                      label: '$activeCount On',
                      foreground: c.success,
                      background: c.successSoft,
                    ),
                  ],
                ),
                const SizedBox(height: 20),
                const ScSectionHeader(
                  title: 'Quick Scenes',
                  subtitle: 'One-tap room routines for daily comfort',
                ),
                const SizedBox(height: 12),
                Wrap(
                  spacing: 10,
                  runSpacing: 10,
                  children: [
                    FilledButton.icon(
                      onPressed: () => _applyScene(
                        'Morning Bright',
                        (d) =>
                            d.id == 'light_living' ||
                            d.id == 'climate_all' ||
                            d.id == 'lock_entry',
                      ),
                      icon: const Icon(LucideIcons.sun, size: 18),
                      label: const Text('Morning Bright'),
                    ),
                    FilledButton.tonalIcon(
                      onPressed: () => _applyScene(
                        'Evening Relax',
                        (d) =>
                            d.id == 'light_bed' ||
                            d.id == 'fan_bed' ||
                            d.id == 'lock_entry',
                      ),
                      icon: const Icon(LucideIcons.moon, size: 18),
                      label: const Text('Evening Relax'),
                    ),
                    OutlinedButton.icon(
                      onPressed: () => _applyScene(
                        'All Off',
                        (d) => d.id == 'lock_entry',
                      ),
                      icon: const Icon(LucideIcons.power, size: 18),
                      label: const Text('All Off (Keep Lock)'),
                    ),
                  ],
                ),
                const SizedBox(height: 24),
                SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Row(
                    children: [
                      for (final room in rooms) ...[
                        ChoiceChip(
                          label: Text(room),
                          selected: _selectedRoom == room,
                          onSelected: (_) =>
                              setState(() => _selectedRoom = room),
                        ),
                        const SizedBox(width: 8),
                      ],
                    ],
                  ),
                ),
                const SizedBox(height: 16),
                Wrap(
                  spacing: 12,
                  runSpacing: 12,
                  children: [
                    for (final device in visible)
                      SizedBox(
                        width: (innerWidth - 12 * (cols - 1) - 0.5) / cols,
                        child: ScCard(
                          selected: device.isOn,
                          highContrast: settings.highContrast,
                          reduceMotion: settings.reduceMotion,
                          onTap: () => _toggleDevice(device, !device.isOn),
                          semanticLabel:
                              '${device.name} in ${device.room}, currently ${device.isOn ? 'on' : 'off'}',
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  Container(
                                    width: 44,
                                    height: 44,
                                    decoration: BoxDecoration(
                                      color: device.isOn
                                          ? c.purple
                                          : c.surfaceSubtle,
                                      borderRadius: BorderRadius.circular(14),
                                    ),
                                    child: Icon(
                                      device.icon,
                                      size: 20,
                                      color: device.isOn
                                          ? Colors.white
                                          : c.textSecondary,
                                    ),
                                  ),
                                  const Spacer(),
                                  Semantics(
                                    label: 'Toggle ${device.name}',
                                    toggled: device.isOn,
                                    child: Switch(
                                      value: device.isOn,
                                      onChanged: (v) => _toggleDevice(device, v),
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 14),
                              Text(
                                device.name,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: textTheme.titleMedium?.copyWith(
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                              const SizedBox(height: 2),
                              Text(
                                '${device.room} • ${device.detail}',
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: textTheme.bodySmall,
                              ),
                              const SizedBox(height: 10),
                              ScStatusPill(
                                label: device.isOn ? 'On' : 'Off',
                                showDot: true,
                                foreground:
                                    device.isOn ? c.success : c.textSecondary,
                                background: device.isOn
                                    ? c.successSoft
                                    : c.surfaceSubtle,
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
