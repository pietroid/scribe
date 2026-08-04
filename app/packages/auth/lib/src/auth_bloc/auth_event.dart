part of 'auth_bloc.dart';

/// {@template auth_event}
/// Base class for all authentication events.
/// {@endtemplate}
abstract class AuthEvent extends Equatable {
  /// {@macro auth_event}
  const AuthEvent();

  @override
  List<Object?> get props => [];
}

/// {@template auth_started}
/// Starts listening to authentication state changes.
/// {@endtemplate}
class AuthStarted extends AuthEvent {
  /// {@macro auth_started}
  const AuthStarted();
}

/// {@template auth_google_sign_in_requested}
/// Request to sign in with Google.
/// {@endtemplate}
class AuthGoogleSignInRequested extends AuthEvent {
  /// {@macro auth_google_sign_in_requested}
  const AuthGoogleSignInRequested();
}

/// {@template auth_apple_sign_in_requested}
/// Request to sign in with Apple.
/// {@endtemplate}
class AuthAppleSignInRequested extends AuthEvent {
  /// {@macro auth_apple_sign_in_requested}
  const AuthAppleSignInRequested();
}

/// {@template auth_send_phone_code_requested}
/// Request to send an SMS verification code to [phoneNumber].
/// {@endtemplate}
class AuthSendPhoneCodeRequested extends AuthEvent {
  /// {@macro auth_send_phone_code_requested}
  const AuthSendPhoneCodeRequested(this.phoneNumber);

  /// Phone number to verify.
  final String phoneNumber;

  @override
  List<Object?> get props => [phoneNumber];
}

/// {@template auth_verify_phone_code_requested}
/// Request to verify an SMS code with a [verificationId].
/// {@endtemplate}
class AuthVerifyPhoneCodeRequested extends AuthEvent {
  /// {@macro auth_verify_phone_code_requested}
  const AuthVerifyPhoneCodeRequested(this.verificationId, this.smsCode);

  /// Verification ID returned by the phone flow.
  final String verificationId;

  /// SMS code entered by the user.
  final String smsCode;

  @override
  List<Object?> get props => [verificationId, smsCode];
}

/// {@template auth_phone_verification_completed}
/// Phone verification completed automatically with a [credential].
/// {@endtemplate}
class AuthPhoneVerificationCompleted extends AuthEvent {
  /// {@macro auth_phone_verification_completed}
  const AuthPhoneVerificationCompleted(this.credential);

  /// Phone auth credential returned by Firebase.
  final PhoneAuthCredential credential;

  @override
  List<Object?> get props => [credential];
}

/// {@template auth_phone_code_sent}
/// SMS code was sent and a [verificationId] was returned.
/// {@endtemplate}
class AuthPhoneCodeSent extends AuthEvent {
  /// {@macro auth_phone_code_sent}
  const AuthPhoneCodeSent(this.verificationId);

  /// Verification ID returned by the phone flow.
  final String verificationId;

  @override
  List<Object?> get props => [verificationId];
}

/// {@template auth_failure_occurred}
/// Authentication failed with [message].
/// {@endtemplate}
class AuthFailureOccurred extends AuthEvent {
  /// {@macro auth_failure_occurred}
  const AuthFailureOccurred(this.message);

  /// Failure message.
  final String message;

  @override
  List<Object?> get props => [message];
}
