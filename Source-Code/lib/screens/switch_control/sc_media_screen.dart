import 'dart:async';

import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

import '../../providers/switch_control_controller.dart';
import '../../theme/switch_control_theme.dart';
import '../../widgets/sc_card.dart';
import '../../widgets/sc_section_header.dart';
import '../../widgets/sc_status_pill.dart';

/// Accessible media controller with oversized transport controls and volume steppers.
class ScMediaScreen extends StatefulWidget {
  const ScMediaScreen({
    super.key,
    required this.controller,
    required this.onAnnounce,
  });

  final SwitchControlController controller;
  final ValueChanged<String> onAnnounce;

  @override
  State<ScMediaScreen> createState() => _ScMediaScreenState();
}

class _ScMediaScreenState extends State<ScMediaScreen> {
  static const _tracks = [
    (
      title: 'Calm Evening Focus',
      subtitle: 'Ambient Audio • 18 min',
      durationSec: 180,
      icon: LucideIcons.headphones,
    ),
    (
      title: 'Daily Accessibility Brief',
      subtitle: 'Podcast Episode • 12 min',
      durationSec: 210,
      icon: LucideIcons.music,
    ),
    (
      title: 'Guided Breathing Session',
      subtitle: 'Wellness Track • 10 min',
      durationSec: 150,
      icon: LucideIcons.sparkles,
    ),
    (
      title: 'Classic Short Stories',
      subtitle: 'Audiobook Chapter 2 • 24 min',
      durationSec: 240,
      icon: LucideIcons.bookOpen,
    ),
  ];

  int _trackIndex = 0;
  bool _isPlaying = false;
  bool _muted = false;
  int _elapsedSec = 42;
  double _volume = 0.65;
  Timer? _timer;

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  void _syncTimer() {
    _timer?.cancel();
    _timer = null;
    if (!_isPlaying) return;
    _timer = Timer.periodic(const Duration(seconds: 1), (_) {
      if (!mounted) return;
      final duration = _tracks[_trackIndex].durationSec;
      setState(() {
        if (_elapsedSec + 1 >= duration) {
          _trackIndex = (_trackIndex + 1) % _tracks.length;
          _elapsedSec = 0;
        } else {
          _elapsedSec += 1;
        }
      });
    });
  }

  void _setPlaying(bool play) {
    if (_isPlaying == play) {
      widget.onAnnounce(play ? 'Already playing' : 'Already paused');
      return;
    }
    setState(() => _isPlaying = play);
    _syncTimer();
    final track = _tracks[_trackIndex].title;
    widget.controller.triggerQuickAction(
      _isPlaying ? 'Playing "$track"' : 'Paused "$track"',
      source: 'Media',
    );
    widget.onAnnounce(_isPlaying ? 'Playing $track' : 'Media paused');
  }

  void _togglePlay() => _setPlaying(!_isPlaying);

  void _switchTrack(int nextIndex) {
    setState(() {
      _trackIndex = (nextIndex + _tracks.length) % _tracks.length;
      _elapsedSec = 0;
    });
    final track = _tracks[_trackIndex].title;
    widget.controller.triggerQuickAction(
      'Switched to "$track"',
      source: 'Media',
    );
    widget.onAnnounce('Now selected: $track');
  }

  void _adjustVolume(double delta) {
    setState(() {
      _muted = false;
      _volume = (_volume + delta).clamp(0.0, 1.0);
    });
    final pct = (_volume * 100).round();
    widget.controller.triggerQuickAction(
      delta > 0 ? 'Volume Up ($pct%)' : 'Volume Down ($pct%)',
      source: 'Media',
    );
    widget.onAnnounce('Volume $pct%');
  }

  String _fmt(int seconds) {
    final m = seconds ~/ 60;
    final s = seconds % 60;
    return '$m:${s.toString().padLeft(2, '0')}';
  }

