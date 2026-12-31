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
    widget.controller.triggerQuickAction(
      'Selected phrase: "$phrase"',
      source: 'Communication',
    );
    widget.onAnnounce('Added "$phrase" to message');
  }

  void _speak(String message) {
    final trimmed = message.trim();
    if (trimmed.isEmpty) return;
    setState(() => _lastSpoken = trimmed);
    widget.controller.triggerQuickAction(
      'Spoke: "$trimmed"',
      source: 'Communication',
    );
    widget.onAnnounce('Speaking: "$trimmed"');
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
                    ],
                  ),
                ),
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
                        style: textTheme.headlineSmall?.copyWith(
                          color: Colors.white,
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
                    ],
                  ),
                ),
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
                    ],
                  ),
                ),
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
}
