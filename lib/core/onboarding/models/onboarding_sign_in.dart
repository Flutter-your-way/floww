enum SignInMethod { google, apple, email }

class SignInRequest {
  const SignInRequest({
    required this.method,
    this.createAccount = false,
    this.email,
    this.password,
  });

  final SignInMethod method;
  final bool createAccount;
  final String? email;
  final String? password;
}

class SignInResult {
  const SignInResult.success({this.existingUser = false})
    : ok = true,
      cancelled = false,
      message = null;

  const SignInResult.cancelled()
    : ok = false,
      cancelled = true,
      existingUser = false,
      message = null;

  const SignInResult.failed([this.message])
    : ok = false,
      cancelled = false,
      existingUser = false;

  final bool ok;
  final bool cancelled;
  final bool existingUser;
  final String? message;

  Map<String, Object?> toJson() => {
    'ok': ok,
    'cancelled': cancelled,
    'existing': existingUser,
    'message': message,
  };
}
