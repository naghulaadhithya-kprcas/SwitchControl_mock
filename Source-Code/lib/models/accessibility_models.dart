import 'package:material_ui/material_ui.dart';

enum SwitchSourceType { external, screen, camera }

extension SwitchSourceTypeLabel on SwitchSourceType {
  String get label => switch (this) {
        SwitchSourceType.external => 'External',
        SwitchSourceType.screen => 'Screen',
        SwitchSourceType.camera => 'Camera',
      };
}

enum ScanMode { auto, manual, dwell }

extension ScanModeLabel on ScanMode {
  String get label => switch (this) {
        ScanMode.auto => 'Auto-Scan',
        ScanMode.manual => 'Manual Step',
        ScanMode.dwell => 'Dwell Control',
      };

  String get description => switch (this) {
        ScanMode.auto => 'Moves highlight automatically on a steady timer',
        ScanMode.manual => 'Advance with one switch, select with another',
        ScanMode.dwell => 'Hold focus on an item to activate hands-free',
      };
}

enum SwitchActionType {
  selectItem,
  moveNext,
  movePrevious,
  home,
  back,
  speakScreen,
  scrollDown,
  togglePause,
}

extension SwitchActionTypeLabel on SwitchActionType {
  String get label => switch (this) {
        SwitchActionType.selectItem => 'Select Item',
        SwitchActionType.moveNext => 'Move to Next',
        SwitchActionType.movePrevious => 'Move to Previous',
        SwitchActionType.home => 'Go Home',
        SwitchActionType.back => 'Navigate Back',
        SwitchActionType.speakScreen => 'Speak Screen',
        SwitchActionType.scrollDown => 'Scroll Down',
        SwitchActionType.togglePause => 'Pause / Resume Scan',
      };
}

@immutable
class AccessibilitySwitch {
  const AccessibilitySwitch({
    required this.id,
    required this.name,
    required this.triggerHint,
    required this.source,
    required this.action,
    this.enabled = true,
    this.triggerCount = 0,
    this.lastTriggered,
    this.batteryPercent,
    this.connectionLabel = 'Connected',
  });

  final String id;
  final String name;
  final String triggerHint;
  final SwitchSourceType source;
  final SwitchActionType action;
  final bool enabled;
  final int triggerCount;
  final DateTime? lastTriggered;
  final int? batteryPercent;
  final String connectionLabel;

  AccessibilitySwitch copyWith({
    String? id,
    String? name,
    String? triggerHint,
    SwitchSourceType? source,
    SwitchActionType? action,
    bool? enabled,
    int? triggerCount,
    DateTime? lastTriggered,
    int? batteryPercent,
    String? connectionLabel,
  }) {
    return AccessibilitySwitch(
      id: id ?? this.id,
      name: name ?? this.name,
      triggerHint: triggerHint ?? this.triggerHint,
      source: source ?? this.source,
      action: action ?? this.action,
      enabled: enabled ?? this.enabled,
      triggerCount: triggerCount ?? this.triggerCount,
      lastTriggered: lastTriggered ?? this.lastTriggered,
      batteryPercent: batteryPercent ?? this.batteryPercent,
      connectionLabel: connectionLabel ?? this.connectionLabel,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'triggerHint': triggerHint,
        'source': source.name,
        'action': action.name,
        'enabled': enabled,
        'triggerCount': triggerCount,
        'lastTriggered': lastTriggered?.toIso8601String(),
        'batteryPercent': batteryPercent,
        'connectionLabel': connectionLabel,
      };

  factory AccessibilitySwitch.fromJson(Map<String, dynamic> json) {
    return AccessibilitySwitch(
      id: json['id'] as String,
      name: json['name'] as String,
      triggerHint: json['triggerHint'] as String? ?? 'Custom trigger',
      source: SwitchSourceType.values.firstWhere(
        (e) => e.name == json['source'],
        orElse: () => SwitchSourceType.external,
      ),
      action: SwitchActionType.values.firstWhere(
        (e) => e.name == json['action'],
        orElse: () => SwitchActionType.selectItem,
      ),
      enabled: json['enabled'] as bool? ?? true,
      triggerCount: json['triggerCount'] as int? ?? 0,
      lastTriggered: json['lastTriggered'] != null
          ? DateTime.tryParse(json['lastTriggered'] as String)
          : null,
      batteryPercent: json['batteryPercent'] as int?,
      connectionLabel: json['connectionLabel'] as String? ?? 'Connected',
    );
  }
}

@immutable
class ControlProfile {
  const ControlProfile({
    required this.id,
    required this.name,
    required this.description,
    required this.iconKey,
    required this.scanMode,
    required this.scanIntervalSec,
    required this.dwellSec,
    required this.repeatDelaySec,
    required this.speechEnabled,
    required this.hapticsEnabled,
    required this.soundEnabled,
    this.isCustom = false,
  });

