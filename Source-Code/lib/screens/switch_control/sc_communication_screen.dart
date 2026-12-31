import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

import '../../providers/switch_control_controller.dart';
import '../../theme/switch_control_theme.dart';
import '../../widgets/sc_card.dart';
import '../../widgets/sc_section_header.dart';
import '../../widgets/sc_status_pill.dart';

/// Accessible AAC Communication screen with quick phrases, composer, and contacts.
class ScCommunicationScreen extends StatefulWidget {
  const ScCommunicationScreen({
    super.key,
    required this.controller,
    required this.onAnnounce,
  });

  final SwitchControlController controller;
  final ValueChanged<String> onAnnounce;

  @override
  State<ScCommunicationScreen> createState() => _ScCommunicationScreenState();
}

class _ScCommunicationScreenState extends State<ScCommunicationScreen> {
  final TextEditingController _composer = TextEditingController();
  final List<String> _selectedPhrases = [];
  String _category = 'All';
  String? _lastSpoken;

  static const _phrases = [
    (text: 'Hello', category: 'Everyday', icon: LucideIcons.hand),
    (text: 'Yes', category: 'Everyday', icon: LucideIcons.circleCheck),
    (text: 'No', category: 'Everyday', icon: LucideIcons.x),
    (text: 'Help', category: 'Urgent', icon: LucideIcons.bell),
    (text: 'Thank you', category: 'Everyday', icon: LucideIcons.sparkles),
    (text: 'I need assistance', category: 'Urgent', icon: LucideIcons.shield),
    (text: 'I need water', category: 'Needs', icon: LucideIcons.coffee),
    (text: 'Please wait a moment', category: 'Needs', icon: LucideIcons.clock),
  ];

  static const _contacts = [
    (name: 'Maya Chen', relation: 'Primary Caregiver', status: 'Available'),
    (name: 'Dr. Arun Rao', relation: 'Care Coordinator', status: 'On Call'),
    (name: 'Family Group', relation: 'Quick Alert Circle', status: '3 Ready'),
  ];

  @override
  void dispose() {
    _composer.dispose();
    super.dispose();
  }

  void _selectPhrase(String phrase) {
    setState(() {
      _selectedPhrases.add(phrase);
      _lastSpoken = phrase;
    });
    widget.controller.speakText(phrase);
    widget.controller.triggerQuickAction(
      'Selected phrase: "$phrase"',
      source: 'Communication',
    );
    widget.onAnnounce('Speaking "$phrase"');
  }

  void _speak(String message) {
    final trimmed = message.trim();
    if (trimmed.isEmpty) return;
    setState(() => _lastSpoken = trimmed);
    widget.controller.speakText(trimmed);
    widget.controller.triggerQuickAction(
      'Spoke: "$trimmed"',
      source: 'Communication',
    );
    widget.onAnnounce('Speaking: "$trimmed"');
  }

  void _repeatLast() {
    final text = _selectedPhrases.isNotEmpty
        ? _selectedPhrases.join(', ')
        : (_lastSpoken ?? '');
    if (text.isEmpty) {
      widget.onAnnounce('Select a phrase first to repeat');
      return;
    }
    _speak(text);
  }

  void _stopSpeech() {
    widget.controller.stopSpeech();
    widget.onAnnounce('Speech stopped');
  }

  List<String> _wordSuggestions() {
    final text = _selectedPhrases.isNotEmpty
        ? _selectedPhrases.last.toLowerCase()
        : _composer.text.trim().toLowerCase();
    if (text.contains('hello')) {
      return const ['everyone', 'friend', 'good morning', 'how are you?'];
    }
    if (text.contains('need') || text.contains('help') || text.contains('assistance')) {
      return const ['water', 'now', 'please', 'rest', 'medicine'];
    }
    if (text.contains('thank')) {
      return const ['so much', 'for helping', 'very much', 'you'];
    }
    return const ['please', 'thank you', 'right now', 'okay', 'wait'];
  }

