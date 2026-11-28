import 'package:material_ui/material_ui.dart';
import 'edit_student.dart';
import 'student_analyse.dart';

class StudentProfileScreen extends StatelessWidget {
  final String name;
  final String department;
  final String studentId;
  final String year;
  final String dob;
  final String email;
  final String phone;
  final String createdAt;
  final String heroTag;
  final String avatarCharacter;
  final Map<String, dynamic> marks;

  const StudentProfileScreen({
    required this.name,
    required this.department,
    required this.studentId,
    required this.year,
    required this.dob,
    required this.email,
    required this.phone,
    required this.createdAt,
    required this.heroTag,
    required this.avatarCharacter,
    this.marks = const {},
    super.key,
  });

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

  // Format Firestore date into dd MMM yyyy.
  String get formattedCreatedAt {
    DateTime? date = DateTime.tryParse(createdAt.trim());

    // Support Unix timestamps supplied as strings.
    if (date == null) {
      final timestamp = int.tryParse(createdAt.trim());

      if (timestamp != null) {
        date = DateTime.fromMillisecondsSinceEpoch(
          timestamp.abs() < 100000000000 ? timestamp * 1000 : timestamp,
        );
      }
    }

    if (date == null) {
      return createdAt;
    }

    date = date.toLocal();

    const months = [
      'Jan',
      'Feb',
      'Mar',
      'Apr',
      'May',
      'Jun',
      'Jul',
      'Aug',
      'Sep',
      'Oct',
      'Nov',
      'Dec',
    ];

    final day = date.day.toString().padLeft(2, '0');

    return '$day ${months[date.month - 1]} ${date.year}';
  }

