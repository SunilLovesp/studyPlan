import 'package:flutter/material.dart';

import '../theme/app_theme.dart';
import '../widgets/dialog_helpers.dart';

class LearningTopic {
  LearningTopic({
    required this.subject,
    required this.name,
    required this.difficulty,
    required this.retention,
    required this.nextReview,
    this.complete = false,
  });
  final String subject;
  final String name;
  int difficulty;
  int retention;
  DateTime nextReview;
  bool complete;
}

class StudyFlashcard {
  StudyFlashcard(this.question, this.answer, {this.mastered = false});
  final String question;
  final String answer;
  bool mastered;
}

class LearningLabPage extends StatefulWidget {
  const LearningLabPage({super.key});
  @override
  State<LearningLabPage> createState() => _LearningLabPageState();
}

class _LearningLabPageState extends State<LearningLabPage> {
  final styles = <String>{'Practice problems'};
  final materials = TextEditingController();
  final topics = <LearningTopic>[];
  final flashcards = <StudyFlashcard>[];
  int selectedCard = 0;
  bool showAnswer = false;

  @override
  void dispose() {
    materials.dispose();
    super.dispose();
  }

  List<LearningTopic> get weakTopics =>
      topics
          .where((topic) => topic.retention < 65 || topic.difficulty >= 4)
          .toList()
        ..sort((a, b) => a.retention.compareTo(b.retention));
  List<LearningTopic> get dueTopics =>
      topics
          .where((topic) => !topic.nextReview.isAfter(DateTime.now()))
          .toList()
        ..sort((a, b) => a.nextReview.compareTo(b.nextReview));

