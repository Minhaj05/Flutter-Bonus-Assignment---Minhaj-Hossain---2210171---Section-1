import 'package:aut_cse464_class_project/models/student_model.dart';
import 'package:flutter/material.dart';

class StudentCard extends StatelessWidget {
  final StudentModel student;
  final VoidCallback? onTap;
  final VoidCallback? onEdit;
  final VoidCallback? onDelete;

  const StudentCard({
    super.key,
    required this.student,
    this.onTap,
    this.onEdit,
    this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    final trimmedName = student.name.trim();
    final initial = trimmedName.isNotEmpty ? trimmedName[0].toUpperCase() : '?';
    final displayName = trimmedName.isNotEmpty ? trimmedName : 'Unnamed Student';
    final department = student.department.trim().isNotEmpty
        ? student.department.trim()
        : 'N/A';

    return Card(
      elevation: 4,
      margin: const EdgeInsets.symmetric(vertical: 6),
      child: ListTile(
        onTap: onTap ?? onEdit,
        title: Text(
          displayName,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: const TextStyle(fontWeight: FontWeight.w600),
        ),
        subtitle: Text(
          "$department • ID: ${student.id} • CGPA: ${student.cgpa.toStringAsFixed(2)}",
        ),
        leading: CircleAvatar(
          backgroundColor: Colors.pink,
          child: Text(
            initial,
            style: const TextStyle(fontSize: 20, color: Colors.white),
          ),
        ),
        trailing: (onEdit != null || onDelete != null)
            ? Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  if (onEdit != null)
                    IconButton(
                      icon: const Icon(Icons.edit, color: Colors.blue),
                      tooltip: 'Edit Student',
                      onPressed: onEdit,
                    ),
                  if (onDelete != null)
                    IconButton(
                      icon: const Icon(Icons.delete, color: Colors.red),
                      tooltip: 'Delete Student',
                      onPressed: onDelete,
                    ),
                ],
              )
            : null,
      ),
    );
  }
}