import 'dart:async';

import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../core/switch_control_constants.dart';
import '../models/accessibility_models.dart';
import '../services/speech_service.dart';
import '../services/switch_control_storage.dart';

/// Central reactive state controller for SwitchControl.
class SwitchControlController extends ChangeNotifier {
  SwitchControlController({
    SwitchControlStorage? storage,
    SpeechService? speechService,
  })  : _storage = storage ?? SwitchControlStorage(),
        _speechService = speechService ?? SpeechService() {
    _switches = _defaultSwitches();
    _profiles = _defaultProfiles();
    _history = _defaultHistory();
    _actionsToday = 14;
  }

  final SwitchControlStorage _storage;
  final SpeechService _speechService;

  SwitchControlSettings _settings = const SwitchControlSettings();
  late List<AccessibilitySwitch> _switches;
  late List<ControlProfile> _profiles;
  late List<ActionLogEntry> _history;
  int _actionsToday = 0;
  String? _lastAnnouncement;
  DateTime? _lastSavedAt;
  DateTime? _lastSelectionAt;
  bool _hydrated = false;

  SwitchControlSettings get settings => _settings;
  List<AccessibilitySwitch> get switches => List.unmodifiable(_switches);
  List<ControlProfile> get profiles => List.unmodifiable(_profiles);
  List<ActionLogEntry> get history => List.unmodifiable(_history);
  int get actionsToday => _actionsToday;
  String? get lastAnnouncement => _lastAnnouncement;
  DateTime? get lastSavedAt => _lastSavedAt;
  bool get isHydrated => _hydrated;

  int get enabledSwitchCount => _switches.where((s) => s.enabled).length;

  ControlProfile get activeProfile => _profiles.firstWhere(
        (p) => p.id == _settings.activeProfileId,
        orElse: () => _profiles.first,
      );

  Future<void> hydrate() async {
    final snapshot = await _storage.load();
    if (snapshot != null) {
      _settings = snapshot.settings;
      if (snapshot.switches.isNotEmpty) _switches = snapshot.switches;
      if (snapshot.profiles.isNotEmpty) _profiles = snapshot.profiles;
      _history = snapshot.history;
      _actionsToday = snapshot.actionsToday;
    }
    _hydrated = true;
    notifyListeners();
  }

  void _persist() {
    _lastSavedAt = DateTime.now();
    unawaited(
      _storage.save(
        SwitchControlSnapshot(
          settings: _settings,
          switches: _switches,
          profiles: _profiles,
          history: _history,
          actionsToday: _actionsToday,
        ),
      ),
    );
  }

  void playTestSound() {
    SystemSound.play(SystemSoundType.click);
  }

  List<String> get availableVoices => _speechService.getVoices();

  void speakText(String text) {
    if (!_settings.speechEnabled) return;
    _speechService.speak(
      text,
      voiceName: _settings.ttsVoice,
      pitch: _settings.ttsPitch,
      rate: _settings.ttsRate,
      volume: _settings.ttsVolume,
    );
  }

  void stopSpeech() {
    _speechService.stop();
  }

  void _feedback() {
    if (_settings.hapticsEnabled) {
      HapticFeedback.lightImpact();
    }
    if (_settings.soundEnabled) {
      SystemSound.play(SystemSoundType.click);
    }
  }

  void updateSettings(SwitchControlSettings Function(SwitchControlSettings) update) {
    _settings = update(_settings);
    notifyListeners();
    _persist();
  }

  void setMasterEnabled(bool enabled) {
    _settings = _settings.copyWith(masterEnabled: enabled);
    _recordLog(
      enabled ? 'Switch Control enabled' : 'Switch Control paused',
      'Master Switch',
    );
    _feedback();
    notifyListeners();
    _persist();
  }

  void setThemeMode(ThemeMode mode) {
    updateSettings((s) => s.copyWith(themeMode: mode));
  }

  void toggleHighContrast(bool value) {
    updateSettings((s) => s.copyWith(highContrast: value));
  }

  void toggleReduceMotion(bool value) {
    updateSettings((s) => s.copyWith(reduceMotion: value));
  }

  void toggleLargeText(bool value) {
    updateSettings((s) => s.copyWith(textScale: value ? 1.2 : 1.0));
  }

  void toggleVisualFeedback(bool value) {
    updateSettings((s) => s.copyWith(visualFeedbackEnabled: value));
  }

  void toggleKeyboardNavigation(bool value) {
    updateSettings((s) => s.copyWith(keyboardNavEnabled: value));
  }

  void toggleSingleSwitchKey(String keyId) {
    final current = List<String>.from(_settings.singleSwitchKeyIds);
    if (current.contains(keyId)) {
      if (current.length <= 1) return; // Keep at least one trigger key.
      current.remove(keyId);
    } else {
      current.add(keyId);
    }
    updateSettings((s) => s.copyWith(singleSwitchKeyIds: current));
  }

