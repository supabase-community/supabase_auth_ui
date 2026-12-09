import 'package:email_validator/email_validator.dart';
import 'package:material_ui/material_ui.dart';
import 'package:supabase_auth_ui/src/components/supa_password_field.dart';
import 'package:supabase_auth_ui/src/l10n/l10n_extension.dart';
import 'package:supabase_auth_ui/src/utils/constants.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

/// {@template metadata_field}
/// Information about the metadata to pass to the signup form
///
/// You can use this object to create additional text fields that will be
/// passed to the metadata of the user upon signup.
/// For example, in order to create an additional `username` field, you can
/// use the following:
/// ```dart
/// MetaDataField(label: 'Username', key: 'username')
/// ```
///
/// Which will update the user's metadata in like the following:
///
/// ```dart
/// { 'username': 'Whatever your user entered' }
/// ```
/// {@endtemplate}
class MetaDataField {
  /// {@macro metadata_field}
  const MetaDataField({
    required this.label,
    required this.key,
    this.validator,
    this.prefixIcon,
  });

  /// Label of the `TextFormField` for this metadata
  final String label;

  /// Key to be used when sending the metadata to Supabase
  final String key;

  /// Validator function for the metadata field
  final String? Function(String?)? validator;

  /// Icon to show as the prefix icon in TextFormField
  final Icon? prefixIcon;
}

/// {@template boolean_metadata_field}
/// Represents a boolean metadata field for the signup form.
///
/// This class is used to create checkbox fields that will be passed
/// to the metadata of the user upon signup. It supports both simple
/// text labels and rich text labels with interactive elements.
///
/// For example, in order to add a simple consent checkbox,
/// you can use the following:
/// ```dart
/// BooleanMetaDataField(
///   label: 'I agree to marketing emails',
///   key: 'email_consent',
/// )
/// ```
///
/// Which will update the user's metadata accordingly:
///
/// ```dart
/// { 'email_consent': true }
/// ```
///
/// You can also use rich text labels with interactive elements.
/// For example:
/// ```dart
/// BooleanMetaDataField(
///   key: 'terms_and_conditions_consent',
///   required: true,
///   richLabelSpans: [
///     TextSpan(text: 'I have read and agree to the '),
///     TextSpan(
///       text: 'Terms and Conditions',
///       style: TextStyle(color: Colors.blue),
///       recognizer: TapGestureRecognizer()
///         ..onTap = () {
///           // Handle tap on 'Terms and Conditions'
///         },
///     ),
///   ],
/// )
/// ```
///
/// This will create a checkbox with a label that includes a link to the terms
/// and conditions. When the user taps on the link, you can handle the tap
/// event in your application. Because `required` is set to `true`, the user
/// must check the checkbox in order to sign up.
/// {@endtemplate}
class BooleanMetaDataField extends MetaDataField {
  /// {@macro boolean_metadata_field}
  BooleanMetaDataField({
    String? label,
    this.value = false,
    this.richLabelSpans,
    this.checkboxSemanticLabel,
    this.isRequired = false,
    this.checkboxPosition = ListTileControlAffinity.platform,
    required super.key,
  }) : assert(
         label != null || richLabelSpans != null,
         'Either label or richLabelSpans must be provided',
       ),
       super(label: label ?? '');

  /// Whether the checkbox is initially checked.
  final bool value;

  /// Rich text spans for the label. If provided, this will be used instead
  /// of [label].
  final List<InlineSpan>? richLabelSpans;

  /// Position of the checkbox in the [ListTile] created by this.
  ///
  /// Default is to ListTileControlAffinity.platform, which matches the default
  /// value of the underlying ListTile widget.
  final ListTileControlAffinity checkboxPosition;

  /// Whether the field is required.
  ///
  /// If true, the user must check the checkbox in order for the form to submit.
  final bool isRequired;

  /// Semantic label for the checkbox.
  final String? checkboxSemanticLabel;

