import 'package:aut_cse464_class_project/models/student_model.dart';
import 'package:aut_cse464_class_project/provider/student_management_provider.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

class AddStudentsPage extends StatefulWidget {
  /// When provided, the form operates in edit/update mode for this student.
  final StudentModel? student;

  const AddStudentsPage({super.key, this.student});

  @override
  State<AddStudentsPage> createState() => _AddStudentsPageState();
}

class _AddStudentsPageState extends State<AddStudentsPage> {
  final formKey = GlobalKey<FormState>();

  final TextEditingController nameController = TextEditingController();
  final TextEditingController idController = TextEditingController();
  final TextEditingController cgpaController = TextEditingController();
  final TextEditingController disController = TextEditingController();

  bool _isSaving = false;

  bool get _isEditMode => widget.student != null;

  @override
  void initState() {
    super.initState();
    final student = widget.student;
    if (student != null) {
      nameController.text = student.name;
      idController.text = student.id.toString();
      cgpaController.text = student.cgpa.toString();
      disController.text = student.department;
    }
  }

  @override
  void dispose() {
    nameController.dispose();
    idController.dispose();
    cgpaController.dispose();
    disController.dispose();
    super.dispose();
  }

  Future<void> _saveStudent() async {
    if (!formKey.currentState!.validate() || _isSaving) {
      return;
    }

    setState(() => _isSaving = true);

    final studentModel = StudentModel(
      docId: widget.student?.docId,
      id: int.tryParse(idController.text.trim()) ?? 0,
      name: nameController.text.trim(),
      department: disController.text.trim(),
      cgpa: double.tryParse(cgpaController.text.trim()) ?? 0.0,
    );

    final provider = Provider.of<StudentManagementProvider>(
      context,
      listen: false,
    );

    try {
      if (_isEditMode) {
        await provider.updateStudent(student: studentModel);
      } else {
        await provider.addStudent(student: studentModel);
        nameController.clear();
        idController.clear();
        cgpaController.clear();
        disController.clear();
      }

      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            _isEditMode
                ? "Student updated in Firebase"
                : "Student saved to Firebase",
          ),
        ),
      );
      Navigator.of(context).pop();
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text("Failed to save student: $e"),
          backgroundColor: Colors.red,
        ),
      );
    } finally {
      if (mounted) {
        setState(() => _isSaving = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(_isEditMode ? "Edit Student" : "Add Student"),
        backgroundColor: Colors.pink,
        foregroundColor: Colors.white,
      ),
      bottomNavigationBar: Container(
        padding: const EdgeInsets.all(20),
        child: ElevatedButton(
          style: ElevatedButton.styleFrom(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
            foregroundColor: Colors.white,
            backgroundColor: Colors.pink,
          ),
          onPressed: _isSaving ? null : _saveStudent,
          child: _isSaving
              ? const SizedBox(
                  height: 20,
                  width: 20,
                  child: CircularProgressIndicator(
                    strokeWidth: 2,
                    color: Colors.white,
                  ),
                )
              : Text(_isEditMode ? "Update Student" : "Save Student"),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20.0),
        child: Form(
          key: formKey,
          child: Column(
            children: [
              TextFormField(
                controller: nameController,
                textInputAction: TextInputAction.next,
                decoration: InputDecoration(
                  label: const Text("Student Name"),
                  prefixIcon: const Icon(Icons.person, color: Colors.pink),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(8),
                  ),
                ),
                validator: (value) {
                  final trimmed = value?.trim() ?? '';
                  if (trimmed.isEmpty) {
                    return "Name is required";
                  } else if (trimmed.length < 5) {
                    return "Name must be at least 5 letters";
                  }
                  return null;
                },
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: idController,
                textInputAction: TextInputAction.next,
                keyboardType: TextInputType.number,
                decoration: InputDecoration(
                  label: const Text("Student ID"),
                  prefixIcon: const Icon(Icons.badge, color: Colors.pink),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(8),
                  ),
                ),
                validator: (value) {
                  final trimmed = value?.trim() ?? '';
                  if (trimmed.isEmpty || int.tryParse(trimmed) == null) {
                    return "Enter a valid id";
                  }
                  if (!RegExp(r'^\d{7}$').hasMatch(trimmed)) {
                    return "Id must be 7 digits";
                  }
                  return null;
                },
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: cgpaController,
                keyboardType: const TextInputType.numberWithOptions(
                  decimal: true,
                ),
                textInputAction: TextInputAction.next,
                decoration: InputDecoration(
                  label: const Text("Student CGPA"),
                  prefixIcon: const Icon(Icons.numbers, color: Colors.pink),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(8),
                  ),
                ),
                validator: (value) {
                  final trimmed = value?.trim() ?? '';
                  final parsed = double.tryParse(trimmed);
                  if (trimmed.isEmpty || parsed == null) {
                    return "Enter a valid CGPA";
                  }
                  if (parsed < 0.0 || parsed > 4.0) {
                    return "CGPA must be between 0.0 and 4.0";
                  }
                  return null;
                },
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: disController,
                keyboardType: TextInputType.multiline,
                maxLines: 5,
                decoration: InputDecoration(
                  label: const Text("Department / Student Info"),
                  prefixIcon: const Icon(Icons.school, color: Colors.pink),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(8),
                  ),
                ),
                validator: (value) {
                  if (value == null || value.trim().isEmpty) {
                    return "Department / info is required";
                  }
                  return null;
                },
              ),
            ],
          ),
        ),
      ),
    );
  }
}
