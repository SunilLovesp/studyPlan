import 'dart:async';

import 'package:flutter/material.dart';

import '../services/alarm_service.dart';
import '../services/phone_lock_service.dart';
import '../services/sound_settings.dart';
import '../theme/app_theme.dart';
import '../widgets/dialog_helpers.dart';
import '../widgets/responsive_page_header.dart';
import '../widgets/sound_tile.dart';
import 'phone_lock_page.dart';

enum FocusPhase { focus, breakTime }

class FocusTimerController extends ChangeNotifier {
  int focusMinutes = 25;
  int breakMinutes = 5;
  int dailyGoalMinutes = 120;
  int remainingSeconds = 25 * 60;
  int focusedSecondsToday = 0;
  int sessionFocusedSeconds = 0;
  int completedCycles = 0;
  int lockedSessionsCompleted = 0;
  FocusPhase phase = FocusPhase.focus;
  bool isRunning = false;
  Timer? _timer;

  double get progress {
    final total =
        (phase == FocusPhase.focus ? focusMinutes : breakMinutes) * 60;
    return total == 0 ? 0 : 1 - remainingSeconds / total;
  }

  void setPreset(int focus, int pause) {
    _pause();
    _cancelBreakAlert();
    focusMinutes = focus;
    breakMinutes = pause;
    phase = FocusPhase.focus;
    remainingSeconds = focus * 60;
    sessionFocusedSeconds = 0;
    notifyListeners();
  }

  void setCustom({required int focus, required int pause, required int goal}) {
    dailyGoalMinutes = goal;
    setPreset(focus, pause);
  }

  void toggle() {
    if (isRunning) {
      _pause();
      _cancelBreakAlert();
      notifyListeners();
      return;
    }
    isRunning = true;
    _timer = Timer.periodic(const Duration(seconds: 1), (_) => _tick());
    if (phase == FocusPhase.breakTime) _scheduleBreakAlert();
    notifyListeners();
  }

  void pause() {
    if (!isRunning) return;
    _pause();
    _cancelBreakAlert();
    notifyListeners();
  }

  /// Rings the "Break over" tone when the break ends, even if the app is
  /// in the background or the screen is off.
  void _scheduleBreakAlert() {
    AlarmService.instance.schedule(
      id: AlarmService.breakOverId,
      title: 'Break over',
      body: 'Time to get back to focus. Tap Start focus to lock in.',
      when: DateTime.now().add(Duration(seconds: remainingSeconds)),
      slot: SoundSlot.breakOver,
    );
  }

  void _cancelBreakAlert() =>
      AlarmService.instance.cancel(AlarmService.breakOverId);

  /// Starts the break countdown after a locked focus block finishes.
  void startBreak() {
    _pause();
    phase = FocusPhase.breakTime;
    remainingSeconds = breakMinutes * 60;
    sessionFocusedSeconds = 0;
    isRunning = true;
    _timer = Timer.periodic(const Duration(seconds: 1), (_) => _tick());
    _scheduleBreakAlert();
    notifyListeners();
  }

  /// Records focus time earned outside the Pomodoro timer (e.g. phone lock).
  void recordLockedSession({required int seconds, required bool completed}) {
    focusedSecondsToday += seconds;
    if (completed) lockedSessionsCompleted++;
    notifyListeners();
  }

  void reset() {
    _pause();
    _cancelBreakAlert();
    phase = FocusPhase.focus;
    remainingSeconds = focusMinutes * 60;
    sessionFocusedSeconds = 0;
    notifyListeners();
  }

  void _tick() {
    if (phase == FocusPhase.focus) {
      focusedSecondsToday++;
      sessionFocusedSeconds++;
    }
    if (remainingSeconds > 0) {
      remainingSeconds--;
    } else if (phase == FocusPhase.focus) {
      phase = FocusPhase.breakTime;
      remainingSeconds = breakMinutes * 60;
    } else {
      // Break over: wait for the user to start the next (locked) focus block.
      completedCycles++;
      phase = FocusPhase.focus;
      remainingSeconds = focusMinutes * 60;
      _pause();
    }
    notifyListeners();
  }

  void _pause() {
    isRunning = false;
    _timer?.cancel();
    _timer = null;
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }
}

class FocusModePage extends StatefulWidget {
  const FocusModePage({super.key});
  @override
  State<FocusModePage> createState() => _FocusModePageState();
}

