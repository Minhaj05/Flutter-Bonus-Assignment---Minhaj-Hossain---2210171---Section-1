Repository:
https://github.com/Flutter-Education-IUB/CSE464-autumn-app-2026.git

Repository Naming Format (MANDATORY)

Create your own repository using the following format:

Flutter Bonus Assignment - <Student Name> - <Student ID> - <Section>

Example:
Flutter Bonus Assignment - John Doe - 2110000 - Section 1

Objective

The goal of this assignment is to:
- Set up your own Firebase project
- Connect it with a Flutter app
- Implement basic CRUD operations using Firestore
- Display real-time data using streams

Tasks

1. Firebase Setup
- Create a new Firebase project
- Enable Firestore Database
- Connect your Firebase project to the provided Flutter app

2. Firestore Rules
Update your Firestore rules to allow:
- Read access
- Write access
- Update access

Example rule:
allow read, write: if true;

3. Data Model Creation
- Use https://quicktype.io Or AI
- Generate a Dart model for your "StudentModel" data

4. Implement all features as shown in the class
Update models
Update the StudentManagementProvider class to incorporate firebase with required method
Send data to firebase
Make new screen and view data from firebase with snapshots and StreamBuilder
All shown functionality from the class need to be present 