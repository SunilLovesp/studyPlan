import 'package:flutter/material.dart';

import '../theme/app_theme.dart';
import '../widgets/dialog_helpers.dart';

class StudentExpense {
  StudentExpense(this.title, this.category, this.amount, this.date);
  final String title;
  final String category;
  final double amount;
  final DateTime date;
}

class CampusEvent {
  CampusEvent(this.title, this.kind, this.date, this.location);
  final String title;
  final String kind;
  final DateTime date;
  final String location;
}

class ReadingItem {
  ReadingItem(this.title, this.read, this.total);
  final String title;
  int read;
  final int total;
}

class LifeHubPage extends StatefulWidget {
  const LifeHubPage({super.key});
  @override
  State<LifeHubPage> createState() => _LifeHubPageState();
}

class _LifeHubPageState extends State<LifeHubPage> {
  int section = 0;
  int classesHeld = 0, classesAttended = 0, requiredAttendance = 75;
  double monthlyBudget = 0;
  double? sleepHours;
  int mood = 0, stress = 0;
  int educationalMinutes = 0, distractingMinutes = 0;
  final expenses = <StudentExpense>[];
  final routines = <String, bool>{};
  final events = <CampusEvent>[];
  final reading = <ReadingItem>[];
  final moodEntries = <String>[];

  @override
  void dispose() {
    super.dispose();
  }