  final String id;
  final String name;
  final String description;
  final String iconKey;
  final ScanMode scanMode;
  final double scanIntervalSec;
  final double scanSpeedMultiplier;
  final bool autoRestartScan;
  final double selectionDelaySec;
  final bool showVisualCountdown;
  final double dwellSec;
  final double repeatDelaySec;
  final bool speechEnabled;
  final String? ttsVoice;
  final double ttsPitch;
  final double ttsRate;
  final double ttsVolume;
  final bool hapticsEnabled;
  final bool soundEnabled;
  final bool isCustom;

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'description': description,
        'iconKey': iconKey,
        'scanMode': scanMode.name,
        'scanIntervalSec': scanIntervalSec,
        'scanSpeedMultiplier': scanSpeedMultiplier,
        'autoRestartScan': autoRestartScan,
        'selectionDelaySec': selectionDelaySec,
        'showVisualCountdown': showVisualCountdown,
        'dwellSec': dwellSec,
        'repeatDelaySec': repeatDelaySec,
        'speechEnabled': speechEnabled,
        'ttsVoice': ttsVoice,
        'ttsPitch': ttsPitch,
        'ttsRate': ttsRate,
        'ttsVolume': ttsVolume,
        'hapticsEnabled': hapticsEnabled,
        'soundEnabled': soundEnabled,
        'isCustom': isCustom,
      };

  factory ControlProfile.fromJson(Map<String, dynamic> json) {
    return ControlProfile(
      id: json['id'] as String,
      name: json['name'] as String,
      description: json['description'] as String? ?? '',
      iconKey: json['iconKey'] as String? ?? 'sparkles',
      scanMode: ScanMode.values.firstWhere(
        (e) => e.name == json['scanMode'],
        orElse: () => ScanMode.auto,
      ),
      scanIntervalSec: (json['scanIntervalSec'] as num?)?.toDouble() ?? 1.4,
      scanSpeedMultiplier:
          (json['scanSpeedMultiplier'] as num?)?.toDouble() ?? 1.0,
      autoRestartScan: json['autoRestartScan'] as bool? ?? true,
      selectionDelaySec: (json['selectionDelaySec'] as num?)?.toDouble() ?? 0.2,
      showVisualCountdown: json['showVisualCountdown'] as bool? ?? true,
      dwellSec: (json['dwellSec'] as num?)?.toDouble() ?? 1.0,
      repeatDelaySec: (json['repeatDelaySec'] as num?)?.toDouble() ?? 0.6,
      speechEnabled: json['speechEnabled'] as bool? ?? true,
      ttsVoice: json['ttsVoice'] as String?,
      ttsPitch: (json['ttsPitch'] as num?)?.toDouble() ?? 1.0,
      ttsRate: (json['ttsRate'] as num?)?.toDouble() ?? 1.0,
      ttsVolume: (json['ttsVolume'] as num?)?.toDouble() ?? 1.0,
      hapticsEnabled: json['hapticsEnabled'] as bool? ?? true,
      soundEnabled: json['soundEnabled'] as bool? ?? false,
      isCustom: json['isCustom'] as bool? ?? false,
    );
  }
}

@immutable
class ActionLogEntry {
  const ActionLogEntry({
    required this.id,
    required this.title,
    required this.sourceLabel,
    required this.timestamp,
  });

  final String id;
  final String title;
  final String sourceLabel;
  final DateTime timestamp;

  Map<String, dynamic> toJson() => {
        'id': id,
        'title': title,
        'sourceLabel': sourceLabel,
        'timestamp': timestamp.toIso8601String(),
      };

  factory ActionLogEntry.fromJson(Map<String, dynamic> json) {
    return ActionLogEntry(
      id: json['id'] as String,
      title: json['title'] as String,
      sourceLabel: json['sourceLabel'] as String? ?? 'Switch',
      timestamp: DateTime.tryParse(json['timestamp'] as String? ?? '') ??
          DateTime.now(),
    );
  }
}

