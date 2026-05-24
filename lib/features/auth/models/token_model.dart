class TokenModel {
  final String access;
  final String refresh;

  TokenModel({required this.access, required this.refresh});

  factory TokenModel.fromJson(Map<String, dynamic> json) =>
      TokenModel(access: json['access'], refresh: json['refresh']);
}
