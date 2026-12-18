import 'package:flutter/foundation.dart';

/// Disposes controllers owned by a dialog after its exit animation finishes.
///
/// `await showDialog(...)` completes as soon as the dialog is popped, but the
/// dialog's text fields keep rebuilding during the fade-out. Disposing their
/// controllers immediately throws "A TextEditingController was used after
/// being disposed", so disposal is deferred until the route is gone.
void disposeAfterDialog(Iterable<ChangeNotifier> controllers) {
  Future<void>.delayed(const Duration(milliseconds: 400), () {
    for (final controller in controllers) {
      controller.dispose();
    }
  });
}
