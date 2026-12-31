import 'dart:async';

import 'package:flutter/services.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/switch_control_constants.dart';
import '../../models/accessibility_models.dart';
import '../../providers/switch_control_controller.dart';
import '../../theme/switch_control_theme.dart';
import '../../widgets/sc_card.dart';
import '../../widgets/sc_icon_helpers.dart';
import '../../widgets/sc_section_header.dart';
import '../../widgets/sc_status_pill.dart';
import '../../widgets/sc_timing_stepper.dart';

/// Interactive SwitchControl auto-scan sandbox & precision timing tuner.
class ScScanScreen extends StatefulWidget {
  const ScScanScreen({
    super.key,
    required this.controller,
    required this.onAnnounce,
  });

  final SwitchControlController controller;
  final ValueChanged<String> onAnnounce;

  @override
  State<ScScanScreen> createState() => _ScScanScreenState();
}

enum _ScanState { stopped, scanning, paused }

class _ScScanScreenState extends State<ScScanScreen> {
  static const _tiles = [
    (label: 'Read Aloud', hint: 'Voice summary', icon: LucideIcons.volume2),
    (label: 'Open Menu', hint: 'Quick drawer', icon: LucideIcons.slidersHorizontal),
    (label: 'Next Item', hint: 'Step forward', icon: LucideIcons.arrowRight),
    (label: 'Confirm', hint: 'Accept action', icon: LucideIcons.circleCheck),
    (label: 'Call Help', hint: 'Alert contact', icon: LucideIcons.bell),
    (label: 'Go Home', hint: 'Main view', icon: LucideIcons.house),
    (label: 'Scroll Down', hint: 'Next section', icon: LucideIcons.arrowDown),
    (label: 'Pause Cue', hint: 'Quiet mode', icon: LucideIcons.volumeX),
  ];

  final FocusNode _keyboardFocus = FocusNode();
  Timer? _scanTimer;
  Timer? _progressTimer;
  Timer? _selectionDelayTimer;
  _ScanState _scanState = _ScanState.stopped;
  int _focusedIndex = 0;
  int? _lastActivatedIndex;
  int? _pendingSelectionIndex;
  double _progress = 0;
  DateTime _stepStarted = DateTime.now();

  bool get _isScanning => _scanState == _ScanState.scanning;
  bool get _isPaused => _scanState == _ScanState.paused;

  int get _effectiveIntervalMs {
    final s = widget.controller.settings;
    final speed = s.scanSpeedMultiplier.clamp(0.5, 2.0);
    return ((s.scanIntervalSec / speed) * 1000).round().clamp(350, 6000);
  }

  @override
  void dispose() {
    _stopTimers();
    _selectionDelayTimer?.cancel();
    _keyboardFocus.dispose();
    super.dispose();
  }

  void _stopTimers() {
    _scanTimer?.cancel();
    _progressTimer?.cancel();
    _scanTimer = null;
    _progressTimer = null;
  }

  void _startScanning({bool resetIndex = false}) {
    _stopTimers();
    final intervalMs = _effectiveIntervalMs;
    setState(() {
      if (resetIndex) _focusedIndex = 0;
      _scanState = _ScanState.scanning;
      _stepStarted = DateTime.now();
      _progress = 0;
    });
    _keyboardFocus.requestFocus();

    _scanTimer = Timer.periodic(Duration(milliseconds: intervalMs), (_) {
      if (!mounted) return;
      final nextIndex = (_focusedIndex + 1) % _tiles.length;
      if (nextIndex == 0 && !widget.controller.settings.autoRestartScan) {
        _stopTimers();
        setState(() {
          _scanState = _ScanState.stopped;
          _focusedIndex = 0;
          _progress = 0;
        });
        widget.onAnnounce('Scan cycle complete');
        return;
      }
      setState(() {
        _focusedIndex = nextIndex;
        _stepStarted = DateTime.now();
        _progress = 0;
      });
    });

    _progressTimer = Timer.periodic(const Duration(milliseconds: 50), (_) {
      if (!mounted || !_isScanning) return;
      final elapsed = DateTime.now().difference(_stepStarted).inMilliseconds;
      setState(() {
        _progress = (elapsed / intervalMs).clamp(0.0, 1.0);
      });
    });
  }

  void _pauseScanning() {
    if (!_isScanning) return;
    _stopTimers();
    setState(() {
      _scanState = _ScanState.paused;
    });
    widget.onAnnounce('Automatic scan paused at ${_tiles[_focusedIndex].label}');
  }

  void _resumeScanning() {
    _startScanning(resetIndex: false);
    widget.onAnnounce('Automatic scan resumed');
  }

  void _stopScanning() {
    _stopTimers();
    setState(() {
      _scanState = _ScanState.stopped;
      _focusedIndex = 0;
      _progress = 0;
    });
    widget.onAnnounce('Automatic scan stopped');
  }

