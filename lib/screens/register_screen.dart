import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../models/patient_model.dart';
import '../repositories/patient_repository.dart';

class RegisterScreen extends StatefulWidget {
  const RegisterScreen({super.key});

  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  final _formKey = GlobalKey<FormState>();
  final _repository = PatientRepository();
  bool _isLoading = false;

  // Controllers
  final _emailController = TextEditingController();
  final _nameController = TextEditingController();
  final _phoneController = TextEditingController();
  final _addressController = TextEditingController();
  final _emergencyController = TextEditingController();

  // State variables
  DateTime? _selectedDate;
  String _gender = 'Male';
  String? _bloodType;
  bool _dateError = false; // Biến để hiển thị lỗi ngày sinh

  // Xử lý Multi-select Allergies
  final List<String> _availableAllergies = [
    'Phấn hoa', 'Hải sản', 'Đậu phộng', 'Thuốc kháng sinh', 'Lông thú', 'Bụi'
  ];
  List<String> _selectedAllergies = [];

  // Hàm chọn ngày sinh
  Future<void> _pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: DateTime(2000),
      firstDate: DateTime(1900),
      lastDate: DateTime.now(),
    );
    if (picked != null) {
      setState(() {
        _selectedDate = picked;
        _dateError = false; // Xóa lỗi khi đã chọn
      });
    }
  }

  void _showAllergyDialog() {
    showDialog(
      context: context,
      builder: (ctx) {
        return StatefulBuilder(
          builder: (context, setStateDialog) {
            return AlertDialog(
              title: const Text("Chọn dị ứng"),
              content: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: _availableAllergies.map((allergy) {
                    return CheckboxListTile(
                      title: Text(allergy),
                      value: _selectedAllergies.contains(allergy),
                      onChanged: (checked) {
                        setStateDialog(() {
                          if (checked == true) {
                            _selectedAllergies.add(allergy);
                          } else {
                            _selectedAllergies.remove(allergy);
                          }
                        });
                        setState(() {});
                      },
                    );
                  }).toList(),
                ),
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(context),
                  child: const Text("Xong"),
                )
              ],
            );
          },
        );
      },
    );
  }

  Future<void> _register() async {
    // 1. Validate Form (Các trường Text)
    bool isFormValid = _formKey.currentState!.validate();

    // 2. Validate Ngày sinh (Trường riêng)
    if (_selectedDate == null) {
      setState(() => _dateError = true);
      isFormValid = false;
    }

    if (!isFormValid) return;

    setState(() => _isLoading = true);

    try {
      final newId = 'patient_${DateTime.now().millisecondsSinceEpoch}';

      final newPatient = PatientModel(
        patientId: newId,
        email: _emailController.text.trim(),
        fullName: _nameController.text.trim(),
        phoneNumber: _phoneController.text.trim(),
        dateOfBirth: _selectedDate!,
        gender: _gender,
        address: _addressController.text.trim(),
        bloodType: _bloodType,
        allergies: _selectedAllergies,
        emergencyContact: _emergencyController.text.trim(),
        createdAt: DateTime.now(),
      );

      await _repository.addPatient(newPatient);

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text("Đăng ký thành công! Vui lòng đăng nhập."), backgroundColor: Colors.green)
        );
        Navigator.pop(context); // Quay về màn hình Login
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text("Lỗi: $e"), backgroundColor: Colors.red));
      }
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Đăng ký Bệnh nhân")),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          child: Column(
            children: [
              // --- EMAIL VALIDATION ---
              TextFormField(
                controller: _emailController,
                decoration: const InputDecoration(labelText: "Email", border: OutlineInputBorder(), prefixIcon: Icon(Icons.email)),
                keyboardType: TextInputType.emailAddress,
                validator: (v) {
                  if (v == null || v.isEmpty) return "Vui lòng nhập email";
                  // Regex check email cơ bản
                  final emailRegex = RegExp(r'^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$');
                  if (!emailRegex.hasMatch(v)) return "Email không hợp lệ (Ví dụ: abc@gmail.com)";
                  return null;
                },
              ),
              const SizedBox(height: 15),

              // --- NAME VALIDATION ---
              TextFormField(
                controller: _nameController,
                decoration: const InputDecoration(labelText: "Họ và tên", border: OutlineInputBorder(), prefixIcon: Icon(Icons.person)),
                validator: (v) {
                  if (v == null || v.trim().isEmpty) return "Vui lòng nhập họ tên";
                  if (v.trim().length < 2) return "Tên quá ngắn";
                  return null;
                },
              ),
              const SizedBox(height: 15),

              // --- PHONE VALIDATION ---
              TextFormField(
                controller: _phoneController,
                decoration: const InputDecoration(labelText: "Số điện thoại", border: OutlineInputBorder(), prefixIcon: Icon(Icons.phone)),
                keyboardType: TextInputType.phone,
                validator: (v) {
                  if (v == null || v.isEmpty) return "Vui lòng nhập SĐT";
                  // Chỉ được nhập số
                  final phoneRegex = RegExp(r'^[0-9]+$');
                  if (!phoneRegex.hasMatch(v)) return "SĐT chỉ được chứa số";
                  if (v.length < 10 || v.length > 11) return "SĐT phải từ 10-11 số";
                  return null;
                },
              ),
              const SizedBox(height: 15),

              // --- DATE PICKER WITH ERROR STATE ---
              InkWell(
                onTap: _pickDate,
                child: InputDecorator(
                  decoration: InputDecoration(
                    labelText: "Ngày sinh",
                    border: const OutlineInputBorder(),
                    prefixIcon: const Icon(Icons.calendar_today),
                    // Hiển thị viền đỏ nếu lỗi
                    errorText: _dateError ? "Vui lòng chọn ngày sinh" : null,
                    errorBorder: const OutlineInputBorder(borderSide: BorderSide(color: Colors.red)),
                  ),
                  child: Text(
                    _selectedDate == null ? "Chọn ngày" : DateFormat('dd/MM/yyyy').format(_selectedDate!),
                    style: TextStyle(color: _selectedDate == null ? Colors.grey : Colors.black),
                  ),
                ),
              ),
              const SizedBox(height: 15),

              // Gender & Blood Type
              Row(
                children: [
                  Expanded(
                    child: DropdownButtonFormField<String>(
                      value: _gender,
                      decoration: const InputDecoration(labelText: "Giới tính", border: OutlineInputBorder()),
                      items: ['Male', 'Female', 'Other'].map((e) => DropdownMenuItem(value: e, child: Text(e))).toList(),
                      onChanged: (v) => setState(() => _gender = v!),
                    ),
                  ),
                  const SizedBox(width: 15),
                  Expanded(
                    child: DropdownButtonFormField<String>(
                      value: _bloodType,
                      decoration: const InputDecoration(labelText: "Nhóm máu", border: OutlineInputBorder()),
                      items: ['A', 'B', 'AB', 'O'].map((e) => DropdownMenuItem(value: e, child: Text(e))).toList(),
                      onChanged: (v) => setState(() => _bloodType = v),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 15),

              // --- ADDRESS VALIDATION ---
              TextFormField(
                controller: _addressController,
                decoration: const InputDecoration(labelText: "Địa chỉ", border: OutlineInputBorder(), prefixIcon: Icon(Icons.home)),
                validator: (v) => v!.isEmpty ? "Vui lòng nhập địa chỉ" : null,
              ),
              const SizedBox(height: 15),

              // --- EMERGENCY CONTACT VALIDATION ---
              TextFormField(
                controller: _emergencyController,
                decoration: const InputDecoration(labelText: "Liên hệ khẩn cấp", border: OutlineInputBorder(), prefixIcon: Icon(Icons.contact_phone)),
                validator: (v) => v!.isEmpty ? "Nhập thông tin người thân" : null,
              ),
              const SizedBox(height: 15),

              // Allergies
              InkWell(
                onTap: _showAllergyDialog,
                child: InputDecorator(
                  decoration: const InputDecoration(labelText: "Dị ứng (Chọn nhiều)", border: OutlineInputBorder(), prefixIcon: Icon(Icons.warning_amber)),
                  child: Text(
                    _selectedAllergies.isEmpty ? "Không có" : _selectedAllergies.join(", "),
                    style: const TextStyle(overflow: TextOverflow.ellipsis),
                  ),
                ),
              ),
              const SizedBox(height: 30),

              SizedBox(
                width: double.infinity,
                height: 50,
                child: ElevatedButton(
                  onPressed: _isLoading ? null : _register,
                  child: _isLoading ? const CircularProgressIndicator(color: Colors.white) : const Text("ĐĂNG KÝ"),
                ),
              )
            ],
          ),
        ),
      ),
    );
  }
}