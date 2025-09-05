import 'dart:convert';

class TokenResponseModel {
  final String? token;

  TokenResponseModel({this.token});

  factory TokenResponseModel.fromJson(String str) =>
      TokenResponseModel.fromMap(json.decode(str));

  String toJson() => json.encode(toMap());

  factory TokenResponseModel.fromMap(Map<String, dynamic> json) =>
      TokenResponseModel(token: json["token"]);

  Map<String, dynamic> toMap() => {"token": token};
}
