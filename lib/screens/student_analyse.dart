import 'dart:math' as math;
import 'package:material_ui/material_ui.dart';

class StudentAnalyseScreen extends StatelessWidget {
  final String studentName;
  final String studentId;
  final Map<String, dynamic> marks;

  const StudentAnalyseScreen({
    super.key,
    required this.studentName,
    required this.studentId,
    required this.marks,
  });

  static const LinearGradient _gradient = LinearGradient(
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
  static const List<String> _subjects = [
    'subject1',
    'subject2',
    'subject3',
    'subject4',
    'subject5',
  ];

  int _mark(String subject) =>
      (num.tryParse(marks[subject]?.toString() ?? '') ?? 0)
          .round()
          .clamp(0, 100)
          .toInt();
  double get _average =>
      _subjects.map(_mark).reduce((a, b) => a + b) / _subjects.length;
  String get _grade => _average >= 85
      ? 'Excellent'
      : _average >= 70
      ? 'Good'
      : _average >= 50
      ? 'Moderate'
      : 'Poor';
  Color get _gradeColor => _average >= 85
      ? Colors.greenAccent
      : _average >= 70
      ? Colors.lightGreen
      : _average >= 50
      ? Colors.orangeAccent
      : Colors.redAccent;

  @override
  Widget build(BuildContext context) {
    final total = _subjects.map(_mark).reduce((a, b) => a + b);
    return Scaffold(
      backgroundColor: const Color(0xFF050505),
      appBar: AppBar(
        backgroundColor: const Color(0xFF080B08),
        foregroundColor: Colors.white,
        title: const Text(
          'Student Analytics',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
      ),
      body: Container(
        decoration: const BoxDecoration(gradient: _gradient),
        child: ListView(
          padding: const EdgeInsets.all(18),
          children: [
            Text(
              studentName,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 24,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 5),
            Text(
              'Student ID: $studentId',
              style: const TextStyle(color: Colors.green, fontSize: 14),
            ),
            const SizedBox(height: 20),
            _panel(
              child: Column(
                children: [
                  const Align(
                    alignment: Alignment.centerLeft,
                    child: Text(
                      'Overall performance',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 17,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                  const SizedBox(height: 20),
                  SizedBox(
                    width: 180,
                    height: 180,
                    child: CustomPaint(
                      painter: _RingPainter(
                        progress: _average / 100,
                        color: _gradeColor,
                      ),
                      child: Center(
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(
                              '${_average.toStringAsFixed(1)}%',
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 30,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            const Text(
                              'Average',
                              style: TextStyle(
                                color: Colors.white60,
                                fontSize: 13,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 15),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 18,
                      vertical: 9,
                    ),
                    decoration: BoxDecoration(
                      color: _gradeColor.withAlpha(35),
                      borderRadius: BorderRadius.circular(30),
                      border: Border.all(color: _gradeColor),
                    ),
                    child: Text(
                      _grade,
                      style: TextStyle(
                        color: _gradeColor,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(
                  child: _statCard(
                    'Total marks',
                    '$total / 500',
                    Icons.assignment_outlined,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: _statCard('Subjects', '5', Icons.menu_book_outlined),
                ),
              ],
            ),
            const SizedBox(height: 16),
            _panel(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Subject-wise performance',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 17,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 20),
                  for (final subject in _subjects) ...[
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          subject.toUpperCase(),
                          style: const TextStyle(
                            color: Colors.white70,
                            fontSize: 13,
                          ),
                        ),
                        Text(
                          '${_mark(subject)} / 100',
                          style: const TextStyle(
                            color: Colors.green,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    ClipRRect(
                      borderRadius: BorderRadius.circular(20),
                      child: LinearProgressIndicator(
                        value: _mark(subject) / 100,
                        minHeight: 11,
                        backgroundColor: Colors.white12,
                        valueColor: AlwaysStoppedAnimation<Color>(
                          _mark(subject) >= 85
                              ? Colors.greenAccent
                              : _mark(subject) >= 70
                              ? Colors.lightGreen
                              : _mark(subject) >= 50
                              ? Colors.orangeAccent
                              : Colors.redAccent,
                        ),
                      ),
                    ),
                    const SizedBox(height: 17),
                  ],
                ],
              ),
            ),
            const SizedBox(height: 16),
            _panel(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Marks comparison',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 17,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 18),
                  SizedBox(
                    height: 190,
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                      children: [
                        for (final subject in _subjects)
                          Expanded(
                            child: Padding(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 5,
                              ),
                              child: Column(
                                mainAxisAlignment: MainAxisAlignment.end,
                                children: [
                                  Text(
                                    '${_mark(subject)}',
                                    style: const TextStyle(
                                      color: Colors.white70,
                                      fontSize: 11,
                                    ),
                                  ),
                                  const SizedBox(height: 6),
                                  Container(
                                    height: 130 * _mark(subject) / 100,
                                    decoration: BoxDecoration(
                                      gradient: const LinearGradient(
                                        colors: [
                                          Color(0xFF2E7D32),
                                          Color(0xFF81C784),
                                        ],
                                        begin: Alignment.bottomCenter,
                                        end: Alignment.topCenter,
                                      ),
                                      borderRadius: const BorderRadius.vertical(
                                        top: Radius.circular(8),
                                      ),
                                    ),
                                  ),
                                  const SizedBox(height: 8),
                                  Text(
                                    'S${_subjects.indexOf(subject) + 1}',
                                    style: const TextStyle(
                                      color: Colors.white60,
                                      fontSize: 12,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 18),
            Text(
              'Performance is calculated from the five subject marks entered for this student.',
              style: TextStyle(
                color: Colors.white.withAlpha(150),
                fontSize: 12,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 20),
          ],
        ),
      ),
    );
  }

  Widget _panel({required Widget child}) => Container(
    width: double.infinity,
    padding: const EdgeInsets.all(18),
    decoration: BoxDecoration(
      gradient: _gradient,
      borderRadius: BorderRadius.circular(18),
      border: Border.all(color: Colors.green.shade800),
      boxShadow: [
        BoxShadow(
          color: Colors.black.withAlpha(70),
          blurRadius: 14,
          offset: const Offset(0, 7),
        ),
      ],
    ),
    child: child,
  );

  Widget _statCard(String title, String value, IconData icon) => _panel(
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon, color: Colors.green, size: 25),
        const SizedBox(height: 12),
        Text(
          value,
          style: const TextStyle(
            color: Colors.white,
            fontSize: 19,
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          title,
          style: const TextStyle(color: Colors.white60, fontSize: 12),
        ),
      ],
    ),
  );
}

class _RingPainter extends CustomPainter {
  final double progress;
  final Color color;
  const _RingPainter({required this.progress, required this.color});
  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = (math.min(size.width, size.height) / 2 - 12).toDouble();
    final rect = Rect.fromCircle(center: center, radius: radius);
    final base = Paint()
      ..color = Colors.white12
      ..style = PaintingStyle.stroke
      ..strokeWidth = 13
      ..strokeCap = StrokeCap.round;
    final value = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 13
      ..strokeCap = StrokeCap.round;
    canvas.drawArc(rect, -math.pi / 2, math.pi * 2, false, base);
    canvas.drawArc(
      rect,
      -math.pi / 2,
      math.pi * 2 * progress.clamp(0, 1).toDouble(),
      false,
      value,
    );
  }

  @override
  bool shouldRepaint(covariant _RingPainter oldDelegate) =>
      oldDelegate.progress != progress || oldDelegate.color != color;
}
