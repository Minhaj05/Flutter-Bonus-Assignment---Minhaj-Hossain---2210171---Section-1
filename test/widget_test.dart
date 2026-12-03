import 'package:aut_cse464_class_project/models/student_model.dart';
import 'package:aut_cse464_class_project/provider/student_management_provider.dart';
import 'package:aut_cse464_class_project/screens/add_students_page.dart';
import 'package:aut_cse464_class_project/widgets/student_card.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';

void main() {
  group('StudentModel', () {
    test('fromJson and toJson serialize fields accurately', () {
      final model = StudentModel.fromJson({
        'id': 2210171,
        'name': 'Minhaj Hossain',
        'department': 'CSE',
        'cgpa': 3.85,
      }, docId: 'abc123');

      expect(model.docId, 'abc123');
      expect(model.id, 2210171);
      expect(model.name, 'Minhaj Hossain');
      expect(model.department, 'CSE');
      expect(model.cgpa, 3.85);

      expect(model.toJson(), {
        'id': 2210171,
        'name': 'Minhaj Hossain',
        'department': 'CSE',
        'cgpa': 3.85,
      });
    });

    test('fromJson handles int cgpa and missing values safely', () {
      final model = StudentModel.fromJson({'cgpa': 4});
      expect(model.id, 0);
      expect(model.name, '');
      expect(model.department, '');
      expect(model.cgpa, 4.0);
    });

    test('copyWith preserves unmodified fields and updates given ones', () {
      final model = StudentModel(
        docId: 'doc_1',
        id: 2210171,
        name: 'Minhaj Hossain',
        department: 'CSE',
        cgpa: 3.85,
      );
      final updated = model.copyWith(cgpa: 3.95, department: 'EEE');
      expect(updated.docId, 'doc_1');
      expect(updated.id, 2210171);
      expect(updated.name, 'Minhaj Hossain');
      expect(updated.department, 'EEE');
      expect(updated.cgpa, 3.95);
    });
  });

  testWidgets('StudentCard renders student info and action callbacks', (
    WidgetTester tester,
  ) async {
    bool editCalled = false;
    bool deleteCalled = false;

    final student = StudentModel(
      docId: 'doc_1',
      id: 2210171,
      name: 'Minhaj Hossain',
      department: 'CSE',
      cgpa: 3.9,
    );

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: StudentCard(
            student: student,
            onEdit: () => editCalled = true,
            onDelete: () => deleteCalled = true,
          ),
        ),
      ),
    );

    expect(find.text('Minhaj Hossain'), findsOneWidget);
    expect(find.text('M'), findsOneWidget);
    expect(find.textContaining('2210171'), findsOneWidget);

    await tester.tap(find.byIcon(Icons.edit));
    await tester.pump();
    expect(editCalled, isTrue);

    await tester.tap(find.byIcon(Icons.delete));
    await tester.pump();
    expect(deleteCalled, isTrue);
  });

  testWidgets('StudentCard handles empty name and department safely', (
    WidgetTester tester,
  ) async {
    final student = StudentModel(
      docId: 'doc_empty',
      id: 1234567,
      name: '   ',
      department: '',
      cgpa: 3.0,
    );

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(body: StudentCard(student: student)),
      ),
    );

    expect(find.text('?'), findsOneWidget);
    expect(find.text('Unnamed Student'), findsOneWidget);
    expect(find.textContaining('N/A'), findsOneWidget);
  });

  testWidgets('AddStudentsPage prefills fields in edit mode', (
    WidgetTester tester,
  ) async {
    final student = StudentModel(
      docId: 'doc_2',
      id: 2210171,
      name: 'Minhaj Hossain',
      department: 'CSE',
      cgpa: 3.75,
    );

    await tester.pumpWidget(
      ChangeNotifierProvider(
        create: (_) => StudentManagementProvider(),
        child: MaterialApp(home: AddStudentsPage(student: student)),
      ),
    );

    expect(find.text('Edit Student'), findsOneWidget);
    expect(find.text('Update Student'), findsOneWidget);
    expect(find.text('Minhaj Hossain'), findsOneWidget);
    expect(find.text('2210171'), findsOneWidget);
  });

  testWidgets('AddStudentsPage rejects signed 7-char IDs like -123456', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(
      ChangeNotifierProvider(
        create: (_) => StudentManagementProvider(),
        child: const MaterialApp(home: AddStudentsPage()),
      ),
    );

    await tester.enterText(find.byType(TextFormField).at(0), 'Minhaj Hossain');
    await tester.enterText(find.byType(TextFormField).at(1), '-123456');
    await tester.enterText(find.byType(TextFormField).at(2), '3.8');
    await tester.enterText(find.byType(TextFormField).at(3), 'CSE');

    await tester.tap(find.text('Save Student'));
    await tester.pump();

    expect(find.text('Id must be 7 digits'), findsOneWidget);
  });
}