  /// Guards against accidental repeated selections using `repeatDelaySec`.
  bool trySingleSwitchSelect({DateTime? now}) {
    final timestamp = now ?? DateTime.now();
    final cooldownMs = (_settings.repeatDelaySec * 1000).round();
    if (_lastSelectionAt != null &&
        timestamp.difference(_lastSelectionAt!).inMilliseconds < cooldownMs) {
      return false;
    }
    _lastSelectionAt = timestamp;
    return true;
  }

  void setTextScale(double scale) {
    updateSettings((s) => s.copyWith(textScale: scale.clamp(0.95, 1.35)));
  }

  void toggleSwitch(String id, bool enabled) {
    _switches = _switches
        .map((sw) => sw.id == id ? sw.copyWith(enabled: enabled) : sw)
        .toList();
    _feedback();
    notifyListeners();
    _persist();
  }

  void addSwitch({
    required String name,
    required String triggerHint,
    required SwitchSourceType source,
    required SwitchActionType action,
  }) {
    final sw = AccessibilitySwitch(
      id: 'sw_${DateTime.now().microsecondsSinceEpoch}',
      name: name.trim(),
      triggerHint: triggerHint.trim().isEmpty
          ? '${source.label} input trigger'
          : triggerHint.trim(),
      source: source,
      action: action,
      enabled: true,
    );
    _switches = [sw, ..._switches];
    _recordLog('Added switch "${sw.name}"', source.label);
    _feedback();
    notifyListeners();
    _persist();
  }

  void removeSwitch(String id) {
    _switches = _switches.where((sw) => sw.id != id).toList();
    notifyListeners();
    _persist();
  }

  void triggerSwitch(String id) {
    AccessibilitySwitch? matched;
    final now = DateTime.now();
    _switches = _switches.map((sw) {
      if (sw.id == id) {
        matched = sw.copyWith(
          triggerCount: sw.triggerCount + 1,
          lastTriggered: now,
        );
        return matched!;
      }
      return sw;
    }).toList();

    if (matched != null) {
      _actionsToday += 1;
      _recordLog(
        '${matched!.name} → ${matched!.action.label}',
        matched!.source.label,
      );
      _feedback();
      notifyListeners();
      _persist();
    }
  }

  void triggerQuickAction(String title, {String source = 'Quick Action'}) {
    _actionsToday += 1;
    _recordLog(title, source);
    _feedback();
    notifyListeners();
    _persist();
  }

  void activateProfile(String profileId) {
    final profile = _profiles.firstWhere(
      (p) => p.id == profileId,
      orElse: () => _profiles.first,
    );
    _settings = _settings.copyWith(
      activeProfileId: profile.id,
      scanMode: profile.scanMode,
      scanIntervalSec: profile.scanIntervalSec,
      dwellSec: profile.dwellSec,
      repeatDelaySec: profile.repeatDelaySec,
      speechEnabled: profile.speechEnabled,
      hapticsEnabled: profile.hapticsEnabled,
      soundEnabled: profile.soundEnabled,
    );
    _recordLog('Activated "${profile.name}" profile', 'Profile');
    _feedback();
    notifyListeners();
    _persist();
  }

  void addProfile({
    required String name,
    required String description,
    required String iconKey,
    required ScanMode scanMode,
    required double scanIntervalSec,
    required double dwellSec,
    required bool speechEnabled,
    required bool hapticsEnabled,
  }) {
    final profile = ControlProfile(
      id: 'prof_${DateTime.now().microsecondsSinceEpoch}',
      name: name.trim(),
      description: description.trim().isEmpty
          ? 'Custom adaptive timing preset'
          : description.trim(),
      iconKey: iconKey,
      scanMode: scanMode,
      scanIntervalSec: scanIntervalSec,
      dwellSec: dwellSec,
      repeatDelaySec: 0.5,
      speechEnabled: speechEnabled,
      hapticsEnabled: hapticsEnabled,
      soundEnabled: false,
      isCustom: true,
    );
    _profiles = [..._profiles, profile];
    activateProfile(profile.id);
  }

  void clearHistory() {
    _history = [];
    notifyListeners();
    _persist();
  }

  Future<void> resetDemoData() async {
    _settings = const SwitchControlSettings();
    _switches = _defaultSwitches();
    _profiles = _defaultProfiles();
    _history = _defaultHistory();
    _actionsToday = 14;
    _lastAnnouncement = 'Default SwitchControl settings restored.';
    await _storage.clear();
    notifyListeners();
  }

  void _recordLog(String title, String sourceLabel) {
    final entry = ActionLogEntry(
      id: 'log_${DateTime.now().microsecondsSinceEpoch}',
      title: title,
      sourceLabel: sourceLabel,
      timestamp: DateTime.now(),
    );
    _history = [entry, ..._history]
        .take(SwitchControlConstants.maxHistoryEntries)
        .toList();
    _lastAnnouncement = title;
  }