  @override
  Widget build(BuildContext context) {
    final double topInset = MediaQuery.of(context).padding.top;

    return Scaffold(
      extendBody: true,
      backgroundColor: const Color(0xFF050505),
      body: Container(
        decoration: BoxDecoration(gradient: appGradient),
        child: CustomScrollView(
          physics: const BouncingScrollPhysics(),
          slivers: <Widget>[
            // COLLAPSING PROFILE HEADER
            SliverPersistentHeader(
              pinned: true,
              delegate: StudentProfileHeaderDelegate(
                name: name,
                createdAt: formattedCreatedAt,
                heroTag: heroTag,
                avatarCharacter: avatarCharacter,
                gradient: appGradient,
                topInset: topInset,
                onBack: () {
                  Navigator.of(context).pop();
                },
                onEdit: () async {
                  final updated = await Navigator.of(context).push<bool>(
                    MaterialPageRoute(
                      builder: (_) => EditStudentScreen(
                        name: name,
                        department: department,
                        studentId: studentId,
                        year: year,
                        dob: dob,
                        email: email,
                        phone: phone,
                        heroTag: heroTag,
                        marks: marks,
                      ),
                    ),
                  );

                  if (updated == true && context.mounted) {
                    Navigator.of(context).pop();
                  }
                },
              ),
            ),

            // STUDENT INFORMATION
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(18, 18, 18, 30),
                child: Column(
                  children: <Widget>[
                    informationTile(
                      Icons.badge_outlined,
                      "Student ID",
                      studentId,
                    ),
                    informationTile(
                      Icons.school_outlined,
                      "Department",
                      department,
                    ),
                    informationTile(
                      Icons.calendar_today_outlined,
                      "Year",
                      year,
                    ),
                    informationTile(Icons.cake_outlined, "Date of Birth", dob),
                    informationTile(Icons.email_outlined, "Email", email),
                    informationTile(Icons.phone_outlined, "Phone", phone),
                    const SizedBox(height: 12),
                    _marksSummary(),
                    const SizedBox(height: 18),
                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton.icon(
                        onPressed: () {
                          Navigator.of(context).push(
                            MaterialPageRoute(
                              builder: (_) => StudentAnalyseScreen(
                                studentName: name,
                                studentId: studentId,
                                marks: marks,
                              ),
                            ),
                          );
                        },
                        icon: const Icon(Icons.analytics_outlined),
                        label: const Text(
                          'View Student Analytics and Statistics',
                        ),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.green,
                          foregroundColor: Colors.white,
                          padding: const EdgeInsets.symmetric(vertical: 16),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(14),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _marksSummary() {
    final subjects = [
      'subject1',
      'subject2',
      'subject3',
      'subject4',
      'subject5',
    ];
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        gradient: appGradient,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.green.shade700),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Subject Marks',
            style: TextStyle(
              color: Colors.white,
              fontSize: 16,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 12),
          for (final subject in subjects)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 5),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    subject.toUpperCase(),
                    style: const TextStyle(color: Colors.white70),
                  ),
                  Text(
                    '${marks[subject] ?? 'Not entered'} / 100',
                    style: const TextStyle(
                      color: Colors.green,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }

  // INFORMATION CARD
  Widget informationTile(IconData icon, String title, String value) {
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.symmetric(vertical: 8),
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 15),
      decoration: BoxDecoration(
        gradient: appGradient,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.green.shade700, width: 1),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: <Widget>[
          // ICON
          Container(
            height: 46,
            width: 46,
            decoration: BoxDecoration(
              color: const Color.fromARGB(134, 0, 103, 3),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(icon, color: Colors.green, size: 23),
          ),

          const SizedBox(width: 15),

          // INFORMATION
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: <Widget>[
                Text(
                  title,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                  ),
                ),

                const SizedBox(height: 6),

                Text(
                  value,
                  softWrap: true,
                  style: const TextStyle(
                    color: Colors.green,
                    fontSize: 14,
                    fontWeight: FontWeight.w500,
                    height: 1.35,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// CUSTOM COLLAPSING STUDENT PROFILE HEADER

class StudentProfileHeaderDelegate extends SliverPersistentHeaderDelegate {
  final String name;
  final String createdAt;
  final String heroTag;
  final String avatarCharacter;
  final Map<String, dynamic> marks;
  final LinearGradient gradient;
  final double topInset;
  final VoidCallback onBack;
  final VoidCallback onEdit;

  StudentProfileHeaderDelegate({
    required this.name,
    required this.createdAt,
    required this.heroTag,
    required this.avatarCharacter,
    this.marks = const {},
    required this.gradient,
    required this.topInset,
    required this.onBack,
    required this.onEdit,
  });

  @override
  double get maxExtent => topInset + 290;

  @override
  double get minExtent => topInset + 72;

  double interpolate(double start, double end, double progress) {
    return start + (end - start) * progress;
  }

  @override
  Widget build(
    BuildContext context,
    double shrinkOffset,
    bool overlapsContent,
  ) {
    final double width = MediaQuery.of(context).size.width;

    final double progress = (shrinkOffset / (maxExtent - minExtent)).clamp(
      0.0,
      1.0,
    );

    // AVATAR SIZE
    final double avatarRadius = interpolate(56, 20, progress);

    // AVATAR POSITION
    final double avatarLeft = interpolate((width - 112) / 2, 56, progress);

    final double avatarTop = interpolate(topInset + 48, topInset + 8, progress);

    // NAME POSITION
    final double nameTop = interpolate(topInset + 165, topInset + 22, progress);

    final double nameLeftPadding = interpolate(0, 108, progress);

    final double nameRightPadding = interpolate(0, 52, progress);

    // ADDED ON VISIBILITY
    final double addedOpacity = (1.0 - (progress * 2)).clamp(0.0, 1.0);

    return Container(
      decoration: BoxDecoration(
        gradient: gradient,
        border: Border(
          bottom: BorderSide(color: Colors.green.shade900, width: 0.5),
        ),
      ),
      child: ClipRect(
        child: Stack(
          clipBehavior: Clip.hardEdge,
          children: <Widget>[
            // BACK BUTTON
            Positioned(
              left: 0,
              top: topInset + 2,
              child: SizedBox(
                width: 48,
                height: 48,
                child: IconButton(
                  onPressed: onBack,
                  icon: const Icon(Icons.arrow_back, color: Colors.white),
                ),
              ),
            ),

            // EDIT BUTTON
            Positioned(
              right: 0,
              top: topInset + 2,
              child: SizedBox(
                width: 48,
                height: 48,
                child: IconButton(
                  tooltip: 'Edit student',
                  onPressed: onEdit,
                  icon: const Icon(Icons.edit_outlined, color: Colors.green),
                ),
              ),
            ),

            // ANIMATED HERO AVATAR
            Positioned(
              left: avatarLeft,
              top: avatarTop,
              child: Hero(
                tag: heroTag,
                child: CircleAvatar(
                  radius: avatarRadius,
                  backgroundColor: const Color(0xFF43A047),
                  child: Text(
                    avatarCharacter,
                    style: TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                      fontSize: avatarRadius * 0.83,
                    ),
                  ),
                ),
              ),
            ),

            // ANIMATED STUDENT NAME
            Positioned(
              left: 0,
              right: 0,
              top: nameTop,
              child: Padding(
                padding: EdgeInsets.only(
                  left: nameLeftPadding,
                  right: nameRightPadding,
                ),
                child: Align(
                  alignment: Alignment.lerp(
                    Alignment.center,
                    Alignment.centerLeft,
                    progress,
                  )!,
                  child: Text(
                    name,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: interpolate(24, 18, progress),
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ),
            ),

            // ADDED ON DATE
            Positioned(
              left: 0,
              right: 0,
              top: topInset + 230,
              child: IgnorePointer(
                child: Opacity(
                  opacity: addedOpacity,
                  child: Center(
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 14,
                        vertical: 8,
                      ),
                      decoration: BoxDecoration(
                        color: const Color(0xFF0F3D1D),
                        borderRadius: BorderRadius.circular(50),
                        border: Border.all(color: Colors.green),
                      ),
                      child: Text(
                        'Added on: $createdAt',
                        style: const TextStyle(
                          fontSize: 14,
                          color: Colors.green,
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  bool shouldRebuild(covariant StudentProfileHeaderDelegate oldDelegate) {
    return oldDelegate.name != name ||
        oldDelegate.createdAt != createdAt ||
        oldDelegate.heroTag != heroTag ||
        oldDelegate.avatarCharacter != avatarCharacter ||
        oldDelegate.topInset != topInset;
  }
}
