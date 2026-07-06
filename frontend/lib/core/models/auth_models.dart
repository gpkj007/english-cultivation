class LoginRequest {
  final String phone;
  final String password;
  LoginRequest({required this.phone, required this.password});
  Map<String, dynamic> toJson() => {'phone': phone, 'password': password};
}

class RegisterRequest {
  final String phone;
  final String password;
  RegisterRequest({required this.phone, required this.password});
  Map<String, dynamic> toJson() => {'phone': phone, 'password': password};
}

class AuthResponse {
  final String accountId;
  final String token;
  final int expiresAt;
  AuthResponse({required this.accountId, required this.token, required this.expiresAt});
  factory AuthResponse.fromJson(Map<String, dynamic> json) => AuthResponse(
    accountId: json['account_id'] as String,
    token: json['token'] as String,
    expiresAt: json['expires_at'] as int,
  );
}
