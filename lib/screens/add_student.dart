import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:material_ui/material_ui.dart';
import '../model/student_model.dart';
import '../service/storage_service.dart';
import '../widgets/marks_dialog.dart';

class AddStudentScreen extends StatefulWidget {
  const AddStudentScreen({super.key});

  @override
  State<AddStudentScreen> createState() => _AddStudentScreenState();
}

class _AddStudentScreenState extends State<AddStudentScreen> {
  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _studentIdController = TextEditingController();
  final TextEditingController _dobController = TextEditingController();
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _phoneController = TextEditingController();
  final StorageService _storageService = StorageService();

  final List<String> departments = [
    "Computer Science",
    "Information Technology",
    "Electronics",
    "Mechanical",
    "Civil",
    "Electrical",
    "Artificial Intelligence",
  ];
  String? selectedDepartment;
  final List<String> years = ['1st year', '2nd year', '3rd year', '4th year'];
  String? selectedYear;
  Map<String, int> _marks = {};
  bool _marksEntered = false;

  Future<void> _openMarksDialog() async {
    final result = await showMarksDialog(context, initialMarks: _marks);
    if (result != null && mounted) {
      setState(() {
        _marks = result;
        _marksEntered = true;
      });
    }
  }

  Widget _marksButton() {
    return SizedBox(
      width: double.infinity,
      child: OutlinedButton.icon(
        onPressed: _openMarksDialog,
        icon: Icon(
          _marksEntered ? Icons.check_circle_outline : Icons.edit_note,
          color: Colors.green,
        ),
        label: Text(
          _marksEntered ? 'Marks added — Edit marks' : 'Add student marks',
          style: const TextStyle(color: Colors.white),
        ),
        style: OutlinedButton.styleFrom(
          padding: const EdgeInsets.symmetric(vertical: 16),
          side: const BorderSide(color: Colors.green),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
        ),
      ),
    );
  }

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

