import 'package:aut_cse464_class_project/models/student_model.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';

class StudentManagementProvider with ChangeNotifier {
  static const String _collectionName = 'students';

  final FirebaseFirestore? _firestoreOverride;

  StudentManagementProvider({FirebaseFirestore? firestore})
    : _firestoreOverride = firestore;

  FirebaseFirestore get _firestore =>
      _firestoreOverride ?? FirebaseFirestore.instance;

  CollectionReference<Map<String, dynamic>> get _studentsCollection =>
      _firestore.collection(_collectionName);

  List<StudentModel> studentList = [];
  bool _isLoading = false;
  String? _errorMessage;

  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;

  /// Real-time Firestore [QuerySnapshot] stream for the `students` collection.
  Stream<QuerySnapshot<Map<String, dynamic>>> get studentsSnapshotStream =>
      _studentsCollection.snapshots();

  /// Real-time stream of parsed [StudentModel] items from Firestore snapshots.
  Stream<List<StudentModel>> get studentsStream => _studentsCollection
      .snapshots()
      .map((snapshot) => snapshot.docs.map(StudentModel.fromFirestore).toList());

  /// Creates a new student document in Firestore.
  Future<void> addStudent({required StudentModel student}) async {
    _setLoading(true);
    try {
      final docRef = await _studentsCollection.add(student.toJson());
      studentList.add(student.copyWith(docId: docRef.id));
      _errorMessage = null;
      notifyListeners();
    } catch (e) {
      _errorMessage = e.toString();
      notifyListeners();
      rethrow;
    } finally {
      _setLoading(false);
    }
  }

  /// Reads all student documents from Firestore once.
  Future<void> fetchStudents() async {
    _setLoading(true);
    try {
      final snapshot = await _studentsCollection.get();
      studentList = snapshot.docs.map(StudentModel.fromFirestore).toList();
      _errorMessage = null;
      notifyListeners();
    } catch (e) {
      _errorMessage = e.toString();
      notifyListeners();
      rethrow;
    } finally {
      _setLoading(false);
    }
  }

  /// Updates an existing student document in Firestore by its [StudentModel.docId].
  Future<void> updateStudent({required StudentModel student}) async {
    final docId = student.docId;
    if (docId == null || docId.isEmpty) {
      throw ArgumentError('Cannot update a student without a Firestore docId.');
    }

    _setLoading(true);
    try {
      await _studentsCollection.doc(docId).update(student.toJson());
      final index = studentList.indexWhere((s) => s.docId == docId);
      if (index != -1) {
        studentList[index] = student;
      }
      _errorMessage = null;
      notifyListeners();
    } catch (e) {
      _errorMessage = e.toString();
      notifyListeners();
      rethrow;
    } finally {
      _setLoading(false);
    }
  }

  /// Deletes a student document from Firestore by [docId].
  Future<void> deleteStudent({required String docId}) async {
    _setLoading(true);
    try {
      await _studentsCollection.doc(docId).delete();
      studentList.removeWhere((s) => s.docId == docId);
      _errorMessage = null;
      notifyListeners();
    } catch (e) {
      _errorMessage = e.toString();
      notifyListeners();
      rethrow;
    } finally {
      _setLoading(false);
    }
  }

  void _setLoading(bool value) {
    _isLoading = value;
    notifyListeners();
  }

  void printStudentList() {
    debugPrint(studentList.toString());
  }
}