  int get allowedMisses =>
      ((classesAttended / (requiredAttendance / 100)) - classesHeld)
          .floor()
          .clamp(0, 9999);
  double get attendancePercent =>
      classesHeld == 0 ? 0 : classesAttended * 100 / classesHeld;
  double get monthSpend => expenses
      .where(
        (expense) =>
            expense.date.month == DateTime.now().month &&
            expense.date.year == DateTime.now().year,
      )
      .fold(0, (sum, expense) => sum + expense.amount);

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      _header(),
      const SizedBox(height: 16),
      SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: SegmentedButton<int>(
          segments: const [
            ButtonSegment(
              value: 0,
              label: Text('Attendance'),
              icon: Icon(Icons.account_balance_wallet_outlined),
            ),
            ButtonSegment(
              value: 1,
              label: Text('Wellbeing'),
              icon: Icon(Icons.spa_outlined),
            ),
            ButtonSegment(
              value: 2,
              label: Text('Campus'),
              icon: Icon(Icons.local_activity_outlined),
            ),
          ],
          selected: {section},
          onSelectionChanged: (value) => setState(() => section = value.first),
          showSelectedIcon: false,
        ),
      ),
      const SizedBox(height: 14),
      Expanded(
        child: SingleChildScrollView(
          child: LayoutBuilder(
            builder: (context, constraints) {
              if (constraints.maxWidth < 760) {
                return Column(children: _withSpacing(_sectionCards()));
              }
              final cards = _sectionCards();
              return Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: Column(
                      children: _withSpacing(
                        cards
                            .asMap()
                            .entries
                            .where((entry) => entry.key.isEven)
                            .map((entry) => entry.value)
                            .toList(),
                      ),
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Column(
                      children: _withSpacing(
                        cards
                            .asMap()
                            .entries
                            .where((entry) => entry.key.isOdd)
                            .map((entry) => entry.value)
                            .toList(),
                      ),
                    ),
                  ),
                ],
              );
            },
          ),
        ),
      ),
    ],
  );

  Widget _header() => const Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Text(
        'Student life hub',
        style: TextStyle(color: ink, fontSize: 25, fontWeight: FontWeight.w800),
      ),
      SizedBox(height: 5),
      Text(
        'Keep everyday student life balanced and in view.',
        style: TextStyle(color: muted, fontSize: 13),
      ),
    ],
  );

  List<Widget> _sectionCards() => switch (section) {
    0 => [_attendanceCard(), _expenseCard()],
    1 => [_sleepCard(), _moodCard(), _routineCard()],
    _ => [_eventsCard(), _readingCard(), _screenTimeCard()],
  };

  List<Widget> _withSpacing(List<Widget> children) => [
    for (var index = 0; index < children.length; index++) ...[
      if (index > 0) const SizedBox(height: 14),
      children[index],
    ],
  ];

  Widget _attendanceCard() => _card(
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Attendance calculator',
          style: TextStyle(
            color: ink,
            fontSize: 15,
            fontWeight: FontWeight.w800,
          ),
        ),
        const SizedBox(height: 4),
        const Text(
          'Check your attendance buffer against the required percentage.',
          style: TextStyle(color: muted, fontSize: 10),
        ),
        const SizedBox(height: 14),
        Row(
          children: [
            Expanded(
              child: _counter(
                'Classes held',
                classesHeld,
                (value) => setState(() {
                  classesHeld = (classesHeld + value).clamp(0, 10000);
                  classesAttended = classesAttended.clamp(0, classesHeld);
                }),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: _counter(
                'Attended',
                classesAttended,
                (value) => setState(
                  () => classesAttended = (classesAttended + value).clamp(
                    0,
                    classesHeld,
                  ),
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 10),
        Row(
          children: [
            const Expanded(
              child: Text(
                'Required attendance',
                style: TextStyle(
                  color: ink,
                  fontSize: 10,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
            DropdownButton<int>(
              value: requiredAttendance,
              items: const [65, 70, 75, 80, 85, 90]
                  .map((v) => DropdownMenuItem(value: v, child: Text('$v%')))
                  .toList(),
              onChanged: (value) => setState(
                () => requiredAttendance = value ?? requiredAttendance,
              ),
            ),
          ],
        ),
        const SizedBox(height: 8),
        Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: const Color(0xFFEAF4EF),
            borderRadius: BorderRadius.circular(12),
          ),
          child: Row(
            children: [
              const Icon(Icons.event_available_outlined, color: green),
              const SizedBox(width: 9),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      classesHeld == 0
                          ? 'No classes logged yet'
                          : '${attendancePercent.toStringAsFixed(1)}% current attendance',
                      style: const TextStyle(
                        color: ink,
                        fontWeight: FontWeight.w800,
                        fontSize: 12,
                      ),
                    ),
                    Text(
                      classesHeld == 0
                          ? 'Add classes held and attended to see your buffer.'
                          : allowedMisses == 0
                          ? 'No more classes can be missed at this rate.'
                          : 'You can miss up to $allowedMisses more class${allowedMisses == 1 ? '' : 'es'} and stay at $requiredAttendance%.',
                      style: const TextStyle(color: muted, fontSize: 10),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ],
    ),
  );

  Widget _counter(String label, int value, ValueChanged<int> onChange) => Row(
    children: [
      Expanded(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(label, style: const TextStyle(color: muted, fontSize: 9)),
            Text(
              '$value',
              style: const TextStyle(
                color: ink,
                fontSize: 16,
                fontWeight: FontWeight.w800,
              ),
            ),
          ],
        ),
      ),
      IconButton(
        onPressed: () => onChange(-1),
        icon: const Icon(Icons.remove_circle_outline, size: 18, color: muted),
      ),
      IconButton(
        onPressed: () => onChange(1),
        icon: const Icon(Icons.add_circle_outline, size: 18, color: green),
      ),
    ],
  );

  Widget _expenseCard() => _card(
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            const Expanded(
              child: Text(
                'Personal expenses',
                style: TextStyle(
                  color: ink,
                  fontSize: 15,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ),
            TextButton.icon(
              onPressed: _addExpense,
              icon: const Icon(Icons.add, size: 15),
              label: const Text('Add'),
            ),
          ],
        ),
        Row(
          children: [
            Expanded(
              child: Text(
                '₹${monthSpend.toStringAsFixed(0)} spent this month',
                style: const TextStyle(color: muted, fontSize: 10),
              ),
            ),
            Text(
              monthlyBudget <= 0
                  ? 'Set a budget'
                  : 'Budget ₹${monthlyBudget.toStringAsFixed(0)}',
              style: const TextStyle(
                color: ink,
                fontSize: 10,
                fontWeight: FontWeight.w700,
              ),
            ),
            IconButton(
              onPressed: _editBudget,
              icon: const Icon(Icons.edit_outlined, size: 15, color: muted),
            ),
          ],
        ),
        ClipRRect(
          borderRadius: BorderRadius.circular(5),
          child: LinearProgressIndicator(
            value: monthlyBudget <= 0
                ? 0
                : (monthSpend / monthlyBudget).clamp(0.0, 1.0),
            minHeight: 6,
            color: monthlyBudget > 0 && monthSpend > monthlyBudget
                ? Colors.redAccent
                : green,
            backgroundColor: const Color(0xFFE8ECE8),
          ),
        ),
        const SizedBox(height: 7),
        if (expenses.isEmpty)
          const Padding(
            padding: EdgeInsets.only(top: 4),
            child: Text(
              'No expenses yet. Tap Add to log one.',
              style: TextStyle(color: muted, fontSize: 10),
            ),
          ),
        ...expenses
            .take(5)
            .map(
              (expense) => ListTile(
                dense: true,
                contentPadding: EdgeInsets.zero,
                leading: const Icon(
                  Icons.receipt_long_outlined,
                  color: green,
                  size: 17,
                ),
                title: Text(
                  expense.title,
                  style: const TextStyle(
                    color: ink,
                    fontSize: 10,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                subtitle: Text(
                  '${expense.category} · ${expense.date.day}/${expense.date.month}',
                  style: const TextStyle(color: muted, fontSize: 9),
                ),
                trailing: Text(
                  '₹${expense.amount.toStringAsFixed(0)}',
                  style: const TextStyle(
                    color: ink,
                    fontSize: 10,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ),
      ],
    ),
  );

  Widget _sleepCard() => _card(
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Sleep schedule',
          style: TextStyle(
            color: ink,
            fontSize: 15,
            fontWeight: FontWeight.w800,
          ),
        ),
        const SizedBox(height: 4),
        const Text(
          'Log last night and aim for a consistent 7–9 hour range.',
          style: TextStyle(color: muted, fontSize: 10),
        ),
        const SizedBox(height: 11),
        Row(
          children: [
            const Icon(Icons.bedtime_outlined, color: Color(0xFF7772B5)),
            const SizedBox(width: 8),
            Text(
              sleepHours == null
                  ? 'No sleep logged yet'
                  : '${sleepHours!.toStringAsFixed(1)} hours last night',
              style: const TextStyle(
                color: ink,
                fontSize: 13,
                fontWeight: FontWeight.w800,
              ),
            ),
            const Spacer(),
            TextButton(onPressed: _logSleep, child: const Text('Log sleep')),
          ],
        ),
        Text(
          sleepHours == null
              ? 'Log how long you slept to track your routine.'
              : sleepHours! < 7
              ? 'Try a steady bedtime to move toward 7–9 hours.'
              : sleepHours! > 9
              ? 'You’re above the typical 7–9 hour recommendation.'
              : 'You’re within the suggested range. Keep a consistent bedtime.',
          style: const TextStyle(color: muted, fontSize: 10),
        ),
      ],
    ),
  );

  Widget _moodCard() => _card(
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Mood & stress journal',
          style: TextStyle(
            color: ink,
            fontSize: 15,
            fontWeight: FontWeight.w800,
          ),
        ),
        const SizedBox(height: 7),
        Row(
          children: [
            const Expanded(
              child: Text(
                'Mood today',
                style: TextStyle(color: muted, fontSize: 10),
              ),
            ),
            ...List.generate(
              5,
              (i) => IconButton(
                visualDensity: VisualDensity.compact,
                onPressed: () => setState(() => mood = i + 1),
                icon: Icon(
                  Icons.sentiment_satisfied_alt,
                  color: mood == i + 1 ? green : const Color(0xFFDDE2DD),
                  size: 20,
                ),
              ),
            ),
          ],
        ),
        Row(
          children: [
            const Expanded(
              child: Text(
                'Stress level',
                style: TextStyle(color: muted, fontSize: 10),
              ),
            ),
            ...List.generate(
              5,
              (i) => IconButton(
                visualDensity: VisualDensity.compact,
                onPressed: () => setState(() => stress = i + 1),
                icon: Icon(
                  Icons.circle,
                  color: stress == i + 1
                      ? const Color(0xFFD98A61)
                      : const Color(0xFFDDE2DD),
                  size: 14,
                ),
              ),
            ),
          ],
        ),
        Align(
          alignment: Alignment.centerLeft,
          child: TextButton.icon(
            onPressed: _journalEntry,
            icon: const Icon(Icons.edit_note, size: 16),
            label: const Text('Add reflection'),
          ),
        ),
        ...moodEntries
            .take(2)
            .map(
              (entry) => Padding(
                padding: const EdgeInsets.only(top: 5),
                child: Text(
                  entry,
                  style: const TextStyle(color: muted, fontSize: 9),
                ),
              ),
            ),
      ],
    ),
  );

  Widget _routineCard() => _card(
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            const Expanded(
              child: Text(
                'Daily routine',
                style: TextStyle(
                  color: ink,
                  fontSize: 15,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ),
            TextButton.icon(
              onPressed: _addRoutine,
              icon: const Icon(Icons.add, size: 14),
              label: const Text('Add'),
            ),
          ],
        ),
        if (routines.isEmpty)
          const Text(
            'No routine steps yet. Add the habits you want to keep.',
            style: TextStyle(color: muted, fontSize: 10),
          ),
        ...routines.entries.map(
          (entry) => CheckboxListTile(
            dense: true,
            contentPadding: EdgeInsets.zero,
            value: entry.value,
            activeColor: green,
            title: Text(
              entry.key,
              style: TextStyle(
                color: entry.value ? muted : ink,
                fontSize: 10,
                decoration: entry.value ? TextDecoration.lineThrough : null,
              ),
            ),
            onChanged: (value) =>
                setState(() => routines[entry.key] = value ?? false),
          ),
        ),
      ],
    ),
  );

  Widget _eventsCard() => _card(
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            const Expanded(
              child: Text(
                'Campus events',
                style: TextStyle(
                  color: ink,
                  fontSize: 15,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ),
            TextButton.icon(
              onPressed: _addEvent,
              icon: const Icon(Icons.add, size: 14),
              label: const Text('Add'),
            ),
          ],
        ),
        if (events.isEmpty)
          const Text(
            'No events yet. Add workshops, seminars, or club meetups.',
            style: TextStyle(color: muted, fontSize: 10),
          ),
        ...events.map(
          (event) => ListTile(
            dense: true,
            contentPadding: EdgeInsets.zero,
            leading: const Icon(
              Icons.event_note_outlined,
              color: green,
              size: 17,
            ),
            title: Text(
              event.title,
              style: const TextStyle(
                color: ink,
                fontSize: 10,
                fontWeight: FontWeight.w700,
              ),
            ),
            subtitle: Text(
              '${event.kind} · ${event.location}',
              style: const TextStyle(color: muted, fontSize: 9),
            ),
            trailing: Text(
              '${event.date.day}/${event.date.month}',
              style: const TextStyle(
                color: green,
                fontSize: 9,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        ),
      ],
    ),
  );

  Widget _readingCard() => _card(
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            const Expanded(
              child: Text(
                'Reading tracker',
                style: TextStyle(
                  color: ink,
                  fontSize: 15,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ),
            TextButton.icon(
              onPressed: _addBook,
              icon: const Icon(Icons.add, size: 14),
              label: const Text('Book'),
            ),
          ],
        ),
        if (reading.isEmpty)
          const Text(
            'No books yet. Add one to track your reading.',
            style: TextStyle(color: muted, fontSize: 10),
          ),
        ...reading.map(
          (book) => Padding(
            padding: const EdgeInsets.only(top: 9),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        book.title,
                        style: const TextStyle(
                          color: ink,
                          fontSize: 10,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                    Text(
                      '${book.read}/${book.total} pages',
                      style: const TextStyle(color: muted, fontSize: 9),
                    ),
                    IconButton(
                      visualDensity: VisualDensity.compact,
                      onPressed: () => setState(
                        () => book.read = (book.read + 10).clamp(0, book.total),
                      ),
                      icon: const Icon(
                        Icons.add_circle_outline,
                        size: 17,
                        color: green,
                      ),
                    ),
                  ],
                ),
                ClipRRect(
                  borderRadius: BorderRadius.circular(5),
                  child: LinearProgressIndicator(
                    value: book.total <= 0 ? 0 : book.read / book.total,
                    minHeight: 5,
                    color: green,
                    backgroundColor: const Color(0xFFE8ECE8),
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    ),
  );

  Widget _screenTimeCard() => _card(
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Screen-time insights',
          style: TextStyle(
            color: ink,
            fontSize: 15,
            fontWeight: FontWeight.w800,
          ),
        ),
        const SizedBox(height: 4),
        const Text(
          'Manually log educational and distracting app time.',
          style: TextStyle(color: muted, fontSize: 10),
        ),
        const SizedBox(height: 9),
        _counter(
          'Educational apps (min)',
          educationalMinutes,
          (value) => setState(
            () => educationalMinutes = (educationalMinutes + value).clamp(
              0,
              100000,
            ),
          ),
        ),
        _counter(
          'Distracting apps (min)',
          distractingMinutes,
          (value) => setState(
            () => distractingMinutes = (distractingMinutes + value).clamp(
              0,
              100000,
            ),
          ),
        ),
        const SizedBox(height: 6),
        Text(
          educationalMinutes == 0 && distractingMinutes == 0
              ? 'Log your app time to see how it balances out.'
              : educationalMinutes >= distractingMinutes
              ? 'More of your tracked screen time supports learning.'
              : 'Consider a short focus block to rebalance today.',
          style: const TextStyle(color: muted, fontSize: 10),
        ),
      ],
    ),
  );

  Future<void> _addExpense() async {
    final title = TextEditingController();
    final amount = TextEditingController();
    final category = TextEditingController();
    await showDialog<void>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Add expense'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: title,
              decoration: const InputDecoration(labelText: 'Expense'),
            ),
            TextField(
              controller: amount,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(labelText: 'Amount (₹)'),
            ),
            TextField(
              controller: category,
              decoration: const InputDecoration(labelText: 'Category'),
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
              final value = double.tryParse(amount.text);
              if (title.text.trim().isEmpty || value == null) return;
              setState(
                () => expenses.insert(
                  0,
                  StudentExpense(
                    title.text.trim(),
                    category.text.trim().isEmpty
                        ? 'Other'
                        : category.text.trim(),
                    value,
                    DateTime.now(),
                  ),
                ),
              );
              Navigator.pop(context);
            },
            child: const Text('Save'),
          ),
        ],
      ),
    );
    disposeAfterDialog([title, amount, category]);
  }

  Future<void> _editBudget() async {
    final value = TextEditingController(
      text: monthlyBudget > 0 ? monthlyBudget.toStringAsFixed(0) : '',
    );
    final result = await showDialog<double>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Monthly budget'),
        content: TextField(
          controller: value,
          keyboardType: TextInputType.number,
          decoration: const InputDecoration(labelText: 'Budget (₹)'),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () =>
                Navigator.pop(context, double.tryParse(value.text)),
            child: const Text('Save'),
          ),
        ],
      ),
    );
    disposeAfterDialog([value]);
    if (result != null && result > 0 && mounted) {
      setState(() => monthlyBudget = result);
    }
  }

  Future<void> _logSleep() async {
    final value = TextEditingController(text: sleepHours?.toString() ?? '');
    final result = await showDialog<double>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Log sleep'),
        content: TextField(
          controller: value,
          keyboardType: const TextInputType.numberWithOptions(decimal: true),
          decoration: const InputDecoration(labelText: 'Hours slept'),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () =>
                Navigator.pop(context, double.tryParse(value.text)),
            child: const Text('Save'),
          ),
        ],
      ),
    );
    disposeAfterDialog([value]);
    if (result != null && result > 0 && result < 24 && mounted) {
      setState(() => sleepHours = result);
    }
  }

  Future<void> _journalEntry() async {
    final note = TextEditingController();
    final result = await showDialog<String>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Daily reflection'),
        content: TextField(
          controller: note,
          minLines: 3,
          maxLines: 5,
          decoration: const InputDecoration(hintText: 'What’s on your mind?'),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, note.text.trim()),
            child: const Text('Save entry'),
          ),
        ],
      ),
    );
    disposeAfterDialog([note]);
    if (result != null && result.isNotEmpty && mounted) {
      setState(
        () => moodEntries.insert(
          0,
          [
            if (mood > 0) 'Mood $mood/5',
            if (stress > 0) 'Stress $stress/5',
            result,
          ].join(' · '),
        ),
      );
    }
  }

  Future<void> _addRoutine() async {
    final item = TextEditingController();
    final result = await showDialog<String>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Add routine step'),
        content: TextField(
          controller: item,
          decoration: const InputDecoration(labelText: 'Routine activity'),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, item.text.trim()),
            child: const Text('Add'),
          ),
        ],
      ),
    );
    disposeAfterDialog([item]);
    if (result != null && result.isNotEmpty && mounted) {
      setState(() => routines[result] = false);
    }
  }

  Future<void> _addEvent() async {
    final title = TextEditingController(), location = TextEditingController();
    var kind = 'Workshop';
    var date = DateTime.now().add(const Duration(days: 7));
    final event = await showDialog<CampusEvent>(
      context: context,
      builder: (dialogContext) => StatefulBuilder(
        builder: (context, refresh) => AlertDialog(
          title: const Text('Add campus event'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: title,
                decoration: const InputDecoration(labelText: 'Event name'),
              ),
              TextField(
                controller: location,
                decoration: const InputDecoration(labelText: 'Location'),
              ),
              DropdownButtonFormField<String>(
                isExpanded: true,
                initialValue: kind,
                items:
                    const ['Workshop', 'Competition', 'Seminar', 'Club event']
                        .map((v) => DropdownMenuItem(value: v, child: Text(v)))
                        .toList(),
                onChanged: (value) => refresh(() => kind = value ?? kind),
              ),
              OutlinedButton.icon(
                onPressed: () async {
                  final value = await showDatePicker(
                    context: context,
                    initialDate: date,
                    firstDate: DateTime.now(),
                    lastDate: DateTime.now().add(const Duration(days: 365)),
                  );
                  if (value != null) refresh(() => date = value);
                },
                icon: const Icon(Icons.calendar_month),
                label: Text('${date.day}/${date.month}/${date.year}'),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext),
              child: const Text('Cancel'),
            ),
            FilledButton(
              onPressed: () {
                if (title.text.trim().isEmpty) return;
                Navigator.pop(
                  dialogContext,
                  CampusEvent(
                    title.text.trim(),
                    kind,
                    date,
                    location.text.trim().isEmpty
                        ? 'Campus'
                        : location.text.trim(),
                  ),
                );
              },
              child: const Text('Add event'),
            ),
          ],
        ),
      ),
    );
    disposeAfterDialog([title, location]);
    if (event != null && mounted) setState(() => events.add(event));
  }

  Future<void> _addBook() async {
    final title = TextEditingController(), total = TextEditingController();
    final result = await showDialog<(String, int)>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Add a book'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: title,
              decoration: const InputDecoration(labelText: 'Book title'),
            ),
            TextField(
              controller: total,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(
                labelText: 'Total pages or chapters',
              ),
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
              final count = int.tryParse(total.text);
              if (title.text.trim().isEmpty || count == null || count <= 0) {
                return;
              }
              Navigator.pop(context, (title.text.trim(), count));
            },
            child: const Text('Add book'),
          ),
        ],
      ),
    );
    disposeAfterDialog([title, total]);
    if (result != null && mounted) {
      setState(() => reading.add(ReadingItem(result.$1, 0, result.$2)));
    }
  }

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