  Widget getLabelWidget(BuildContext context) {
    // This matches the default style of [TextField], to match the other fields
    // in the form. TextField's default style uses `bodyLarge` for Material 3,
    // or otherwise `titleMedium`.
    final defaultStyle = Theme.of(context).useMaterial3
        ? Theme.of(context).textTheme.bodyLarge
        : Theme.of(context).textTheme.titleMedium;
    return richLabelSpans != null
        ? RichText(
            text: TextSpan(
              style: defaultStyle,
              children: richLabelSpans,
            ),
          )
        : Text(label, style: defaultStyle);
  }
}

// Used to allow storing both bool and TextEditingController in the same map.
typedef MetadataController = Object;

/// {@template supa_email_auth}
/// UI component to create email and password signup/ signin form
///
/// ```dart
/// SupaEmailAuth(
///   onSignInComplete: (response) {
///     // handle sign in complete here
///   },
///   onSignUpComplete: (response) {
///     // handle sign up complete here
///   },
/// ),
/// ```
/// {@endtemplate}
class SupaEmailAuth extends StatefulWidget {
  /// {@macro supa_email_auth}
  const SupaEmailAuth({
    super.key,
    this.autofocus = true,
    this.redirectTo,
    this.resetPasswordRedirectTo,
    this.passwordValidator,
    required this.onSignInComplete,
    required this.onSignUpComplete,
    this.onPasswordResetEmailSent,
    this.onError,
    this.onToggleSignIn,
    this.onToggleRecoverPassword,
    this.metadataFields,
    this.extraMetadata,
    this.isInitiallySigningIn = true,
    this.prefixIconEmail = const Icon(Icons.email),
    this.prefixIconPassword = const Icon(Icons.lock),
    this.prefixIconOtp = const Icon(Icons.security),
    this.showConfirmPasswordField = false,
    this.showSnackBars = true,
    this.useOtpForPasswordRecovery = false,
    this.prefilledEmail,
    this.prefilledPassword,
    this.enableAutomaticFormSubmission = true,
  });

  /// Whether the email field should automatically focus when the form is shown
  final bool autofocus;

  /// The URL to redirect the user to when clicking on the link on the
  /// confirmation link after signing up.
  final String? redirectTo;

  /// The URL to redirect the user to when clicking on the link on the
  /// password recovery link.
  ///
  /// If unspecified, the [redirectTo] value will be used.
  final String? resetPasswordRedirectTo;

  /// Validator function for the password field
  ///
  /// If null, a default validator will be used that checks if
  /// the password is at least 6 characters long.
  final String? Function(String?)? passwordValidator;

  /// Callback for the user to complete a sign in.
  final void Function(AuthResponse response) onSignInComplete;

  /// Callback for the user to complete a signUp.
  ///
  /// If email confirmation is turned on, the user is
  final void Function(AuthResponse response) onSignUpComplete;

  /// Callback for sending the password reset email
  ///
  /// The [email] the reset was requested for is passed back so it can be
  /// reused, for example to verify an OTP for that same email.
  final void Function(String email)? onPasswordResetEmailSent;

  /// Callback for when the auth action threw an exception
  ///
  /// If set to `null`, a snack bar with error color will show up.
  final void Function(Object error)? onError;

  /// Callback for toggling between sign in and sign up
  final void Function(bool isSigningIn)? onToggleSignIn;

  /// Callback for toggling between sign-in/ sign-up and password recovery
  final void Function(bool isRecoveringPassword)? onToggleRecoverPassword;

  /// Set of additional fields to the signup form that will become
  /// part of the user_metadata
  final List<MetaDataField>? metadataFields;

  /// Additional properties for user_metadata on signup
  final Map<String, dynamic>? extraMetadata;

  /// Whether the form should display sign-in or sign-up initially
  final bool isInitiallySigningIn;

