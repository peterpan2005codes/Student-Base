import 'dart:math' as math;
import 'package:material_ui/material_ui.dart';

class StudentAnalyseScreen extends StatelessWidget {
  final String name;
  final String studentId;
  final String department;
  final String year;
  final Map<String, int> marks;

  const StudentAnalyseScreen({
    super.key,
    required this.name,
    required this.studentId,
    required this.department,
    required this.year,
    required this.marks,
  });

  static const LinearGradient appGradient = LinearGradient(
    colors: [
      Color(0xFF050505),
      Color(0xFF080B08),
      Color(0xFF0B120D),
      Color(0xFF0F1A12),
      Color(0xFF16261A),
    ],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  static const List<String> subjects = [
    'Subject 1',
    'Subject 2',
    'Subject 3',
    'Subject 4',
    'Subject 5',
  ];

  // PERFORMANCE GRADE
  String getGrade(double percentage) {
    if (percentage >= 85) return 'Excellent';
    if (percentage >= 70) return 'Good';
    if (percentage >= 50) return 'Moderate';
    return 'Poor';
  }

  Color getGradeColor(double percentage) {
    if (percentage >= 85) return Colors.greenAccent;
    if (percentage >= 70) return Colors.lightBlueAccent;
    if (percentage >= 50) return Colors.orangeAccent;
    return Colors.redAccent;
  }

  int getMark(String subject) {
    return (marks[subject] ?? 0).clamp(0, 100).toInt();
  }

  @override
  Widget build(BuildContext context) {
    final totalMarks = subjects.fold<int>(
      0,
      (sum, subject) => sum + getMark(subject),
    );

    final average = totalMarks / subjects.length;

    final percentage = average;

    final grade = getGrade(percentage);
    final gradeColor = getGradeColor(percentage);

    final passedSubjects = subjects
        .where((subject) => getMark(subject) >= 50)
        .length;

    return Scaffold(
      backgroundColor: const Color(0xFF050505),
      appBar: AppBar(
        backgroundColor: Colors.black,
        foregroundColor: Colors.white,
        elevation: 0,
        title: const Text(
          'Student Analytics',
          style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
        ),
      ),
      body: Container(
        decoration: const BoxDecoration(gradient: appGradient),
        child: SafeArea(
          child: SingleChildScrollView(
            physics: const BouncingScrollPhysics(),
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // STUDENT HEADER
                _studentHeader(),

                const SizedBox(height: 22),

                // OVERALL PERFORMANCE
                _sectionTitle('Overall Performance'),

                const SizedBox(height: 14),

                _overallCard(average, totalMarks, grade, gradeColor),

                const SizedBox(height: 25),

                // STATISTICS
                _sectionTitle('Academic Statistics'),

                const SizedBox(height: 14),

                Row(
                  children: [
                    Expanded(
                      child: _statCard(
                        'Total Marks',
                        '$totalMarks / 500',
                        Icons.assessment_outlined,
                        Colors.greenAccent,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: _statCard(
                        'Average',
                        '${average.toStringAsFixed(1)}%',
                        Icons.trending_up,
                        Colors.lightBlueAccent,
                      ),
                    ),
                  ],
                ),

                const SizedBox(height: 12),

                Row(
                  children: [
                    Expanded(
                      child: _statCard(
                        'Subjects Passed',
                        '$passedSubjects / 5',
                        Icons.check_circle_outline,
                        Colors.greenAccent,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: _statCard(
                        'Performance',
                        grade,
                        Icons.workspace_premium_outlined,
                        gradeColor,
                      ),
                    ),
                  ],
                ),

                const SizedBox(height: 25),

                // SUBJECT PERFORMANCE
                _sectionTitle('Subject-wise Performance'),

                const SizedBox(height: 14),

                ...subjects.map((subject) {
                  final mark = getMark(subject);
                  final color = getGradeColor(mark.toDouble());

                  return _subjectCard(subject, mark, color);
                }),

                const SizedBox(height: 25),

                // BAR GRAPH
                _sectionTitle('Marks Comparison'),

                const SizedBox(height: 14),

                _barChart(),

                const SizedBox(height: 25),

                // ACADEMIC PROGRESS
                _sectionTitle('Academic Progress'),

                const SizedBox(height: 14),

                _progressCard(average, grade, gradeColor, passedSubjects),

                const SizedBox(height: 25),

                Center(
                  child: Text(
                    'Student Academic Analytics',
                    style: TextStyle(
                      color: Colors.green.shade400,
                      fontSize: 13,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ),

                const SizedBox(height: 20),
              ],
            ),
          ),
        ),
      ),
    );
  }

  // STUDENT HEADER
  Widget _studentHeader() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Color(0xFF102014), Color(0xFF16261A), Color(0xFF0B120D)],
        ),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: Colors.green.shade800),
      ),
      child: Row(
        children: [
          CircleAvatar(
            radius: 30,
            backgroundColor: Colors.green,
            child: Text(
              name.isNotEmpty ? name[0].toUpperCase() : '?',
              style: const TextStyle(
                fontSize: 25,
                color: Colors.white,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),

          const SizedBox(width: 15),

          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  name,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 19,
                    fontWeight: FontWeight.bold,
                  ),
                ),

                const SizedBox(height: 5),

                Text(
                  'ID: $studentId',
                  style: const TextStyle(color: Colors.green, fontSize: 13),
                ),

                const SizedBox(height: 4),

                Text(
                  '$department • $year',
                  style: const TextStyle(color: Colors.white60, fontSize: 12),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // SECTION TITLE
  Widget _sectionTitle(String title) {
    return Row(
      children: [
        Container(
          height: 23,
          width: 4,
          decoration: BoxDecoration(
            color: Colors.green,
            borderRadius: BorderRadius.circular(5),
          ),
        ),

        const SizedBox(width: 10),

        Text(
          title,
          style: const TextStyle(
            color: Colors.white,
            fontSize: 18,
            fontWeight: FontWeight.bold,
          ),
        ),
      ],
    );
  }

  // OVERALL PERFORMANCE CARD
  Widget _overallCard(
    double average,
    int total,
    String grade,
    Color gradeColor,
  ) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Color(0xFF080B08), Color(0xFF16261A)],
        ),
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: Colors.green.shade800),
      ),
      child: Column(
        children: [
          const Text(
            'Overall Academic Score',
            style: TextStyle(color: Colors.white70, fontSize: 15),
          ),

          const SizedBox(height: 22),

          SizedBox(
            height: 185,
            width: 185,
            child: Stack(
              alignment: Alignment.center,
              children: [
                CustomPaint(
                  size: const Size(185, 185),
                  painter: CircleProgressPainter(
                    progress: average / 100,
                    progressColor: gradeColor,
                  ),
                ),

                Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      '${average.toStringAsFixed(1)}%',
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 32,
                        fontWeight: FontWeight.bold,
                      ),
                    ),

                    const SizedBox(height: 5),

                    const Text(
                      'Overall Score',
                      style: TextStyle(color: Colors.white54, fontSize: 12),
                    ),
                  ],
                ),
              ],
            ),
          ),

          const SizedBox(height: 20),

          Container(
            padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 10),
            decoration: BoxDecoration(
              color: gradeColor.withAlpha(30),
              borderRadius: BorderRadius.circular(30),
              border: Border.all(color: gradeColor),
            ),
            child: Text(
              grade,
              style: TextStyle(
                color: gradeColor,
                fontSize: 16,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),

          const SizedBox(height: 15),

          Text(
            'Total: $total / 500',
            style: const TextStyle(color: Colors.white70, fontSize: 14),
          ),
        ],
      ),
    );
  }

  // STATISTICS CARD
  Widget _statCard(String title, String value, IconData icon, Color color) {
    return Container(
      padding: const EdgeInsets.all(15),
      decoration: BoxDecoration(
        color: const Color(0xFF101810),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.green.shade900),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: color, size: 27),

          const SizedBox(height: 13),

          Text(
            value,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 18,
              fontWeight: FontWeight.bold,
            ),
          ),

          const SizedBox(height: 5),

          Text(
            title,
            style: const TextStyle(color: Colors.white54, fontSize: 12),
          ),
        ],
      ),
    );
  }

  // SUBJECT-WISE PERFORMANCE CARD
  Widget _subjectCard(String subject, int mark, Color color) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: const Color(0xFF101810),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.green.shade900),
      ),
      child: Row(
        children: [
          SizedBox(
            height: 65,
            width: 65,
            child: Stack(
              alignment: Alignment.center,
              children: [
                CustomPaint(
                  size: const Size(65, 65),
                  painter: CircleProgressPainter(
                    progress: mark / 100,
                    progressColor: color,
                    strokeWidth: 6,
                  ),
                ),

                Text(
                  '$mark',
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(width: 15),

          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  subject,
                  style: const TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                    fontSize: 15,
                  ),
                ),

                const SizedBox(height: 7),

                ClipRRect(
                  borderRadius: BorderRadius.circular(10),
                  child: LinearProgressIndicator(
                    value: mark / 100,
                    minHeight: 7,
                    backgroundColor: Colors.white12,
                    valueColor: AlwaysStoppedAnimation<Color>(color),
                  ),
                ),

                const SizedBox(height: 7),

                Text(
                  getGrade(mark.toDouble()),
                  style: TextStyle(
                    color: color,
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ),

          Text(
            '$mark/100',
            style: const TextStyle(
              color: Colors.white,
              fontWeight: FontWeight.bold,
              fontSize: 14,
            ),
          ),
        ],
      ),
    );
  }

  // SUBJECT BAR CHART
  Widget _barChart() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(12, 20, 12, 15),
      decoration: BoxDecoration(
        color: const Color(0xFF101810),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: Colors.green.shade900),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Subject Marks Distribution',
            style: TextStyle(color: Colors.white70, fontSize: 14),
          ),

          const SizedBox(height: 25),

          SizedBox(
            height: 195,
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: subjects.map((subject) {
                final mark = getMark(subject);
                final color = getGradeColor(mark.toDouble());

                return Expanded(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 4),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.end,
                      children: [
                        Text(
                          '$mark',
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 11,
                            fontWeight: FontWeight.bold,
                          ),
                        ),

                        const SizedBox(height: 7),

                        Expanded(
                          child: Align(
                            alignment: Alignment.bottomCenter,
                            child: FractionallySizedBox(
                              heightFactor: mark / 100,
                              child: Container(
                                width: 24,
                                decoration: BoxDecoration(
                                  color: color,
                                  borderRadius: const BorderRadius.vertical(
                                    top: Radius.circular(8),
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ),

                        const SizedBox(height: 9),

                        Text(
                          'S${subjects.indexOf(subject) + 1}',
                          style: const TextStyle(
                            color: Colors.white70,
                            fontSize: 11,
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              }).toList(),
            ),
          ),

          const SizedBox(height: 15),

          const Center(
            child: Text(
              'Subject-wise marks out of 100',
              style: TextStyle(color: Colors.white54, fontSize: 11),
            ),
          ),
        ],
      ),
    );
  }

  // ACADEMIC PROGRESS CARD
  Widget _progressCard(
    double average,
    String grade,
    Color gradeColor,
    int passedSubjects,
  ) {
    String message;

    if (average >= 85) {
      message = 'Outstanding academic performance! Keep it up.';
    } else if (average >= 70) {
      message = 'Good academic performance. Keep improving.';
    } else if (average >= 50) {
      message = 'Moderate performance. More practice is recommended.';
    } else {
      message = 'Needs improvement. Focus on weaker subjects.';
    }

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Color(0xFF102014), Color(0xFF16261A)],
        ),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: Colors.green.shade800),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(
                Icons.insights_outlined,
                color: Colors.green,
                size: 25,
              ),

              const SizedBox(width: 10),

              const Expanded(
                child: Text(
                  'Performance Overview',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ],
          ),

          const SizedBox(height: 18),

          Text(
            'Current Grade: $grade',
            style: TextStyle(
              color: gradeColor,
              fontWeight: FontWeight.bold,
              fontSize: 16,
            ),
          ),

          const SizedBox(height: 12),

          Text(
            'Subjects passed: $passedSubjects out of 5',
            style: const TextStyle(color: Colors.white70, fontSize: 14),
          ),

          const SizedBox(height: 15),

          ClipRRect(
            borderRadius: BorderRadius.circular(10),
            child: LinearProgressIndicator(
              value: average / 100,
              minHeight: 10,
              backgroundColor: Colors.white12,
              valueColor: AlwaysStoppedAnimation<Color>(gradeColor),
            ),
          ),

          const SizedBox(height: 15),

          Text(
            message,
            style: const TextStyle(
              color: Colors.white70,
              fontSize: 14,
              height: 1.5,
            ),
          ),
        ],
      ),
    );
  }
}

// CIRCULAR PROGRESS PAINTER
class CircleProgressPainter extends CustomPainter {
  final double progress;
  final Color progressColor;
  final double strokeWidth;

  CircleProgressPainter({
    required this.progress,
    required this.progressColor,
    this.strokeWidth = 9,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);

    final radius = (size.width - strokeWidth) / 2;

    final backgroundPaint = Paint()
      ..color = Colors.white12
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth
      ..strokeCap = StrokeCap.round;

    final progressPaint = Paint()
      ..color = progressColor
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth
      ..strokeCap = StrokeCap.round;

    canvas.drawCircle(center, radius, backgroundPaint);

    canvas.drawArc(
      Rect.fromCircle(center: center, radius: radius),
      -math.pi / 2,
      2 * math.pi * progress.clamp(0.0, 1.0),
      false,
      progressPaint,
    );
  }

  @override
  bool shouldRepaint(covariant CircleProgressPainter oldDelegate) {
    return oldDelegate.progress != progress ||
        oldDelegate.progressColor != progressColor ||
        oldDelegate.strokeWidth != strokeWidth;
  }
}
