import 'package:flutter/material.dart';
import 'package:responsi_prak_mobile/screens/auth/login_screen.dart';
import 'package:responsi_prak_mobile/services/session_service.dart';
import 'package:responsi_prak_mobile/utils/colors.dart';
import 'package:image_picker/image_picker.dart';
import 'dart:io';

class ProfilScreen extends StatefulWidget {
  const ProfilScreen({super.key});

  @override
  State<ProfilScreen> createState() => _ProfilScreenState();
}

class _ProfilScreenState extends State<ProfilScreen> {
  final SessionService _sessionService = SessionService();
  String _username = 'Guest';
  String _profileImagePath = '';

  final String nama = "Anisa Nurita";
  final String nim = "124230072";
  final String plug = "Praktikum Pemrograman Aplikasi Mobile SI-B";

  static const String _defaultImagePath = 'assets/images/anisanurita.jpg';

  @override
  void initState() {
    super.initState();
    _loadProfileData();
  }

  Future<void> _loadProfileData() async {
    final username = await _sessionService.getSessionUsername();
    final imagePath = await _sessionService.getProfileImagePath();

    setState(() {
      _username = username ?? 'Guest';
      _profileImagePath = imagePath ?? '';
    });
  }

  Future<void> _pickImage(ImageSource source) async {
    final ImagePicker picker = ImagePicker();
    final XFile? image = await picker.pickImage(source: source);

    if (image != null) {
      await _sessionService.saveProfileImagePath(image.path);
      setState(() {
        _profileImagePath = image.path;
      });
    }
  }

  void _showImageSourceDialog() {
    showModalBottomSheet(
      context: context,
      backgroundColor: AppColors.secondary,
      builder: (BuildContext context) {
        return SafeArea(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              ListTile(
                leading: const Icon(Icons.camera, color: AppColors.text),
                title: const Text(
                  'Kamera',
                  style: TextStyle(color: AppColors.text),
                ),
                onTap: () {
                  Navigator.pop(context);
                  _pickImage(ImageSource.camera);
                },
              ),
              ListTile(
                leading: const Icon(Icons.photo_library, color: AppColors.text),
                title: const Text(
                  'Galeri',
                  style: TextStyle(color: AppColors.text),
                ),
                onTap: () {
                  Navigator.pop(context);
                  _pickImage(ImageSource.gallery);
                },
              ),
            ],
          ),
        );
      },
    );
  }

  void _confirmLogout() {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          backgroundColor: AppColors.background,
          title: const Text(
            'Konfirmasi Logout',
            style: TextStyle(color: AppColors.text),
          ),
          content: const Text(
            'Anda yakin ingin keluar dari akun ini?',
            style: TextStyle(color: AppColors.primary),
          ),
          actions: <Widget>[
            TextButton(
              child: const Text(
                'Batal',
                style: TextStyle(color: AppColors.primary),
              ),
              onPressed: () {
                Navigator.of(context).pop(); // Tutup dialog
              },
            ),
            TextButton(
              child: const Text(
                'Ya, Logout',
                style: TextStyle(
                  color: AppColors.error,
                  fontWeight: FontWeight.bold,
                ),
              ),
              onPressed: () {
                Navigator.of(context).pop(); // Tutup dialog
                _logout(); // Lakukan logout
              },
            ),
          ],
        );
      },
    );
  }

  Future<void> _logout() async {
    await _sessionService.clearSession();

    if (mounted) {
      Navigator.of(context).pushAndRemoveUntil(
        MaterialPageRoute(builder: (context) => const LoginScreen()),
        (Route<dynamic> route) => false,
      );
    }
  }

  Widget _buildProfileAvatar() {
    ImageProvider imageProvider;

    if (_profileImagePath.isNotEmpty) {
      imageProvider = FileImage(File(_profileImagePath));
    } else {
      imageProvider = const AssetImage(_defaultImagePath);
    }

    return GestureDetector(
      onTap: _showImageSourceDialog,
      child: CircleAvatar(
        radius: 60,
        backgroundColor: AppColors.primary,
        backgroundImage: imageProvider,
      ),
    );
  }

  Widget _buildInfoText(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4.0),
      child: Text.rich(
        TextSpan(
          text: '$label: ',
          style: const TextStyle(
            fontWeight: FontWeight.bold,
            color: AppColors.primary,
            fontSize: 16,
          ),
          children: [
            TextSpan(
              text: value,
              style: const TextStyle(
                fontWeight: FontWeight.normal,
                color: AppColors.text,
              ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      color: AppColors.background,
      child: Center(
        child: Padding(
          padding: const EdgeInsets.all(24.0),
          child: Container(
            padding: const EdgeInsets.all(24.0),
            decoration: BoxDecoration(
              color: AppColors.secondary.withOpacity(0.15),
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: AppColors.primary, width: 1.5),
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                _buildProfileAvatar(),
                const SizedBox(height: 20),

                Text(
                  nama,
                  style: const TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                    color: AppColors.text,
                  ),
                ),
                const SizedBox(height: 5),

                Text(
                  'Logged as: $_username',
                  style: const TextStyle(
                    fontSize: 16,
                    color: AppColors.primary,
                  ),
                ),
                const Divider(height: 30, color: AppColors.secondary),

                Align(
                  alignment: Alignment.centerLeft,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _buildInfoText('NIM', nim),
                      _buildInfoText('Plug', plug),
                    ],
                  ),
                ),
                const SizedBox(height: 40),

                ElevatedButton(
                  onPressed: _confirmLogout,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.primary,
                    minimumSize: const Size(double.infinity, 50),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10),
                    ),
                  ),
                  child: const Text(
                    'Logout',
                    style: TextStyle(fontSize: 18, color: AppColors.text),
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