  Widget buildField({
    required String label,
    required String hint,
    required IconData icon,
    required TextEditingController controller,
    TextInputType keyboardType = TextInputType.text,
    int maxLines = 1,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          '$label:',
          style: const TextStyle(
            fontWeight: FontWeight.bold,
            color: Colors.white,
          ),
        ),
        const SizedBox(height: 10.0),
        TextField(
          controller: controller,
          keyboardType: keyboardType,
          textInputAction: TextInputAction.next,
          maxLines: maxLines,
          cursorColor: Colors.green,
          style: const TextStyle(color: Colors.white70),
          decoration: InputDecoration(
            hintText: hint,
            hintStyle: const TextStyle(color: Colors.white38),
            prefixIcon: Icon(icon, color: Colors.white54),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(10.0),
              borderSide: const BorderSide(color: Colors.white54),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(10.0),
              borderSide: const BorderSide(color: Colors.white),
            ),
          ),
        ),
      ],
    );
  }

  Widget buildDropdown(
    String title,
    String hint,
    List<String> dropDownList,
    bool indication,
  ) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          '$title:',
          style: TextStyle(fontWeight: FontWeight.bold, color: Colors.white),
        ),
        const SizedBox(height: 10.0),
        DropdownButtonFormField<String>(
          initialValue: (indication) ? selectedDepartment : selectedYear,
          dropdownColor: Colors.green,
          iconEnabledColor: Colors.white54,
          style: const TextStyle(color: Colors.white70),
          decoration: InputDecoration(
            hintText: hint,
            hintStyle: const TextStyle(color: Colors.white),
            prefixIcon: const Icon(
              Icons.school_outlined,
              color: Colors.white54,
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(10.0),
              borderSide: const BorderSide(color: Colors.white54),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(10.0),
              borderSide: const BorderSide(color: Colors.white),
            ),
          ),
          items: dropDownList.map((department) {
            return DropdownMenuItem(
              value: department,
              child: Container(
                alignment: Alignment.center,
                height: 40.0,
                width: MediaQuery.of(context).size.width * 0.50,
                decoration: BoxDecoration(
                  color: Colors.black,
                  borderRadius: BorderRadius.circular(20.0),
                  border: Border.all(color: Colors.green, width: 2.0),
                ),
                child: Text(department, style: TextStyle(color: Colors.white)),
              ),
            );
          }).toList(),
          onChanged: (value) {
            setState(() {
              if (indication) {
                selectedDepartment = value;
              } else {
                selectedYear = value;
              }
            });
          },
        ),
      ],
    );
  }

  Widget buildDateField() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          "Date of Birth:",
          style: TextStyle(fontWeight: FontWeight.bold, color: Colors.white),
        ),
        const SizedBox(height: 10.0),
        TextField(
          controller: _dobController,
          readOnly: true,
          cursorColor: Colors.green,
          style: const TextStyle(color: Colors.white70),
          decoration: InputDecoration(
            hintText: "Select Date of Birth",
            hintStyle: const TextStyle(color: Colors.white38),
            prefixIcon: const Icon(Icons.cake_outlined, color: Colors.white54),
            suffixIcon: const Icon(Icons.calendar_month, color: Colors.white54),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(10.0),
              borderSide: const BorderSide(color: Colors.white54),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(10.0),
              borderSide: const BorderSide(color: Colors.white),
            ),
          ),
          onTap: () async {
            DateTime? pickedDate = await showDatePicker(
              context: context,
              initialDate: DateTime(2005),
              firstDate: DateTime(1980),
              lastDate: DateTime.now(),
              builder: (context, child) {
                return Theme(
                  data: Theme.of(context).copyWith(
                    colorScheme: ColorScheme.dark(
                      primary: Colors.white,
                      onPrimary: Colors.black,
                      surface: Colors.green,
                      onSurface: Colors.black,
                    ),
                  ),
                  child: child!,
                );
              },
            );
            if (pickedDate != null) {
              setState(() {
                _dobController.text =
                    "${pickedDate.day.toString().padLeft(2, '0')}/"
                    "${pickedDate.month.toString().padLeft(2, '0')}/"
                    "${pickedDate.year}";
              });
            }
          },
        ),
      ],
    );
  }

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

  void saveStudent() async {
    if (_nameController.text.isEmpty ||
        _studentIdController.text.isEmpty ||
        _dobController.text.isEmpty ||
        _emailController.text.isEmpty ||
        _phoneController.text.isEmpty ||
        selectedDepartment == null ||
        selectedYear == null ||
        !_marksEntered) {
      showMessageBar(
        'Please complete student details and enter all five subject marks',
        Colors.red,
      );
      return;
    }
    if (!_emailController.text.contains('@')) {
      showMessageBar('Given enail is not valid', Colors.red);
      return;
    }
    if (_phoneController.text.length != 10) {
      showMessageBar('Given Phone No. is not valid', Colors.red);
      return;
    }
    if (_studentIdController.text.length != 5) {
      showMessageBar('ID should be atleast 5 digits', Colors.red);
      return;
    }
    final student = Student(
      name: _nameController.text.trim(),
      department: selectedDepartment ?? '',
      studentId: _studentIdController.text.trim(),
      year: selectedYear ?? '',
      dob: _dobController.text.trim(),
      email: _emailController.text.trim(),
      phone: _phoneController.text.trim(),
      marks: _marks,
    );
    try {
      await _storageService.addStudent(student);
      _nameController.clear();
      _studentIdController.clear();
      _dobController.clear();
      _emailController.clear();
      _phoneController.clear();
      if (!mounted) return;
      Navigator.of(context).pop();
      showMessageBar('student saved successfully', Colors.green);
    } on FirebaseException catch (e) {
      debugPrint('Code: ${e.code}');
      debugPrint('Message: ${e.message}');
      showMessageBar('Failed to Save student:${e.message}', Colors.red);
    }
  }

  @override
  void dispose() {
    _nameController.dispose();
    _studentIdController.dispose();
    _dobController.dispose();
    _emailController.dispose();
    _phoneController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      extendBody: true,
      extendBodyBehindAppBar: true,
      body: Container(
        height: MediaQuery.of(context).size.height,
        width: MediaQuery.of(context).size.width,
        padding: EdgeInsets.only(
          left: 15.0,
          right: 15.0,
          top: 50.0,
          bottom: 50.0,
        ),
        decoration: BoxDecoration(gradient: appGradient),
        child: SingleChildScrollView(
          physics: BouncingScrollPhysics(),
          //padding: const EdgeInsets.all(20.0),
          clipBehavior: Clip.none,
          child: Column(
            children: [
              Align(
                alignment: Alignment.centerLeft,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    const Text(
                      'create student profile',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 30.0,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const Text(
                      'Fill all required student details.',
                      style: TextStyle(color: Colors.green, fontSize: 18.0),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 50.0),
              buildField(
                label: "Student Name",
                hint: "Enter student name",
                icon: Icons.person_outline,
                controller: _nameController,
              ),
              const SizedBox(height: 20.0),
              buildDropdown(
                'Department',
                'Select department',
                departments,
                true,
              ),
              const SizedBox(height: 20.0),
              buildField(
                label: "Student ID",
                hint: "Enter student ID",
                icon: Icons.badge_outlined,
                controller: _studentIdController,
              ),
              const SizedBox(height: 20.0),
              buildDropdown('Year', 'Select year', years, false),
              const SizedBox(height: 20.0),
              buildDateField(),
              const SizedBox(height: 20.0),
              buildField(
                label: "Email",
                hint: "Enter email",
                icon: Icons.email_outlined,
                controller: _emailController,
                keyboardType: TextInputType.emailAddress,
              ),
              const SizedBox(height: 20.0),
              buildField(
                label: "Phone",
                hint: "Enter phone number",
                icon: Icons.phone_outlined,
                controller: _phoneController,
                keyboardType: TextInputType.phone,
              ),
              const SizedBox(height: 20.0),
              _marksButton(),
              const SizedBox(height: 35.0),
            ],
          ),
        ),
      ),
      bottomNavigationBar: Container(
        color: Color.fromARGB(146, 22, 38, 26),
        padding: const EdgeInsets.all(8.0),
        child: Row(
          children: [
            Expanded(
              child: OutlinedButton(
                onPressed: () {
                  Navigator.of(context).pop();
                },
                style: OutlinedButton.styleFrom(
                  foregroundColor: Colors.white,
                  side: const BorderSide(color: Colors.green),
                  padding: const EdgeInsets.symmetric(vertical: 16.0),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(50.0),
                  ),
                ),
                child: Padding(
                  padding: const EdgeInsets.symmetric(vertical: 5.0),
                  child: const Text(
                    "Dismiss",
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 15.0,
                    ),
                  ),
                ),
              ),
            ),
            const SizedBox(width: 15.0),
            Expanded(
              child: ElevatedButton(
                onPressed: saveStudent,
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.green,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 16.0),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(50.0),
                  ),
                ),
                child: Padding(
                  padding: const EdgeInsets.symmetric(vertical: 5.0),
                  child: const Text(
                    "Add",
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 15.0,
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
}
