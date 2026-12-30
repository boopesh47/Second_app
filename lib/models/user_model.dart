import 'package:cloud_firestore/cloud_firestore.dart';

class AppUser {
  final String uid;
  final String name;
  final String email;
  final String? phone;
  final String role;
  final bool isActive;
  final String? departmentId;
  final String? departmentName;
  final DateTime? createdAt;

  const AppUser({
    required this.uid,
    required this.name,
    required this.email,
    this.phone,
    required this.role,
    this.isActive = true,
    this.departmentId,
    this.departmentName,
    this.createdAt,
  });

  factory AppUser.fromMap(Map<String, dynamic> map, String id) {
    return AppUser(
      uid: id,
      name: (map['name'] ?? '') as String,
      email: (map['email'] ?? '') as String,
      phone: map['phone'] as String?,
      role: (map['role'] ?? 'CITIZEN') as String,
      isActive: (map['isActive'] ?? true) as bool,
      departmentId: map['departmentId'] as String?,
      departmentName: map['departmentName'] as String?,
      createdAt: (map['createdAt'] as Timestamp?)?.toDate(),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'name': name,
      'email': email,
      'phone': phone,
      'role': role,
      'isActive': isActive,
      'departmentId': departmentId,
      'departmentName': departmentName,
      'createdAt': createdAt != null ? Timestamp.fromDate(createdAt!) : FieldValue.serverTimestamp(),
    };
  }

  AppUser copyWith({
    String? name,
    String? phone,
    String? role,
    bool? isActive,
    String? departmentId,
    String? departmentName,
  }) {
    return AppUser(
      uid: uid,
      name: name ?? this.name,
      email: email,
      phone: phone ?? this.phone,
      role: role ?? this.role,
      isActive: isActive ?? this.isActive,
      departmentId: departmentId ?? this.departmentId,
      departmentName: departmentName ?? this.departmentName,
      createdAt: createdAt,
    );
  }
}