  /// Icons or custom prefix widgets for email UI
  final Widget? prefixIconEmail;
  final Widget? prefixIconPassword;

  /// Icon or custom prefix widget for OTP input field
  final Widget? prefixIconOtp;

  /// Whether the confirm password field should be displayed
  final bool showConfirmPasswordField;

  /// Whether to show snack bars
  final bool showSnackBars;

  /// Whether to use OTP for password recovery instead of magic link
  final bool useOtpForPasswordRecovery;

  /// Pre-filled email for the form
  final String? prefilledEmail;

  /// Pre-filled password for the form
  final String? prefilledPassword;

  /// Whether pressing Enter on the on-screen keyboard should automatically
  /// submit the form.
  ///
  /// When set to `false`, the user must explicitly click the submit button
  /// to proceed with the authentication process.
  ///
  /// Defaults to `true` for backward compatibility.
  final bool enableAutomaticFormSubmission;

  @override
  State<SupaEmailAuth> createState() => _SupaEmailAuthState();
}

class _SupaEmailAuthState extends State<SupaEmailAuth> {
  final _formKey = GlobalKey<FormState>();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final _confirmPasswordController = TextEditingController();
  late bool _isSigningIn;
  late final Map<String, MetadataController> _metadataControllers;

  bool _isLoading = false;

  /// The user has pressed forgot password button
  bool _isRecoveringPassword = false;

  /// Focus node for email field
  final FocusNode _emailFocusNode = FocusNode();

  /// Controller for OTP input field
  final _otpController = TextEditingController();

  /// Controller for new password input field
  final _newPasswordController = TextEditingController();

  /// Controller for confirm new password input field
  final _confirmNewPasswordController = TextEditingController();

  /// Whether the user is entering OTP code
  bool _isEnteringOtp = false;