@immutable
class SwitchControlSettings {
  const SwitchControlSettings({
    this.masterEnabled = true,
    this.themeMode = ThemeMode.light,
    this.highContrast = false,
    this.reduceMotion = false,
    this.textScale = 1.0,
    this.speechEnabled = true,
    this.ttsVoice,
    this.ttsPitch = 1.0,
    this.ttsRate = 1.0,
    this.ttsVolume = 1.0,
    this.hapticsEnabled = true,
    this.soundEnabled = false,
    this.visualFeedbackEnabled = true,
    this.keyboardNavEnabled = true,
    this.singleSwitchKeyIds = const ['space', 'enter'],
    this.largeFocusBorder = true,
    this.confirmBeforeDisable = true,
    this.scanMode = ScanMode.auto,
    this.scanIntervalSec = 1.4,
    this.scanSpeedMultiplier = 1.0,
    this.autoRestartScan = true,
    this.selectionDelaySec = 0.2,
    this.showVisualCountdown = true,
    this.dwellSec = 1.0,
    this.repeatDelaySec = 0.6,
    this.loopCount = 3,
    this.activeProfileId = 'everyday',
  });

  final bool masterEnabled;
  final ThemeMode themeMode;
  final bool highContrast;
  final bool reduceMotion;
  final double textScale;
  final bool speechEnabled;
  final String? ttsVoice;
  final double ttsPitch;
  final double ttsRate;
  final double ttsVolume;
  final bool hapticsEnabled;
  final bool soundEnabled;
  final bool visualFeedbackEnabled;
  final bool keyboardNavEnabled;
  final List<String> singleSwitchKeyIds;
  final bool largeFocusBorder;
  final bool confirmBeforeDisable;
  final ScanMode scanMode;
  final double scanIntervalSec;
  final double scanSpeedMultiplier;
  final bool autoRestartScan;
  final double selectionDelaySec;
  final bool showVisualCountdown;
  final double dwellSec;
  final double repeatDelaySec;
  final int loopCount;
  final String activeProfileId;

  bool get largeTextEnabled => textScale >= 1.15;

  SwitchControlSettings copyWith({
    bool? masterEnabled,
    ThemeMode? themeMode,
    bool? highContrast,
    bool? reduceMotion,
    double? textScale,
    bool? speechEnabled,
    String? ttsVoice,
    double? ttsPitch,
    double? ttsRate,
    double? ttsVolume,
    bool? hapticsEnabled,
    bool? soundEnabled,
    bool? visualFeedbackEnabled,
    bool? keyboardNavEnabled,
    List<String>? singleSwitchKeyIds,
    bool? largeFocusBorder,
    bool? confirmBeforeDisable,
    ScanMode? scanMode,
    double? scanIntervalSec,
    double? scanSpeedMultiplier,
    bool? autoRestartScan,
    double? selectionDelaySec,
    bool? showVisualCountdown,
    double? dwellSec,
    double? repeatDelaySec,
    int? loopCount,
    String? activeProfileId,
  }) {
    return SwitchControlSettings(
      masterEnabled: masterEnabled ?? this.masterEnabled,
      themeMode: themeMode ?? this.themeMode,
      highContrast: highContrast ?? this.highContrast,
      reduceMotion: reduceMotion ?? this.reduceMotion,
      textScale: textScale ?? this.textScale,
      speechEnabled: speechEnabled ?? this.speechEnabled,
      ttsVoice: ttsVoice ?? this.ttsVoice,
      ttsPitch: ttsPitch ?? this.ttsPitch,
      ttsRate: ttsRate ?? this.ttsRate,
      ttsVolume: ttsVolume ?? this.ttsVolume,
      hapticsEnabled: hapticsEnabled ?? this.hapticsEnabled,
      soundEnabled: soundEnabled ?? this.soundEnabled,
      visualFeedbackEnabled:
          visualFeedbackEnabled ?? this.visualFeedbackEnabled,
      keyboardNavEnabled: keyboardNavEnabled ?? this.keyboardNavEnabled,
      singleSwitchKeyIds: singleSwitchKeyIds ?? this.singleSwitchKeyIds,
      largeFocusBorder: largeFocusBorder ?? this.largeFocusBorder,
      confirmBeforeDisable: confirmBeforeDisable ?? this.confirmBeforeDisable,
      scanMode: scanMode ?? this.scanMode,
      scanIntervalSec: scanIntervalSec ?? this.scanIntervalSec,
      scanSpeedMultiplier: scanSpeedMultiplier ?? this.scanSpeedMultiplier,
      autoRestartScan: autoRestartScan ?? this.autoRestartScan,
      selectionDelaySec: selectionDelaySec ?? this.selectionDelaySec,
      showVisualCountdown: showVisualCountdown ?? this.showVisualCountdown,
      dwellSec: dwellSec ?? this.dwellSec,
      repeatDelaySec: repeatDelaySec ?? this.repeatDelaySec,
      loopCount: loopCount ?? this.loopCount,
      activeProfileId: activeProfileId ?? this.activeProfileId,
    );
  }