  @override
  Widget build(BuildContext context) => SingleChildScrollView(
    child: Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 1080),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _header(),
            const SizedBox(height: 18),
            LayoutBuilder(
              builder: (context, constraints) {
                if (constraints.maxWidth < 760) {
                  return Column(
                    children: [
                      _recommendationsCard(),
                      const SizedBox(height: 16),
                      _topicCard(),
                      const SizedBox(height: 16),
                      _flashcardsCard(),
                      const SizedBox(height: 16),
                      _syllabusCard(),
                      const SizedBox(height: 16),
                      _styleCard(),
                    ],
                  );
                }
                return Column(
                  children: [
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(flex: 6, child: _recommendationsCard()),
                        const SizedBox(width: 16),
                        Expanded(flex: 4, child: _styleCard()),
                      ],
                    ),
                    const SizedBox(height: 16),
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(flex: 6, child: _topicCard()),
                        const SizedBox(width: 16),
                        Expanded(flex: 4, child: _syllabusCard()),
                      ],
                    ),
                    const SizedBox(height: 16),
                    _flashcardsCard(),
                  ],
                );
              },
            ),
          ],
        ),
      ),
    ),
  );

  Widget _header() => const Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Text(
        'Learning lab',
        style: TextStyle(color: ink, fontSize: 25, fontWeight: FontWeight.w800),
      ),
      SizedBox(height: 5),
      Text(
        'Understand what sticks and choose the right next review.',
        style: TextStyle(color: muted, fontSize: 13),
      ),
    ],
  );

  Widget _styleCard() => _card(
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Learning style preferences',
          style: TextStyle(
            color: ink,
            fontSize: 15,
            fontWeight: FontWeight.w800,
          ),
        ),
        const SizedBox(height: 5),
        const Text(
          'Choose methods that help you learn best.',
          style: TextStyle(color: muted, fontSize: 10),
        ),
        const SizedBox(height: 10),
        Wrap(
          spacing: 7,
          runSpacing: 6,
          children:
              [
                    'Visual',
                    'Read & write',
                    'Audio',
                    'Practice problems',
                    'Group discussion',
                  ]
                  .map(
                    (style) => FilterChip(
                      label: Text(style, style: const TextStyle(fontSize: 10)),
                      selected: styles.contains(style),
                      onSelected: (value) => setState(() {
                        if (value) {
                          styles.add(style);
                        } else {
                          styles.remove(style);
                        }
                      }),
                      selectedColor: const Color(0xFFEAF4EF),
                      checkmarkColor: green,
                    ),
                  )
                  .toList(),
        ),
        const SizedBox(height: 6),
        Text(
          styles.isEmpty
              ? 'Choose a style to personalize suggestions.'
              : 'Recommendations will include ${styles.join(', ').toLowerCase()}.',
          style: const TextStyle(color: muted, fontSize: 9, height: 1.4),
        ),
      ],
    ),
  );

  Widget _recommendationsCard() => _card(
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            const Expanded(
              child: Text(
                'Your next revision',
                style: TextStyle(
                  color: ink,
                  fontSize: 15,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ),
            _badge('${weakTopics.length} need attention'),
          ],
        ),
        const SizedBox(height: 5),
        const Text(
          'Weighted by recall, difficulty, and upcoming study plan.',
          style: TextStyle(color: muted, fontSize: 10),
        ),
        const SizedBox(height: 10),
        if (topics.isEmpty)
          const Text(
            'Add the topics you’re studying to get revision suggestions.',
            style: TextStyle(color: muted, fontSize: 11),
          )
        else if (weakTopics.isEmpty)
          const Text(
            'You’re retaining your topics well. Keep reviewing regularly.',
            style: TextStyle(color: muted, fontSize: 11),
          ),
        ...weakTopics
            .take(3)
            .map(
              (topic) => ListTile(
                dense: true,
                contentPadding: EdgeInsets.zero,
                leading: CircleAvatar(
                  radius: 16,
                  backgroundColor: const Color(0xFFFFF0E8),
                  child: Text(
                    '${topic.retention}%',
                    style: const TextStyle(
                      color: Color(0xFFC86357),
                      fontSize: 9,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ),
                title: Text(
                  topic.name,
                  style: const TextStyle(
                    color: ink,
                    fontSize: 11,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                subtitle: Text(
                  '${topic.subject} · Difficulty ${topic.difficulty}/5',
                  style: const TextStyle(color: muted, fontSize: 9),
                ),
                trailing: TextButton(
                  onPressed: () => _reviewTopic(topic),
                  child: const Text('Review'),
                ),
              ),
            ),
        const Divider(height: 18),
        Row(
          children: [
            const Icon(Icons.repeat, color: green, size: 16),
            const SizedBox(width: 7),
            Expanded(
              child: Text(
                '${dueTopics.length} topics due for spaced review',
                style: const TextStyle(
                  color: ink,
                  fontSize: 10,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          ],
        ),
        ...dueTopics
            .take(3)
            .map(
              (topic) => Padding(
                padding: const EdgeInsets.only(top: 7, left: 23),
                child: Text(
                  '${topic.subject} · ${topic.name}',
                  style: const TextStyle(color: muted, fontSize: 9),
                ),
              ),
            ),
      ],
    ),
  );

  Widget _topicCard() => _card(
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            const Expanded(
              child: Text(
                'Topic retention & difficulty',
                style: TextStyle(
                  color: ink,
                  fontSize: 15,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ),
            TextButton.icon(
              onPressed: _addTopic,
              icon: const Icon(Icons.add, size: 15),
              label: const Text('Add topic'),
            ),
          ],
        ),
        const SizedBox(height: 5),
        const Text(
          'Rate difficulty and log how well you recalled each topic.',
          style: TextStyle(color: muted, fontSize: 10),
        ),
        const SizedBox(height: 9),
        if (topics.isEmpty)
          const Text(
            'No topics yet. Add a topic to start tracking recall.',
            style: TextStyle(color: muted, fontSize: 11),
          ),
        ...topics.map(
          (topic) => Container(
            margin: const EdgeInsets.only(top: 8),
            padding: const EdgeInsets.all(11),
            decoration: BoxDecoration(
              color: const Color(0xFFFAFBF8),
              borderRadius: BorderRadius.circular(11),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            topic.name,
                            style: const TextStyle(
                              color: ink,
                              fontSize: 11,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          Text(
                            topic.subject,
                            style: const TextStyle(color: muted, fontSize: 9),
                          ),
                        ],
                      ),
                    ),
                    Text(
                      '${topic.retention}% recall',
                      style: const TextStyle(
                        color: green,
                        fontSize: 9,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 5),
                Wrap(
                  spacing: 8,
                  runSpacing: 2,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Text(
                          'Difficulty',
                          style: TextStyle(color: muted, fontSize: 9),
                        ),
                        const SizedBox(width: 4),
                        ...List.generate(
                          5,
                          (i) => InkWell(
                            onTap: () =>
                                setState(() => topic.difficulty = i + 1),
                            child: Icon(
                              Icons.star_rounded,
                              size: 16,
                              color: i < topic.difficulty
                                  ? const Color(0xFFD9A843)
                                  : const Color(0xFFDDE2DD),
                            ),
                          ),
                        ),
                      ],
                    ),
                    Text(
                      'Review ${_reviewDate(topic.nextReview)}',
                      style: const TextStyle(color: muted, fontSize: 8),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ],
    ),
  );

  Widget _flashcardsCard() => _card(
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            const Expanded(
              child: Text(
                'Smart flashcards',
                style: TextStyle(
                  color: ink,
                  fontSize: 15,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ),
            _badge('LOCAL GENERATION'),
          ],
        ),
        const SizedBox(height: 5),
        const Text(
          'Paste study material to make recall cards from key terms and sentences.',
          style: TextStyle(color: muted, fontSize: 10),
        ),
        const SizedBox(height: 9),
        TextField(
          controller: materials,
          minLines: 3,
          maxLines: 6,
          decoration: const InputDecoration(
            hintText: 'Paste a paragraph or chapter notes…',
            filled: true,
            fillColor: Color(0xFFFAFBF8),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.all(Radius.circular(12)),
              borderSide: BorderSide.none,
            ),
          ),
        ),
        const SizedBox(height: 8),
        FilledButton.tonalIcon(
          onPressed: _generateFlashcards,
          icon: const Icon(Icons.auto_awesome, size: 15),
          label: const Text('Generate flashcards'),
        ),
        if (flashcards.isNotEmpty) ...[
          const Divider(height: 22),
          InkWell(
            onTap: () => setState(() => showAnswer = !showAnswer),
            child: Container(
              width: double.infinity,
              constraints: const BoxConstraints(minHeight: 110),
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: const Color(0xFFF1F6F2),
                borderRadius: BorderRadius.circular(13),
              ),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    'CARD ${selectedCard + 1} OF ${flashcards.length}',
                    style: const TextStyle(
                      color: green,
                      fontSize: 9,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  const SizedBox(height: 9),
                  Text(
                    showAnswer
                        ? flashcards[selectedCard].answer
                        : flashcards[selectedCard].question,
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      color: ink,
                      fontSize: 13,
                      fontWeight: FontWeight.w700,
                      height: 1.4,
                    ),
                  ),
                  if (!showAnswer)
                    const Padding(
                      padding: EdgeInsets.only(top: 7),
                      child: Text(
                        'Tap to reveal answer',
                        style: TextStyle(color: muted, fontSize: 9),
                      ),
                    ),
                ],
              ),
            ),
          ),
          Row(
            children: [
              TextButton.icon(
                onPressed: () => setState(() {
                  selectedCard =
                      (selectedCard - 1 + flashcards.length) %
                      flashcards.length;
                  showAnswer = false;
                }),
                icon: const Icon(Icons.chevron_left),
                label: const Text('Previous'),
              ),
              const Spacer(),
              TextButton.icon(
                onPressed: () => setState(() {
                  flashcards[selectedCard].mastered =
                      !flashcards[selectedCard].mastered;
                }),
                icon: Icon(
                  flashcards[selectedCard].mastered
                      ? Icons.check_circle
                      : Icons.check_circle_outline,
                ),
                label: Text(
                  flashcards[selectedCard].mastered
                      ? 'Mastered'
                      : 'Mark mastered',
                ),
              ),
              const Spacer(),
              TextButton.icon(
                onPressed: () => setState(() {
                  selectedCard = (selectedCard + 1) % flashcards.length;
                  showAnswer = false;
                }),
                icon: const Icon(Icons.chevron_right),
                label: const Text('Next'),
              ),
            ],
          ),
        ],
      ],
    ),
  );

  Widget _syllabusCard() {
    final subjects = topics.map((topic) => topic.subject).toSet();
    return _card(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Syllabus milestones',
            style: TextStyle(
              color: ink,
              fontSize: 15,
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 5),
          const Text(
            'Track progress through each subject.',
            style: TextStyle(color: muted, fontSize: 10),
          ),
          const SizedBox(height: 10),
          if (topics.isEmpty)
            const Text(
              'Subjects appear here once you add topics.',
              style: TextStyle(color: muted, fontSize: 11),
            ),
          ...subjects.map((subject) {
            final subjectTopics = topics
                .where((topic) => topic.subject == subject)
                .toList();
            final complete = subjectTopics
                .where((topic) => topic.complete)
                .length;
            return Padding(
              padding: const EdgeInsets.only(top: 11),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          subject,
                          style: const TextStyle(
                            color: ink,
                            fontSize: 10,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                      Text(
                        '$complete/${subjectTopics.length} topics',
                        style: const TextStyle(color: muted, fontSize: 9),
                      ),
                    ],
                  ),
                  const SizedBox(height: 5),
                  ClipRRect(
                    borderRadius: BorderRadius.circular(5),
                    child: LinearProgressIndicator(
                      value: subjectTopics.isEmpty
                          ? 0
                          : complete / subjectTopics.length,
                      minHeight: 6,
                      color: green,
                      backgroundColor: const Color(0xFFE8ECE8),
                    ),
                  ),
                ],
              ),
            );
          }),
          const SizedBox(height: 12),
          ...topics.map(
            (topic) => CheckboxListTile(
              dense: true,
              contentPadding: EdgeInsets.zero,
              value: topic.complete,
              activeColor: green,
              title: Text(
                topic.name,
                style: const TextStyle(color: ink, fontSize: 9),
              ),
              onChanged: (value) =>
                  setState(() => topic.complete = value ?? false),
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _addTopic() async {
    final subject = TextEditingController(), name = TextEditingController();
    final result = await showDialog<(String, String)>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Add a topic'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: name,
              decoration: const InputDecoration(labelText: 'Topic'),
            ),
            TextField(
              controller: subject,
              decoration: const InputDecoration(labelText: 'Subject'),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () {
              if (name.text.trim().isEmpty) return;
              Navigator.pop(context, (name.text.trim(), subject.text.trim()));
            },
            child: const Text('Add topic'),
          ),
        ],
      ),
    );
    disposeAfterDialog([subject, name]);
    if (result != null && mounted) {
      setState(
        () => topics.add(
          LearningTopic(
            subject: result.$2.isEmpty ? 'General' : result.$2,
            name: result.$1,
            difficulty: 3,
            retention: 0,
            nextReview: DateTime.now(),
          ),
        ),
      );
    }
  }

  Future<void> _reviewTopic(LearningTopic topic) async {
    var recall = topic.retention.toDouble();
    final result = await showDialog<int>(
      context: context,
      builder: (dialogContext) => StatefulBuilder(
        builder: (context, refresh) => AlertDialog(
          title: Text('Review ${topic.name}'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text(
                'How much could you recall without looking?',
                style: TextStyle(color: muted, fontSize: 11),
              ),
              Slider(
                value: recall,
                min: 0,
                max: 100,
                divisions: 10,
                label: '${recall.round()}%',
                onChanged: (value) => refresh(() => recall = value),
              ),
              Text(
                '${recall.round()}% recalled',
                style: const TextStyle(
                  color: green,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext),
              child: const Text('Cancel'),
            ),
            FilledButton(
              onPressed: () => Navigator.pop(dialogContext, recall.round()),
              child: const Text('Save review'),
            ),
          ],
        ),
      ),
    );
    if (result != null && mounted) {
      setState(() {
        topic.retention = topic.retention == 0
            ? result
            : ((topic.retention + result) / 2).round();
        final interval = result < 60
            ? 1
            : result < 80
            ? 3
            : 7;
        topic.nextReview = DateTime.now().add(Duration(days: interval));
      });
    }
  }

  void _generateFlashcards() {
    final sentences = materials.text
        .trim()
        .split(RegExp(r'(?<=[.!?])\s+'))
        .where((value) => value.trim().length > 20)
        .toList();
    if (sentences.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Paste a few study sentences first.')),
      );
      return;
    }
    setState(() {
      flashcards
        ..clear()
        ..addAll(
          sentences.take(12).map((sentence) {
            final terms = sentence
                .split(RegExp(r'\s+'))
                .map((word) => word.replaceAll(RegExp(r'[^A-Za-z0-9-]'), ''))
                .where((word) => word.length > 6)
                .toList();
            final term = terms.isEmpty ? 'this idea' : terms.first;
            return StudyFlashcard(
              'What does $term mean in this context?',
              sentence,
            );
          }),
        );
      selectedCard = 0;
      showAnswer = false;
    });
  }

  String _reviewDate(DateTime date) {
    final days = DateTime(
      date.year,
      date.month,
      date.day,
    ).difference(DateTime.now()).inDays;
    if (days < 0) return 'overdue';
    if (days == 0) return 'today';
    if (days == 1) return 'tomorrow';
    return 'in $days days';
  }

  Widget _badge(String text) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 5),
    decoration: BoxDecoration(
      color: const Color(0xFFEAF4EF),
      borderRadius: BorderRadius.circular(20),
    ),
    child: Text(
      text,
      style: const TextStyle(
        color: green,
        fontSize: 8,
        fontWeight: FontWeight.w800,
        letterSpacing: .4,
      ),
    ),
  );
  Widget _card({required Widget child}) => Container(
    width: double.infinity,
    padding: const EdgeInsets.all(17),
    decoration: BoxDecoration(
      color: Colors.white,
      borderRadius: BorderRadius.circular(16),
      border: Border.all(color: const Color(0xFFEDEFEB)),
    ),
    child: Material(type: MaterialType.transparency, child: child),
  );
}
