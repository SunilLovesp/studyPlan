import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

import '../services/auth_helpers.dart';
import '../theme/app_theme.dart';
import '../widgets/responsive_page_header.dart';
import '../widgets/brand_name.dart';

class PhoneAuthPage extends StatefulWidget {
  const PhoneAuthPage({required this.firebaseReady, super.key});
  final bool firebaseReady;

  @override
  State<PhoneAuthPage> createState() => _PhoneAuthPageState();
}

class _PhoneAuthPageState extends State<PhoneAuthPage> {
  final phoneController = TextEditingController();
  final codeController = TextEditingController();
  final nameController = TextEditingController();
  bool isSignUp = false;
  bool isLoading = false;
  String? verificationId;
  ConfirmationResult? webConfirmation;
  String? errorMessage;
  String? infoMessage;

  @override
  void dispose() {
    phoneController.dispose();
    codeController.dispose();
    nameController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    body: SafeArea(
      child: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 460),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Row(
                  children: [
                    Icon(Icons.auto_awesome, color: green, size: 30),
                    SizedBox(width: 10),
                    Flexible(child: BrandName(fontSize: 22)),
                  ],
                ),
                const SizedBox(height: 18),
                ResponsivePageHeader(
                  title: isSignUp ? 'Create your account' : 'Welcome back',
                  subtitle: 'Sign in securely with your phone number.',
                ),
                const SizedBox(height: 24),
                if (!widget.firebaseReady) _configurationNotice(),
                if (widget.firebaseReady) _authForm(),
                const SizedBox(height: 16),
                _guestButton(),
              ],
            ),
          ),
        ),
      ),
    ),
  );

  Widget _guestButton() => Column(
    children: [
      Row(
        children: const [
          Expanded(child: Divider()),
          Padding(
            padding: EdgeInsets.symmetric(horizontal: 10),
            child: Text('or', style: TextStyle(color: muted, fontSize: 12)),
          ),
          Expanded(child: Divider()),
        ],
      ),
      const SizedBox(height: 12),
      SizedBox(
        width: double.infinity,
        child: OutlinedButton.icon(
          onPressed: isLoading ? null : () => guestMode.value = true,
          icon: const Icon(Icons.person_outline, size: 18),
          label: const Text('Continue as guest'),
          style: OutlinedButton.styleFrom(
            foregroundColor: ink,
            padding: const EdgeInsets.symmetric(vertical: 14),
          ),
        ),
      ),
      const SizedBox(height: 6),
      const Text(
        'Try every feature without an account. Sign in any time to keep your progress.',
        textAlign: TextAlign.center,
        style: TextStyle(color: muted, fontSize: 11, height: 1.4),
      ),
    ],
  );

  Widget _configurationNotice() => Container(
    padding: const EdgeInsets.all(18),
    decoration: BoxDecoration(
      color: Colors.white,
      borderRadius: BorderRadius.circular(18),
      border: Border.all(color: const Color(0xFFEDEFEB)),
    ),
    child: const Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(Icons.settings_outlined, color: green),
        SizedBox(height: 10),
        Text(
          'Firebase setup needed',
          style: TextStyle(
            color: ink,
            fontWeight: FontWeight.w800,
            fontSize: 15,
          ),
        ),
        SizedBox(height: 6),
        Text(
          'Add this app’s Firebase project settings and enable Phone sign-in to send verification codes. The sign-in flow is ready once those values are configured.',
          style: TextStyle(color: muted, fontSize: 12, height: 1.5),
        ),
      ],
    ),
  );

  Widget _authForm() => Container(
    padding: const EdgeInsets.all(20),
    decoration: BoxDecoration(
      color: Colors.white,
      borderRadius: BorderRadius.circular(18),
      border: Border.all(color: const Color(0xFFEDEFEB)),
    ),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SegmentedButton<bool>(
          segments: const [
            ButtonSegment(value: false, label: Text('Sign in')),
            ButtonSegment(value: true, label: Text('Sign up')),
          ],
          selected: {isSignUp},
          onSelectionChanged: (selection) => setState(() {
            isSignUp = selection.first;
            errorMessage = null;
          }),
          showSelectedIcon: false,
        ),
        if (isSignUp) ...[
          const SizedBox(height: 14),
          TextField(
            controller: nameController,
            textCapitalization: TextCapitalization.words,
            decoration: const InputDecoration(
              labelText: 'Your name',
              prefixIcon: Icon(Icons.person_outline),
            ),
          ),
        ],
        const SizedBox(height: 14),
        TextField(
          controller: phoneController,
          keyboardType: TextInputType.phone,
          autofillHints: const [AutofillHints.telephoneNumber],
          decoration: const InputDecoration(
            labelText: 'Phone number',
            hintText: '+1 555 123 4567',
            prefixIcon: Icon(Icons.phone_outlined),
            helperText: 'Include your country code.',
          ),
        ),
        if (verificationId != null || webConfirmation != null) ...[
          const SizedBox(height: 12),
          TextField(
            controller: codeController,
            keyboardType: TextInputType.number,
            maxLength: 6,
            decoration: const InputDecoration(
              labelText: 'SMS verification code',
              prefixIcon: Icon(Icons.sms_outlined),
            ),
          ),
        ],
        if (errorMessage != null)
          Padding(
            padding: const EdgeInsets.only(top: 8),
            child: Text(
              errorMessage!,
              style: const TextStyle(color: Color(0xFFC86357), fontSize: 11),
            ),
          ),
        if (infoMessage != null)
          Padding(
            padding: const EdgeInsets.only(top: 8),
            child: Text(
              infoMessage!,
              style: const TextStyle(color: green, fontSize: 11),
            ),
          ),
        const SizedBox(height: 14),
        SizedBox(
          width: double.infinity,
          child: FilledButton.icon(
            onPressed: isLoading
                ? null
                : (verificationId == null && webConfirmation == null
                      ? _sendCode
                      : _verifyCode),
            icon: isLoading
                ? const SizedBox(
                    width: 16,
                    height: 16,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                : Icon(
                    verificationId == null && webConfirmation == null
                        ? Icons.sms_outlined
                        : Icons.verified_outlined,
                    size: 17,
                  ),
            label: Text(
              isLoading
                  ? 'Please wait…'
                  : verificationId == null && webConfirmation == null
                  ? 'Send verification code'
                  : 'Verify and continue',
            ),
          ),
        ),
        if (verificationId != null || webConfirmation != null)
          Align(
            alignment: Alignment.center,
            child: TextButton(
              onPressed: isLoading ? null : _sendCode,
              child: const Text('Resend code'),
            ),
          ),
        const SizedBox(height: 8),
        const Text(
          'By continuing, you agree that Firebase may process your phone number to deliver verification codes and help prevent abuse.',
          style: TextStyle(color: muted, fontSize: 9, height: 1.4),
        ),
      ],
    ),
  );

  Future<void> _sendCode() async {
    final phone = phoneController.text.trim();
    if (!RegExp(r'^\+[1-9]\d{7,14}$').hasMatch(phone)) {
      setState(() {
        errorMessage =
            'Enter a valid number with country code, such as +15551234567.';
        infoMessage = null;
      });
      return;
    }
    if (isSignUp && nameController.text.trim().isEmpty) {
      setState(() {
        errorMessage = 'Enter your name to create an account.';
        infoMessage = null;
      });
      return;
    }
    setState(() {
      isLoading = true;
      errorMessage = null;
      infoMessage = null;
    });
    try {
      if (kIsWeb) {
        webConfirmation = await FirebaseAuth.instance.signInWithPhoneNumber(
          phone,
        );
        if (mounted) {
          setState(() {
            isLoading = false;
            infoMessage = 'Code sent. Check your messages.';
          });
        }
      } else {
        await FirebaseAuth.instance.verifyPhoneNumber(
          phoneNumber: phone,
          verificationCompleted: (credential) async {
            await _signIn(credential);
          },
          verificationFailed: (exception) {
            if (mounted) {
              setState(() {
                isLoading = false;
                errorMessage = _friendlyError(exception);
              });
            }
          },
          codeSent: (id, _) {
            if (mounted) {
              setState(() {
                verificationId = id;
                isLoading = false;
                infoMessage = 'Code sent. Check your messages.';
              });
            }
          },
          codeAutoRetrievalTimeout: (id) {
            if (mounted) {
              setState(() {
                verificationId = id;
                isLoading = false;
              });
            }
          },
        );
      }
    } on FirebaseAuthException catch (exception) {
      if (mounted) {
        setState(() {
          isLoading = false;
          errorMessage = _friendlyError(exception);
        });
      }
    } catch (_) {
      if (mounted) {
        setState(() {
          isLoading = false;
          errorMessage =
              'Could not send the code. Check Firebase Phone sign-in setup.';
        });
      }
    }
  }

  Future<void> _verifyCode() async {
    final code = codeController.text.trim();
    if (code.length != 6) {
      setState(() => errorMessage = 'Enter the six-digit code.');
      return;
    }
    setState(() {
      isLoading = true;
      errorMessage = null;
    });
    try {
      if (kIsWeb) {
        await webConfirmation!.confirm(code);
      } else {
        final credential = PhoneAuthProvider.credential(
          verificationId: verificationId!,
          smsCode: code,
        );
        await _signIn(credential);
      }
      final user = FirebaseAuth.instance.currentUser;
      if (isSignUp && user != null) {
        await user.updateDisplayName(nameController.text.trim());
      }
    } on FirebaseAuthException catch (exception) {
      if (mounted) {
        setState(() {
          isLoading = false;
          errorMessage = _friendlyError(exception);
        });
      }
    } catch (_) {
      if (mounted) {
        setState(() {
          isLoading = false;
          errorMessage = 'Could not verify the code. Try again.';
        });
      }
    }
  }

  Future<void> _signIn(PhoneAuthCredential credential) async {
    await FirebaseAuth.instance.signInWithCredential(credential);
    if (isSignUp) {
      await FirebaseAuth.instance.currentUser?.updateDisplayName(
        nameController.text.trim(),
      );
    }
  }

  String _friendlyError(FirebaseAuthException exception) =>
      switch (exception.code) {
        'invalid-phone-number' =>
          'That phone number is not valid. Include the country code.',
        'invalid-verification-code' =>
          'That code did not match. Check the message and try again.',
        'session-expired' => 'That code has expired. Request a new one.',
        'too-many-requests' => 'Too many attempts. Wait a while and try again.',
        'quota-exceeded' => 'SMS quota reached for this Firebase project.',
        'operation-not-allowed' =>
          'Enable Phone sign-in in Firebase Authentication settings.',
        _ => exception.message ?? 'Authentication failed. Please try again.',
      };
}
