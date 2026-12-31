import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

import '../models/accessibility_models.dart';

IconData switchSourceIcon(SwitchSourceType source) => switch (source) {
      SwitchSourceType.external => LucideIcons.keyboard,
      SwitchSourceType.screen => LucideIcons.smartphone,
      SwitchSourceType.camera => LucideIcons.camera,
    };

IconData switchActionIcon(SwitchActionType action) => switch (action) {
      SwitchActionType.selectItem => LucideIcons.pointer,
      SwitchActionType.moveNext => LucideIcons.arrowRight,
      SwitchActionType.movePrevious => LucideIcons.arrowLeft,
      SwitchActionType.home => LucideIcons.house,
      SwitchActionType.back => LucideIcons.arrowLeft,
      SwitchActionType.speakScreen => LucideIcons.volume2,
      SwitchActionType.scrollDown => LucideIcons.arrowDown,
      SwitchActionType.togglePause => LucideIcons.pause,
    };

IconData profileIconForKey(String key) => switch (key) {
      'sparkles' => LucideIcons.sparkles,
      'zap' => LucideIcons.zap,
      'feather' => LucideIcons.feather,
      'focus' => LucideIcons.focus,
      'shield' => LucideIcons.shield,
      'eye' => LucideIcons.eye,
      'hand' => LucideIcons.hand,
      _ => LucideIcons.sparkles,
    };

IconData scanModeIcon(ScanMode mode) => switch (mode) {
      ScanMode.auto => LucideIcons.scan,
      ScanMode.manual => LucideIcons.hand,
      ScanMode.dwell => LucideIcons.focus,
    };
