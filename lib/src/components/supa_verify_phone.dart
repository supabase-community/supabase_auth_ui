import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:supabase_auth_ui/src/l10n/l10n_extension.dart';
import 'package:supabase_auth_ui/src/utils/constants.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

/// UI component for verifying phone number
class SupaVerifyPhone extends StatefulWidget {
  const SupaVerifyPhone({
    super.key,
    required this.onSuccess,
    this.onError,
    this.showSnackBars = true,
  });

  /// Method to be called when the auth action is success
  final void Function(AuthResponse response) onSuccess;

  /// Method to be called when the auth action threw an excepction
  final void Function(Object error)? onError;

  /// Whether to show snack bars
  final bool showSnackBars;

  @override
  State<SupaVerifyPhone> createState() => _SupaVerifyPhoneState();
}

class _SupaVerifyPhoneState extends State<SupaVerifyPhone> {
  Map<String, dynamic>? data;
  final _formKey = GlobalKey<FormState>();
  final _code = TextEditingController();

  @override
  void dispose() {
    _code.dispose();
    super.dispose();
  }

  Future<void> _verifyPhone() async {
    final localization = context.l10n;
    if (!_formKey.currentState!.validate()) {
      return;
    }
    try {
      // SupaPhoneAuth adds a phone number to an anonymous user through
      // updateUser, which sends a phone change code instead of a sign up code.
      final isAnonymous = supabase.auth.currentUser?.isAnonymous ?? false;
      final response = await supabase.auth.verifyOTP(
        phone: data!['phone'],
        token: _code.text,
        type: isAnonymous ? OtpType.phoneChange : OtpType.sms,
      );
      widget.onSuccess(response);
    } catch (error) {
      if (mounted) {
        handleAuthError(
          context,
          error,
          onError: widget.onError,
          showSnackBars: widget.showSnackBars,
          unexpectedErrorText: localization.unexpectedError,
        );
      }
    }
    if (mounted) {
      setState(() {
        _code.text = '';
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final localization = context.l10n;
    var args = ModalRoute.of(context)?.settings.arguments;
    if (args != null) data = args as Map<String, dynamic>;
    return Form(
      key: _formKey,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          TextFormField(
            validator: (value) {
              if (value == null || value.isEmpty) {
                return localization.enterOneTimeCode;
              }
              return null;
            },
            decoration: InputDecoration(
              prefixIcon: const Icon(Icons.code),
              label: Text(localization.enterCodeSent),
            ),
            controller: _code,
          ),
          spacer(16),
          ElevatedButton(
            onPressed: () => unawaited(_verifyPhone()),
            child: Text(
              localization.verifyPhone,
              style: const TextStyle(fontWeight: FontWeight.bold),
            ),
          ),
          spacer(10),
        ],
      ),
    );
  }
}
