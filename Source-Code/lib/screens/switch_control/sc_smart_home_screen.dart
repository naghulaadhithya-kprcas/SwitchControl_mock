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
    required this.category,
    required this.name,
    required this.room,
    required this.detail,
    required this.icon,
    required this.isOn,
    this.isSimulated = true,
  });

  final String id;
  final String category;
  final String name;
  final String room;
  String detail;
  final IconData icon;
  bool isOn;
  final bool isSimulated;
}

/// Accessible Smart Home dashboard with selectable Lights, Fan, Temperature,
/// Door, and TV controls. Clearly labels simulated demo controls vs real devices.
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
  int _temperatureC = 22;
  int _fanSpeed = 2;
  int _lightBrightness = 75;

  late final List<_SmartDevice> _devices = [
    _SmartDevice(
      id: 'light_living',
      category: 'Lights',
      name: 'Lights — Living Room',
      room: 'Living Room',
      detail: 'Warm white • 75%',
      icon: LucideIcons.lamp,
      isOn: true,
      isSimulated: true,
    ),
    _SmartDevice(
      id: 'fan_bed',
      category: 'Fan',
      name: 'Fan — Ceiling',
      room: 'Bedroom',
      detail: 'Speed 2 • Quiet mode',
      icon: LucideIcons.wind,
      isOn: true,
      isSimulated: true,
    ),
    _SmartDevice(
      id: 'climate_all',
      category: 'Temperature',
      name: 'Temperature — Thermostat',
      room: 'Living Room',
      detail: 'Target 22°C • Auto',
      icon: LucideIcons.thermometer,
      isOn: true,
      isSimulated: true,
    ),
    _SmartDevice(
      id: 'lock_entry',
      category: 'Door',
      name: 'Door — Front Entrance',
      room: 'Entrance',
      detail: 'Locked • Security latch',
      icon: LucideIcons.lock,
      isOn: true,
      isSimulated: true,
    ),
    _SmartDevice(
      id: 'tv_living',
      category: 'TV',
      name: 'TV — Living Room',
      room: 'Living Room',
      detail: 'Standby • Captions ready',
      icon: LucideIcons.tv,
      isOn: false,
      isSimulated: true,
    ),
    _SmartDevice(
      id: 'light_bed',
      category: 'Lights',
      name: 'Lights — Bedside',
      room: 'Bedroom',
      detail: 'Night glow • 35%',
      icon: LucideIcons.lightbulb,
      isOn: false,
      isSimulated: true,
    ),
  ];

  void _toggleDevice(_SmartDevice device, bool next) {
    setState(() {
      device.isOn = next;
      if (device.id == 'lock_entry') {
        device.detail = next ? 'Locked • Security latch' : 'Unlocked (demo)';
      } else if (device.id == 'tv_living') {
        device.detail = next ? 'Active • HDMI 1 • Captions On' : 'Standby • Captions ready';
      }
    });
    final label = device.id == 'lock_entry'
        ? (next ? 'Locked' : 'Unlocked')
        : (next ? 'ON' : 'OFF');
    final prefix = device.isSimulated ? '[SIMULATED] ' : '';
    widget.controller.triggerQuickAction(
      '$prefix${device.name} set to $label',
      source: device.isSimulated ? 'Smart Home (Demo)' : 'Smart Home',
    );
    widget.onAnnounce('$prefix${device.name}: $label');
  }

  void _adjustTemperature(int delta) {
    setState(() {
      _temperatureC = (_temperatureC + delta).clamp(16, 30);
      for (final d in _devices) {
        if (d.id == 'climate_all') {
          d.isOn = true;
          d.detail = 'Target $_temperatureC°C • Auto';
        }
      }
    });
    widget.controller.triggerQuickAction(
      '[SIMULATED] Temperature set to $_temperatureC°C',
      source: 'Smart Home (Demo)',
    );
    widget.onAnnounce('Simulated thermostat set to $_temperatureC°C');
  }

  void _cycleFanSpeed() {
    setState(() {
      _fanSpeed = (_fanSpeed % 3) + 1;
      for (final d in _devices) {
        if (d.id == 'fan_bed') {
          d.isOn = true;
          d.detail = 'Speed $_fanSpeed • Quiet mode';
        }
      }
    });
    widget.controller.triggerQuickAction(
      '[SIMULATED] Fan speed set to $_fanSpeed',
      source: 'Smart Home (Demo)',
    );
    widget.onAnnounce('Simulated fan speed $_fanSpeed');
  }

  void _cycleBrightness() {
    setState(() {
      _lightBrightness = _lightBrightness >= 100 ? 25 : _lightBrightness + 25;
      for (final d in _devices) {
        if (d.id == 'light_living') {
          d.isOn = true;
          d.detail = 'Warm white • $_lightBrightness%';
        }
      }
    });
    widget.controller.triggerQuickAction(
      '[SIMULATED] Lights set to $_lightBrightness%',
      source: 'Smart Home (Demo)',
    );
    widget.onAnnounce('Simulated light brightness $_lightBrightness%');
  }

  void _applyScene(String name, bool Function(_SmartDevice) rule) {
    setState(() {
      for (final d in _devices) {
        d.isOn = rule(d);
      }
    });
    widget.controller.triggerQuickAction(
      '[SIMULATED] Applied "$name" scene',
      source: 'Smart Home (Demo)',
    );
    widget.onAnnounce('Simulated scene activated: $name');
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
    final realCount = _devices.where((d) => !d.isSimulated).length;
    final simCount = _devices.where((d) => d.isSimulated).length;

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
                              '$activeCount active • $realCount real connected • $simCount simulated',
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
                              'SIMULATED DEMO CONTROLS (NO REAL HARDWARE LINKED)',
                              style: textTheme.labelLarge?.copyWith(
                                color: c.warning,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              'Devices tagged SIMULATED update local demo state only. Real connected hardware devices will display a live CONNECTED badge when paired.',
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
                const SizedBox(height: 20),
                const ScSectionHeader(
                  title: 'Quick Scenes (Demo)',
                  subtitle: 'One-tap simulated room routines for daily comfort',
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
                              '${device.name} (${device.isSimulated ? 'Simulated demo' : 'Real connected'}) in ${device.room}, currently ${device.isOn ? 'on' : 'off'}',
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
                              const SizedBox(height: 12),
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
                              Wrap(
                                spacing: 6,
                                runSpacing: 6,
                                children: [
                                  ScStatusPill(
                                    label: device.id == 'lock_entry'
                                        ? (device.isOn ? 'Locked' : 'Unlocked')
                                        : (device.isOn ? 'On' : 'Off'),
                                    showDot: true,
                                    foreground: device.isOn
                                        ? c.success
                                        : c.textSecondary,
                                    background: device.isOn
                                        ? c.successSoft
                                        : c.surfaceSubtle,
                                  ),
                                  ScStatusPill(
                                    label: device.isSimulated
                                        ? 'SIMULATED'
                                        : 'CONNECTED',
                                    foreground: device.isSimulated
                                        ? c.warning
                                        : c.purple,
                                    background: device.isSimulated
                                        ? c.warningSoft
                                        : c.purpleSoft,
                                  ),
                                ],
                              ),
                              if (device.id == 'climate_all') ...[
                                const SizedBox(height: 10),
                                Row(
                                  children: [
                                    Expanded(
                                      child: OutlinedButton(
                                        onPressed: () =>
                                            _adjustTemperature(-1),
                                        style: OutlinedButton.styleFrom(
                                          minimumSize: const Size(44, 40),
                                          padding: EdgeInsets.zero,
                                        ),
                                        child: const Text('−1°C'),
                                      ),
                                    ),
                                    const SizedBox(width: 8),
                                    Expanded(
                                      child: OutlinedButton(
                                        onPressed: () =>
                                            _adjustTemperature(1),
                                        style: OutlinedButton.styleFrom(
                                          minimumSize: const Size(44, 40),
                                          padding: EdgeInsets.zero,
                                        ),
                                        child: const Text('+1°C'),
                                      ),
                                    ),
                                  ],
                                ),
                              ],
                              if (device.id == 'fan_bed') ...[
                                const SizedBox(height: 10),
                                SizedBox(
                                  width: double.infinity,
                                  child: OutlinedButton(
                                    onPressed: _cycleFanSpeed,
                                    style: OutlinedButton.styleFrom(
                                      minimumSize: const Size(44, 40),
                                    ),
                                    child: Text('Speed: $_fanSpeed / 3'),
                                  ),
                                ),
                              ],
                              if (device.id == 'light_living') ...[
                                const SizedBox(height: 10),
                                SizedBox(
                                  width: double.infinity,
                                  child: OutlinedButton(
                                    onPressed: _cycleBrightness,
                                    style: OutlinedButton.styleFrom(
                                      minimumSize: const Size(44, 40),
                                    ),
                                    child: Text(
                                      'Brightness: $_lightBrightness%',
                                    ),
                                  ),
                                ),
                              ],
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
