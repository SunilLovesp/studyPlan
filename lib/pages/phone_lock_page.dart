import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../services/alarm_service.dart';
import '../services/phone_lock_service.dart';
import '../services/sound_settings.dart';
import '../theme/app_theme.dart';

/// Outcome of a locked focus session, returned when [PhoneLockPage] closes.
class PhoneLockResult {
  const PhoneLockResult({
    required this.completed,
    required this.focusedSeconds,
    required this.timesLeftApp,
  });

  final bool completed;
  final int focusedSeconds;
  final int timesLeftApp;
}

/// Opens the full-screen lock until [endsAt] and resolves when it ends.
Future<PhoneLockResult?> showPhoneLock(
  NavigatorState navigator, {
  required DateTime startedAt,
  required DateTime endsAt,
  String goal = '',
  bool isNewSession = true,
}) => navigator.push<PhoneLockResult>(
  PageRouteBuilder<PhoneLockResult>(
    opaque: true,
    fullscreenDialog: true,
    pageBuilder: (_, _, _) => PhoneLockPage(
      startedAt: startedAt,
      endsAt: endsAt,
      goal: goal,
      isNewSession: isNewSession,
    ),
    transitionsBuilder: (_, animation, _, child) =>
        FadeTransition(opacity: animation, child: child),
  ),
);

/// Full-screen focus lock. The user cannot navigate away until the selected
/// time is up, except through a deliberate hold-to-unlock emergency exit.
class PhoneLockPage extends StatefulWidget {
  const PhoneLockPage({
    required this.startedAt,
    required this.endsAt,
    this.goal = '',
    this.isNewSession = true,
    super.key,
  });

  /// False when re-opening a session after an app restart (no start beep).
  final bool isNewSession;

  final DateTime startedAt;
  final DateTime endsAt;
  final String goal;

  int get totalSeconds => endsAt.difference(startedAt).inSeconds;

  @override
  State<PhoneLockPage> createState() => _PhoneLockPageState();
}

