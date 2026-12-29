import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../services/api_client.dart';
import '../services/spara_api.dart';
import '../theme/app_colors.dart';
import '../widgets/app_feedback.dart';
import '../widgets/auth_shell.dart';
import 'login.dart';

class RegisterPage extends StatefulWidget {
  const RegisterPage({super.key});

  @override
  State<RegisterPage> createState() => _RegisterPageState();
}

class _RegisterPageState extends State<RegisterPage> {
  static const int _totalPages = 2;
  static const String _requiredFieldMessage = 'Isi data terlebih dahulu!';

  Map<String, List<Map<String, dynamic>>> _prodiByJurusan = {};
  bool _isLoadingProdi = true;
  String? _prodiError;

  final _formKey = GlobalKey<FormState>();
  int _currentPage = 0;
  bool _obscurePassword = true;
  bool _obscureConfirm = true;
  bool _isSubmitting = false;

  final _nameController = TextEditingController();
  final _emailController = TextEditingController();
  final _phoneController = TextEditingController();
  final _nimController = TextEditingController();
  final _passwordController = TextEditingController();
  final _confirmController = TextEditingController();

  String? _jurusan;
  String? _prodi;
  Map<String, String> _fieldErrors = {};

  List<String> get _jurusanList => _prodiByJurusan.keys.toList();
  List<String> get _prodiList => _jurusan == null
      ? const []
      : (_prodiByJurusan[_jurusan] ?? const [])
            .map((program) => '${program['study_program_name']}')
            .toList();

  int? get _selectedProdiId {
    if (_jurusan == null || _prodi == null) return null;
    for (final program in _prodiByJurusan[_jurusan] ?? const []) {
      if ('${program['study_program_name']}' == _prodi) {
        return int.tryParse('${program['study_program_id']}');
      }
    }
    return null;
  }

  @override
  void initState() {
    super.initState();
    _loadProgramStudi();
  }

