import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../model/student_model.dart';

class StorageService {
  final FirebaseFirestore firestore = FirebaseFirestore.instance;

  //add student to specific account
  Future<void> addStudent(Student student) async {
    final userID = FirebaseAuth.instance.currentUser!.uid;
    final studentsDoc = firestore
        .collection('users')
        .doc(userID)
        .collection('students')
        .doc(student.studentId); // Student ID as document ID
    final studentsData = await studentsDoc.get();
    //checks if the student ID is already exists
    if (studentsData.exists) {
      throw Exception('Student with same ID already exists');
    }
    await studentsDoc.set(student.toMap());
  }

  //gets all students data list from current account
  Stream<QuerySnapshot> getStudents() {
    final userID = FirebaseAuth.instance.currentUser!.uid;
    return firestore
        .collection('users')
        .doc(userID)
        .collection('students')
        .orderBy('createdAt', descending: true)
        .snapshots();
  }

  // Update an existing student in the currently signed-in user's collection.
  // studentId is also the Firestore document ID and must remain unchanged.
  Future<void> updateStudent(
    String studentId,
    Map<String, dynamic> updates,
  ) async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) {
      throw StateError('No user is currently signed in.');
    }

    await firestore
        .collection('users')
        .doc(user.uid)
        .collection('students')
        .doc(studentId)
        .update(updates);
  }

  //delete the student document from current account
  Future<void> deleteStudent(String studentId) async {
    final userId = FirebaseAuth.instance.currentUser!.uid;
    await firestore
        .collection('users')
        .doc(userId)
        .collection('students')
        .doc(studentId)
        .delete();
  }

  //delete all the data related to the current account
  Future<void> deleteAccountData() async {
    final userId = FirebaseAuth.instance.currentUser!.uid;
    final studentsRef = firestore
        .collection('users')
        .doc(userId)
        .collection('students');
    //get all student documents from collection -> students
    final students = await studentsRef.get();
    for (final doc in students.docs) {
      await doc.reference.delete();
    }
    await firestore.collection('users').doc(userId).delete();
  }
}