  @override
  void initState() {
    super.initState();
    _emailController.text = widget.prefilledEmail ?? '';
    _passwordController.text = widget.prefilledPassword ?? '';
    _isSigningIn = widget.isInitiallySigningIn;
    _metadataControllers = Map.fromEntries(
      (widget.metadataFields ?? []).map(
        (metadataField) => MapEntry(
          metadataField.key,
          metadataField is BooleanMetaDataField
              ? metadataField.value
              // ignore: avoid-undisposed-instances, disposed in dispose()
              : TextEditingController(),
        ),
      ),
    );
  }

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    _confirmPasswordController.dispose();
    _otpController.dispose();
    _newPasswordController.dispose();
    _confirmNewPasswordController.dispose();
    _emailFocusNode.dispose();
    for (final controller in _metadataControllers.values) {
      if (controller is TextEditingController) {
        controller.dispose();
      }
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final localization = context.l10n;
    return AutofillGroup(
      child: Form(
        key: _formKey,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            TextFormField(
              keyboardType: TextInputType.emailAddress,
              autofillHints: const [AutofillHints.email],
              autovalidateMode: AutovalidateMode.onUserInteraction,
              autofocus: widget.autofocus,
              focusNode: _emailFocusNode,
              textInputAction: _isRecoveringPassword
                  ? TextInputAction.done
                  : TextInputAction.next,
              validator: (value) {
                if (value == null ||
                    value.isEmpty ||
                    !EmailValidator.validate(_emailController.text)) {
                  return localization.validEmailError;
                }
                return null;
              },
              decoration: InputDecoration(
                prefixIcon: widget.prefixIconEmail,
                label: Text(localization.enterEmail),
              ),
              controller: _emailController,
              onFieldSubmitted: (_) {
                if (_isRecoveringPassword &&
                    widget.enableAutomaticFormSubmission) {
                  _passwordRecovery();
                }
              },
            ),
            if (!_isRecoveringPassword) ...[
              spacer(16),
              SupaPasswordField(
                controller: _passwordController,
                labelText: localization.enterPassword,
                prefixIcon: widget.prefixIconPassword,
                autofillHints: _isSigningIn
                    ? [AutofillHints.password]
                    : [AutofillHints.newPassword],
                autovalidateMode: AutovalidateMode.onUserInteraction,
                textInputAction: widget.metadataFields != null && !_isSigningIn
                    ? TextInputAction.next
                    : TextInputAction.done,
                validator:
                    widget.passwordValidator ??
                    defaultPasswordValidator(localization.passwordLengthError),
                onFieldSubmitted: (_) {
                  if ((widget.metadataFields == null || _isSigningIn) &&
                      widget.enableAutomaticFormSubmission) {
                    _signInSignUp();
                  }
                },
              ),
              if (widget.showConfirmPasswordField && !_isSigningIn) ...[
                spacer(16),
                SupaPasswordField(
                  controller: _confirmPasswordController,
                  labelText: localization.confirmPassword,
                  prefixIcon: widget.prefixIconPassword,
                  validator: (value) {
                    if (value != _passwordController.text) {
                      return localization.confirmPasswordError;
                    }
                    return null;
                  },
                ),
              ],
              spacer(16),
              if (!_isSigningIn)
                ...?widget.metadataFields
                    ?.map(
                      (metadataField) => [
                        // Render a Checkbox that displays an error message
                        // beneath it if the field is required and the user
                        // hasn't checked it when submitting the form.
                        if (metadataField is BooleanMetaDataField)
                          FormField<bool>(
                            initialValue: metadataField.value,
                            validator: metadataField.isRequired
                                ? (bool? value) {
                                    if (value != true) {
                                      return localization.requiredFieldError;
                                    }
                                    return null;
                                  }
                                : null,
                            builder: (FormFieldState<bool> field) {
                              final theme = Theme.of(context);

                              return Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  CheckboxListTile(
                                    title: metadataField.getLabelWidget(
                                      context,
                                    ),
                                    value:
                                        _metadataControllers[metadataField.key]
                                            as bool,
                                    onChanged: (bool? value) {
                                      setState(() {
                                        _metadataControllers[metadataField
                                                .key] =
                                            value ?? false;
                                      });
                                      field.didChange(value);
                                    },
                                    checkboxSemanticLabel:
                                        metadataField.checkboxSemanticLabel,
                                    controlAffinity:
                                        metadataField.checkboxPosition,
                                    contentPadding: const EdgeInsets.symmetric(
                                      horizontal: 4.0,
                                    ),
                                  ),
                                  if (field.hasError)
                                    Padding(
                                      padding: const EdgeInsets.only(
                                        left: 16,
                                        top: 4,
                                      ),
                                      child: Text(
                                        field.errorText!,
                                        style: theme.textTheme.labelSmall
                                            ?.copyWith(
                                              color: theme.colorScheme.error,
                                            ),
                                      ),
                                    ),
                                ],
                              );
                            },
                          )
                        else
                          // Otherwise render a normal TextFormField matching
                          // the style of the other fields in the form.
                          TextFormField(
                            controller:
                                _metadataControllers[metadataField.key]
                                    as TextEditingController,
                            textInputAction:
                                widget.metadataFields!.last == metadataField
                                ? TextInputAction.done
                                : TextInputAction.next,
                            decoration: InputDecoration(
                              label: Text(metadataField.label),
                              prefixIcon: metadataField.prefixIcon,
                            ),
                            validator: metadataField.validator,
                            autovalidateMode:
                                AutovalidateMode.onUserInteraction,
                            onFieldSubmitted: (_) {
                              if (metadataField !=
                                  widget.metadataFields!.last) {
                                FocusScope.of(context).nextFocus();
                              } else if (widget.enableAutomaticFormSubmission) {
                                _signInSignUp();
                              }
                            },
                          ),
                        spacer(16),
                      ],
                    )
                    .expand((element) => element),
              ElevatedButton(
                onPressed: _signInSignUp,
                child: (_isLoading)
                    ? SizedBox(
                        height: 16,
                        width: 16,
                        child: CircularProgressIndicator(
                          color: Theme.of(context).colorScheme.onPrimary,
                          strokeWidth: 1.5,
                        ),
                      )
                    : Text(
                        _isSigningIn
                            ? localization.signIn
                            : localization.signUp,
                      ),
              ),
              spacer(16),
              if (_isSigningIn)
                TextButton(
                  onPressed: () {
                    setState(() {
                      _isRecoveringPassword = true;
                    });
                    widget.onToggleRecoverPassword?.call(_isRecoveringPassword);
                  },
                  child: Text(localization.forgotPassword),
                ),
              TextButton(
                key: const ValueKey('toggleSignInButton'),
                onPressed: () {
                  setState(() {
                    _isRecoveringPassword = false;
                    _isSigningIn = !_isSigningIn;
                  });
                  widget.onToggleSignIn?.call(_isSigningIn);
                  widget.onToggleRecoverPassword?.call(_isRecoveringPassword);
                },
                child: Text(
                  _isSigningIn
                      ? localization.dontHaveAccount
                      : localization.haveAccount,
                ),
              ),
            ],
            if (_isSigningIn && _isRecoveringPassword) ...[
              spacer(16),
              if (!_isEnteringOtp)
                ElevatedButton(
                  onPressed: _passwordRecovery,
                  child: Text(localization.sendPasswordReset),
                )
              else ...[
                TextFormField(
                  controller: _otpController,
                  decoration: InputDecoration(
                    label: Text(localization.enterOtpCode),
                    prefixIcon: widget.prefixIconOtp,
                  ),
                  keyboardType: TextInputType.number,
                  textInputAction: TextInputAction.next,
                  validator: (value) {
                    if (value == null || value.trim().isEmpty) {
                      return localization.requiredFieldError;
                    }
                    return null;
                  },
                ),
                spacer(16),
                TextFormField(
                  controller: _newPasswordController,
                  decoration: InputDecoration(
                    label: Text(localization.enterNewPassword),
                    prefixIcon: widget.prefixIconPassword,
                  ),
                  obscureText: true,
                  textInputAction: TextInputAction.next,
                  validator:
                      widget.passwordValidator ??
                      defaultPasswordValidator(
                        localization.passwordLengthError,
                      ),
                ),
                spacer(16),
                TextFormField(
                  controller: _confirmNewPasswordController,
                  decoration: InputDecoration(
                    label: Text(localization.confirmPassword),
                    prefixIcon: widget.prefixIconPassword,
                  ),
                  obscureText: true,
                  textInputAction: TextInputAction.done,
                  validator: (value) {
                    if (value != _newPasswordController.text) {
                      return localization.confirmPasswordError;
                    }
                    return null;
                  },
                  onFieldSubmitted: (_) {
                    if (widget.enableAutomaticFormSubmission) {
                      _verifyOtpAndResetPassword();
                    }
                  },
                ),
                spacer(16),
                ElevatedButton(
                  onPressed: _verifyOtpAndResetPassword,
                  child: Text(localization.changePassword),
                ),
              ],
              spacer(16),
              TextButton(
                onPressed: () {
                  setState(() {
                    _isRecoveringPassword = false;
                    _isEnteringOtp = false;
                  });
                  widget.onToggleRecoverPassword?.call(_isRecoveringPassword);
                },
                child: Text(localization.backToSignIn),
              ),
            ],
            spacer(16),
          ],
        ),
      ),
    );
  }

  void _signInSignUp() async {
    final localization = context.l10n;
    if (!_formKey.currentState!.validate()) {
      return;
    }
    setState(() {
      _isLoading = true;
    });
    try {
      if (_isSigningIn) {
        final response = await supabase.auth.signInWithPassword(
          email: _emailController.text.trim(),
          password: _passwordController.text.trim(),
        );
        widget.onSignInComplete(response);
      } else {
        final user = supabase.auth.currentUser;
        final AuthResponse response;
        if (user?.isAnonymous == true) {
          await supabase.auth.updateUser(
            UserAttributes(
              email: _emailController.text.trim(),
              password: _passwordController.text.trim(),
              data: _resolveData(),
            ),
            emailRedirectTo: widget.redirectTo,
          );
          final newSession = supabase.auth.currentSession;
          response = AuthResponse(session: newSession);
        } else {
          response = await supabase.auth.signUp(
            email: _emailController.text.trim(),
            password: _passwordController.text.trim(),
            emailRedirectTo: widget.redirectTo,
            data: _resolveData(),
          );
        }
        widget.onSignUpComplete(response);
      }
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
      _emailFocusNode.requestFocus();
    }
    if (mounted) {
      setState(() {
        _isLoading = false;
      });
    }
  }

  void _passwordRecovery() async {
    final localization = context.l10n;
    try {
      if (!_formKey.currentState!.validate()) {
        // Focus on email field if validation fails
        _emailFocusNode.requestFocus();
        return;
      }
      setState(() {
        _isLoading = true;
      });

      final email = _emailController.text.trim();

      await supabase.auth.resetPasswordForEmail(
        email,
        redirectTo: widget.resetPasswordRedirectTo ?? widget.redirectTo,
      );
      widget.onPasswordResetEmailSent?.call(email);
      if (!mounted) return;
      if (widget.showSnackBars) {
        context.showSnackBar(localization.passwordResetSent);
      }
      setState(() {
        if (widget.useOtpForPasswordRecovery) {
          _isEnteringOtp = true;
        } else {
          _isRecoveringPassword = false;
        }
      });
      if (!widget.useOtpForPasswordRecovery) {
        widget.onToggleRecoverPassword?.call(_isRecoveringPassword);
      }
    } catch (error) {
      widget.onError?.call(error);
    } finally {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  void _verifyOtpAndResetPassword() async {
    final localization = context.l10n;
    try {
      if (!_formKey.currentState!.validate()) {
        return;
      }

      setState(() {
        _isLoading = true;
      });

      try {
        await supabase.auth.verifyOTP(
          type: OtpType.recovery,
          email: _emailController.text.trim(),
          token: _otpController.text.trim(),
        );
      } on AuthException catch (error) {
        if (error.code == 'otp_expired') {
          if (!mounted) return;
          context.showErrorSnackBar(localization.otpCodeError);
          return;
        } else if (error.code == 'otp_disabled') {
          if (!mounted) return;
          context.showErrorSnackBar(localization.otpDisabledError);
          return;
        }
        rethrow;
      }

      await supabase.auth.updateUser(
        UserAttributes(password: _newPasswordController.text.trim()),
      );

      if (!mounted) return;
      if (widget.showSnackBars) {
        context.showSnackBar(localization.passwordChangedSuccess);
      }
      setState(() {
        _isRecoveringPassword = false;
        _isEnteringOtp = false;
      });
      widget.onToggleRecoverPassword?.call(_isRecoveringPassword);
    } catch (error) {
      widget.onError?.call(error);
    } finally {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  /// Resolve the user_metadata that we will send during sign-up
  ///
  /// In case both MetadataFields and extraMetadata have the same
  /// key in their map, the MetadataFields (form fields) win
  Map<String, dynamic> _resolveData() {
    return {
      ...?widget.extraMetadata,
      ..._resolveMetadataFieldsData(),
    };
  }

  /// Resolve the user_metadata coming from the metadataFields
  Map<String, dynamic> _resolveMetadataFieldsData() {
    return Map.fromEntries(
      _metadataControllers.entries.map(
        (entry) => MapEntry(
          entry.key,
          entry.value is TextEditingController
              ? (entry.value as TextEditingController).text
              : entry.value,
        ),
      ),
    );
  }
}