class _FocusModePageState extends State<FocusModePage> {
  static const _lockPresets = [15, 30, 45, 60, 90, 120];

  late final FocusTimerController controller;
  final _lockGoal = TextEditingController();
  int _lockMinutes = 30;
  bool _wasBreak = false;

  @override
  void initState() {
    super.initState();
    controller = FocusTimerController();
    controller.addListener(_onTick);
  }

  @override
  void dispose() {
    controller.removeListener(_onTick);
    controller.dispose();
    _lockGoal.dispose();
    super.dispose();
  }

  void _onTick() {
    final isBreak = controller.phase == FocusPhase.breakTime;
    if (isBreak && !_wasBreak && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Focus block complete. Time for a break.'),
        ),
      );
    }
    _wasBreak = isBreak;
    if (mounted) setState(() {});
  }

  @override
  Widget build(BuildContext context) => SingleChildScrollView(
    child: Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 850),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _header(),
            const SizedBox(height: 20),
            _phoneLockCard(),
            const SizedBox(height: 16),
            _timerCard(),
            const SizedBox(height: 16),
            _metrics(),
            const SizedBox(height: 16),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.fromLTRB(16, 14, 16, 6),
              decoration: _cardDecoration(),
              child: const SoundSettingsCard(
                slots: [
                  SoundSlot.focusStart,
                  SoundSlot.focusComplete,
                  SoundSlot.breakOver,
                ],
              ),
            ),
            const SizedBox(height: 16),
            _tipsCard(),
          ],
        ),
      ),
    ),
  );

  Widget _header() => ResponsivePageHeader(
    title: 'Focus mode',
    subtitle: 'One task, one session, one step at a time.',
    action: FilledButton.icon(
      onPressed: _startPhoneLock,
      icon: const Icon(Icons.lock_rounded, size: 17),
      label: const Text('Lock phone'),
      style: FilledButton.styleFrom(backgroundColor: green),
    ),
  );

  Widget _metrics() {
    final tiles = [
      _metric(
        'Focused today',
        _format(controller.focusedSecondsToday),
        Icons.bolt_rounded,
      ),
      _metric(
        'Completed cycles',
        '${controller.completedCycles}',
        Icons.loop_rounded,
      ),
      _metric(
        'Phone locks done',
        '${controller.lockedSessionsCompleted}',
        Icons.lock_outline_rounded,
      ),
      _metric(
        'Daily goal',
        '${controller.dailyGoalMinutes} min',
        Icons.flag_outlined,
      ),
    ];
    Widget row(List<Widget> items) => IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          for (var i = 0; i < items.length; i++) ...[
            if (i > 0) const SizedBox(width: 12),
            Expanded(child: items[i]),
          ],
        ],
      ),
    );
    return LayoutBuilder(
      builder: (context, constraints) => constraints.maxWidth >= 600
          ? row(tiles)
          : Column(
              children: [
                row(tiles.sublist(0, 2)),
                const SizedBox(height: 12),
                row(tiles.sublist(2)),
              ],
            ),
    );
  }

  Widget _timerCard() => Container(
    width: double.infinity,
    padding: const EdgeInsets.all(22),
    decoration: BoxDecoration(
      color: const Color(0xFF1E4037),
      borderRadius: BorderRadius.circular(22),
    ),
    child: Column(
      children: [
        const Text(
          'CHOOSE YOUR RHYTHM',
          style: TextStyle(
            color: Color(0xFFAED8C2),
            fontSize: 10,
            letterSpacing: 1.4,
            fontWeight: FontWeight.w800,
          ),
        ),
        const SizedBox(height: 14),
        Wrap(
          spacing: 9,
          children: [
            _presetButton('25 / 5', 25, 5),
            _presetButton('50 / 10', 50, 10),
            OutlinedButton.icon(
              onPressed: _customSettings,
              icon: const Icon(Icons.tune, size: 15),
              label: const Text('Custom'),
              style: OutlinedButton.styleFrom(
                foregroundColor: Colors.white,
                side: BorderSide(color: Colors.white.withValues(alpha: .3)),
              ),
            ),
          ],
        ),
        const SizedBox(height: 20),
        AnimatedBuilder(
          animation: controller,
          builder: (context, _) => Column(
            children: [
              Container(
                width: 210,
                height: 210,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  border: Border.all(
                    color: Colors.white.withValues(alpha: .13),
                    width: 11,
                  ),
                ),
                child: SizedBox(
                  width: 210,
                  height: 210,
                  child: Stack(
                    alignment: Alignment.center,
                    children: [
                      SizedBox.expand(
                        child: CircularProgressIndicator(
                          value: controller.progress,
                          strokeWidth: 10,
                          strokeCap: StrokeCap.round,
                          backgroundColor: Colors.transparent,
                          color: const Color(0xFF8BD1AF),
                        ),
                      ),
                      Center(
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(
                              controller.phase == FocusPhase.focus
                                  ? 'FOCUS'
                                  : 'BREAK',
                              style: const TextStyle(
                                color: Color(0xFFAED8C2),
                                fontSize: 10,
                                letterSpacing: 2,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                            const SizedBox(height: 7),
                            Text(
                              _formatCountdown(controller.remainingSeconds),
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 41,
                                fontWeight: FontWeight.w700,
                                fontFeatures: [FontFeature.tabularFigures()],
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 18),
              Text(
                controller.phase == FocusPhase.focus
                    ? 'Stay with it. You’re doing great.'
                    : 'Step away and recharge for a moment.',
                style: const TextStyle(color: Color(0xFFD0E1D9), fontSize: 12),
              ),
              const SizedBox(height: 16),
              Wrap(
                alignment: WrapAlignment.center,
                crossAxisAlignment: WrapCrossAlignment.center,
                spacing: 10,
                runSpacing: 6,
                children: [
                  FilledButton.icon(
                    onPressed: controller.phase == FocusPhase.focus
                        ? _startFocusBlock
                        : controller.toggle,
                    icon: Icon(
                      controller.phase == FocusPhase.focus
                          ? Icons.lock_rounded
                          : controller.isRunning
                          ? Icons.pause_rounded
                          : Icons.play_arrow_rounded,
                    ),
                    label: Text(
                      controller.phase == FocusPhase.focus
                          ? 'Start focus'
                          : controller.isRunning
                          ? 'Pause break'
                          : 'Resume break',
                    ),
                    style: FilledButton.styleFrom(
                      backgroundColor: Colors.white,
                      foregroundColor: ink,
                    ),
                  ),

                  IconButton(
                    onPressed: controller.reset,
                    icon: const Icon(Icons.restart_alt, color: Colors.white),
                    tooltip: 'Reset timer',
                  ),
                ],
              ),
            ],
          ),
        ),
      ],
    ),
  );

  Widget _presetButton(
    String label,
    int focus,
    int pause,
  ) => FilledButton.tonal(
    onPressed: () => setState(() => controller.setPreset(focus, pause)),
    style: FilledButton.styleFrom(
      backgroundColor:
          controller.focusMinutes == focus && controller.breakMinutes == pause
          ? const Color(0xFF8BD1AF)
          : Colors.white.withValues(alpha: .12),
      foregroundColor:
          controller.focusMinutes == focus && controller.breakMinutes == pause
          ? ink
          : Colors.white,
    ),
    child: Text(label),
  );

  Widget _metric(String title, String value, IconData icon) => Container(
    padding: const EdgeInsets.all(14),
    decoration: _cardDecoration(),
    child: Row(
      children: [
        Icon(icon, color: green, size: 17),
        const SizedBox(width: 8),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(title, style: const TextStyle(color: muted, fontSize: 9)),
              const SizedBox(height: 3),
              Text(
                value,
                style: const TextStyle(
                  color: ink,
                  fontSize: 14,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ],
          ),
        ),
      ],
    ),
  );

  Widget _phoneLockCard() => Container(
    width: double.infinity,
    padding: const EdgeInsets.all(18),
    decoration: _cardDecoration(),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Row(
          children: [
            Icon(Icons.phonelink_lock_rounded, color: green, size: 19),
            SizedBox(width: 9),
            Expanded(
              child: Text(
                'Lock your phone',
                style: TextStyle(
                  color: ink,
                  fontSize: 14,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 5),
        const Text(
          'Pick a time. Your phone stays locked on the focus screen until it’s up.',
          style: TextStyle(color: muted, fontSize: 11, height: 1.4),
        ),
        const SizedBox(height: 14),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            for (final minutes in _lockPresets)
              ChoiceChip(
                label: Text(_lockLabel(minutes)),
                selected: _lockMinutes == minutes,
                onSelected: (_) => setState(() => _lockMinutes = minutes),
                selectedColor: const Color(0xFF8BD1AF),
              ),
            ChoiceChip(
              avatar: const Icon(Icons.tune, size: 15),
              label: Text(
                _lockPresets.contains(_lockMinutes)
                    ? 'Custom'
                    : _lockLabel(_lockMinutes),
              ),
              selected: !_lockPresets.contains(_lockMinutes),
              onSelected: (_) => _customLockDuration(),
              selectedColor: const Color(0xFF8BD1AF),
            ),
          ],
        ),
        const SizedBox(height: 14),
        TextField(
          controller: _lockGoal,
          textInputAction: TextInputAction.done,
          decoration: const InputDecoration(
            labelText: 'What will you work on? (optional)',
            isDense: true,
            border: OutlineInputBorder(),
          ),
        ),
        const SizedBox(height: 14),
        SizedBox(
          width: double.infinity,
          child: FilledButton.icon(
            onPressed: _startPhoneLock,
            icon: const Icon(Icons.lock_rounded, size: 18),
            label: Text('Lock phone for ${_lockLabel(_lockMinutes)}'),
            style: FilledButton.styleFrom(
              backgroundColor: green,
              padding: const EdgeInsets.symmetric(vertical: 14),
            ),
          ),
        ),
      ],
    ),
  );

  Future<void> _customLockDuration() async {
    final minutes = TextEditingController(text: '$_lockMinutes');
    final picked = await showDialog<int>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Lock duration'),
        content: TextField(
          controller: minutes,
          autofocus: true,
          keyboardType: TextInputType.number,
          decoration: const InputDecoration(labelText: 'Minutes (1–480)'),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () {
              final value = int.tryParse(minutes.text);
              if (value != null && value >= 1 && value <= 480) {
                Navigator.pop(dialogContext, value);
              }
            },
            child: const Text('Set'),
          ),
        ],
      ),
    );
    disposeAfterDialog([minutes]);
    if (picked != null && mounted) setState(() => _lockMinutes = picked);
  }

  /// "Start focus" on the Pomodoro timer: locks the phone for the focus
  /// length, then starts the break countdown when the lock ends.
  Future<void> _startFocusBlock() async {
    final result = await _lockPhone(
      minutes: controller.focusMinutes,
      askFirst: false,
      showSummary: false,
    );
    if (result == null || !mounted) return;
    if (result.completed) {
      controller.startBreak();
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            'Focus block complete! Phone unlocked — enjoy a '
            '${controller.breakMinutes}-minute break.',
          ),
        ),
      );
    } else {
      controller.reset();
    }
  }

  Future<void> _startPhoneLock() async {
    await _lockPhone(minutes: _lockMinutes, goal: _lockGoal.text);
  }

  /// Locks the phone for [minutes] and records the result. Returns null if
  /// the user cancelled before the lock started.
  Future<PhoneLockResult?> _lockPhone({
    required int minutes,
    String goal = '',
    bool askFirst = true,
    bool showSummary = true,
  }) async {
    final confirmed = !askFirst || await _confirmLock(minutes);
    if (!confirmed || !mounted) return null;

    // Needed so the "Focus complete" sound can ring at the end.
    await AlarmService.instance.ensurePermissions();
    if (!mounted) return null;
    final permissionError = await PhoneLockService.prepare();
    if (!mounted) return null;
    if (permissionError != null) {
      final lockAnyway = await showDialog<bool>(
        context: context,
        builder: (dialogContext) => AlertDialog(
          icon: const Icon(Icons.admin_panel_settings_outlined),
          title: const Text('Phone lock needs permission'),
          content: Text(permissionError),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext, false),
              child: const Text('Cancel'),
            ),
            FilledButton(
              onPressed: () => Navigator.pop(dialogContext, true),
              child: const Text('Start lock'),
            ),
          ],
        ),
      );
      if (lockAnyway != true || !mounted) return null;
    }

    controller.pause();
    final startedAt = DateTime.now();
    final result = await showPhoneLock(
      Navigator.of(context, rootNavigator: true),
      startedAt: startedAt,
      endsAt: startedAt.add(Duration(minutes: minutes)),
      goal: goal,
    );
    if (result == null || !mounted) return result;

    controller.recordLockedSession(
      seconds: result.focusedSeconds,
      completed: result.completed,
    );
    if (!showSummary && result.completed) return result;
    final focused = (result.focusedSeconds / 60).floor();
    final leftNote = result.timesLeftApp > 0
        ? ' You left the app ${result.timesLeftApp}×.'
        : '';
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          result.completed
              ? 'Focus complete! $focused min locked in. Phone unlocked.$leftNote'
              : 'Session ended early after $focused min.$leftNote',
        ),
      ),
    );
    return result;
  }

  Future<bool> _confirmLock(int minutes) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        icon: const Icon(Icons.lock_clock_outlined),
        title: Text('Lock phone for ${_lockLabel(minutes)}?'),
        content: const Text(
          'You won’t be able to use other apps until the timer ends. '
          'On Android, accept the “Pin app” prompt to block Home and Recents. '
          'On iPhone, allow Screen Time access so other apps can be blocked. '
          'An emergency exit is available by holding the button for 3 seconds.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            child: const Text('Lock now'),
          ),
        ],
      ),
    );
    return confirmed == true;
  }

  String _lockLabel(int minutes) {
    if (minutes < 60) return '$minutes min';
    final h = minutes ~/ 60, m = minutes % 60;
    return m == 0 ? '$h h' : '$h h $m m';
  }

  Widget _tipsCard() => Container(
    padding: const EdgeInsets.all(16),
    decoration: _cardDecoration(),
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Icon(Icons.lightbulb_outline, color: green, size: 18),
        const SizedBox(width: 10),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Protect your focus',
                style: TextStyle(
                  color: ink,
                  fontSize: 12,
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(height: 4),
              const Text(
                'Choose one clear goal for this session. When the timer ends, take the break before starting again.',
                style: TextStyle(color: muted, fontSize: 10, height: 1.45),
              ),
              const SizedBox(height: 9),
              ClipRRect(
                borderRadius: BorderRadius.circular(5),
                child: LinearProgressIndicator(
                  value:
                      (controller.focusedSecondsToday /
                              (controller.dailyGoalMinutes * 60))
                          .clamp(0, 1),
                  minHeight: 6,
                  backgroundColor: const Color(0xFFE8ECE8),
                  color: green,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                '${(controller.focusedSecondsToday / 60).floor()} of ${controller.dailyGoalMinutes} minutes toward today’s goal',
                style: const TextStyle(color: muted, fontSize: 9),
              ),
            ],
          ),
        ),
      ],
    ),
  );

  Future<void> _customSettings() async {
    final focus = TextEditingController(text: '${controller.focusMinutes}');
    final pause = TextEditingController(text: '${controller.breakMinutes}');
    final goal = TextEditingController(text: '${controller.dailyGoalMinutes}');
    await showDialog<void>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Focus settings'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: focus,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(labelText: 'Focus minutes'),
            ),
            TextField(
              controller: pause,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(labelText: 'Break minutes'),
            ),
            TextField(
              controller: goal,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(
                labelText: 'Daily focus goal (minutes)',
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
            onPressed: () {
              final f = int.tryParse(focus.text),
                  b = int.tryParse(pause.text),
                  g = int.tryParse(goal.text);
              if (f != null &&
                  f > 0 &&
                  b != null &&
                  b > 0 &&
                  g != null &&
                  g > 0) {
                controller.setCustom(focus: f, pause: b, goal: g);
                setState(() {});
                Navigator.pop(dialogContext);
              }
            },
            child: const Text('Save'),
          ),
        ],
      ),
    );
    disposeAfterDialog([focus, pause, goal]);
  }

  String _formatCountdown(int seconds) =>
      '${(seconds ~/ 60).toString().padLeft(2, '0')}:${(seconds % 60).toString().padLeft(2, '0')}';
  String _format(int seconds) =>
      '${(seconds ~/ 3600)}h ${((seconds ~/ 60) % 60).toString().padLeft(2, '0')}m';
  BoxDecoration _cardDecoration() => BoxDecoration(
    color: Colors.white,
    borderRadius: BorderRadius.circular(16),
    border: Border.all(color: const Color(0xFFEDEFEB)),
  );
}
