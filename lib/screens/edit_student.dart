import 'package:material_ui/material_ui.dart';
import '../service/storage_service.dart';
import '../widgets/marks_dialog.dart';

/// Edit form for a student stored under:
/// users/{currentUserUid}/students/{studentId}
///
/// The studentId is intentionally read-only because it is also the Firestore
/// document ID in this project.
class EditStudentScreen extends StatefulWidget {
  final String name;
  final String department;
  final String studentId;
  final String year;
  final String dob;
  final String email;
  final String phone;
  final String heroTag;
  final Map<String, dynamic> marks;

  const EditStudentScreen({
    super.key,
    required this.name,
    required this.department,
    required this.studentId,
    required this.year,
    required this.dob,
    required this.email,
    required this.phone,
    required this.heroTag,
    this.marks = const {},
  });

  @override
  State<EditStudentScreen> createState() => _EditStudentScreenState();
}

class _EditStudentScreenState extends State<EditStudentScreen> {
  final _formKey = GlobalKey<FormState>();
  final StorageService _storageService = StorageService();

  late final TextEditingController _nameController;
  late final TextEditingController _dobController;
  late final TextEditingController _emailController;
  late final TextEditingController _phoneController;

  final List<String> _departments = const [
    'Computer Science',
    'Information Technology',
    'Electronics',
    'Mechanical',
    'Civil',
    'Electrical',
    'Artificial Intelligence',
  ];

  final List<String> _years = const [
    '1st year',
    '2nd year',
    '3rd year',
    '4th year',
  ];

  late String? _selectedDepartment;
  late String? _selectedYear;
  bool _isSaving = false;
  late Map<String, int> _marks;

  Future<void> _editMarks() async {
    final result = await showMarksDialog(context, initialMarks: _marks);
    if (result != null && mounted) setState(() => _marks = result);
  }

