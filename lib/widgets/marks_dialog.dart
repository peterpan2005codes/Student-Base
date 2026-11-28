import 'package:material_ui/material_ui.dart';

const List<String> studentSubjects = [
  'subject1',
  'subject2',
  'subject3',
  'subject4',
  'subject5',
];

Future<Map<String, int>?> showMarksDialog(
  BuildContext context, {
  Map<String, dynamic> initialMarks = const {},
}) async {
  final controllers = <String, TextEditingController>{
    for (final subject in studentSubjects)
      subject: TextEditingController(
        text: initialMarks[subject]?.toString() ?? '',
      ),
  };
  final formKey = GlobalKey<FormState>();
  try {
    return await showDialog<Map<String, int>>(
      context: context,
      barrierDismissible: false,
      builder: (dialogContext) => AlertDialog(
        backgroundColor: const Color(0xFF080B08),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
          side: const BorderSide(color: Colors.green),
        ),
        title: const Text(
          'Enter Student Marks',
          style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
        ),
        content: Form(
          key: formKey,
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                for (final subject in studentSubjects) ...[
                  TextFormField(
                    controller: controllers[subject],
                    keyboardType: const TextInputType.numberWithOptions(
                      decimal: false,
                    ),
                    style: const TextStyle(color: Colors.white),
                    cursorColor: Colors.green,
                    decoration: InputDecoration(
                      labelText: subject.toUpperCase(),
                      labelStyle: const TextStyle(color: Colors.green),
                      hintText: 'Enter marks (0–100)',
                      hintStyle: const TextStyle(color: Colors.white38),
                      enabledBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(10),
                        borderSide: const BorderSide(color: Colors.white38),
                      ),
                      focusedBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(10),
                        borderSide: const BorderSide(
                          color: Colors.green,
                          width: 1.5,
                        ),
                      ),
                    ),
                    validator: (value) {
                      final mark = int.tryParse((value ?? '').trim());
                      if (mark == null) return 'Enter a whole number';
                      if (mark < 0 || mark > 100)
                        return 'Marks must be between 0 and 100';
                      return null;
                    },
                  ),
                  const SizedBox(height: 14),
                ],
              ],
            ),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: const Text(
              'Cancel',
              style: TextStyle(color: Colors.white70),
            ),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.green,
              foregroundColor: Colors.white,
            ),
            onPressed: () {
              if (!formKey.currentState!.validate()) return;
              Navigator.pop(dialogContext, {
                for (final subject in studentSubjects)
                  subject: int.parse(controllers[subject]!.text.trim()),
              });
            },
            child: const Text('Save Marks'),
          ),
        ],
      ),
    );
  } finally {
    for (final controller in controllers.values) {
      controller.dispose();
    }
  }
}