  Widget _buildWordSuggestions(BuildContext context) {
    final c = context.scColors;
    final textTheme = Theme.of(context).textTheme;
    final suggestions = _wordSuggestions();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Word Suggestions',
          style: textTheme.titleSmall?.copyWith(color: c.textSecondary),
        ),
        const SizedBox(height: 8),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            for (final word in suggestions)
              ActionChip(
                avatar: Icon(LucideIcons.plus, size: 15, color: c.purple),
                label: Text(
                  word,
                  style: textTheme.labelLarge?.copyWith(color: c.textPrimary),
                ),
                onPressed: () => _selectPhrase(word),
              ),
          ],
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final settings = widget.controller.settings;
    final c = context.scColors;
    final textTheme = Theme.of(context).textTheme;
    final categories = ['All', 'Everyday', 'Needs', 'Urgent'];
    final visiblePhrases = _category == 'All'
        ? _phrases
        : _phrases.where((p) => p.category == _category).toList();

    return Align(
      alignment: Alignment.topCenter,
      child: ConstrainedBox(
        constraints:
            const BoxConstraints(maxWidth: SwitchControlTheme.maxContentWidth),
        child: LayoutBuilder(
          builder: (context, constraints) {
            final isWide = constraints.maxWidth >= 860;
            final cols = isWide ? 4 : 2;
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
                      Text('Communication', style: textTheme.headlineMedium),
                      const SizedBox(height: 4),
                      Text(
                        'Tap any large phrase card to speak aloud or alert a contact.',
                        style: textTheme.bodyMedium,
                      ),
                      const SizedBox(height: 12),
                      Wrap(
                        spacing: 10,
                        runSpacing: 10,
                        children: [
                          OutlinedButton.icon(
                            onPressed: _repeatLast,
                            style: OutlinedButton.styleFrom(
                              foregroundColor: Colors.white,
                              side: BorderSide(
                                color: Colors.white.withValues(alpha: 0.4),
                              ),
                            ),
                            icon: const Icon(LucideIcons.rotateCcw, size: 17),
                            label: const Text('Repeat'),
                          ),
                          OutlinedButton.icon(
                            onPressed: _stopSpeech,
                            style: OutlinedButton.styleFrom(
                              foregroundColor: Colors.white,
                              side: BorderSide(
                                color: Colors.white.withValues(alpha: 0.4),
                              ),
                            ),
                            icon: const Icon(LucideIcons.volumeX, size: 17),
                            label: const Text('Stop'),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 16),
                _buildWordSuggestions(context),
                const SizedBox(height: 20),
                _buildSpeechControlsCard(context),
                const SizedBox(height: 20),
                ScCard(
                  highContrast: settings.highContrast,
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
                          ScStatusPill(
                            icon: LucideIcons.volume2,
                            label: _selectedPhrases.isEmpty
                                ? 'MESSAGE AREA'
                                : 'MESSAGE (${_selectedPhrases.length})',
                            foreground: Colors.white,
                            background: Colors.white.withValues(alpha: 0.16),
                            borderColor: Colors.white.withValues(alpha: 0.2),
                          ),
                          const Spacer(),
                          if (_selectedPhrases.isNotEmpty) ...[
                            TextButton.icon(
                              onPressed: () => setState(
                                () => _selectedPhrases.removeLast(),
                              ),
                              style: TextButton.styleFrom(
                                foregroundColor: Colors.white,
                              ),
                              icon: const Icon(LucideIcons.arrowLeft, size: 16),
                              label: const Text('Undo'),
                            ),
                            TextButton.icon(
                              onPressed: () => setState(() {
                                _selectedPhrases.clear();
                                _lastSpoken = null;
                              }),
                              style: TextButton.styleFrom(
                                foregroundColor: Colors.white,
                              ),
                              icon: const Icon(LucideIcons.trash2, size: 16),
                              label: const Text('Clear'),
                            ),
                          ],
                        ],
                      ),
                      const SizedBox(height: 14),
                      Text(
                        _selectedPhrases.isNotEmpty
                            ? _selectedPhrases.join(' • ')
                            : (_lastSpoken ??
                                'Select a phrase below to build your message.'),
                        style: textTheme.headlineMedium?.copyWith(
                          color: Colors.white,
                          fontSize: 24,
                          height: 1.3,
                        ),
                      ),
                      const SizedBox(height: 16),
                      Row(
                        children: [
                          Expanded(
                            child: TextField(
                              controller: _composer,
                              style: const TextStyle(color: Color(0xFF0F172A)),
                              decoration: InputDecoration(
                                hintText: 'Type a custom message to speak...',
                                hintStyle: const TextStyle(
                                  color: Color(0xFF64748B),
                                ),
                                fillColor: Colors.white,
                                filled: true,
                                border: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(14),
                                  borderSide: BorderSide.none,
                                ),
                              ),
                              onSubmitted: (value) {
                                _speak(value);
                                _composer.clear();
                              },
                            ),
                          ),
                          const SizedBox(width: 10),
                          FilledButton.icon(
                            onPressed: () {
                              _speak(_composer.text);
                              _composer.clear();
                            },
                            style: FilledButton.styleFrom(
                              backgroundColor: Colors.white,
                              foregroundColor: const Color(0xFF0F172A),
                              minimumSize: const Size(52, 54),
                            ),
                            icon: const Icon(LucideIcons.send, size: 18),
                            label: const Text('Speak'),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      Wrap(
                        spacing: 10,
                        runSpacing: 10,
                        children: [
                          OutlinedButton.icon(
                            onPressed: _repeatLast,
                            style: OutlinedButton.styleFrom(
                              foregroundColor: Colors.white,
                              side: BorderSide(
                                color: Colors.white.withValues(alpha: 0.4),
                              ),
                            ),
                            icon: const Icon(LucideIcons.rotateCcw, size: 17),
                            label: const Text('Repeat'),
                          ),
                          OutlinedButton.icon(
                            onPressed: _stopSpeech,
                            style: OutlinedButton.styleFrom(
                              foregroundColor: Colors.white,
                              side: BorderSide(
                                color: Colors.white.withValues(alpha: 0.4),
                              ),
                            ),
                            icon: const Icon(LucideIcons.volumeX, size: 17),
                            label: const Text('Stop'),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 16),
                _buildWordSuggestions(context),
                const SizedBox(height: 20),
                _buildSpeechControlsCard(context),
                const SizedBox(height: 24),
                SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Row(
                    children: [
                      for (final cat in categories) ...[
                        ChoiceChip(
                          label: Text(cat),
                          selected: _category == cat,
                          onSelected: (_) => setState(() => _category = cat),
                        ),
                        const SizedBox(width: 8),
                      ],
                      const SizedBox(height: 12),
                      Wrap(
                        spacing: 10,
                        runSpacing: 10,
                        children: [
                          OutlinedButton.icon(
                            onPressed: _repeatLast,
                            style: OutlinedButton.styleFrom(
                              foregroundColor: Colors.white,
                              side: BorderSide(
                                color: Colors.white.withValues(alpha: 0.4),
                              ),
                            ),
                            icon: const Icon(LucideIcons.rotateCcw, size: 17),
                            label: const Text('Repeat'),
                          ),
                          OutlinedButton.icon(
                            onPressed: _stopSpeech,
                            style: OutlinedButton.styleFrom(
                              foregroundColor: Colors.white,
                              side: BorderSide(
                                color: Colors.white.withValues(alpha: 0.4),
                              ),
                            ),
                            icon: const Icon(LucideIcons.volumeX, size: 17),
                            label: const Text('Stop'),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 16),
                _buildWordSuggestions(context),
                const SizedBox(height: 20),
                _buildSpeechControlsCard(context),
                const SizedBox(height: 16),
                Wrap(
                  spacing: 12,
                  runSpacing: 12,
                  children: [
                    for (final phrase in visiblePhrases)
                      SizedBox(
                        width: (innerWidth - 12 * (cols - 1) - 0.5) / cols,
                        child: ScCard(
                          highContrast: settings.highContrast,
                          reduceMotion: settings.reduceMotion,
                          selected: _lastSpoken == phrase.text,
                          padding: const EdgeInsets.all(16),
                          onTap: () => _selectPhrase(phrase.text),
                          semanticLabel: 'Speak phrase: ${phrase.text}',
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Container(
                                width: 42,
                                height: 42,
                                decoration: BoxDecoration(
                                  color: phrase.category == 'Urgent'
                                      ? c.errorSoft
                                      : c.purpleSoft,
                                  borderRadius: BorderRadius.circular(13),
                                ),
                                child: Icon(
                                  phrase.icon,
                                  size: 20,
                                  color: phrase.category == 'Urgent'
                                      ? c.error
                                      : c.purple,
                                ),
                              ),
                              const SizedBox(height: 12),
                              Text(
                                phrase.text,
                                style: textTheme.titleMedium?.copyWith(
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                              const SizedBox(height: 2),
                              Text(
                                phrase.category,
                                style: textTheme.bodySmall,
                              ),
                            ],
                          ),
                        ),
                      ),
                  ],
                ),
                const SizedBox(height: 28),
                const ScSectionHeader(
                  title: 'Quick Contacts',
                  subtitle: 'One-tap call or alert notification shortcuts',
                ),
                const SizedBox(height: 12),
                Wrap(
                  spacing: 12,
                  runSpacing: 12,
                  children: [
                    for (final contact in _contacts)
                      SizedBox(
                        width: isWide
                            ? (innerWidth - 24 - 0.5) / 3
                            : double.infinity,
                        child: ScCard(
                          highContrast: settings.highContrast,
                          padding: const EdgeInsets.all(16),
                          child: Row(
                            children: [
                              Container(
                                width: 44,
                                height: 44,
                                decoration: BoxDecoration(
                                  color: c.purpleSoft,
                                  borderRadius: BorderRadius.circular(14),
                                ),
                                child: Icon(
                                  LucideIcons.phone,
                                  size: 19,
                                  color: c.purple,
                                ),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      contact.name,
                                      style: textTheme.titleSmall?.copyWith(
                                        fontWeight: FontWeight.w700,
                                      ),
                                    ),
                                    Text(
                                      '${contact.relation} • ${contact.status}',
                                      style: textTheme.bodySmall,
                                    ),
                                  ],
                                ),
                              ),
                              OutlinedButton(
                                onPressed: () {
                                  widget.controller.triggerQuickAction(
                                    'Called ${contact.name}',
                                    source: 'Communication',
                                  );
                                  widget.onAnnounce(
                                    'Calling ${contact.name} (demo)',
                                  );
                                },
                                style: OutlinedButton.styleFrom(
                                  minimumSize: const Size(64, 44),
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 14,
                                  ),
                                ),
                                child: const Text('Call'),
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

  Widget _buildSpeechControlsCard(BuildContext context) {
    final controller = widget.controller;
    final settings = controller.settings;
    final c = context.scColors;
    final textTheme = Theme.of(context).textTheme;
    final voices = controller.availableVoices;
    final selectedVoice = voices.contains(settings.ttsVoice)
        ? settings.ttsVoice!
        : voices.first;

    return ScCard(
      highContrast: settings.highContrast,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(LucideIcons.volume2, color: c.purple, size: 20),
              const SizedBox(width: 10),
              Expanded(
                child: Text('Speech Controls', style: textTheme.titleLarge),
              ),
              ScStatusPill(
                label: settings.speechEnabled ? 'TTS On' : 'Muted',
                foreground:
                    settings.speechEnabled ? c.success : c.textSecondary,
                background: settings.speechEnabled
                    ? c.successSoft
                    : c.surfaceSubtle,
              ),
            ],
          ),
          const SizedBox(height: 14),
          DropdownButtonFormField<String>(
            initialValue: selectedVoice,
            decoration: const InputDecoration(
              labelText: 'Voice',
              prefixIcon: Icon(LucideIcons.sparkles, size: 18),
            ),
            items: [
              for (final v in voices)
                DropdownMenuItem(
                  value: v,
                  child: Text(v, overflow: TextOverflow.ellipsis),
                ),
            ],
            onChanged: (value) {
              if (value != null) {
                controller.updateSettings((s) => s.copyWith(ttsVoice: value));
              }
            },
          ),
          const SizedBox(height: 14),
          _TtsSliderRow(
            label: 'Pitch',
            valueLabel: '${settings.ttsPitch.toStringAsFixed(1)}×',
            value: settings.ttsPitch,
            min: 0.5,
            max: 2.0,
            onChanged: (v) => controller.updateSettings(
              (s) => s.copyWith(ttsPitch: double.parse(v.toStringAsFixed(1))),
            ),
          ),
          _TtsSliderRow(
            label: 'Rate',
            valueLabel: '${settings.ttsRate.toStringAsFixed(1)}×',
            value: settings.ttsRate,
            min: 0.5,
            max: 2.0,
            onChanged: (v) => controller.updateSettings(
              (s) => s.copyWith(ttsRate: double.parse(v.toStringAsFixed(1))),
            ),
          ),
          _TtsSliderRow(
            label: 'Volume',
            valueLabel: '${(settings.ttsVolume * 100).round()}%',
            value: settings.ttsVolume,
            min: 0.0,
            max: 1.0,
            onChanged: (v) => controller.updateSettings(
              (s) => s.copyWith(ttsVolume: double.parse(v.toStringAsFixed(2))),
            ),
          ),
        ],
      ),
    );
  }
}

class _TtsSliderRow extends StatelessWidget {
  const _TtsSliderRow({
    required this.label,
    required this.valueLabel,
    required this.value,
    required this.min,
    required this.max,
    required this.onChanged,
  });

  final String label;
  final String valueLabel;
  final double value;
  final double min;
  final double max;
  final ValueChanged<double> onChanged;

  List<String> _wordSuggestions() {
    final text = _selectedPhrases.isNotEmpty
        ? _selectedPhrases.last.toLowerCase()
        : _composer.text.trim().toLowerCase();
    if (text.contains('hello')) {
      return const ['everyone', 'friend', 'good morning', 'how are you?'];
    }
    if (text.contains('need') || text.contains('help') || text.contains('assistance')) {
      return const ['water', 'now', 'please', 'rest', 'medicine'];
    }
    if (text.contains('thank')) {
      return const ['so much', 'for helping', 'very much', 'you'];
    }
    return const ['please', 'thank you', 'right now', 'okay', 'wait'];
  }

  Widget _buildWordSuggestions(BuildContext context) {
    final c = context.scColors;
    final textTheme = Theme.of(context).textTheme;
    final suggestions = _wordSuggestions();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Word Suggestions',
          style: textTheme.titleSmall?.copyWith(color: c.textSecondary),
        ),
        const SizedBox(height: 8),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            for (final word in suggestions)
              ActionChip(
                avatar: Icon(LucideIcons.plus, size: 15, color: c.purple),
                label: Text(
                  word,
                  style: textTheme.labelLarge?.copyWith(color: c.textPrimary),
                ),
                onPressed: () => _selectPhrase(word),
              ),
          ],
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final c = context.scColors;
    final textTheme = Theme.of(context).textTheme;
    return Row(
      children: [
        SizedBox(
          width: 62,
          child: Text(label, style: textTheme.titleSmall),
        ),
        Expanded(
          child: Slider(
            value: value.clamp(min, max),
            min: min,
            max: max,
            onChanged: onChanged,
          ),
        ),
        SizedBox(
          width: 48,
          child: Text(
            valueLabel,
            textAlign: TextAlign.end,
            style: textTheme.labelLarge?.copyWith(
              color: c.purple,
              fontFeatures: const [FontFeature.tabularFigures()],
            ),
          ),
        ),
      ],
    );
  }
}