  void _stepManual() {
    setState(() {
      _focusedIndex = (_focusedIndex + 1) % _tiles.length;
      _stepStarted = DateTime.now();
      _progress = 0;
    });
  }

  void _triggerFocused({int? explicitIndex}) {
    final index = explicitIndex ?? _focusedIndex;
    final delayMs =
        (widget.controller.settings.selectionDelaySec * 1000).round();
    _selectionDelayTimer?.cancel();

    void execute() {
      if (!mounted) return;
      final tile = _tiles[index];
      setState(() {
        _pendingSelectionIndex = null;
        _focusedIndex = index;
        _lastActivatedIndex = index;
      });
      widget.controller.triggerQuickAction(
        'Selected "${tile.label}"',
        source: 'Live Scan',
      );
      widget.onAnnounce('Selected ${tile.label}');
      Future.delayed(const Duration(milliseconds: 520), () {
        if (mounted && _lastActivatedIndex == index) {
          setState(() => _lastActivatedIndex = null);
        }
      });
    }

    if (delayMs <= 0) {
      execute();
    } else {
      setState(() {
        _focusedIndex = index;
        _pendingSelectionIndex = index;
      });
      _selectionDelayTimer = Timer(Duration(milliseconds: delayMs), execute);
    }
  }

  void _resyncInterval() {
    if (_isScanning) {
      _startScanning();
    }
  }

  KeyEventResult _handleKeyEvent(FocusNode _, KeyEvent event) {
    if (!widget.controller.settings.keyboardNavEnabled) {
      return KeyEventResult.ignored;
    }
    if (event is KeyDownEvent) {
      if (event.logicalKey == LogicalKeyboardKey.space ||
          event.logicalKey == LogicalKeyboardKey.enter) {
        _triggerFocused();
        return KeyEventResult.handled;
      }
      if (event.logicalKey == LogicalKeyboardKey.arrowRight) {
        _stepManual();
        return KeyEventResult.handled;
      }
    }
    return KeyEventResult.ignored;
  }

