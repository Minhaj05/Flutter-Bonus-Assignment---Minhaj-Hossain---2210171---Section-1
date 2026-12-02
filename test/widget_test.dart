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
}
