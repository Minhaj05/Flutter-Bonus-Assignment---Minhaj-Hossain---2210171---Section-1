import 'package:cloud_firestore/cloud_firestore.dart';

class StudentModel {
  final String? docId;
  final int id;
  final String name;
  final String department;
  final double cgpa;

  StudentModel({
    this.docId,
    required this.id,
    required this.name,
    required this.department,
    required this.cgpa,
  });

  /// Creates a [StudentModel] from a JSON map (e.g., Firestore document data).
  factory StudentModel.fromJson(Map<String, dynamic> json, {String? docId}) {
    return StudentModel(
      docId: docId ?? json['docId'] as String?,
      id: (json['id'] as num?)?.toInt() ?? 0,
      name: (json['name'] as String?) ?? '',
      department: (json['department'] as String?) ?? '',
      cgpa: (json['cgpa'] as num?)?.toDouble() ?? 0.0,
    );
  }

  /// Creates a [StudentModel] directly from a Firestore [DocumentSnapshot].
  factory StudentModel.fromFirestore(
    DocumentSnapshot<Map<String, dynamic>> doc,
  ) {
    final data = doc.data() ?? <String, dynamic>{};
    return StudentModel.fromJson(data, docId: doc.id);
  }

  /// Converts this [StudentModel] into a JSON map for Firestore writes.
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'department': department,
      'cgpa': cgpa,
    };
  }

  StudentModel copyWith({
    String? docId,
    int? id,
    String? name,
    String? department,
    double? cgpa,
  }) {
    return StudentModel(
      docId: docId ?? this.docId,
      id: id ?? this.id,
      name: name ?? this.name,
      department: department ?? this.department,
      cgpa: cgpa ?? this.cgpa,
    );
  }

  @override
  String toString() {
    return "docId: $docId, ID: $id , name: $name, dis: $department , CGPA: $cgpa ";
  }
}