  Map<String, dynamic> toJson() => {
        'masterEnabled': masterEnabled,
        'themeMode': themeMode.name,
        'highContrast': highContrast,
        'reduceMotion': reduceMotion,
        'textScale': textScale,
        'speechEnabled': speechEnabled,
        'ttsVoice': ttsVoice,
        'ttsPitch': ttsPitch,
        'ttsRate': ttsRate,
        'ttsVolume': ttsVolume,
        'hapticsEnabled': hapticsEnabled,
        'soundEnabled': soundEnabled,
        'visualFeedbackEnabled': visualFeedbackEnabled,
        'keyboardNavEnabled': keyboardNavEnabled,
        'singleSwitchKeyIds': singleSwitchKeyIds,
        'largeFocusBorder': largeFocusBorder,
        'confirmBeforeDisable': confirmBeforeDisable,
        'scanMode': scanMode.name,
        'scanIntervalSec': scanIntervalSec,
        'scanSpeedMultiplier': scanSpeedMultiplier,
        'autoRestartScan': autoRestartScan,
        'selectionDelaySec': selectionDelaySec,
        'showVisualCountdown': showVisualCountdown,
        'dwellSec': dwellSec,
        'repeatDelaySec': repeatDelaySec,
        'loopCount': loopCount,
        'activeProfileId': activeProfileId,
      };

  factory SwitchControlSettings.fromJson(Map<String, dynamic> json) {
    return SwitchControlSettings(
      masterEnabled: json['masterEnabled'] as bool? ?? true,
      themeMode: ThemeMode.values.firstWhere(
        (e) => e.name == json['themeMode'],
        orElse: () => ThemeMode.light,
      ),
      highContrast: json['highContrast'] as bool? ?? false,
      reduceMotion: json['reduceMotion'] as bool? ?? false,
      textScale: (json['textScale'] as num?)?.toDouble() ?? 1.0,
      speechEnabled: json['speechEnabled'] as bool? ?? true,
      ttsVoice: json['ttsVoice'] as String?,
      ttsPitch: (json['ttsPitch'] as num?)?.toDouble() ?? 1.0,
      ttsRate: (json['ttsRate'] as num?)?.toDouble() ?? 1.0,
      ttsVolume: (json['ttsVolume'] as num?)?.toDouble() ?? 1.0,
      hapticsEnabled: json['hapticsEnabled'] as bool? ?? true,
      soundEnabled: json['soundEnabled'] as bool? ?? false,
      visualFeedbackEnabled: json['visualFeedbackEnabled'] as bool? ?? true,
      keyboardNavEnabled: json['keyboardNavEnabled'] as bool? ?? true,
      singleSwitchKeyIds: (json['singleSwitchKeyIds'] as List<dynamic>?)
              ?.whereType<String>()
              .toList() ??
          const ['space', 'enter'],
      largeFocusBorder: json['largeFocusBorder'] as bool? ?? true,
      confirmBeforeDisable: json['confirmBeforeDisable'] as bool? ?? true,
      scanMode: ScanMode.values.firstWhere(
        (e) => e.name == json['scanMode'],
        orElse: () => ScanMode.auto,
      ),
      scanIntervalSec: (json['scanIntervalSec'] as num?)?.toDouble() ?? 1.4,
      scanSpeedMultiplier:
          (json['scanSpeedMultiplier'] as num?)?.toDouble() ?? 1.0,
      autoRestartScan: json['autoRestartScan'] as bool? ?? true,
      selectionDelaySec: (json['selectionDelaySec'] as num?)?.toDouble() ?? 0.2,
      showVisualCountdown: json['showVisualCountdown'] as bool? ?? true,
      dwellSec: (json['dwellSec'] as num?)?.toDouble() ?? 1.0,
      repeatDelaySec: (json['repeatDelaySec'] as num?)?.toDouble() ?? 0.6,
      loopCount: json['loopCount'] as int? ?? 3,
      activeProfileId: json['activeProfileId'] as String? ?? 'everyday',
    );
  }
}
