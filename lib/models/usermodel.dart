// ignore_for_file: public_member_api_docs, sort_constructors_first
import 'dart:convert';

class UserModel {
  String name;
  String? email;
  String? password;
  String userId;
  String? fcmToken;
  bool isActive; 

  UserModel({
    required this.name,
    this.email,
    this.password,
    required this.userId,
    this.fcmToken,
    this.isActive = false, 
  });

  UserModel copyWith({
    String? name,
    String? email,
    String? password,
    String? userId,
    String? fcmToken,
    bool? isActive,
  }) {
    return UserModel(
      name: name ?? this.name,
      email: email ?? this.email,
      password: password ?? this.password,
      userId: userId ?? this.userId,
      fcmToken: fcmToken ?? this.fcmToken,
      isActive: isActive ?? this.isActive,
    );
  }

  Map<String, dynamic> toMap() {
    return <String, dynamic>{
      'name': name,
      'email': email,
      'password': password,
      'userId': userId,
      'fcmToken': fcmToken,
      'isActive': isActive, 
    };
  }

  factory UserModel.fromMap(Map<String, dynamic> map) {
    return UserModel(
      name: map['name']  as String ,
      email: map['email'] != null ? map['email'] as String : null,
      password: map['password'] != null ? map['password'] as String : null,
      userId:map['userId'] as String ,
      fcmToken: map['fcmToken'] != null ? map['fcmToken'] as String : null,
      isActive: map['isActive'] ?? false, 
    );
  }

  String toJson() => json.encode(toMap());

  factory UserModel.fromJson(String source) =>
      UserModel.fromMap(json.decode(source) as Map<String, dynamic>);

  @override
  String toString() {
    return 'UserModel(name: $name, email: $email, password: $password, userId: $userId, fcmToken: $fcmToken, isActive: $isActive)';
  }

  @override
  bool operator ==(covariant UserModel other) {
    if (identical(this, other)) return true;

    return other.name == name &&
        other.email == email &&
        other.password == password &&
        other.userId == userId &&
        other.fcmToken == fcmToken &&
        other.isActive == isActive;
  }

  @override
  int get hashCode {
    return name.hashCode ^
        email.hashCode ^
        password.hashCode ^
        userId.hashCode ^
        fcmToken.hashCode ^
        isActive.hashCode;
  }
}
