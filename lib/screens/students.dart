import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/services.dart';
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

  static const List<String> _departments = <String>[
    'Computer Science',
    'Information Technology',
    'Electronics',
    'Mechanical',
    'Civil',
    'Electrical',
    'Artificial Intelligence',
  ];

  final LinearGradient appGradient = const LinearGradient(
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

  Map<String, dynamic> _studentData(QueryDocumentSnapshot student) {
    return student.data() as Map<String, dynamic>;
  }

  double _percentageOf(Map<String, dynamic> student) {
    final rawMarks = student['marks'];
    if (rawMarks is! Map || rawMarks.isEmpty) return 0;

    final marks = rawMarks.values
        .whereType()
        .map((value) => (value).toDouble())
        .toList();

    if (marks.isEmpty) return 0;
    return marks.reduce((a, b) => a + b) / marks.length;
  }

  void _openStudentProfile(QueryDocumentSnapshot student, int index) {
    final data = _studentData(student);
    final name = (data['name'] ?? '').toString();
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (context) {
          return StudentProfileScreen(
            name: name,
            studentId: data['studentId'] ?? '',
            department: data['department'] ?? '',
            year: data['year'] ?? '',
            dob: data['dob'] ?? '',
            email: data['email'] ?? '',
            phone: data['phone'] ?? '',
            createdAt: data['createdAt'] is Timestamp
                ? (data['createdAt'] as Timestamp).toDate().toString()
                : (data['createdAt'] ?? '').toString(),
            marks: Map<String, int>.from(
              (data['marks'] as Map?)?.map(
                    (key, value) =>
                        MapEntry(key.toString(), (value as num).toInt()),
                  ) ??
                  <String, int>{},
            ),
            heroTag: 'hero-tag-${data['studentId'] ?? index}',
            avatarCharacter: name.isNotEmpty ? name[0].toUpperCase() : '?',
          );
        },
      ),
    );
  }

  Future<bool> _confirmStudentDeletion(String name) async {
    return await showDialog<bool>(
          context: context,
          builder: (dialogContext) {
            return AlertDialog(
              backgroundColor: const Color(0xFF101510),
              title: const Text(
                'Delete Student',
                style: TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.bold,
                ),
              ),
              shape: RoundedRectangleBorder(
                side: const BorderSide(color: Colors.green, width: 1.5),
                borderRadius: BorderRadius.circular(18),
              ),
              content: Text.rich(
                TextSpan(
                  text: 'Are you sure you want to delete ',
                  style: const TextStyle(color: Colors.white70),
                  children: <TextSpan>[
                    TextSpan(
                      text: name,
                      style: const TextStyle(
                        color: Colors.green,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const TextSpan(text: '?'),
                  ],
                ),
              ),
              actions: <Widget>[
                TextButton(
                  onPressed: () => Navigator.of(dialogContext).pop(false),
                  child: const Text('Cancel'),
                ),
                TextButton(
                  onPressed: () => Navigator.of(dialogContext).pop(true),
                  child: const Text(
                    'Delete',
                    style: TextStyle(color: Colors.red),
                  ),
                ),
              ],
            );
          },
        ) ??
        false;
  }

  Widget _buildStudentCard(QueryDocumentSnapshot student, int index) {
    final data = _studentData(student);
    final name = (data['name'] ?? 'Unknown student').toString();
    final studentId = (data['studentId'] ?? student.id).toString();
    final year = (data['year'] ?? '').toString();

    return Dismissible(
      key: ValueKey<String>(studentId),
      direction: DismissDirection.startToEnd,
      confirmDismiss: (_) => _confirmStudentDeletion(name),
      onDismissed: (_) async {
        try {
          await _storageService.deleteStudent(studentId);
          showMessageBar('Student [$name] has been deleted', Colors.green);
        } on FirebaseException catch (e) {
          debugPrint('Code: ${e.code}');
          debugPrint('Message: ${e.message}');
          showMessageBar(
            'Failed to delete this student: ${e.message}',
            Colors.red,
          );
        }
      },
      background: Container(
        margin: const EdgeInsets.symmetric(horizontal: 8, vertical: 7),
        padding: const EdgeInsets.only(left: 22),
        decoration: BoxDecoration(
          color: Colors.red.withAlpha(35),
          borderRadius: BorderRadius.circular(18),
        ),
        alignment: Alignment.centerLeft,
        child: const Row(
          children: <Widget>[
            Icon(Icons.delete_outline, color: Colors.red),
            SizedBox(width: 8),
            Text(
              'Delete student',
              style: TextStyle(color: Colors.red, fontWeight: FontWeight.w600),
            ),
          ],
        ),
      ),
      child: Card(
        color: const Color(0xFF101710),
        elevation: 2,
        margin: const EdgeInsets.symmetric(horizontal: 8, vertical: 7),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(18),
          side: BorderSide(color: Colors.green.withAlpha(100)),
        ),
        child: InkWell(
          borderRadius: BorderRadius.circular(18),
          onTap: () => _openStudentProfile(student, index),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 15),
            child: Row(
              children: <Widget>[
                Hero(
                  tag: 'hero-tag-$studentId',
                  child: CircleAvatar(
                    radius: 25,
                    backgroundColor: Colors.green,
                    child: Text(
                      name.isNotEmpty ? name[0].toUpperCase() : '?',
                      style: const TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                        fontSize: 18,
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Text(
                        name,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 5),
                      Text(
                        year,
                        style: const TextStyle(
                          color: Colors.white60,
                          fontSize: 13,
                        ),
                      ),
                      const SizedBox(height: 3),
                      Text(
                        (data['department'] ?? '').toString(),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          color: Colors.green,
                          fontSize: 12,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 10),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 11,
                    vertical: 8,
                  ),
                  decoration: BoxDecoration(
                    color: const Color(0xFF0F3D1D),
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(color: Colors.green.withAlpha(180)),
                  ),
                  child: Text(
                    studentId,
                    style: const TextStyle(
                      color: Colors.green,
                      fontWeight: FontWeight.bold,
                      fontSize: 12,
                    ),
                  ),
                ),
                const SizedBox(width: 3),
                const Icon(
                  Icons.chevron_right,
                  color: Colors.white38,
                  size: 20,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildDepartmentTab(
    List<QueryDocumentSnapshot> allStudents,
    String department,
  ) {
    final departmentStudents = allStudents.where((student) {
      final value = _studentData(student)['department'];
      return value?.toString().trim().toLowerCase() == department.toLowerCase();
    }).toList();

    if (departmentStudents.isEmpty) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(28),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              Image.asset(
                'assets/images/empty_student_placeholder.png',
                height: 200,
                width: 200,
              ),
              const SizedBox(height: 14),
              const Text(
                'No students in this department',
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 6),
              const Text(
                'Students added to this department will appear here.',
                textAlign: TextAlign.center,
                style: TextStyle(color: Colors.white54, fontSize: 13),
              ),
            ],
          ),
        ),
      );
    }

    return ListView.builder(
      physics: const BouncingScrollPhysics(),
      padding: const EdgeInsets.fromLTRB(8, 12, 8, 100),
      itemCount: departmentStudents.length,
      itemBuilder: (context, index) =>
          _buildStudentCard(departmentStudents[index], index),
    );
  }

  Widget _buildDrawer(List<QueryDocumentSnapshot> students) {
    final highScorers =
        students
            .where((student) => _percentageOf(_studentData(student)) > 80)
            .toList()
          ..sort(
            (a, b) => _percentageOf(
              _studentData(b),
            ).compareTo(_percentageOf(_studentData(a))),
          );

    return Drawer(
      backgroundColor: const Color(0xFF080D09),
      child: SafeArea(
        child: Column(
          children: <Widget>[
            UserAccountsDrawerHeader(
              margin: EdgeInsets.zero,
              accountName: Text(
                _authService.currentUser?.displayName ?? 'Student Admin',
                style: const TextStyle(fontWeight: FontWeight.bold),
              ),
              accountEmail: Text(_authService.currentUser?.email ?? ''),
              decoration: BoxDecoration(gradient: appGradient),
              currentAccountPicture: const CircleAvatar(
                backgroundColor: Colors.green,
                child: Icon(
                  Icons.account_circle_outlined,
                  color: Colors.white,
                  size: 42,
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 18, 16, 12),
              child: Container(
                width: double.infinity,
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: const Color(0xFF102016),
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: Colors.green.withAlpha(120)),
                ),
                child: Row(
                  children: <Widget>[
                    const Icon(
                      Icons.groups_2_outlined,
                      color: Colors.green,
                      size: 30,
                    ),
                    const SizedBox(width: 13),
                    const Expanded(
                      child: Text(
                        'Total students added',
                        style: TextStyle(color: Colors.white70, fontSize: 14),
                      ),
                    ),
                    Text(
                      '${students.length}',
                      style: const TextStyle(
                        color: Colors.green,
                        fontSize: 25,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(18, 12, 18, 8),
              child: Row(
                children: <Widget>[
                  const Icon(Icons.emoji_events_outlined, color: Colors.green),
                  const SizedBox(width: 9),
                  const Expanded(
                    child: Text(
                      'Students scoring above 80%',
                      style: TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                  Text(
                    '${highScorers.length}',
                    style: const TextStyle(
                      color: Colors.green,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
            ),
            const Divider(color: Colors.white24, height: 12),
            Expanded(
              child: highScorers.isEmpty
                  ? const Center(
                      child: Padding(
                        padding: EdgeInsets.all(20),
                        child: Text(
                          'No students above 80% yet.',
                          textAlign: TextAlign.center,
                          style: TextStyle(color: Colors.white54),
                        ),
                      ),
                    )
                  : ListView.separated(
                      padding: const EdgeInsets.symmetric(vertical: 4),
                      itemCount: highScorers.length,
                      separatorBuilder: (_, _) =>
                          const Divider(color: Colors.white10, height: 1),
                      itemBuilder: (context, index) {
                        final student = highScorers[index];
                        final data = _studentData(student);
                        final name = (data['name'] ?? 'Unknown').toString();
                        return ListTile(
                          dense: true,
                          leading: CircleAvatar(
                            radius: 17,
                            backgroundColor: const Color(0xFF174A27),
                            child: Text(
                              name.isNotEmpty ? name[0].toUpperCase() : '?',
                              style: const TextStyle(color: Colors.green),
                            ),
                          ),
                          title: Text(
                            name,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(color: Colors.white),
                          ),
                          subtitle: Text(
                            (data['studentId'] ?? '').toString(),
                            style: const TextStyle(color: Colors.white54),
                          ),
                          trailing: Text(
                            '${_percentageOf(data).toStringAsFixed(1)}%',
                            style: const TextStyle(
                              color: Colors.green,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          onTap: () {
                            Navigator.pop(context);
                            _openStudentProfile(student, index);
                          },
                        );
                      },
                    ),
            ),
            const Padding(
              padding: EdgeInsets.all(14),
              child: Text(
                'Student Management',
                style: TextStyle(color: Colors.white30, fontSize: 11),
              ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: _departments.length + 1,
      child: StreamBuilder<QuerySnapshot>(
        stream: _storageService.getStudents(),
        builder: (context, snapshot) {
          final students = snapshot.data?.docs ?? <QueryDocumentSnapshot>[];

          return Scaffold(
            extendBodyBehindAppBar: false,
            appBar: AppBar(
              backgroundColor: Colors.black,
              foregroundColor: Colors.white,
              elevation: 0,
              leading: Builder(
                builder: (context) => IconButton(
                  tooltip: 'Open student overview',
                  onPressed: () => Scaffold.of(context).openDrawer(),
                  icon: const Icon(
                    Icons.school_rounded,
                    color: Colors.green,
                    size: 29,
                  ),
                ),
              ),
              title: const Text(
                'Students',
                style: TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.bold,
                ),
              ),
              actions: <Widget>[
                IconButton(
                  tooltip: 'Account',
                  onPressed: () {
                    Navigator.of(context).push(
                      MaterialPageRoute(builder: (context) => AccountScreen()),
                    );
                  },
                  icon: const Icon(
                    Icons.account_circle_outlined,
                    color: Colors.green,
                    size: 27,
                  ),
                ),
                IconButton(
                  tooltip: 'Exit app',
                  onPressed: () => SystemNavigator.pop(),
                  icon: const Icon(Icons.logout_rounded, color: Colors.white70),
                ),
                const SizedBox(width: 6),
              ],
              bottom: TabBar(
                isScrollable: true,
                tabAlignment: TabAlignment.start,
                indicatorColor: Colors.green,
                indicatorWeight: 3,
                labelColor: Colors.green,
                unselectedLabelColor: Colors.white60,
                labelStyle: const TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 13,
                ),
                tabs: [
                  const Tab(text: 'All Students'),
                  ..._departments.map((department) => Tab(text: department)),
                ],
              ),
            ),
            drawer: _buildDrawer(students),
            body: Container(
              decoration: BoxDecoration(gradient: appGradient),
              child: Builder(
                builder: (context) {
                  if (snapshot.hasError) {
                    return Center(
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: <Widget>[
                          Image.asset(
                            'assets/images/student_fetch_error_placeholder.png',
                            scale: 5,
                          ),
                          const SizedBox(height: 12),
                          const Text(
                            'Something went wrong',
                            style: TextStyle(color: Colors.white),
                          ),
                        ],
                      ),
                    );
                  }

                  if (snapshot.connectionState == ConnectionState.waiting) {
                    return const Center(
                      child: CircularProgressIndicator(color: Colors.green),
                    );
                  }

                  return TabBarView(
                    children: [
                      // All Students Tab
                      students.isEmpty
                          ? Center(
                              child: Row(
                                children: [
                                  Image.asset(
                                    'assets/images/empty_student_placeholder.png',
                                    height: 200,
                                    width: 200,
                                  ),
                                  Text(
                                    'No students added yet',
                                    style: TextStyle(color: Colors.white70),
                                  ),
                                ],
                              ),
                            )
                          : ListView.builder(
                              physics: const BouncingScrollPhysics(),
                              padding: const EdgeInsets.fromLTRB(8, 12, 8, 100),
                              itemCount: students.length,
                              itemBuilder: (context, index) {
                                return _buildStudentCard(
                                  students[index],
                                  index,
                                );
                              },
                            ),

                      // Individual Department Tabs
                      ..._departments.map(
                        (department) =>
                            _buildDepartmentTab(students, department),
                      ),
                    ],
                  );
                },
              ),
            ),
            floatingActionButton: FloatingActionButton.extended(
              backgroundColor: Colors.green,
              foregroundColor: Colors.black,
              elevation: 5,
              onPressed: () {
                Navigator.of(context).push(
                  MaterialPageRoute(builder: (context) => AddStudentScreen()),
                );
              },
              icon: const Icon(Icons.add),
              label: const Text(
                'Add student',
                style: TextStyle(fontWeight: FontWeight.bold),
              ),
            ),
          );
        },
      ),
    );
  }
}
