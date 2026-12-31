import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../core/switch_control_constants.dart';
import '../models/accessibility_models.dart';

/// Persisted snapshot of SwitchControl settings, switches, profiles, and logs.
class SwitchControlSnapshot {
  const SwitchControlSnapshot({
    required this.settings,
    required this.switches,
    required this.profiles,
    required this.history,
    required this.actionsToday,
  });

  final SwitchControlSettings settings;
  final List<AccessibilitySwitch> switches;
  final List<ControlProfile> profiles;
  final List<ActionLogEntry> history;
  final int actionsToday;

  Map<String, dynamic> toJson() => {
        'settings': settings.toJson(),
        'switches': switches.map((e) => e.toJson()).toList(),
        'profiles': profiles.map((e) => e.toJson()).toList(),
        'history': history.map((e) => e.toJson()).toList(),
        'actionsToday': actionsToday,
      };

  factory SwitchControlSnapshot.fromJson(Map<String, dynamic> json) {
    final rawSwitches = (json['switches'] as List<dynamic>? ?? [])
        .whereType<Map<String, dynamic>>()
        .map(AccessibilitySwitch.fromJson)
        .toList();
    final rawProfiles = (json['profiles'] as List<dynamic>? ?? [])
        .whereType<Map<String, dynamic>>()
        .map(ControlProfile.fromJson)
        .toList();
    final rawHistory = (json['history'] as List<dynamic>? ?? [])
        .whereType<Map<String, dynamic>>()
        .map(ActionLogEntry.fromJson)
        .toList();

    return SwitchControlSnapshot(
      settings: SwitchControlSettings.fromJson(
        (json['settings'] as Map<String, dynamic>?) ?? const {},
      ),
      switches: rawSwitches,
      profiles: rawProfiles,
      history: rawHistory,
      actionsToday: json['actionsToday'] as int? ?? 0,
    );
  }
}

/// Offline-first local storage backed by `shared_preferences`.
class SwitchControlStorage {
  Future<SwitchControlSnapshot?> load() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final raw = prefs.getString(SwitchControlConstants.storageKeyState);
      if (raw == null || raw.isEmpty) return null;
      final decoded = jsonDecode(raw) as Map<String, dynamic>;
      return SwitchControlSnapshot.fromJson(decoded);
    } catch (_) {
      return null;
    }
  }

  Future<void> save(SwitchControlSnapshot snapshot) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(
        SwitchControlConstants.storageKeyState,
        jsonEncode(snapshot.toJson()),
      );
    } catch (_) {
      // Fail gracefully in restricted/test environments without breaking UI.
    }
  }

  Future<void> clear() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.remove(SwitchControlConstants.storageKeyState);
    } catch (_) {
      // No-op if storage is unavailable.
    }
  }
}
