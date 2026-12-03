import 'package:aut_cse464_class_project/models/student_model.dart';
import 'package:aut_cse464_class_project/provider/student_management_provider.dart';
import 'package:aut_cse464_class_project/screens/add_students_page.dart';
import 'package:aut_cse464_class_project/widgets/student_card.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

class FirebaseStudentListPage extends StatefulWidget {
  const FirebaseStudentListPage({super.key});

  @override
  State<FirebaseStudentListPage> createState() =>
      _FirebaseStudentListPageState();
}

class _FirebaseStudentListPageState extends State<FirebaseStudentListPage> {
  late final StudentManagementProvider _studentProvider;
  late final Stream<QuerySnapshot<Map<String, dynamic>>> _studentsStream;

  @override
  void initState() {
    super.initState();
    _studentProvider = Provider.of<StudentManagementProvider>(
      context,
      listen: false,
    );
    // Cache stream in initState so parent rebuilds never flicker StreamBuilder.
    _studentsStream = _studentProvider.studentsSnapshotStream;
  }

  Future<void> _confirmDelete(
    BuildContext context,
    StudentModel student,
  ) async {
    final docId = student.docId;
    if (docId == null) return;

    final shouldDelete = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: const Text('Delete Student'),
          content: Text(
            'Are you sure you want to delete ${student.name} (ID: ${student.id})?',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(false),
              child: const Text('Cancel'),
            ),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.red,
                foregroundColor: Colors.white,
              ),
              onPressed: () => Navigator.of(dialogContext).pop(true),
              child: const Text('Delete'),
            ),
          ],
        );
      },
    );

    if (shouldDelete != true || !context.mounted) return;

    try {
      await _studentProvider.deleteStudent(docId: docId);
      if (!context.mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('${student.name} deleted from Firebase')),
      );
    } catch (e) {
      if (!context.mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Failed to delete student: $e'),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  void _openAddEditPage(BuildContext context, {StudentModel? student}) {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (context) => AddStudentsPage(student: student),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.pink,
        foregroundColor: Colors.white,
        title: const Text('Firebase Student List'),
      ),
      floatingActionButton: FloatingActionButton(
        backgroundColor: Colors.pink,
        onPressed: () => _openAddEditPage(context),
        child: const Icon(Icons.add, color: Colors.white),
      ),
      body: StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
        stream: _studentsStream,
        builder: (context, snapshot) {
          if (snapshot.hasError) {
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(20),
                child: Text(
                  'Error loading students: ${snapshot.error}',
                  textAlign: TextAlign.center,
                  style: const TextStyle(color: Colors.red),
                ),
              ),
            );
          }

          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          final docs = snapshot.data?.docs ?? [];
          if (docs.isEmpty) {
            return const Center(
              child: Text(
                'No students found in Firebase.\nTap + to add a student.',
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 16),
              ),
            );
          }

          final students = docs.map(StudentModel.fromFirestore).toList()
            ..sort(
              (a, b) => a.name.toLowerCase().compareTo(b.name.toLowerCase()),
            );

          return ListView.builder(
            padding: const EdgeInsets.all(10),
            itemCount: students.length,
            itemBuilder: (context, index) {
              final student = students[index];
              return StudentCard(
                student: student,
                onEdit: () => _openAddEditPage(context, student: student),
                onDelete: () => _confirmDelete(context, student),
              );
            },
          );
        },
      ),
    );
  }
}
