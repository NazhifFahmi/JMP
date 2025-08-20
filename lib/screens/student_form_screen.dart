import 'package:flutter/material.dart';
import '../models/student.dart';
import '../services/database_service.dart';
import '../utils/constants.dart';
import '../widgets/custom_text_field.dart';
import '../widgets/custom_button.dart';

class StudentFormScreen extends StatefulWidget {
  final Student? student;

  const StudentFormScreen({super.key, this.student});

  @override
  State<StudentFormScreen> createState() => _StudentFormScreenState();
}

class _StudentFormScreenState extends State<StudentFormScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nimController = TextEditingController();
  final _nameController = TextEditingController();
  final _addressController = TextEditingController();
  final DatabaseService _databaseService = DatabaseService();
  bool _isLoading = false;

  DateTime _selectedBirthDate = DateTime.now().subtract(
    const Duration(days: 6570),
  ); // Default 18 tahun yang lalu
  String _selectedGender = 'Laki-laki';

  bool get _isEditing => widget.student != null;

  final List<String> _genderList = ['Laki-laki', 'Perempuan'];

  @override
  void initState() {
    super.initState();
    if (_isEditing) {
      _nimController.text = widget.student!.nim;
      _nameController.text = widget.student!.name;
      _addressController.text = widget.student!.address;
      _selectedBirthDate = widget.student!.birthDate;
      _selectedGender = widget.student!.gender;
    }
  }

  @override
  void dispose() {
    _nimController.dispose();
    _nameController.dispose();
    _addressController.dispose();
    super.dispose();
  }

  Future<void> _selectDate(BuildContext context) async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: _selectedBirthDate,
      firstDate: DateTime(1950),
      lastDate: DateTime.now(),
    );
    if (picked != null && picked != _selectedBirthDate) {
      setState(() {
        _selectedBirthDate = picked;
      });
    }
  }

  String _formatDate(DateTime date) {
    final months = [
      'Januari',
      'Februari',
      'Maret',
      'April',
      'Mei',
      'Juni',
      'Juli',
      'Agustus',
      'September',
      'Oktober',
      'November',
      'Desember',
    ];
    return '${date.day} ${months[date.month - 1]} ${date.year}';
  }

  Future<void> _saveStudent() async {
    if (_formKey.currentState!.validate()) {
      setState(() {
        _isLoading = true;
      });

      try {
        final student = Student(
          id: _isEditing ? widget.student!.id : null,
          nim: _nimController.text.trim(),
          name: _nameController.text.trim(),
          birthDate: _selectedBirthDate,
          gender: _selectedGender,
          address: _addressController.text.trim(),
          createdAt: _isEditing ? widget.student!.createdAt : DateTime.now(),
        );

        print('Saving student: ${student.toString()}'); // Debug log

        if (_isEditing) {
          await _databaseService.updateStudent(student);
        } else {
          await _databaseService.insertStudent(student);
        }

        if (mounted) {
          Navigator.of(context).pop();
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(
                _isEditing
                    ? 'Data berhasil diupdate'
                    : 'Data berhasil ditambahkan',
              ),
              backgroundColor: AppColors.success,
            ),
          );
        }
      } catch (e, stackTrace) {
        print('Error saving student: $e'); // Debug log
        print('Stack trace: $stackTrace'); // Debug log
        setState(() {
          _isLoading = false;
        });
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('Error: ${e.toString()}'),
              backgroundColor: AppColors.error,
            ),
          );
        }
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: Text(
          _isEditing ? 'Edit Mahasiswa' : 'Tambah Mahasiswa',
          style: const TextStyle(fontWeight: FontWeight.bold),
        ),
        backgroundColor: AppColors.primary,
        foregroundColor: Colors.white,
        elevation: 0,
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(AppSizes.paddingMedium),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const SizedBox(height: AppSizes.paddingMedium),

                // Form Header
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(AppSizes.paddingMedium),
                  decoration: BoxDecoration(
                    color: AppColors.surface,
                    borderRadius: BorderRadius.circular(AppSizes.borderRadius),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withOpacity(0.05),
                        blurRadius: 10,
                        offset: const Offset(0, 2),
                      ),
                    ],
                  ),
                  child: Column(
                    children: [
                      Icon(
                        _isEditing ? Icons.edit : Icons.person_add,
                        size: 48,
                        color: AppColors.primary,
                      ),
                      const SizedBox(height: AppSizes.paddingSmall),
                      Text(
                        _isEditing
                            ? 'Ubah informasi mahasiswa'
                            : 'Masukkan informasi mahasiswa baru',
                        textAlign: TextAlign.center,
                        style: const TextStyle(
                          fontSize: 16,
                          color: AppColors.textSecondary,
                        ),
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: AppSizes.paddingLarge),

                // NIM Field
                CustomTextField(
                  controller: _nimController,
                  labelText: AppStrings.nim,
                  hintText: 'Masukkan NIM mahasiswa',
                  prefixIcon: Icons.badge_outlined,
                  validator: (value) {
                    if (value == null || value.isEmpty) {
                      return 'NIM tidak boleh kosong';
                    }
                    if (value.trim().length < 5) {
                      return 'NIM minimal 5 karakter';
                    }
                    return null;
                  },
                ),

                const SizedBox(height: AppSizes.paddingMedium),

                // Name Field
                CustomTextField(
                  controller: _nameController,
                  labelText: AppStrings.name,
                  hintText: 'Masukkan nama lengkap',
                  prefixIcon: Icons.person_outline,
                  validator: (value) {
                    if (value == null || value.isEmpty) {
                      return 'Nama tidak boleh kosong';
                    }
                    if (value.trim().length < 2) {
                      return 'Nama minimal 2 karakter';
                    }
                    return null;
                  },
                ),

                const SizedBox(height: AppSizes.paddingMedium),

                // Birth Date Field
                InkWell(
                  onTap: () => _selectDate(context),
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: AppSizes.paddingMedium,
                      vertical: AppSizes.paddingMedium,
                    ),
                    decoration: BoxDecoration(
                      border: Border.all(color: AppColors.divider),
                      borderRadius: BorderRadius.circular(
                        AppSizes.borderRadius,
                      ),
                      color: AppColors.surface,
                    ),
                    child: Row(
                      children: [
                        const Icon(
                          Icons.calendar_today,
                          color: AppColors.textSecondary,
                        ),
                        const SizedBox(width: AppSizes.paddingSmall),
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              AppStrings.birthDate,
                              style: const TextStyle(
                                fontSize: 12,
                                color: AppColors.textSecondary,
                              ),
                            ),
                            Text(
                              _formatDate(_selectedBirthDate),
                              style: const TextStyle(
                                fontSize: 16,
                                color: AppColors.textPrimary,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),

                const SizedBox(height: AppSizes.paddingMedium),

                // Gender Field
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppSizes.paddingMedium,
                    vertical: AppSizes.paddingSmall,
                  ),
                  decoration: BoxDecoration(
                    border: Border.all(color: AppColors.divider),
                    borderRadius: BorderRadius.circular(AppSizes.borderRadius),
                    color: AppColors.surface,
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        AppStrings.gender,
                        style: TextStyle(
                          fontSize: 12,
                          color: AppColors.textSecondary,
                        ),
                      ),
                      DropdownButton<String>(
                        value: _selectedGender,
                        isExpanded: true,
                        underline: const SizedBox(),
                        icon: const Icon(Icons.arrow_drop_down),
                        onChanged: (String? newValue) {
                          if (newValue != null) {
                            setState(() {
                              _selectedGender = newValue;
                            });
                          }
                        },
                        items:
                            _genderList.map<DropdownMenuItem<String>>((
                              String value,
                            ) {
                              return DropdownMenuItem<String>(
                                value: value,
                                child: Text(value),
                              );
                            }).toList(),
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: AppSizes.paddingMedium),

                // Address Field
                CustomTextField(
                  controller: _addressController,
                  labelText: AppStrings.address,
                  hintText: 'Masukkan alamat lengkap',
                  prefixIcon: Icons.location_on_outlined,
                  maxLines: 3,
                  validator: (value) {
                    if (value == null || value.isEmpty) {
                      return 'Alamat tidak boleh kosong';
                    }
                    if (value.trim().length < 5) {
                      return 'Alamat minimal 5 karakter';
                    }
                    return null;
                  },
                ),

                const SizedBox(height: AppSizes.paddingXLarge),

                // Action Buttons
                Row(
                  children: [
                    Expanded(
                      child: CustomButton(
                        text: AppStrings.cancel,
                        onPressed: () => Navigator.of(context).pop(),
                        isOutlined: true,
                        backgroundColor: AppColors.textSecondary,
                      ),
                    ),
                    const SizedBox(width: AppSizes.paddingMedium),
                    Expanded(
                      child: CustomButton(
                        text: AppStrings.save,
                        onPressed: _isLoading ? null : _saveStudent,
                        isLoading: _isLoading,
                        icon: _isEditing ? Icons.update : Icons.save,
                      ),
                    ),
                  ],
                ),

                const SizedBox(height: AppSizes.paddingLarge),

                // Information Card
                if (_isEditing)
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(AppSizes.paddingMedium),
                    decoration: BoxDecoration(
                      color: AppColors.primary.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(
                        AppSizes.borderRadius,
                      ),
                      border: Border.all(
                        color: AppColors.primary.withOpacity(0.3),
                      ),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Informasi:',
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                            color: AppColors.primary,
                          ),
                        ),
                        const SizedBox(height: AppSizes.paddingSmall),
                        Text(
                          'Dibuat pada: ${_formatDate(widget.student!.createdAt)}',
                          style: const TextStyle(
                            color: AppColors.textSecondary,
                            fontSize: 14,
                          ),
                        ),
                      ],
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
