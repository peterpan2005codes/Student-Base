import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:material_ui/material_ui.dart';
import '../service/auth_service.dart';
import '../service/storage_service.dart';
import 'student_profile.dart';
import 'account.dart';
import 'add_student.dart';

class Students extends StatefulWidget {
  const Students({super.key});

  @override
  State<Students> createState() => _DashBoardState();
}

class _DashBoardState extends State<Students> {
  final AuthService _authService = AuthService();
  final StorageService _storageService = StorageService();
  final LinearGradient appGradient = LinearGradient(
    colors: <Color>[
      Color(0xFF050505),
      Color(0xFF080B08),
      Color(0xFF0B120D),
      Color(0xFF0F1A12),
      Color(0xFF16261A),
    ],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  void showMessageBar(String message, Color barColor) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        behavior: SnackBarBehavior.floating,
        margin: const EdgeInsets.all(16),
        elevation: 8,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        dismissDirection: DismissDirection.horizontal,
        duration: const Duration(seconds: 3),
        backgroundColor: barColor.withAlpha(128),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      extendBodyBehindAppBar: true,
      extendBody: true,
      appBar: AppBar(
        backgroundColor: Colors.black,
        foregroundColor: Colors.white,
        title: Text('Students', style: TextStyle(color: Colors.white)),
        actions: <Widget>[
          IconButton(
            onPressed: () {
              Navigator.of(context).push(
                MaterialPageRoute(
                  builder: (context) {
                    return AccountScreen();
                  },
                ),
              );
            },
            icon: Icon(
              Icons.account_circle_outlined,
              color: Colors.green,
              size: 30.0,
            ),
          ),
          const SizedBox(width: 20.0),
        ],
      ),
      drawer: Drawer(
        child: Container(
          height: MediaQuery.of(context).size.height,
          width: MediaQuery.of(context).size.width,
          decoration: BoxDecoration(gradient: appGradient),
          child: ListView(
            physics: BouncingScrollPhysics(),
            padding: EdgeInsets.zero,
            children: <Widget>[
              UserAccountsDrawerHeader(
                accountName: Text(_authService.currentUser?.displayName ?? ''),
                accountEmail: Text(_authService.currentUser?.email ?? ''),
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: <Color>[
                      Color(0xFF050505),
                      Color(0xFF080B08),
                      Color(0xFF0B120D),
                      Color(0xFF0F1A12),
                      Color(0xFF16261A),
                    ],
                    begin: Alignment.topRight,
                    end: Alignment.bottomLeft,
                  ),
                ),
                currentAccountPicture: CircleAvatar(
                  backgroundColor: Colors.green,
                  foregroundColor: Colors.white,
                  child: Icon(
                    Icons.account_circle_outlined,
                    color: Colors.white,
                    size: 50.0,
                  ),
                ),
              ),
              Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 50.0,
                  vertical: 50.0,
                ),
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    foregroundColor: Colors.green,
                    backgroundColor: Colors.black,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(50.0),
                    ),
                    side: BorderSide(color: Colors.green, width: 2.0),
                  ),
                  onPressed: () async {
                    try {
                      await _authService.logout();
                      showMessageBar('Logged out successfully', Colors.green);
                    } on FirebaseAuthException catch (e) {
                      debugPrint("Code: ${e.code}");
                      debugPrint("Message: ${e.message}");
                      showMessageBar(
                        'Failed to logout:${e.message}',
                        Colors.red,
                      );
                    }
                  },
                  child: Padding(
                    padding: const EdgeInsets.all(8.0),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                      children: <Widget>[
                        Icon(Icons.logout_outlined, color: Colors.white),
                        const Text('logout', style: TextStyle(fontSize: 20.0)),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
      body: SafeArea(
        child: Container(
          height: MediaQuery.of(context).size.height,
          width: MediaQuery.of(context).size.width,
          decoration: BoxDecoration(gradient: appGradient),
          child: StreamBuilder<QuerySnapshot>(
            stream: _storageService.getStudents(),
            builder: (context, snapshot) {
              if (snapshot.hasError) {
                return Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: <Widget>[
                    Image.asset(
                      'assets/images/student_fetch_error_placeholder.png',
                      scale: 5.0,
                    ),
                    const Text(
                      "Something went wrong",
                      style: TextStyle(color: Colors.white),
                    ),
                  ],
                );
              }
              if (snapshot.connectionState == ConnectionState.waiting) {
                return Container(
                  alignment: Alignment.center,
                  height: MediaQuery.of(context).size.height,
                  width: MediaQuery.of(context).size.width,
                  decoration: BoxDecoration(gradient: appGradient),
                  child: CircularProgressIndicator(color: Colors.green),
                );
              }
              final docs = snapshot.data!.docs;
              if (docs.isEmpty) {
                return Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: <Widget>[
                    Image.asset(
                      'assets/images/empty_student_placeholder.png',
                      scale: 5.0,
                    ),
                    const Text(
                      "No students added",
                      style: TextStyle(color: Colors.white),
                    ),
                  ],
                );
              }
              return Flexible(
                child: ListView.builder(
                  physics: BouncingScrollPhysics(),
                  padding: const EdgeInsets.all(16.0),
                  itemCount: docs.length,
                  itemBuilder: (context, index) {
                    final student = docs[index];
                    return Dismissible(
                      key: Key(student['studentId']),
                      direction: DismissDirection.startToEnd,
                      confirmDismiss: (direction) async {
                        return await showDialog(
                          context: context,
                          builder: (context) {
                            return AlertDialog(
                              backgroundColor: Colors.black,
                              title: const Text(
                                'Delete Student',
                                style: TextStyle(
                                  color: Colors.white,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              shape: Border.all(
                                color: Colors.green,
                                width: 2.0,
                              ),
                              content: RichText(
                                text: TextSpan(
                                  text: 'Are you sure you want to delete',
                                  style: TextStyle(
                                    color: Colors.white,
                                    fontWeight: FontWeight.bold,
                                  ),
                                  children: <TextSpan>[
                                    TextSpan(
                                      text: '[${student['name']}]',
                                      style: TextStyle(color: Colors.green),
                                    ),
                                  ],
                                ),
                              ),
                              actions: <Widget>[
                                TextButton(
                                  onPressed: () {
                                    Navigator.of(context).pop(false);
                                  },
                                  child: const Text(
                                    'Cancel',
                                    style: TextStyle(
                                      color: Colors.white,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                ),
                                TextButton(
                                  onPressed: () {
                                    Navigator.of(context).pop(true);
                                  },
                                  child: const Text(
                                    'Delete',
                                    style: TextStyle(
                                      color: Colors.red,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                ),
                              ],
                            );
                          },
                        );
                      },
                      onDismissed: (direction) async {
                        try {
                          await _storageService.deleteStudent(
                            student['studentId'],
                          );
                          showMessageBar(
                            'one student [${student['name']}] has been deleted',
                            Colors.green,
                          );
                        } on FirebaseException catch (e) {
                          debugPrint("Code: ${e.code}");
                          debugPrint("Message: ${e.message}");
                          showMessageBar(
                            'Failed to delete this student:${e.message}',
                            Colors.red,
                          );
                        }
                      },
                      child: GestureDetector(
                        onTap: () {
                          Navigator.of(context).push(
                            MaterialPageRoute(
                              builder: (context) {
                                return StudentProfileScreen(
                                  name: student['name'],
                                  studentId: student['studentId'],
                                  department: student['department'],
                                  year: student['year'],
                                  dob: student['dob'],
                                  email: student['email'],
                                  phone: student['phone'],
                                  createdAt: student['createdAt']
                                      .toDate()
                                      .toString(),
                                  marks: Map<String, int>.from(
                                    (student.data()
                                            as Map<String, dynamic>)['marks'] ??
                                        {},
                                  ),
                                  heroTag: 'hero-tag-$index',
                                  avatarCharacter: student['name'][0]
                                      .toUpperCase(),
                                );
                              },
                            ),
                          );
                        },
                        child: Container(
                          margin: const EdgeInsets.symmetric(
                            horizontal: 16.0,
                            vertical: 8.0,
                          ),
                          padding: const EdgeInsets.all(16.0),
                          decoration: BoxDecoration(
                            gradient: appGradient,
                            borderRadius: BorderRadius.circular(16.0),
                            border: Border.all(color: Colors.green, width: 1.0),
                          ),
                          child: Row(
                            children: [
                              Hero(
                                tag: 'hero-tag-$index',
                                child: CircleAvatar(
                                  radius: 24.0,
                                  backgroundColor: Colors.green,
                                  child: Text(
                                    student['name'][0].toUpperCase(),
                                    style: const TextStyle(
                                      color: Colors.white,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                ),
                              ),
                              const SizedBox(width: 16.0),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      student['name'],
                                      style: const TextStyle(
                                        color: Colors.white,
                                        fontSize: 18.0,
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                    const SizedBox(height: 4.0),
                                    Text(
                                      student['year'],
                                      style: TextStyle(
                                        color: Colors.grey,
                                        fontSize: 14.0,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 12.0,
                                  vertical: 8.0,
                                ),
                                decoration: BoxDecoration(
                                  color: const Color(
                                    0xFF0F3D1D,
                                  ), // Solid dark green
                                  borderRadius: BorderRadius.circular(10.0),
                                  border: Border.all(color: Colors.green),
                                ),
                                child: Text(
                                  student['studentId'],
                                  style: const TextStyle(
                                    color: Colors.green,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    );
                  },
                ),
              );
            },
          ),
        ),
      ),
      floatingActionButton: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(20.0),
          onTap: () {
            Navigator.of(context).push(
              MaterialPageRoute(
                builder: (context) {
                  return AddStudentScreen();
                },
              ),
            );
          },
          child: Ink(
            height: 50.0,
            width: 120.0,
            decoration: BoxDecoration(
              color: Colors.green,
              borderRadius: BorderRadius.circular(20.0),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: <Widget>[
                Container(
                  height: 25.0,
                  width: 25.0,
                  decoration: BoxDecoration(
                    color: Colors.black,
                    borderRadius: BorderRadius.circular(10.0),
                  ),
                  child: Icon(Icons.add, color: Colors.green),
                ),
                const Text(
                  'Add student',
                  style: TextStyle(
                    color: Colors.black,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