  @override
  Widget build(BuildContext context) {
    final controller = widget.controller;
    final settings = controller.settings;
    final c = context.scColors;
    final textTheme = Theme.of(context).textTheme;
    final disableAnim =
        settings.reduceMotion || MediaQuery.disableAnimationsOf(context);

    return Focus(
      focusNode: _keyboardFocus,
      onKeyEvent: _handleKeyEvent,
      child: Align(
        alignment: Alignment.topCenter,
        child: ConstrainedBox(
          constraints:
              const BoxConstraints(maxWidth: SwitchControlTheme.maxContentWidth),
          child: LayoutBuilder(
            builder: (context, constraints) {
              final isWide = constraints.maxWidth >= 860;
              final tileCols = isWide ? 4 : 2;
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
                        Text('Live Scan', style: textTheme.headlineMedium),
                        const SizedBox(height: 4),
                        Text(
                          'Practice single-switch selection and tune your timing rhythm.',
                          style: textTheme.bodyMedium,
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 20),
                  ScCard(
                    highContrast: settings.highContrast,
                    padding: const EdgeInsets.all(20),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            ScStatusPill(
                              label: switch (_scanState) {
                                _ScanState.scanning =>
                                  'SCANNING • ${_tiles[_focusedIndex].label}',
                                _ScanState.paused =>
                                  'PAUSED • ${_tiles[_focusedIndex].label}',
                                _ScanState.stopped =>
                                  'STOPPED • ${settings.scanMode.label}',
                              },
                              showDot: true,
                              foreground: switch (_scanState) {
                                _ScanState.scanning => c.purple,
                                _ScanState.paused => c.warning,
                                _ScanState.stopped => c.textPrimary,
                              },
                              background: switch (_scanState) {
                                _ScanState.scanning => c.purpleSoft,
                                _ScanState.paused => c.warningSoft,
                                _ScanState.stopped => c.surfaceSubtle,
                              },
                            ),
                            const Spacer(),
                            if (settings.showVisualCountdown)
                              Text(
                                _isScanning
                                    ? '${((1 - _progress) * (_effectiveIntervalMs / 1000)).clamp(0.0, 9.9).toStringAsFixed(1)}s • Item ${_focusedIndex + 1}/${_tiles.length}'
                                    : 'Item ${_focusedIndex + 1} of ${_tiles.length} • ${(_effectiveIntervalMs / 1000).toStringAsFixed(1)}s',
                                style: textTheme.labelLarge?.copyWith(
                                  color: c.purple,
                                  fontFeatures: const [
                                    FontFeature.tabularFigures(),
                                  ],
                                ),
                              ),
                          ],
                        ),
                        if (settings.showVisualCountdown) ...[
                          const SizedBox(height: 12),
                          ClipRRect(
                            borderRadius: BorderRadius.circular(999),
                            child: LinearProgressIndicator(
                              value: _isScanning ? _progress : 0,
                              minHeight: 7,
                              backgroundColor: c.surfaceSubtle,
                              color: c.purple,
                            ),
                          ),
                        ],
                        const SizedBox(height: 18),
                        LayoutBuilder(
                          builder: (context, cardConstraints) {
                            final tileWidth =
                                (cardConstraints.maxWidth - 12 * (tileCols - 1) - 0.5) /
                                    tileCols;
                            return Wrap(
                              spacing: 12,
                              runSpacing: 12,
                              children: [
                                for (var i = 0; i < _tiles.length; i++)
                                  SizedBox(
                                    width: tileWidth,
                                    child: _buildScanTile(
                                      context,
                                      index: i,
                                      label: _tiles[i].label,
                                      hint: _tiles[i].hint,
                                      icon: _tiles[i].icon,
                                      isFocused: i == _focusedIndex,
                                      isActivated: i == _lastActivatedIndex,
                                      largeBorder: settings.largeFocusBorder,
                                      highContrast: settings.highContrast,
                                      disableAnim: disableAnim,
                                    ),
                                  ),
                              ],
                            );
                          },
                        ),
                        const SizedBox(height: 20),
                        Wrap(
                          spacing: 10,
                          runSpacing: 10,
                          children: [
                            if (_scanState == _ScanState.stopped)
                              FilledButton.icon(
                                onPressed: () {
                                  _startScanning(resetIndex: true);
                                  widget.onAnnounce('Automatic scan started');
                                },
                                icon: const Icon(LucideIcons.play, size: 18),
                                label: const Text('Start Auto-Scan'),
                              )
                            else if (_isScanning)
                              FilledButton.icon(
                                onPressed: _pauseScanning,
                                icon: const Icon(LucideIcons.pause, size: 18),
                                label: const Text('Pause'),
                              )
                            else if (_isPaused)
                              FilledButton.icon(
                                onPressed: _resumeScanning,
                                icon: const Icon(LucideIcons.play, size: 18),
                                label: const Text('Resume'),
                              ),
                            if (_scanState != _ScanState.stopped)
                              OutlinedButton.icon(
                                onPressed: _stopScanning,
                                icon: const Icon(LucideIcons.x, size: 18),
                                label: const Text('Stop'),
                              ),
                            FilledButton.tonalIcon(
                              onPressed: () => _triggerFocused(),
                              icon: const Icon(LucideIcons.pointer, size: 18),
                              label: const Text('Select'),
                            ),
                            OutlinedButton.icon(
                              onPressed: _stepManual,
                              icon: const Icon(LucideIcons.arrowRight, size: 18),
                              label: const Text('Step Next'),
                            ),
                          ],
                        ),
                        const SizedBox(height: 10),
                        Text(
                          'Keyboard shortcut: Space / Enter selects the highlighted tile; Right Arrow steps forward.',
                          style: textTheme.bodySmall,
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 26),
                  const ScSectionHeader(
                    title: 'Scan Mode',
                    subtitle: 'Choose how the highlight advances across items',
                  ),
                  const SizedBox(height: 12),
                  Wrap(
                    spacing: 10,
                    runSpacing: 10,
                    children: [
                      for (final mode in ScanMode.values)
                        SizedBox(
                          width: isWide
                              ? (innerWidth - 20 - 0.5) / 3
                              : double.infinity,
                          child: ScCard(
                            padding: const EdgeInsets.all(16),
                            selected: settings.scanMode == mode,
                            highContrast: settings.highContrast,
                            onTap: () {
                              controller.updateSettings(
                                (s) => s.copyWith(scanMode: mode),
                              );
                              widget.onAnnounce('Scan mode: ${mode.label}');
                            },
                            child: Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Container(
                                  width: 40,
                                  height: 40,
                                  decoration: BoxDecoration(
                                    color: settings.scanMode == mode
                                        ? c.purple
                                        : c.purpleSoft,
                                    borderRadius: BorderRadius.circular(12),
                                  ),
                                  child: Icon(
                                    scanModeIcon(mode),
                                    size: 19,
                                    color: settings.scanMode == mode
                                        ? Colors.white
                                        : c.purple,
                                  ),
                                ),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        mode.label,
                                        style: textTheme.titleMedium,
                                      ),
                                      const SizedBox(height: 2),
                                      Text(
                                        mode.description,
                                        style: textTheme.bodySmall,
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                    ],
                  ),
                  const SizedBox(height: 26),
                  const ScSectionHeader(
                    title: 'Scanning Customization',
                    subtitle: 'Changes apply immediately to active scanning',
                  ),
                  const SizedBox(height: 12),
                  ScCard(
                    highContrast: settings.highContrast,
                    padding: const EdgeInsets.all(20),
                    child: Column(
                      children: [
                        ScTimingStepper(
                          icon: LucideIcons.zap,
                          title: 'Scanning Speed',
                          subtitle: 'Multiplier applied to your base interval',
                          value: settings.scanSpeedMultiplier,
                          valueLabel:
                              '${settings.scanSpeedMultiplier.toStringAsFixed(1)}×',
                          min: 0.5,
                          max: 2.0,
                          step: 0.1,
                          onChanged: (v) {
                            controller.updateSettings(
                              (s) => s.copyWith(scanSpeedMultiplier: v),
                            );
                            _resyncInterval();
                          },
                        ),
                        Divider(height: 28, color: c.border),
                        ScTimingStepper(
                          icon: LucideIcons.timer,
                          title: 'Scanning Interval',
                          subtitle: 'Base time each item stays highlighted',
                          value: settings.scanIntervalSec,
                          valueLabel:
                              '${settings.scanIntervalSec.toStringAsFixed(1)}s',
                          min: SwitchControlConstants.minScanIntervalSec,
                          max: SwitchControlConstants.maxScanIntervalSec,
                          step: 0.1,
                          onChanged: (v) {
                            controller.updateSettings(
                              (s) => s.copyWith(scanIntervalSec: v),
                            );
                            _resyncInterval();
                          },
                        ),
                        Divider(height: 28, color: c.border),
                        ScTimingStepper(
                          icon: LucideIcons.clock,
                          title: 'Selection Delay',
                          subtitle: 'Hold confirmation delay before activating',
                          value: settings.selectionDelaySec,
                          valueLabel:
                              '${settings.selectionDelaySec.toStringAsFixed(1)}s',
                          min: 0.0,
                          max: 1.5,
                          step: 0.1,
                          onChanged: (v) => controller.updateSettings(
                            (s) => s.copyWith(selectionDelaySec: v),
                          ),
                        ),
                        Divider(height: 24, color: c.border),
                        SwitchListTile(
                          contentPadding: EdgeInsets.zero,
                          title: const Text('Automatic Restart'),
                          subtitle: const Text(
                            'Loop back to Item 1 after reaching the last tile',
                          ),
                          value: settings.autoRestartScan,
                          onChanged: (v) => controller.updateSettings(
                            (s) => s.copyWith(autoRestartScan: v),
                          ),
                        ),
                        SwitchListTile(
                          contentPadding: EdgeInsets.zero,
                          title: const Text('Visual Countdown'),
                          subtitle: const Text(
                            'Show live remaining seconds and progress bar',
                          ),
                          value: settings.showVisualCountdown,
                          onChanged: (v) => controller.updateSettings(
                            (s) => s.copyWith(showVisualCountdown: v),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              );
            },
          ),
        ),
      ),
    );
  }

  Widget _buildScanTile(
    BuildContext context, {
    required int index,
    required String label,
    required String hint,
    required IconData icon,
    required bool isFocused,
    required bool isActivated,
    required bool largeBorder,
    required bool highContrast,
    required bool disableAnim,
  }) {
    final c = context.scColors;
    final textTheme = Theme.of(context).textTheme;

    final borderColor = isActivated
        ? c.success
        : (isFocused ? c.purple : c.border);
    final bgColor = isActivated
        ? c.successSoft
        : (isFocused ? c.purpleSoft : c.surfaceSubtle);

    return Semantics(
      button: true,
      selected: isFocused,
      label: '$label. $hint',
      child: AnimatedContainer(
        duration: disableAnim ? Duration.zero : SwitchControlTheme.fastMotion,
        curve: Curves.easeOutCubic,
        decoration: BoxDecoration(
          color: bgColor,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(
            color: borderColor,
            width: isFocused || isActivated
                ? (largeBorder || highContrast ? 3.2 : 2.2)
                : 1.0,
          ),
          boxShadow: isFocused ? c.purpleGlow : const [],
        ),
        child: Material(
          color: Colors.transparent,
          borderRadius: BorderRadius.circular(18),
          child: InkWell(
            borderRadius: BorderRadius.circular(18),
            onTap: () => _triggerFocused(explicitIndex: index),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 16),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    icon,
                    size: 24,
                    color: isActivated
                        ? c.success
                        : (isFocused ? c.purple : c.textPrimary),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    label,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    textAlign: TextAlign.center,
                    style: textTheme.titleSmall?.copyWith(
                      fontWeight: FontWeight.w700,
                      color: isActivated ? c.success : c.textPrimary,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    hint,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    textAlign: TextAlign.center,
                    style: textTheme.bodySmall,
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
