import 'dart:async';

import 'package:flutter/material.dart';

import '../widgets/responsive_page_header.dart';

import '../theme/app_theme.dart';
import '../widgets/dialog_helpers.dart';

enum FocusPhase { focus, breakTime }

class FocusTimerController extends ChangeNotifier {
  int focusMinutes = 25;
  int breakMinutes = 5;
  int dailyGoalMinutes = 120;
  int remainingSeconds = 25 * 60;
  int focusedSecondsToday = 0;
  int sessionFocusedSeconds = 0;
  int completedCycles = 0;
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
      notifyListeners();
      return;
    }
    isRunning = true;
    _timer = Timer.periodic(const Duration(seconds: 1), (_) => _tick());
    notifyListeners();
  }

  void reset() {
    _pause();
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
      completedCycles++;
      phase = FocusPhase.focus;
      remainingSeconds = focusMinutes * 60;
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
  late final FocusTimerController controller;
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
            _timerCard(),
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(
                  child: _metric(
                    'Focused today',
                    _format(controller.focusedSecondsToday),
                    Icons.bolt_rounded,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: _metric(
                    'Completed cycles',
                    '${controller.completedCycles}',
                    Icons.loop_rounded,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: _metric(
                    'Daily goal',
                    '${controller.dailyGoalMinutes} min',
                    Icons.flag_outlined,
                  ),
                ),
              ],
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
    action: OutlinedButton.icon(
      onPressed: _openDistractionFree,
      icon: const Icon(Icons.fullscreen, size: 17),
      label: const Text('Distraction-free'),
    ),
  );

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
                    onPressed: controller.toggle,
                    icon: Icon(
                      controller.isRunning
                          ? Icons.pause_rounded
                          : Icons.play_arrow_rounded,
                    ),
                    label: Text(
                      controller.isRunning
                          ? 'Pause'
                          : controller.sessionFocusedSeconds > 0
                          ? 'Resume'
                          : 'Start focus',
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

  void _openDistractionFree() => Navigator.of(context).push(
    MaterialPageRoute<void>(
      builder: (_) => _DistractionFreePage(controller: controller),
    ),
  );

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

class _DistractionFreePage extends StatelessWidget {
  const _DistractionFreePage({required this.controller});
  final FocusTimerController controller;

  @override
  Widget build(BuildContext context) => Scaffold(
    backgroundColor: const Color(0xFF142D26),
    body: SafeArea(
      child: Center(
        child: AnimatedBuilder(
          animation: controller,
          builder: (context, _) => Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Text(
                'STUDYFLOW · FOCUS',
                style: TextStyle(
                  color: Color(0xFFAED8C2),
                  letterSpacing: 2,
                  fontSize: 11,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 50),
              Text(
                controller.phase == FocusPhase.focus ? 'Focus' : 'Take a break',
                style: const TextStyle(color: Colors.white, fontSize: 19),
              ),
              const SizedBox(height: 12),
              Text(
                '${(controller.remainingSeconds ~/ 60).toString().padLeft(2, '0')}:${(controller.remainingSeconds % 60).toString().padLeft(2, '0')}',
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 76,
                  fontWeight: FontWeight.w300,
                  fontFeatures: [FontFeature.tabularFigures()],
                ),
              ),
              const SizedBox(height: 32),
              FilledButton.icon(
                onPressed: controller.toggle,
                icon: Icon(
                  controller.isRunning ? Icons.pause : Icons.play_arrow,
                ),
                label: Text(controller.isRunning ? 'Pause' : 'Resume'),
                style: FilledButton.styleFrom(
                  backgroundColor: const Color(0xFF8BD1AF),
                  foregroundColor: ink,
                ),
              ),
              const SizedBox(height: 14),
              TextButton.icon(
                onPressed: () => Navigator.pop(context),
                icon: const Icon(Icons.fullscreen_exit, color: Colors.white70),
                label: const Text(
                  'Exit focus mode',
                  style: TextStyle(color: Colors.white70),
                ),
              ),
            ],
          ),
        ),
      ),
    ),
  );
}