class _PhoneLockPageState extends State<PhoneLockPage>
    with WidgetsBindingObserver, SingleTickerProviderStateMixin {
  static const _holdToUnlock = Duration(seconds: 3);

  late final AnimationController _hold;
  Timer? _ticker;
  int _remainingSeconds = 0;
  int _timesLeftApp = 0;
  bool _wentToBackground = false;
  bool _osLocked = false;
  String? _lockError;
  DateTime? _lastPinRequest;
  bool _finished = false;
  int _tickCount = 0;

  @override
  void initState() {
    super.initState();
    _remainingSeconds = _secondsLeft();
    _hold = AnimationController(vsync: this, duration: _holdToUnlock)
      ..addStatusListener((status) {
        if (status == AnimationStatus.completed) _confirmEmergencyExit();
      });
    WidgetsBinding.instance.addObserver(this);
    SystemChrome.setEnabledSystemUIMode(SystemUiMode.immersiveSticky);
    _engageOsLock();
    _scheduleFinishedAlert();
    if (widget.isNewSession) {
      TonePicker.play(SoundSettings.instance.toneFor(SoundSlot.focusStart));
    }
    _ticker = Timer.periodic(const Duration(seconds: 1), (_) => _tick());
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _ticker?.cancel();
    _hold.dispose();
    if (!_finished) {
      _releaseLock();
      AlarmService.instance.cancel(AlarmService.focusCompleteId);
    }
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    switch (state) {
      case AppLifecycleState.hidden:
      case AppLifecycleState.paused:
        _wentToBackground = true;
      case AppLifecycleState.resumed:
        if (_wentToBackground && !_finished) {
          _wentToBackground = false;
          setState(() => _timesLeftApp++);
          SystemChrome.setEnabledSystemUIMode(SystemUiMode.immersiveSticky);
          _tick();
          _lastPinRequest = null;
          _refreshOsLockState();
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('You left focus mode. Your phone stays locked.'),
            ),
          );
        }
      case AppLifecycleState.inactive:
      case AppLifecycleState.detached:
        break;
    }
  }

  /// Rings the "Focus complete" tone when the session ends. On iOS the
  /// native Screen Time lock posts its own end-of-session notification.
  void _scheduleFinishedAlert() {
    if (!PhoneLockService.isAndroid) return;
    AlarmService.instance.schedule(
      id: AlarmService.focusCompleteId,
      title: 'Focus session complete',
      body: 'Nice work! Your phone is unlocked.',
      when: widget.endsAt,
      slot: SoundSlot.focusComplete,
    );
  }

  Future<void> _engageOsLock() async {
    _lastPinRequest = DateTime.now();
    final error = await PhoneLockService.start(
      startedAt: widget.startedAt,
      endsAt: widget.endsAt,
    );
    if (mounted) setState(() => _lockError = error);
    await _refreshOsLockState();
  }

  Future<void> _refreshOsLockState() async {
    final locked = await PhoneLockService.isLocked();
    if (!mounted || _finished) return;
    if (locked != _osLocked) setState(() => _osLocked = locked);
    // On Android the user can decline the pin prompt or unpin with
    // Back + Overview. Keep asking to pin again until the session ends.
    final last = _lastPinRequest;
    if (!locked &&
        PhoneLockService.isAndroid &&
        (last == null ||
            DateTime.now().difference(last) > const Duration(seconds: 8))) {
      await _engageOsLock();
    }
  }

  void _tick() {
    if (_finished) return;
    // Derive from wall-clock time so the countdown stays correct even if the
    // app was suspended in the background.
    final remaining = _secondsLeft();
    if (remaining <= 0) {
      _finish(completed: true);
      return;
    }
    setState(() => _remainingSeconds = remaining);
    if (++_tickCount % 3 == 0) _refreshOsLockState();
  }

  int _secondsLeft() => widget.endsAt.difference(DateTime.now()).inSeconds;

  Future<void> _releaseLock() async {
    await PhoneLockService.stop();
    await SystemChrome.setEnabledSystemUIMode(
      SystemUiMode.manual,
      overlays: SystemUiOverlay.values,
    );
  }

  Future<void> _finish({required bool completed}) async {
    if (_finished) return;
    _finished = true;
    _ticker?.cancel();
    // Ended early: don't ring the "complete" tone later.
    if (!completed) AlarmService.instance.cancel(AlarmService.focusCompleteId);
    await _releaseLock();
    if (!mounted) return;
    final elapsed = DateTime.now().difference(widget.startedAt).inSeconds;
    Navigator.of(context).pop(
      PhoneLockResult(
        completed: completed,
        focusedSeconds: elapsed.clamp(0, widget.totalSeconds),
        timesLeftApp: _timesLeftApp,
      ),
    );
  }

  Future<void> _confirmEmergencyExit() async {
    final endEarly = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('End focus early?'),
        content: Text(
          'You still have ${_formatRemaining(_remainingSeconds)} left. '
          'This session will be marked as incomplete.',
        ),
        actions: [
          FilledButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text('Keep focusing'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            child: const Text('End session'),
          ),
        ],
      ),
    );
    _hold.reset();
    if (endEarly == true) await _finish(completed: false);
  }

  @override
  Widget build(BuildContext context) {
    final total = widget.totalSeconds;
    final progress = total == 0 ? 1.0 : 1 - _remainingSeconds / total;
    return PopScope(
      canPop: false,
      child: Scaffold(
        backgroundColor: const Color(0xFF0F231D),
        body: SafeArea(
          child: Center(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(24),
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 420),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(
                      Icons.lock_rounded,
                      color: Color(0xFF8BD1AF),
                      size: 30,
                    ),
                    const SizedBox(height: 10),
                    const Text(
                      'PHONE LOCKED · FOCUS',
                      style: TextStyle(
                        color: Color(0xFFAED8C2),
                        letterSpacing: 2,
                        fontSize: 11,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    if (widget.goal.trim().isNotEmpty) ...[
                      const SizedBox(height: 14),
                      Text(
                        widget.goal.trim(),
                        textAlign: TextAlign.center,
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 17,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                    const SizedBox(height: 36),
                    SizedBox(
                      width: 250,
                      height: 250,
                      child: Stack(
                        alignment: Alignment.center,
                        children: [
                          SizedBox.expand(
                            child: CircularProgressIndicator(
                              value: progress.clamp(0.0, 1.0),
                              strokeWidth: 10,
                              strokeCap: StrokeCap.round,
                              backgroundColor: Colors.white.withValues(
                                alpha: .1,
                              ),
                              color: const Color(0xFF8BD1AF),
                            ),
                          ),
                          Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Text(
                                _formatClock(_remainingSeconds),
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontSize: 48,
                                  fontWeight: FontWeight.w300,
                                  fontFeatures: [FontFeature.tabularFigures()],
                                ),
                              ),
                              const SizedBox(height: 6),
                              Text(
                                'Unlocks at ${TimeOfDay.fromDateTime(widget.endsAt).format(context)}',
                                style: const TextStyle(
                                  color: Color(0xFFAED8C2),
                                  fontSize: 12,
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 30),
                    const Text(
                      'Put the phone down. It will unlock automatically when the time is up.',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        color: Color(0xFFD0E1D9),
                        fontSize: 13,
                        height: 1.4,
                      ),
                    ),
                    if (_timesLeftApp > 0) ...[
                      const SizedBox(height: 12),
                      Text(
                        'Left the app $_timesLeftApp ${_timesLeftApp == 1 ? 'time' : 'times'}',
                        style: const TextStyle(
                          color: Color(0xFFE7A968),
                          fontSize: 12,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ],
                    const SizedBox(height: 20),
                    _lockStatus(),
                    const SizedBox(height: 36),
                    _holdToUnlockButton(),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _lockStatus() {
    if (_osLocked) {
      return _statusChip(
        Icons.verified_user_outlined,
        PhoneLockService.isAndroid
            ? 'Screen pinned — other apps are blocked'
            : 'Screen Time is blocking all other apps',
      );
    }
    if (_lockError != null) {
      return _statusChip(
        Icons.warning_amber_rounded,
        'Other apps are not blocked: $_lockError',
      );
    }
    if (PhoneLockService.isAndroid) {
      return OutlinedButton.icon(
        onPressed: _engageOsLock,
        icon: const Icon(Icons.push_pin_outlined, size: 16),
        label: const Text('Pin screen to block other apps'),
        style: OutlinedButton.styleFrom(
          foregroundColor: Colors.white,
          side: BorderSide(color: Colors.white.withValues(alpha: .35)),
        ),
      );
    }
    return const SizedBox.shrink();
  }

  Widget _statusChip(IconData icon, String text) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 9),
    decoration: BoxDecoration(
      color: Colors.white.withValues(alpha: .07),
      borderRadius: BorderRadius.circular(12),
    ),
    child: Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, color: const Color(0xFF8BD1AF), size: 15),
        const SizedBox(width: 8),
        Flexible(
          child: Text(
            text,
            style: const TextStyle(color: Color(0xFFD0E1D9), fontSize: 11),
          ),
        ),
      ],
    ),
  );

  Widget _holdToUnlockButton() => GestureDetector(
    onTapDown: (_) => _hold.forward(),
    onTapUp: (_) {
      if (_hold.status != AnimationStatus.completed) _hold.reverse();
    },
    onTapCancel: () {
      if (_hold.status != AnimationStatus.completed) _hold.reverse();
    },
    child: AnimatedBuilder(
      animation: _hold,
      builder: (context, _) => Container(
        width: 230,
        height: 44,
        clipBehavior: Clip.antiAlias,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(22),
          border: Border.all(color: Colors.white.withValues(alpha: .2)),
        ),
        child: Stack(
          children: [
            FractionallySizedBox(
              widthFactor: _hold.value,
              child: Container(color: const Color(0xFFE7A968)),
            ),
            Center(
              child: Text(
                _hold.value > 0
                    ? 'Keep holding…'
                    : 'Hold 3s for emergency exit',
                style: TextStyle(
                  color: _hold.value > .5 ? ink : Colors.white60,
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ],
        ),
      ),
    ),
  );

  String _formatClock(int seconds) {
    final h = seconds ~/ 3600;
    final m = (seconds ~/ 60 % 60).toString().padLeft(2, '0');
    final s = (seconds % 60).toString().padLeft(2, '0');
    return h > 0 ? '$h:$m:$s' : '$m:$s';
  }

  String _formatRemaining(int seconds) {
    final minutes = (seconds / 60).ceil();
    if (minutes < 60) return '$minutes min';
    final h = minutes ~/ 60, m = minutes % 60;
    return m == 0 ? '$h h' : '$h h $m min';
  }
}
