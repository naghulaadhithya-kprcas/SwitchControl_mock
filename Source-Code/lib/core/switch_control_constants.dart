/// Constants and defaults for SwitchControl.
abstract final class SwitchControlConstants {
  static const String appName = 'SwitchControl';
  static const String appTagline = 'Adaptive Switch Accessibility';
  static const String appVersion = '1.0.0';

  // Responsive layout breakpoints.
  static const double tabletBreakpoint = 720;
  static const double desktopBreakpoint = 1100;

  // Timing constraints (seconds).
  static const double minScanIntervalSec = 0.5;
  static const double maxScanIntervalSec = 4.0;
  static const double minDwellSec = 0.3;
  static const double maxDwellSec = 3.0;
  static const double minRepeatDelaySec = 0.2;
  static const double maxRepeatDelaySec = 2.0;

  // SharedPreferences keys.
  static const String storageKeyState = 'switch_control_state_v1';

  // History cap.
  static const int maxHistoryEntries = 30;
}
