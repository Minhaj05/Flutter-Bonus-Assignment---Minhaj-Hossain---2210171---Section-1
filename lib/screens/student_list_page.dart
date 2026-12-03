import 'package:aut_cse464_class_project/models/student_model.dart';
import 'package:aut_cse464_class_project/provider/student_management_provider.dart';
import 'package:aut_cse464_class_project/screens/add_students_page.dart';
import 'package:aut_cse464_class_project/widgets/student_card.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

class StudentListPage extends StatefulWidget {
  const StudentListPage({super.key});

  @override
  State<StudentListPage> createState() => _StudentListPageState();
}

class _StudentListPageState extends State<StudentListPage> {
  late StudentManagementProvider studentManagementProvider;

  @override
  void initState() {
    studentManagementProvider = Provider.of<StudentManagementProvider>(
      context,
      listen: false,
    );
    super.initState();

    WidgetsBinding.instance.addPostFrameCallback((_) {
      studentManagementProvider.fetchStudents().catchError((_) {});
    });
  }

  Future<void> addStudentInTheListAtTheTop() async {
    final st = StudentModel(
      id: 2210171,
      name: "TEST USER",
      department: "CSE",
      cgpa: 3.50,
    );
    try {
      await studentManagementProvider.addStudent(student: st);
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Failed to add student: $e'),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.pink,
        foregroundColor: Colors.white,
        title: const Text("Student List"),
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: addStudentInTheListAtTheTop,
        backgroundColor: Colors.pink,
        child: const Icon(Icons.add, color: Colors.white),
      ),
      body: Consumer<StudentManagementProvider>(
        builder: (context, studentManagementProvider, _) {
          if (studentManagementProvider.isLoading &&
              studentManagementProvider.studentList.isEmpty) {
            return const Center(child: CircularProgressIndicator());
          }
          if (studentManagementProvider.studentList.isEmpty &&
              studentManagementProvider.errorMessage != null) {
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(20),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      'Failed to load students: ${studentManagementProvider.errorMessage}',
                      textAlign: TextAlign.center,
                      style: const TextStyle(color: Colors.red),
                    ),
                    const SizedBox(height: 12),
                    ElevatedButton(
                      onPressed: () {
                        studentManagementProvider.fetchStudents().catchError(
                          (_) {},
                        );
                      },
                      child: const Text('Retry'),
                    ),
                  ],
                ),
              ),
            );
          }
          if (studentManagementProvider.studentList.isEmpty) {
            return const Center(child: Text("No students loaded yet."));
          }
          return ListView.builder(
            padding: const EdgeInsets.all(10),
            itemCount: studentManagementProvider.studentList.length,
            itemBuilder: (context, index) {
              final student = studentManagementProvider.studentList[index];
              return StudentCard(
                student: student,
                onEdit: student.docId == null
                    ? null
                    : () {
                        Navigator.of(context).push(
                          MaterialPageRoute(
                            builder: (context) =>
                                AddStudentsPage(student: student),
                          ),
                        );
                      },
                onDelete: student.docId == null
                    ? null
                    : () => studentManagementProvider.deleteStudent(
                          docId: student.docId!,
                        ),
              );
            },
          );
        },
      ),
    );
  }
}