  Future<void> _loadProgramStudi() async {
    setState(() {
      _isLoadingProdi = true;
      _prodiError = null;
    });
    try {
      final programs = await SparaApi.instance.getProgramStudi();
      final grouped = <String, List<Map<String, dynamic>>>{};
      for (final program in programs) {
        final department = '${program['department_name'] ?? 'Lainnya'}';
        grouped.putIfAbsent(department, () => []).add(program);
      }
      if (!mounted) return;
      setState(() {
        _prodiByJurusan = grouped;
        _isLoadingProdi = false;
        _prodiError = null;
      });
    } on ApiException catch (e) {
      if (!mounted) return;
      setState(() {
        _isLoadingProdi = false;
        _prodiError = e.message;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _isLoadingProdi = false;
        _prodiError = 'Gagal memuat program studi.';
      });
    }
  }

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _phoneController.dispose();
    _nimController.dispose();
    _passwordController.dispose();
    _confirmController.dispose();
    super.dispose();
  }

  void _next() {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _currentPage = 1);
  }

  void _back() => setState(() => _currentPage = 0);

  void _goToLogin() => Navigator.pushReplacement(
    context,
    MaterialPageRoute(builder: (_) => const LoginPage()),
  );

  Future<void> _submit() async {
    if (_isSubmitting) return;
    if (!_formKey.currentState!.validate()) return;

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(22)),
        backgroundColor: Colors.white,
        surfaceTintColor: Colors.transparent,
        icon: Container(
          padding: const EdgeInsets.all(10),
          decoration: const BoxDecoration(
            color: Color(0xFFE7F4F1),
            shape: BoxShape.circle,
          ),
          child: const Icon(
            Icons.help_outline_rounded,
            color: AppColors.primary,
            size: 28,
          ),
        ),
        title: const Text(
          'Konfirmasi Pendaftaran',
          style: TextStyle(
            fontSize: 16.5,
            fontWeight: FontWeight.w800,
            color: AppColors.textDark,
          ),
        ),
        content: const Text(
          'Apakah anda yakin data yang dimasukkan sudah benar?',
          textAlign: TextAlign.center,
          style: TextStyle(
            fontSize: 13.5,
            color: AppColors.textGrey,
            height: 1.4,
          ),
        ),
        actionsAlignment: MainAxisAlignment.center,
        actions: [
          OutlinedButton(
            style: AuthUi.outlinedButtonStyle(),
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text('Periksa Kembali'),
          ),
          ElevatedButton(
            style: AuthUi.primaryButtonStyle(),
            onPressed: () => Navigator.pop(dialogContext, true),
            child: const Text('Ya, benar'),
          ),
        ],
      ),
    );
    if (confirmed != true || !mounted) return;

    final prodiId = _selectedProdiId;
    if (prodiId == null) {
      AppFeedback.showError(
        context,
        'Pilih jurusan dan program studi terlebih dahulu sebelum mendaftar.',
      );
      return;
    }

    setState(() {
      _isSubmitting = true;
      _fieldErrors = {};
    });
    try {
      await SparaApi.instance.register(
        idNumber: _nimController.text.trim(),
        name: _nameController.text.trim(),
        email: _emailController.text.trim(),
        phoneNumber: _phoneController.text.trim(),
        studyProgramId: prodiId,
        password: _passwordController.text,
        passwordConfirmation: _confirmController.text,
      );
      if (!mounted) return;
      AppFeedback.showSuccess(
        context,
        'Pendaftaran berhasil! Silakan masuk menggunakan Nomor Induk dan kata sandi Anda.',
      );
      _goToLogin();
    } on ApiException catch (e) {
      if (!mounted) return;
      final serverErrors = <String, String>{};
      e.errors?.forEach((key, messages) {
        if (messages.isNotEmpty) {
          serverErrors[key] = messages.first;
        }
      });
      const pageOneKeys = {'name', 'email', 'phone_number', 'study_program_id'};
      final hasPageOneError = serverErrors.keys.any(pageOneKeys.contains);
      setState(() {
        _fieldErrors = serverErrors;
        if (hasPageOneError) {
          _currentPage = 0;
        }
      });
      AppFeedback.showError(
        context,
        serverErrors.isNotEmpty
            ? serverErrors.values.first
            : 'Pendaftaran gagal: ${e.message}',
      );
    } catch (_) {
      if (!mounted) return;
      AppFeedback.showError(
        context,
        'Pendaftaran gagal karena kendala tak terduga. Periksa koneksi internet Anda lalu coba lagi.',
      );
    } finally {
      if (mounted) setState(() => _isSubmitting = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return AuthShell(
      title: 'Daftar Akun',
      subtitle: 'Isi data di bawah ini dengan baik dan benar!',
      onBackPressed: _currentPage == 1 ? _back : _goToLogin,
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 6, 20, 8),
            child: _buildStepIndicator(),
          ),
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(20, 4, 20, 14),
              child: Form(
                key: _formKey,
                child: Container(
                  padding: const EdgeInsets.fromLTRB(18, 18, 18, 20),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(22),
                    border: Border.all(color: const Color(0xFFE5ECEA)),
                    boxShadow: [
                      BoxShadow(
                        color: AppColors.navDark.withValues(alpha: 0.05),
                        blurRadius: 16,
                        offset: const Offset(0, 6),
                      ),
                    ],
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: _currentPage == 0
                        ? _buildPageOne()
                        : _buildPageTwo(),
                  ),
                ),
              ),
            ),
          ),
          _buildBottomActions(),
        ],
      ),
    );
  }

  Widget _buildStepIndicator() {
    final bool isFirst = _currentPage == 0;
    final String stepTitle = isFirst ? 'Identitas Pengguna' : 'Kredensial Akun';

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFFE5ECEA)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Flexible(
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 9,
                    vertical: 3,
                  ),
                  decoration: BoxDecoration(
                    color: const Color(0xFFE7F4F1),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(
                    stepTitle,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontSize: 11.5,
                      fontWeight: FontWeight.w700,
                      color: AppColors.primary,
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Text(
                'Halaman ${_currentPage + 1} dari $_totalPages',
                style: const TextStyle(
                  color: AppColors.textGrey,
                  fontSize: 11.5,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              Expanded(
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(4),
                  child: Container(
                    height: 5,
                    color: AppColors.accentTeal,
                  ),
                ),
              ),
              const SizedBox(width: 6),
              Expanded(
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(4),
                  child: Container(
                    height: 5,
                    color: isFirst
                        ? const Color(0xFFE0E8E6)
                        : AppColors.accentTeal,
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  List<Widget> _buildPageOne() {
    return [
      AuthUi.fieldLabel('Nama'),
      const SizedBox(height: 8),
      TextFormField(
        controller: _nameController,
        textCapitalization: TextCapitalization.words,
        textInputAction: TextInputAction.next,
        validator: _requiredFieldValidator,
        onChanged: (_) => _clearFieldError('name'),
        decoration: AuthUi.inputDecoration(
          hint: 'Masukkan nama anda',
          prefixIcon: Icons.person_outline_rounded,
          errorText: _fieldErrors['name'],
        ),
      ),
      const SizedBox(height: 14),
      AuthUi.fieldLabel('Email'),
      const SizedBox(height: 8),
      TextFormField(
        controller: _emailController,
        keyboardType: TextInputType.emailAddress,
        textInputAction: TextInputAction.next,
        onChanged: (_) => _clearFieldError('email'),
        validator: (value) {
          final requiredMsg = _requiredFieldValidator(value);
          if (requiredMsg != null) return requiredMsg;
          final trimmed = value!.trim();
          if (!trimmed.contains('@') || !trimmed.contains('.')) {
            return 'Format email tidak valid (contoh: nama@polibatam.ac.id).';
          }
          return null;
        },
        decoration: AuthUi.inputDecoration(
          hint: 'Masukkan email anda',
          prefixIcon: Icons.mail_outline_rounded,
          errorText: _fieldErrors['email'],
        ),
      ),
      const SizedBox(height: 14),
      AuthUi.fieldLabel('Nomor Telepon'),
      const SizedBox(height: 8),
      TextFormField(
        controller: _phoneController,
        keyboardType: TextInputType.phone,
        textInputAction: TextInputAction.next,
        inputFormatters: [
          FilteringTextInputFormatter.digitsOnly,
          LengthLimitingTextInputFormatter(15),
        ],
        onChanged: (_) => _clearFieldError('phone_number'),
        validator: (value) {
          final requiredMsg = _requiredFieldValidator(value);
          if (requiredMsg != null) return requiredMsg;
          if (value!.trim().length > 15) {
            return 'Nomor telepon maksimal 15 karakter.';
          }
          return null;
        },
        decoration: AuthUi.inputDecoration(
          hint: 'Masukkan nomor telepon anda',
          prefixIcon: Icons.phone_outlined,
          errorText: _fieldErrors['phone_number'],
        ),
      ),
      const SizedBox(height: 14),
      if (_isLoadingProdi) ...[
        const LinearProgressIndicator(minHeight: 3),
        const SizedBox(height: 10),
      ],
      if (_prodiError != null) ...[
        Container(
          margin: const EdgeInsets.only(bottom: 10),
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
          decoration: BoxDecoration(
            color: AppColors.errorBg,
            borderRadius: BorderRadius.circular(10),
          ),
          child: TextButton.icon(
            onPressed: _loadProgramStudi,
            icon: const Icon(Icons.refresh_rounded, size: 17),
            label: Text(
              '$_prodiError Ketuk untuk mencoba lagi.',
              style: const TextStyle(fontSize: 12),
            ),
          ),
        ),
      ],
      AuthUi.fieldLabel('Jurusan'),
      const SizedBox(height: 8),
      _dropdown(
        value: _jurusan,
        hint: 'Pilih jurusan anda',
        prefixIcon: Icons.account_balance_outlined,
        items: _jurusanList,
        onChanged: (v) => setState(() {
          _jurusan = v;
          _prodi = null;
        }),
      ),
      const SizedBox(height: 14),
      AuthUi.fieldLabel('Program Studi'),
      const SizedBox(height: 8),
      _dropdown(
        key: ValueKey(_jurusan),
        value: _prodi,
        hint: _jurusan == null
            ? 'Pilih jurusan terlebih dahulu'
            : 'Pilih program studi anda',
        prefixIcon: Icons.menu_book_outlined,
        items: _prodiList,
        errorText: _fieldErrors['study_program_id'],
        onChanged: _jurusan == null
            ? null
            : (v) => setState(() {
                _prodi = v;
                _fieldErrors.remove('study_program_id');
              }),
      ),
    ];
  }

  List<Widget> _buildPageTwo() {
    return [
      AuthUi.fieldLabel('NIM'),
      const SizedBox(height: 8),
      TextFormField(
        controller: _nimController,
        keyboardType: TextInputType.number,
        textInputAction: TextInputAction.next,
        inputFormatters: [FilteringTextInputFormatter.digitsOnly],
        onChanged: (_) => _clearFieldError('id_number'),
        validator: _requiredFieldValidator,
        decoration: AuthUi.inputDecoration(
          hint: 'Masukkan nomor induk anda',
          prefixIcon: Icons.badge_outlined,
          errorText: _fieldErrors['id_number'],
        ),
      ),
      const SizedBox(height: 14),
      AuthUi.fieldLabel('Kata Sandi'),
      const SizedBox(height: 8),
      TextFormField(
        controller: _passwordController,
        obscureText: _obscurePassword,
        textInputAction: TextInputAction.next,
        onChanged: (_) => _clearFieldError('password'),
        validator: (value) {
          final requiredMsg = _requiredFieldValidator(value);
          if (requiredMsg != null) return requiredMsg;
          if (value!.length < 8) {
            return 'Kata sandi minimal 8 karakter.';
          }
          return null;
        },
        decoration: AuthUi.inputDecoration(
          hint: 'Minimal 8 karakter',
          prefixIcon: Icons.lock_outline_rounded,
          errorText: _fieldErrors['password'],
          suffix: _visibilityButton(
            obscure: _obscurePassword,
            onPressed: () =>
                setState(() => _obscurePassword = !_obscurePassword),
          ),
        ),
      ),
      const SizedBox(height: 14),
      AuthUi.fieldLabel('Konfirmasi Kata Sandi'),
      const SizedBox(height: 8),
      TextFormField(
        controller: _confirmController,
        obscureText: _obscureConfirm,
        textInputAction: TextInputAction.done,
        onChanged: (_) => _clearFieldError('password_confirmation'),
        validator: (value) {
          final requiredMsg = _requiredFieldValidator(value);
          if (requiredMsg != null) return requiredMsg;
          if (value != _passwordController.text) {
            return 'Konfirmasi kata sandi tidak sama dengan kata sandi.';
          }
          return null;
        },
        decoration: AuthUi.inputDecoration(
          hint: 'Ulangi kata sandi anda',
          prefixIcon: Icons.lock_reset_rounded,
          errorText: _fieldErrors['password_confirmation'],
          suffix: _visibilityButton(
            obscure: _obscureConfirm,
            onPressed: () => setState(() => _obscureConfirm = !_obscureConfirm),
          ),
        ),
      ),
    ];
  }

  Widget _buildBottomActions() {
    final bool isFirst = _currentPage == 0;

    return SafeArea(
      top: false,
      child: Container(
        padding: const EdgeInsets.fromLTRB(20, 10, 20, 16),
        decoration: const BoxDecoration(
          color: AppColors.backgroundWhite,
          border: Border(top: BorderSide(color: Color(0xFFE7DFD1))),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (isFirst)
              SizedBox(
                height: 50,
                child: ElevatedButton(
                  style: AuthUi.primaryButtonStyle(),
                  onPressed: _next,
                  child: const Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(
                        'Berikutnya',
                        style: TextStyle(
                          fontSize: 15.5,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      SizedBox(width: 8),
                      Icon(Icons.arrow_forward_rounded, size: 18),
                    ],
                  ),
                ),
              )
            else
              Row(
                children: [
                  Expanded(
                    flex: 4,
                    child: SizedBox(
                      height: 50,
                      child: OutlinedButton(
                        style: AuthUi.outlinedButtonStyle(),
                        onPressed: _back,
                        child: const Text(
                          'Kembali',
                          style: TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    flex: 6,
                    child: SizedBox(
                      height: 50,
                      child: ElevatedButton(
                        style: AuthUi.primaryButtonStyle(),
                        onPressed: _isSubmitting ? null : _submit,
                        child: _isSubmitting
                            ? const SizedBox(
                                width: 22,
                                height: 22,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2.4,
                                  color: Colors.white,
                                ),
                              )
                            : const Text(
                                'Daftar akun',
                                style: TextStyle(
                                  fontSize: 15.5,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                      ),
                    ),
                  ),
                ],
              ),
            const SizedBox(height: 10),
            Wrap(
              alignment: WrapAlignment.center,
              crossAxisAlignment: WrapCrossAlignment.center,
              spacing: 4,
              children: [
                const Text(
                  'Sudah memiliki akun?',
                  style: TextStyle(color: AppColors.textGrey, fontSize: 12.5),
                ),
                GestureDetector(
                  onTap: _goToLogin,
                  child: const Text(
                    'Masuk',
                    style: TextStyle(
                      color: AppColors.darkTeal,
                      fontWeight: FontWeight.w800,
                      fontSize: 12.5,
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _visibilityButton({
    required bool obscure,
    required VoidCallback onPressed,
  }) {
    return IconButton(
      icon: Icon(
        obscure ? Icons.visibility_off_outlined : Icons.visibility_outlined,
        color: AppColors.textGrey,
        size: 20,
      ),
      onPressed: onPressed,
    );
  }

  void _clearFieldError(String key) {
    if (_fieldErrors.containsKey(key)) {
      setState(() => _fieldErrors.remove(key));
    }
  }

  Widget _dropdown({
    Key? key,
    required String? value,
    required String hint,
    required IconData prefixIcon,
    required List<String> items,
    required ValueChanged<String?>? onChanged,
    String? errorText,
  }) {
    return DropdownButtonFormField<String>(
      key: key,
      initialValue: value,
      isExpanded: true,
      icon: const Icon(
        Icons.keyboard_arrow_down_rounded,
        color: AppColors.primary,
      ),
      decoration: AuthUi.inputDecoration(
        hint: hint,
        prefixIcon: prefixIcon,
        errorText: errorText,
      ),
      validator: (selectedValue) {
        if (selectedValue == null || selectedValue.isEmpty) {
          return _requiredFieldMessage;
        }
        return null;
      },
      hint: Text(
        hint,
        overflow: TextOverflow.ellipsis,
        style: const TextStyle(color: Color(0xFF9BA6A5), fontSize: 13.5),
      ),
      items: items
          .map(
            (e) => DropdownMenuItem(
              value: e,
              child: Text(
                e,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(fontSize: 13.5),
              ),
            ),
          )
          .toList(),
      onChanged: onChanged,
    );
  }

  String? _requiredFieldValidator(String? value) {
    if (value == null || value.trim().isEmpty) {
      return _requiredFieldMessage;
    }
    return null;
  }
}