  static List<AccessibilitySwitch> _defaultSwitches() => [
        AccessibilitySwitch(
          id: 'sw_space',
          name: 'Space Bar Key',
          triggerHint: 'Single press • Wired USB keyboard',
          source: SwitchSourceType.external,
          action: SwitchActionType.selectItem,
          enabled: true,
          triggerCount: 18,
          connectionLabel: 'USB Ready',
          lastTriggered: DateTime.now().subtract(const Duration(minutes: 4)),
        ),
        AccessibilitySwitch(
          id: 'sw_pedal',
          name: 'Bluetooth Foot Pedal',
          triggerHint: 'Tap pedal • Wireless HID switch',
          source: SwitchSourceType.external,
          action: SwitchActionType.moveNext,
          enabled: true,
          triggerCount: 12,
          batteryPercent: 86,
          connectionLabel: 'Connected',
          lastTriggered: DateTime.now().subtract(const Duration(minutes: 9)),
        ),
        AccessibilitySwitch(
          id: 'sw_screen',
          name: 'Full Screen Tap',
          triggerHint: 'Tap anywhere • Touch surface',
          source: SwitchSourceType.screen,
          action: SwitchActionType.selectItem,
          enabled: true,
          triggerCount: 9,
          connectionLabel: 'Active',
          lastTriggered: DateTime.now().subtract(const Duration(minutes: 22)),
        ),
        AccessibilitySwitch(
          id: 'sw_head',
          name: 'Head Turn Right',
          triggerHint: 'Gentle nod • Front camera tracking',
          source: SwitchSourceType.camera,
          action: SwitchActionType.moveNext,
          enabled: false,
          triggerCount: 3,
          connectionLabel: 'Standby',
          lastTriggered: DateTime.now().subtract(const Duration(hours: 3)),
        ),
        AccessibilitySwitch(
          id: 'sw_smile',
          name: 'Smile Gesture',
          triggerHint: 'Hold 0.6s • Expression trigger',
          source: SwitchSourceType.camera,
          action: SwitchActionType.speakScreen,
          enabled: true,
          triggerCount: 7,
          connectionLabel: 'Ready',
          lastTriggered: DateTime.now().subtract(const Duration(minutes: 41)),
        ),
      ];

  static List<ControlProfile> _defaultProfiles() => const [
        ControlProfile(
          id: 'everyday',
          name: 'Everyday Gentle',
          description: 'Balanced pace with spoken labels and soft haptics for daily browsing.',
          iconKey: 'sparkles',
          scanMode: ScanMode.auto,
          scanIntervalSec: 1.4,
          dwellSec: 1.0,
          repeatDelaySec: 0.6,
          speechEnabled: true,
          hapticsEnabled: true,
          soundEnabled: false,
        ),
        ControlProfile(
          id: 'rapid',
          name: 'Quick Power User',
          description: 'Faster auto-scan cadence tailored for experienced single-switch navigation.',
          iconKey: 'zap',
          scanMode: ScanMode.auto,
          scanIntervalSec: 0.8,
          dwellSec: 0.5,
          repeatDelaySec: 0.3,
          speechEnabled: false,
          hapticsEnabled: true,
          soundEnabled: true,
        ),
        ControlProfile(
          id: 'calm',
          name: 'Low-Fatigue Rest',
          description: 'Extra breathing room between highlights to reduce physical and visual strain.',
          iconKey: 'feather',
          scanMode: ScanMode.auto,
          scanIntervalSec: 2.5,
          dwellSec: 1.8,
          repeatDelaySec: 1.0,
          speechEnabled: true,
          hapticsEnabled: true,
          soundEnabled: true,
        ),
        ControlProfile(
          id: 'dwell',
          name: 'Hands-Free Dwell',
          description: 'Keep gaze or pointer steady to activate controls without pressing a switch.',
          iconKey: 'focus',
          scanMode: ScanMode.dwell,
          scanIntervalSec: 1.8,
          dwellSec: 1.2,
          repeatDelaySec: 0.7,
          speechEnabled: true,
          hapticsEnabled: false,
          soundEnabled: true,
        ),
      ];

  static List<ActionLogEntry> _defaultHistory() => [
        ActionLogEntry(
          id: 'log_1',
          title: 'Speak Screen activated',
          sourceLabel: 'Smile Gesture',
          timestamp: DateTime.now().subtract(const Duration(minutes: 4)),
        ),
        ActionLogEntry(
          id: 'log_2',
          title: 'Selected "Read Aloud" tile',
          sourceLabel: 'Space Bar Key',
          timestamp: DateTime.now().subtract(const Duration(minutes: 9)),
        ),
        ActionLogEntry(
          id: 'log_3',
          title: 'Stepped to next control group',
          sourceLabel: 'Bluetooth Foot Pedal',
          timestamp: DateTime.now().subtract(const Duration(minutes: 17)),
        ),
        ActionLogEntry(
          id: 'log_4',
          title: 'Activated "Everyday Gentle" profile',
          sourceLabel: 'Profile',
          timestamp: DateTime.now().subtract(const Duration(minutes: 25)),
        ),
        ActionLogEntry(
          id: 'log_5',
          title: 'High-visibility focus ring enabled',
          sourceLabel: 'Settings',
          timestamp: DateTime.now().subtract(const Duration(minutes: 48)),
        ),
      ];
}
