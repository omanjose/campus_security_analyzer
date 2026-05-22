import 'package:campus_security_analyzer/models/user_model.dart';
import 'package:hive/hive.dart';

@HiveType(typeId: 0)
class UserModel extends User {
  @HiveField(0)
  final String id;

  @HiveField(1)
  final String email;

  @HiveField(2)
  final String fullName;

  @HiveField(3)
  final String studentId;

  @HiveField(4)
  final String passwordHash;

  const UserModel({
    required this.id,
    required this.email,
    required this.fullName,
    required this.studentId,
    required this.passwordHash,
  }) : super(
    id: id,
    email: email,
    fullName: fullName,
    studentId: studentId,
  );

  Map<String, dynamic> toJson() => {
    'id': id,
    'email': email,
    'fullName': fullName,
    'studentId': studentId,
    'passwordHash': passwordHash,
  };

  factory UserModel.fromJson(Map<String, dynamic> json) => UserModel(
    id: json['id'] as String,
    email: json['email'] as String,
    fullName: json['fullName'] as String,
    studentId: json['studentId'] as String,
    passwordHash: json['passwordHash'] as String,
  );
}