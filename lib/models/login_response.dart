class LoginResponse {
  final int idUser;
  final String username;
  final String role;
  final String message;
  final String token;

  LoginResponse({
    required this.idUser,
    required this.username,
    required this.role,
    required this.message,
    required this.token,
  });

  factory LoginResponse.fromJson(
    Map<String, dynamic> json,
  ) {
    return LoginResponse(
      idUser: json['idUser'],
      username: json['username'],
      role: json['role'],
      message: json['message'],
      token: json['token'],
    );
  }
}