  @override
  Widget build(BuildContext context) {
    final settings = widget.controller.settings;
    final c = context.scColors;
    final textTheme = Theme.of(context).textTheme;
    final track = _tracks[_trackIndex];
    final progress = (_elapsedSec / track.durationSec).clamp(0.0, 1.0);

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
                Semantics(
                  header: true,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Media', style: textTheme.headlineMedium),
                      const SizedBox(height: 4),
                      Text(
                        'Oversized playback & volume controls built for effortless switch access.',
                        style: textTheme.bodyMedium,
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 20),
                ScCard(
                  highContrast: settings.highContrast,
                  padding: EdgeInsets.all(isWide ? 28 : 22),
                  gradient: LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: c.heroGradient,
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Container(
                            width: 60,
                            height: 60,
                            decoration: BoxDecoration(
                              color: Colors.white.withValues(alpha: 0.16),
                              borderRadius: BorderRadius.circular(18),
                              border: Border.all(
                                color: Colors.white.withValues(alpha: 0.22),
                              ),
                            ),
                            child: Icon(
                              track.icon,
                              color: Colors.white,
                              size: 28,
                            ),
                          ),
                          const SizedBox(width: 16),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                ScStatusPill(
                                  label: _isPlaying ? 'PLAYING' : 'PAUSED',
                                  showDot: true,
                                  foreground: _isPlaying
                                      ? const Color(0xFF6EE7B7)
                                      : const Color(0xFFFCD34D),
                                  background:
                                      Colors.white.withValues(alpha: 0.14),
                                ),
                                const SizedBox(height: 8),
                                Text(
                                  track.title,
                                  style: textTheme.headlineSmall?.copyWith(
                                    color: Colors.white,
                                  ),
                                ),
                                Text(
                                  track.subtitle,
                                  style: textTheme.bodyMedium?.copyWith(
                                    color: Colors.white.withValues(alpha: 0.8),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 22),
                      ClipRRect(
                        borderRadius: BorderRadius.circular(999),
                        child: LinearProgressIndicator(
                          value: progress,
                          minHeight: 8,
                          backgroundColor: Colors.white.withValues(alpha: 0.2),
                          color: Colors.white,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            _fmt(_elapsedSec),
                            style: textTheme.bodySmall?.copyWith(
                              color: Colors.white.withValues(alpha: 0.84),
                            ),
                          ),
                          Text(
                            _fmt(track.durationSec),
                            style: textTheme.bodySmall?.copyWith(
                              color: Colors.white.withValues(alpha: 0.84),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 20),
                      Wrap(
                        spacing: 12,
                        runSpacing: 10,
                        alignment: WrapAlignment.center,
                        children: [
                          OutlinedButton.icon(
                            onPressed: () => _switchTrack(_trackIndex - 1),
                            style: OutlinedButton.styleFrom(
                              foregroundColor: Colors.white,
                              side: BorderSide(
                                color: Colors.white.withValues(alpha: 0.35),
                              ),
                              minimumSize: const Size(110, 52),
                            ),
                            icon: const Icon(LucideIcons.skipBack, size: 19),
                            label: const Text('Previous'),
                          ),
                          FilledButton.icon(
                            onPressed: _togglePlay,
                            style: FilledButton.styleFrom(
                              backgroundColor: Colors.white,
                              foregroundColor: const Color(0xFF0F172A),
                              minimumSize: const Size(140, 52),
                            ),
                            icon: Icon(
                              _isPlaying ? LucideIcons.pause : LucideIcons.play,
                              size: 20,
                            ),
                            label: Text(_isPlaying ? 'Pause' : 'Play'),
                          ),
                          OutlinedButton.icon(
                            onPressed: () => _switchTrack(_trackIndex + 1),
                            style: OutlinedButton.styleFrom(
                              foregroundColor: Colors.white,
                              side: BorderSide(
                                color: Colors.white.withValues(alpha: 0.35),
                              ),
                              minimumSize: const Size(110, 52),
                            ),
                            icon: const Icon(LucideIcons.skipForward, size: 19),
                            label: const Text('Next'),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 22),
                ScCard(
                  highContrast: settings.highContrast,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Icon(
                            _muted ? LucideIcons.volumeX : LucideIcons.volume2,
                            color: c.purple,
                            size: 20,
                          ),
                          const SizedBox(width: 10),
                          Text('Volume Control', style: textTheme.titleMedium),
                          const Spacer(),
                          Text(
                            _muted ? 'Muted' : '${(_volume * 100).round()}%',
                            style: textTheme.labelLarge?.copyWith(
                              color: c.purple,
                              fontFeatures: const [
                                FontFeature.tabularFigures(),
                              ],
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 14),
                      Wrap(
                        spacing: 12,
                        runSpacing: 12,
                        children: [
                          SizedBox(
                            width: isWide
                                ? (innerWidth - 24 - 0.5) / 3
                                : (innerWidth - 12 - 0.5) / 2,
                            child: _MediaControlTile(
                              icon: LucideIcons.play,
                              label: 'Play',
                              subtitle: 'Start playback',
                              selected: _isPlaying,
                              highContrast: settings.highContrast,
                              reduceMotion: settings.reduceMotion,
                              onTap: () => _setPlaying(true),
                            ),
                          ),
                          SizedBox(
                            width: isWide
                                ? (innerWidth - 24 - 0.5) / 3
                                : (innerWidth - 12 - 0.5) / 2,
                            child: _MediaControlTile(
                              icon: LucideIcons.pause,
                              label: 'Pause',
                              subtitle: 'Hold playback',
                              selected: !_isPlaying,
                              highContrast: settings.highContrast,
                              reduceMotion: settings.reduceMotion,
                              onTap: () => _setPlaying(false),
                            ),
                          ),
                          SizedBox(
                            width: isWide
                                ? (innerWidth - 24 - 0.5) / 3
                                : (innerWidth - 12 - 0.5) / 2,
                            child: _MediaControlTile(
                              icon: LucideIcons.skipBack,
                              label: 'Previous',
                              subtitle: 'Prior track',
                              highContrast: settings.highContrast,
                              reduceMotion: settings.reduceMotion,
                              onTap: () => _switchTrack(_trackIndex - 1),
                            ),
                          ),
                          SizedBox(
                            width: isWide
                                ? (innerWidth - 24 - 0.5) / 3
                                : (innerWidth - 12 - 0.5) / 2,
                            child: _MediaControlTile(
                              icon: LucideIcons.skipForward,
                              label: 'Next',
                              subtitle: 'Next track',
                              highContrast: settings.highContrast,
                              reduceMotion: settings.reduceMotion,
                              onTap: () => _switchTrack(_trackIndex + 1),
                            ),
                          ),
                          SizedBox(
                            width: isWide
                                ? (innerWidth - 24 - 0.5) / 3
                                : (innerWidth - 12 - 0.5) / 2,
                            child: _MediaControlTile(
                              icon: LucideIcons.volume2,
                              label: 'Volume Up',
                              subtitle: 'Louder (+10%)',
                              highContrast: settings.highContrast,
                              reduceMotion: settings.reduceMotion,
                              onTap: () => _adjustVolume(0.1),
                            ),
                          ),
                          SizedBox(
                            width: isWide
                                ? (innerWidth - 24 - 0.5) / 3
                                : (innerWidth - 12 - 0.5) / 2,
                            child: _MediaControlTile(
                              icon: LucideIcons.minus,
                              label: 'Volume Down',
                              subtitle: 'Quieter (-10%)',
                              highContrast: settings.highContrast,
                              reduceMotion: settings.reduceMotion,
                              onTap: () => _adjustVolume(-0.1),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 16),
                      Row(
                        children: [
                          OutlinedButton(
                            onPressed: () => _adjustVolume(-0.1),
                            style: OutlinedButton.styleFrom(
                              minimumSize: const Size(52, 48),
                              padding: EdgeInsets.zero,
                            ),
                            child: const Icon(LucideIcons.minus, size: 18),
                          ),
                          Expanded(
                            child: Slider(
                              value: _muted ? 0 : _volume,
                              onChanged: (v) => setState(() {
                                _muted = false;
                                _volume = v;
                              }),
                            ),
                          ),
                          OutlinedButton(
                            onPressed: () => _adjustVolume(0.1),
                            style: OutlinedButton.styleFrom(
                              minimumSize: const Size(52, 48),
                              padding: EdgeInsets.zero,
                            ),
                            child: const Icon(LucideIcons.plus, size: 18),
                          ),
                          const SizedBox(width: 8),
                          FilledButton.tonal(
                            onPressed: () {
                              setState(() => _muted = !_muted);
                              widget.onAnnounce(
                                _muted ? 'Audio muted' : 'Audio unmuted',
                              );
                            },
                            style: FilledButton.styleFrom(
                              minimumSize: const Size(52, 48),
                              padding: EdgeInsets.zero,
                            ),
                            child: Icon(
                              _muted
                                  ? LucideIcons.volumeX
                                  : LucideIcons.volume2,
                              size: 18,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 26),
                const ScSectionHeader(
                  title: 'Accessible Library',
                  subtitle: 'Select any audio track or guided session',
                ),
                const SizedBox(height: 12),
                Wrap(
                  spacing: 12,
                  runSpacing: 12,
                  children: [
                    for (var i = 0; i < _tracks.length; i++)
                      SizedBox(
                        width: isWide
                            ? (innerWidth - 12 - 0.5) / 2
                            : double.infinity,
                        child: ScCard(
                          selected: i == _trackIndex,
                          highContrast: settings.highContrast,
                          reduceMotion: settings.reduceMotion,
                          onTap: () => _switchTrack(i),
                          padding: const EdgeInsets.all(16),
                          child: Row(
                            children: [
                              Container(
                                width: 46,
                                height: 46,
                                decoration: BoxDecoration(
                                  color: i == _trackIndex
                                      ? c.purple
                                      : c.purpleSoft,
                                  borderRadius: BorderRadius.circular(14),
                                ),
                                child: Icon(
                                  _tracks[i].icon,
                                  size: 20,
                                  color: i == _trackIndex
                                      ? Colors.white
                                      : c.purple,
                                ),
                              ),
                              const SizedBox(width: 14),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      _tracks[i].title,
                                      style: textTheme.titleMedium,
                                    ),
                                    Text(
                                      _tracks[i].subtitle,
                                      style: textTheme.bodySmall,
                                    ),
                                  ],
                                ),
                              ),
                              if (i == _trackIndex)
                                Icon(
                                  LucideIcons.circleCheck,
                                  color: c.purple,
                                  size: 20,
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

class _MediaControlTile extends StatelessWidget {
  const _MediaControlTile({
    required this.icon,
    required this.label,
    required this.subtitle,
    required this.highContrast,
    required this.reduceMotion,
    required this.onTap,
    this.selected = false,
  });

  final IconData icon;
  final String label;
  final String subtitle;
  final bool highContrast;
  final bool reduceMotion;
  final VoidCallback onTap;
  final bool selected;

  @override
  Widget build(BuildContext context) {
    final c = context.scColors;
    final textTheme = Theme.of(context).textTheme;

    return ScCard(
      selected: selected,
      highContrast: highContrast,
      reduceMotion: reduceMotion,
      padding: const EdgeInsets.all(14),
      onTap: onTap,
      semanticLabel: '$label. $subtitle',
      child: Row(
        children: [
          Container(
            width: 42,
            height: 42,
            decoration: BoxDecoration(
              color: selected ? c.purple : c.purpleSoft,
              borderRadius: BorderRadius.circular(13),
            ),
            child: Icon(
              icon,
              size: 20,
              color: selected ? Colors.white : c.purple,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: textTheme.titleSmall?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
                ),
                Text(
                  subtitle,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: textTheme.bodySmall,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