  static const LinearGradient _appGradient = LinearGradient(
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

  @override
  void initState() {
    super.initState();

    // Populate the form with the values passed from the student details screen.
    _nameController = TextEditingController(text: widget.name);
    _dobController = TextEditingController(text: widget.dob);
    _emailController = TextEditingController(text: widget.email);
    _phoneController = TextEditingController(text: widget.phone);

    // Retain existing values even if they are not in the current dropdown list.
    _selectedDepartment = widget.department;
    _selectedYear = widget.year;
    _marks = {
      for (final key in studentSubjects)
        key: int.tryParse(widget.marks[key]?.toString() ?? '') ?? 0,
    };
  }

  @override
  void dispose() {
    _nameController.dispose();
    _dobController.dispose();
    _emailController.dispose();
    _phoneController.dispose();
    super.dispose();
  }

  void _showMessage(String message, Color color) {
    if (!mounted) return;

    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(message),
          behavior: SnackBarBehavior.floating,
          margin: const EdgeInsets.all(16),
          duration: const Duration(seconds: 3),
          backgroundColor: color.withAlpha(230),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
          ),
        ),
      );
  }

  InputDecoration _inputDecoration({
    required String hint,
    required IconData icon,
    Widget? suffixIcon,
  }) {
    return InputDecoration(
      hintText: hint,
      hintStyle: const TextStyle(color: Colors.white38),
      prefixIcon: Icon(icon, color: Colors.white54),
      suffixIcon: suffixIcon,
      filled: true,
      fillColor: const Color(0xFF101610).withAlpha(150),
      contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 16),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(10),
        borderSide: const BorderSide(color: Colors.white54),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(10),
        borderSide: const BorderSide(color: Colors.green, width: 1.5),
      ),
      errorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(10),
        borderSide: const BorderSide(color: Colors.redAccent),
      ),
      focusedErrorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(10),
        borderSide: const BorderSide(color: Colors.redAccent, width: 1.5),
      ),
    );
  }

  Widget _field({
    required String label,
    required String hint,
    required IconData icon,
    required TextEditingController controller,
    TextInputType keyboardType = TextInputType.text,
    String? Function(String?)? validator,
    bool readOnly = false,
    Widget? suffixIcon,
    String? helperText,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          '$label:',
          style: const TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.bold,
            fontSize: 15,
          ),
        ),
        const SizedBox(height: 10),
        TextFormField(
          controller: controller,
          readOnly: readOnly,
          keyboardType: keyboardType,
          textInputAction: TextInputAction.next,
          cursorColor: Colors.green,
          style: const TextStyle(color: Colors.white70),
          validator: validator,
          decoration: _inputDecoration(
            hint: hint,
            icon: icon,
            suffixIcon: suffixIcon,
          ).copyWith(helperText: helperText),
        ),
      ],
    );
  }

  Widget _dropdown({
    required String label,
    required String hint,
    required IconData icon,
    required String? value,
    required List<String> options,
    required ValueChanged<String?> onChanged,
  }) {
    // DropdownButtonFormField requires its initial value to match exactly one
    // item. Include an existing legacy value if it is not in the options list.
    final items = <String>[
      ...options,
      if (value != null && !options.contains(value)) value,
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          '$label:',
          style: const TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.bold,
            fontSize: 15,
          ),
        ),
        const SizedBox(height: 10),
        DropdownButtonFormField<String>(
          initialValue: value,
          dropdownColor: const Color(0xFF102014),
          iconEnabledColor: Colors.green,
          style: const TextStyle(color: Colors.white),
          decoration: _inputDecoration(hint: hint, icon: icon),
          items: items
              .map(
                (item) => DropdownMenuItem<String>(
                  value: item,
                  child: Text(
                    item,
                    style: const TextStyle(color: Colors.white),
                  ),
                ),
              )
              .toList(),
          onChanged: _isSaving ? null : onChanged,
          validator: (selected) {
            if (selected == null || selected.trim().isEmpty) {
              return 'Please select $label';
            }
            return null;
          },
        ),
      ],
    );
  }

  Future<void> _selectDate() async {
    final now = DateTime.now();
    DateTime initialDate = DateTime(2005);

    // The project stores dates as dd/MM/yyyy.
    try {
      final parts = _dobController.text.split('/');
      if (parts.length == 3) {
        initialDate = DateTime(
          int.parse(parts[2]),
          int.parse(parts[1]),
          int.parse(parts[0]),
        );
      }
    } catch (_) {
      initialDate = DateTime(2005);
    }

    if (initialDate.isAfter(now)) initialDate = now;
    if (initialDate.isBefore(DateTime(1980))) {
      initialDate = DateTime(2005);
    }

    final picked = await showDatePicker(
      context: context,
      initialDate: initialDate,
      firstDate: DateTime(1980),
      lastDate: now,
      builder: (context, child) {
        return Theme(
          data: Theme.of(context).copyWith(
            colorScheme: const ColorScheme.dark(
              primary: Colors.green,
              onPrimary: Colors.white,
              surface: Color(0xFF16261A),
              onSurface: Colors.white,
            ),
            dialogTheme: DialogThemeData(
              backgroundColor: const Color(0xFF080B08),
            ),
          ),
          child: child!,
        );
      },
    );

    if (picked != null) {
      setState(() {
        _dobController.text =
            '${picked.day.toString().padLeft(2, '0')}/'
            '${picked.month.toString().padLeft(2, '0')}/'
            '${picked.year}';
      });
    }
  }

  String? _validateName(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'Please enter the student name';
    }
    if (value.trim().length < 2) return 'Name is too short';
    return null;
  }

  String? _validateEmail(String? value) {
    final email = value?.trim() ?? '';
    if (email.isEmpty) return 'Please enter an email address';
    final valid = RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$').hasMatch(email);
    if (!valid) return 'Please enter a valid email address';
    return null;
  }

  String? _validatePhone(String? value) {
    final phone = value?.trim() ?? '';
    if (phone.isEmpty) return 'Please enter a phone number';
    if (!RegExp(r'^\d{10}$').hasMatch(phone)) {
      return 'Enter a valid 10-digit phone number';
    }
    return null;
  }

  Future<void> _updateStudent() async {
    FocusScope.of(context).unfocus();

    if (!_formKey.currentState!.validate()) return;

    if (_dobController.text.trim().isEmpty) {
      _showMessage('Please select the date of birth', Colors.red);
      return;
    }

    if (_selectedDepartment == null || _selectedYear == null) {
      _showMessage('Please select department and year', Colors.red);
      return;
    }

    setState(() => _isSaving = true);

    try {
      await _storageService.updateStudent(widget.studentId, {
        'name': _nameController.text.trim(),
        'department': _selectedDepartment!,
        'year': _selectedYear!,
        'dob': _dobController.text.trim(),
        'email': _emailController.text.trim(),
        'phone': _phoneController.text.trim(),
        'marks': _marks,
        // Do not update studentId or createdAt. studentId is the document
        // key, and createdAt records when the student was first added.
      });

      if (!mounted) return;
      _showMessage('Student details updated successfully', Colors.green);
      Navigator.of(context).pop(true);
    } catch (error) {
      if (!mounted) return;
      _showMessage('Failed to update student: $error', Colors.red);
    } finally {
      if (mounted) setState(() => _isSaving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      extendBody: true,
      extendBodyBehindAppBar: true,
      body: Container(
        width: double.infinity,
        height: double.infinity,
        decoration: const BoxDecoration(gradient: _appGradient),
        child: Form(
          key: _formKey,
          child: SingleChildScrollView(
            physics: const BouncingScrollPhysics(),
            padding: const EdgeInsets.fromLTRB(15, 30, 15, 30),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const Text(
                  'Edit student profile',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 30,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 5),
                const Text(
                  'Update the required information below.',
                  style: TextStyle(color: Colors.green, fontSize: 17),
                ),
                const SizedBox(height: 28),
                Center(
                  child: Hero(
                    tag: widget.heroTag,
                    child: CircleAvatar(
                      radius: 43,
                      backgroundColor: Colors.green,
                      child: Text(
                        widget.name.trim().isEmpty
                            ? '?'
                            : widget.name.trim()[0].toUpperCase(),
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 36,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 28),
                _field(
                  label: 'Student Name',
                  hint: 'Enter student name',
                  icon: Icons.person_outline,
                  controller: _nameController,
                  validator: _validateName,
                ),
                const SizedBox(height: 20),
                _dropdown(
                  label: 'Department',
                  hint: 'Select department',
                  icon: Icons.school_outlined,
                  value: _selectedDepartment,
                  options: _departments,
                  onChanged: (value) {
                    setState(() => _selectedDepartment = value);
                  },
                ),
                const SizedBox(height: 20),
                _dropdown(
                  label: 'Year',
                  hint: 'Select year',
                  icon: Icons.calendar_month_outlined,
                  value: _selectedYear,
                  options: _years,
                  onChanged: (value) {
                    setState(() => _selectedYear = value);
                  },
                ),
                const SizedBox(height: 20),
                _field(
                  label: 'Date of Birth',
                  hint: 'Select date of birth',
                  icon: Icons.cake_outlined,
                  controller: _dobController,
                  readOnly: true,
                  suffixIcon: IconButton(
                    onPressed: _isSaving ? null : _selectDate,
                    icon: const Icon(
                      Icons.calendar_month,
                      color: Colors.white54,
                    ),
                  ),
                  validator: (value) {
                    if (value == null || value.trim().isEmpty) {
                      return 'Please select date of birth';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 20),
                _field(
                  label: 'Email',
                  hint: 'Enter email address',
                  icon: Icons.email_outlined,
                  controller: _emailController,
                  keyboardType: TextInputType.emailAddress,
                  validator: _validateEmail,
                ),
                const SizedBox(height: 20),
                _field(
                  label: 'Phone',
                  hint: 'Enter 10-digit phone number',
                  icon: Icons.phone_outlined,
                  controller: _phoneController,
                  keyboardType: TextInputType.phone,
                  validator: _validatePhone,
                ),
                const SizedBox(height: 20),
                SizedBox(
                  width: double.infinity,
                  child: OutlinedButton.icon(
                    onPressed: _isSaving ? null : _editMarks,
                    icon: const Icon(Icons.edit_note, color: Colors.green),
                    label: const Text(
                      'Edit subject marks',
                      style: TextStyle(color: Colors.white),
                    ),
                    style: OutlinedButton.styleFrom(
                      padding: const EdgeInsets.symmetric(vertical: 16),
                      side: const BorderSide(color: Colors.green),
                    ),
                  ),
                ),
                const SizedBox(height: 30),
              ],
            ),
          ),
        ),
      ),
      bottomNavigationBar: Container(
        color: const Color.fromARGB(146, 22, 38, 26),
        padding: const EdgeInsets.all(15),
        child: Row(
          children: [
            Expanded(
              child: OutlinedButton(
                onPressed: _isSaving
                    ? null
                    : () => Navigator.of(context).pop(false),
                style: OutlinedButton.styleFrom(
                  foregroundColor: Colors.white,
                  side: const BorderSide(color: Colors.green),
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(50),
                  ),
                ),
                child: const Text(
                  'Dismiss',
                  style: TextStyle(fontWeight: FontWeight.bold),
                ),
              ),
            ),
            const SizedBox(width: 15),
            Expanded(
              child: ElevatedButton(
                onPressed: _isSaving ? null : _updateStudent,
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.green,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(50),
                  ),
                ),
                child: _isSaving
                    ? const SizedBox(
                        height: 20,
                        width: 20,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          color: Colors.white,
                        ),
                      )
                    : const Text(
                        'Update',
                        style: TextStyle(fontWeight: FontWeight.bold),
                      ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
