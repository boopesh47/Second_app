import 'package:cloud_firestore/cloud_firestore.dart';

class ReportModel {
  final String id;
  final String citizenId;
  final String citizenName;
  final String title;
  final String description;
  final String category;
  final String imageUrl;
  final double latitude;
  final double longitude;
  final String? addressNote;
  final DateTime? createdAt;
  final String status;
  final String? assignedDepartmentId;
  final String? assignedDepartmentName;
  final String? assignedAuthorityId;
  final String? assignedAuthorityName;
  final String? resolutionComments;
  final DateTime? updatedAt;
  final String? lastUpdatedBy;

  const ReportModel({
    required this.id,
    required this.citizenId,
    required this.citizenName,
    required this.title,
    required this.description,
    required this.category,
    required this.imageUrl,
    required this.latitude,
    required this.longitude,
    this.addressNote,
    this.createdAt,
    required this.status,
    this.assignedDepartmentId,
    this.assignedDepartmentName,
    this.assignedAuthorityId,
    this.assignedAuthorityName,
    this.resolutionComments,
    this.updatedAt,
    this.lastUpdatedBy,
  });

  factory ReportModel.fromMap(Map<String, dynamic> map, String id) {
    return ReportModel(
      id: id,
      citizenId: (map['citizenId'] ?? '') as String,
      citizenName: (map['citizenName'] ?? 'Citizen') as String,
      title: (map['title'] ?? '') as String,
      description: (map['description'] ?? '') as String,
      category: (map['category'] ?? 'Other accessibility barriers') as String,
      imageUrl: (map['imageUrl'] ?? '') as String,
      latitude: (map['latitude'] as num?)?.toDouble() ?? 0.0,
      longitude: (map['longitude'] as num?)?.toDouble() ?? 0.0,
      addressNote: map['addressNote'] as String?,
      createdAt: (map['createdAt'] as Timestamp?)?.toDate(),
      status: (map['status'] ?? 'PENDING') as String,
      assignedDepartmentId: map['assignedDepartmentId'] as String?,
      assignedDepartmentName: map['assignedDepartmentName'] as String?,
      assignedAuthorityId: map['assignedAuthorityId'] as String?,
      assignedAuthorityName: map['assignedAuthorityName'] as String?,
      resolutionComments: map['resolutionComments'] as String?,
      updatedAt: (map['updatedAt'] as Timestamp?)?.toDate(),
      lastUpdatedBy: map['lastUpdatedBy'] as String?,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'citizenId': citizenId,
      'citizenName': citizenName,
      'title': title,
      'description': description,
      'category': category,
      'imageUrl': imageUrl,
      'latitude': latitude,
      'longitude': longitude,
      'addressNote': addressNote,
      'createdAt': createdAt != null ? Timestamp.fromDate(createdAt!) : FieldValue.serverTimestamp(),
      'status': status,
      'assignedDepartmentId': assignedDepartmentId,
      'assignedDepartmentName': assignedDepartmentName,
      'assignedAuthorityId': assignedAuthorityId,
      'assignedAuthorityName': assignedAuthorityName,
      'resolutionComments': resolutionComments,
      'updatedAt': FieldValue.serverTimestamp(),
      'lastUpdatedBy': lastUpdatedBy,
    };
  }
}
