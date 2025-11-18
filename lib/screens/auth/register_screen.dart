import 'package:flutter/material.dart';
import 'package:responsi_prak_mobile/services/hive_service.dart';
import 'package:responsi_prak_mobile/utils/colors.dart';
import 'package:responsi_prak_mobile/screens/auth/login_screen.dart';

class RegisterScreen extends StatefulWidget {
  const RegisterScreen({super.key});

  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _usernameController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();
  final TextEditingController _confirmPasswordController =
      TextEditingController();
  final HiveService _hiveService = HiveService();

  bool _isPasswordVisible = false;
  bool _isConfirmPasswordVisible = false;

  Future<void> _register() async {
    final email = _emailController.text;
    final username = _usernameController.text;
    final password = _passwordController.text;
    final confirmPassword = _confirmPasswordController.text;

    if (username.isEmpty || password.isEmpty || email.isEmpty) {
      _showSnackBar('Semua field wajib diisi.');
      return;
    }

    if (password != confirmPassword) {
      _showSnackBar('Password dan Konfirmasi Password tidak cocok.');
      return;
    }

    try {
      final userBox = await _hiveService.openUserBox();
      if (userBox.containsKey(username)) {
        _showSnackBar(
          'Username sudah terdaftar. Silakan gunakan username lain.',
        );
        return;
      }

      await _hiveService.registerUser(username, password, email);

      _showSnackBar('Registrasi Berhasil! Silakan Login.');

      if (mounted) {
        Navigator.of(context).pushReplacement(
          MaterialPageRoute(builder: (context) => const LoginScreen()),
        );
      }
    } catch (e) {
      _showSnackBar('Terjadi kesalahan saat registrasi.');
    }
  }

  void _showSnackBar(String message) {
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(SnackBar(content: Text(message)));
  }

  Widget _buildTextField(
    TextEditingController controller,
    String label,
    IconData icon,
    bool isPassword,
    bool isConfirm,
  ) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10),
      decoration: BoxDecoration(
        color: AppColors.background.withOpacity(0.05),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: AppColors.secondary.withOpacity(0.5)),
      ),
      child: TextField(
        controller: controller,
        obscureText:
            isPassword &&
            (isConfirm ? !_isConfirmPasswordVisible : !_isPasswordVisible),
        style: const TextStyle(color: AppColors.text),
        decoration: InputDecoration(
          labelText: label,
          labelStyle: TextStyle(color: AppColors.secondary.withOpacity(0.8)),
          prefixIcon: Icon(icon, color: AppColors.secondary),
          suffixIcon: isPassword
              ? IconButton(
                  icon: Icon(
                    (isConfirm ? _isConfirmPasswordVisible : _isPasswordVisible)
                        ? Icons.visibility
                        : Icons.visibility_off,
                    color: AppColors.secondary,
                  ),
                  onPressed: () {
                    setState(() {
                      if (isConfirm) {
                        _isConfirmPasswordVisible = !_isConfirmPasswordVisible;
                      } else {
                        _isPasswordVisible = !_isPasswordVisible;
                      }
                    });
                  },
                )
              : null,
          border: InputBorder.none,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.primary,
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(30.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(
                Icons.shopping_cart,
                size: 60,
                color: AppColors.background,
              ),
              const SizedBox(height: 10),

              const Text(
                'BUAT AKUN BARU',
                style: TextStyle(
                  color: AppColors.background,
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 5),

              Text(
                'Lengkapi data anda untuk mendaftar.',
                style: TextStyle(
                  color: AppColors.background.withOpacity(0.7),
                  fontSize: 14,
                ),
              ),
              const SizedBox(height: 30),

              Container(
                padding: const EdgeInsets.all(25),
                decoration: BoxDecoration(
                  color: AppColors.background,
                  borderRadius: BorderRadius.circular(15),
                  boxShadow: [
                    BoxShadow(
                      color: AppColors.background.withOpacity(0.2),
                      blurRadius: 10,
                      offset: const Offset(0, 5),
                    ),
                  ],
                ),
                child: Column(
                  children: [
                    _buildTextField(
                      _emailController,
                      'Email',
                      Icons.email,
                      false,
                      false,
                    ),
                    const SizedBox(height: 15),

                    _buildTextField(
                      _usernameController,
                      'Username',
                      Icons.person,
                      false,
                      false,
                    ),
                    const SizedBox(height: 15),

                    _buildTextField(
                      _passwordController,
                      'Password',
                      Icons.lock,
                      true,
                      false,
                    ),
                    const SizedBox(height: 15),

                    _buildTextField(
                      _confirmPasswordController,
                      'Confirm Password',
                      Icons.lock,
                      true,
                      true,
                    ),
                    const SizedBox(height: 30),

                    ElevatedButton(
                      onPressed: _register,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.primary,
                        minimumSize: const Size(double.infinity, 50),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(10),
                        ),
                      ),
                      child: const Text(
                        'DAFTAR',
                        style: TextStyle(fontSize: 18, color: AppColors.text),
                      ),
                    ),
                    const SizedBox(height: 15),

                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(
                          'Sudah punya akun?',
                          style: TextStyle(
                            color: AppColors.secondary.withOpacity(0.8),
                          ),
                        ),
                        TextButton(
                          onPressed: () {
                            Navigator.of(context).pop();
                          },
                          child: const Text(
                            'Masuk',
                            style: TextStyle(
                              color: AppColors.secondary,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
