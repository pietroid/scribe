import 'package:auth/src/auth_bloc/auth_bloc.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

/// {@template phone_sign_in_dialog}
/// Dialog that collects a phone number and SMS code to sign in with Firebase
/// Phone Authentication.
/// {@endtemplate}
class PhoneSignInDialog extends StatefulWidget {
  /// {@macro phone_sign_in_dialog}
  const PhoneSignInDialog({super.key});

  @override
  State<PhoneSignInDialog> createState() => _PhoneSignInDialogState();
}

class _PhoneSignInDialogState extends State<PhoneSignInDialog> {
  final _phoneController = TextEditingController();
  final _codeController = TextEditingController();

  @override
  void dispose() {
    _phoneController.dispose();
    _codeController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return BlocListener<AuthBloc, AuthState>(
      listenWhen: (previous, current) => previous.status != current.status,
      listener: (context, state) {
        if (state.status == AuthStatus.authenticated) {
          Navigator.of(context).pop();
        }
        if (state.status == AuthStatus.failure) {
          _showError(state.errorMessage ?? 'Phone verification failed');
        }
      },
      child: BlocBuilder<AuthBloc, AuthState>(
        buildWhen: (previous, current) =>
            previous.status != current.status ||
            previous.verificationId != current.verificationId,
        builder: (context, state) {
          final codeSent = state.verificationId != null;

          return AlertDialog(
            title: const Text('Phone sign in'),
            content: state.status == AuthStatus.loading
                ? const SizedBox(
                    height: 48,
                    child: Center(child: CircularProgressIndicator()),
                  )
                : Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      TextField(
                        controller: _phoneController,
                        keyboardType: TextInputType.phone,
                        decoration: const InputDecoration(
                          labelText: 'Phone number',
                          hintText: '+1 650 555 1212',
                        ),
                      ),
                      if (codeSent) ...[
                        const SizedBox(height: 16),
                        TextField(
                          controller: _codeController,
                          keyboardType: TextInputType.number,
                          decoration: const InputDecoration(
                            labelText: 'SMS code',
                          ),
                        ),
                      ],
                    ],
                  ),
            actions: [
              TextButton(
                onPressed: () => Navigator.of(context).pop(),
                child: const Text('Cancel'),
              ),
              if (!codeSent)
                TextButton(
                  onPressed: state.status == AuthStatus.loading
                      ? null
                      : () => context.read<AuthBloc>().add(
                            AuthSendPhoneCodeRequested(
                              _phoneController.text.trim(),
                            ),
                          ),
                  child: const Text('Send code'),
                )
              else
                TextButton(
                  onPressed: state.status == AuthStatus.loading
                      ? null
                      : () {
                          final verificationId = state.verificationId;
                          if (verificationId == null) return;

                          context.read<AuthBloc>().add(
                                AuthVerifyPhoneCodeRequested(
                                  verificationId,
                                  _codeController.text.trim(),
                                ),
                              );
                        },
                  child: const Text('Verify'),
                ),
            ],
          );
        },
      ),
    );
  }

  void _showError(String message) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message)));
  }
}
