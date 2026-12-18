
import 'dart:typed_data';

import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart';
import 'package:image_picker/image_picker.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../utils/profile_image_storage.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  String fullName = 'Pengguna Wisata Candi';
  String username = 'pengguna';

  Uint8List? profileImageBytes;
  bool isLoading = true;

  final ImagePicker picker = ImagePicker();

  static const String imageKey = 'profile_image_path';

  @override
  void initState() {
    super.initState();
    loadProfile();
  }

  // MEMUAT PROFIL
  Future<void> loadProfile() async {
    try {
      final prefs = await SharedPreferences.getInstance();

      final savedName = prefs.getString('fullname');
      final savedUsername = prefs.getString('username');
      final savedImage = prefs.getString(imageKey);

      Uint8List? bytes;

      if (savedImage != null && savedImage.isNotEmpty) {
        try {
          bytes = await loadProfileImage(savedImage);
        } catch (e) {
          debugPrint('Gagal memuat foto: $e');
        }
      }

      if (!mounted) return;

      setState(() {
        fullName = savedName ?? 'Pengguna Wisata Candi';
        username = savedUsername ?? 'pengguna';
        profileImageBytes = bytes;
        isLoading = false;
      });
    } catch (e) {
      debugPrint('Gagal memuat profil: $e');

      if (!mounted) return;

      setState(() {
        isLoading = false;
      });
    }
  }

  // MENYIMPAN FOTO
  Future<String> saveImage(XFile image) async {
    return await saveProfileImage(image);
  }

  // MEMILIH FOTO KAMERA ATAU GALERI
  Future<void> pickProfileImage(ImageSource source) async {
    try {
      final XFile? image = await picker.pickImage(
        source: source,
        imageQuality: 80,
        maxWidth: 1000,
      );

      if (image == null) return;

      final savedPath = await saveImage(image);

      final bytes = await loadProfileImage(savedPath);

      final prefs = await SharedPreferences.getInstance();

      await prefs.setString(imageKey, savedPath);

      if (!mounted) return;

      setState(() {
        profileImageBytes = bytes;
      });

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Foto profil berhasil diperbarui'),
        ),
      );
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Gagal memilih foto: $e'),
        ),
      );
    }
  }

  // PILIHAN KAMERA DAN GALERI
  void showImageOptions() {
    showModalBottomSheet(
      context: context,
      builder: (context) {
        return SafeArea(
          child: Wrap(
            children: [
              ListTile(
                leading: const Icon(
                  Icons.camera_alt,
                  color: Colors.deepPurple,
                ),
                title: const Text('Ambil dari Kamera'),
                onTap: () {
                  Navigator.pop(context);
                  pickProfileImage(ImageSource.camera);
                },
              ),
              ListTile(
                leading: const Icon(
                  Icons.photo_library,
                  color: Colors.deepPurple,
                ),
                title: const Text('Pilih dari Galeri'),
                onTap: () {
                  Navigator.pop(context);
                  pickProfileImage(ImageSource.gallery);
                },
              ),
            ],
          ),
        );
      },
    );
  }

  // EDIT NAMA LENGKAP
  Future<void> editFullName() async {
    final controller = TextEditingController(text: fullName);

    final result = await showDialog<String>(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text('Edit Nama Lengkap'),
          content: TextField(
            controller: controller,
            decoration: const InputDecoration(
              labelText: 'Nama Lengkap',
              border: OutlineInputBorder(),
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Batal'),
            ),
            ElevatedButton(
              onPressed: () {
                Navigator.pop(context, controller.text.trim());
              },
              child: const Text('Simpan'),
            ),
          ],
        );
      },
    );

    controller.dispose();

    if (result == null || result.isEmpty) return;

    final prefs = await SharedPreferences.getInstance();

    await prefs.setString('fullname', result);

    if (!mounted) return;

    setState(() {
      fullName = result;
    });
  }

  // LOGOUT
  Future<void> logout() async {
    final prefs = await SharedPreferences.getInstance();

    await prefs.setBool('isLoggedIn', false);

    if (!mounted) return;

    Navigator.pushNamedAndRemoveUntil(
      context,
      '/signin',
      (route) => false,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF7F5FC),
      appBar: AppBar(
        title: const Text(
          'Profil Saya',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        centerTitle: true,
        backgroundColor: Colors.deepPurple,
        foregroundColor: Colors.white,
      ),
      body: isLoading
          ? const Center(
              child: CircularProgressIndicator(),
            )
          : SingleChildScrollView(
              padding: const EdgeInsets.all(20),
              child: Column(
                children: [
                  const SizedBox(height: 20),

                  // FOTO PROFIL
                  Stack(
                    children: [
                      CircleAvatar(
                        radius: 65,
                        backgroundColor: Colors.deepPurple.shade100,
                        backgroundImage: profileImageBytes != null
                            ? MemoryImage(profileImageBytes!)
                            : null,
                        child: profileImageBytes == null
                            ? const Icon(
                                Icons.person,
                                size: 75,
                                color: Colors.deepPurple,
                              )
                            : null,
                      ),

                      // TOMBOL KAMERA
                      Positioned(
                        bottom: 0,
                        right: 0,
                        child: IconButton(
                          onPressed: showImageOptions,
                          icon: const Icon(
                            Icons.camera_alt,
                            color: Colors.white,
                            size: 22,
                          ),
                          style: IconButton.styleFrom(
                            backgroundColor: Colors.deepPurple,
                          ),
                        ),
                      ),
                    ],
                  ),

                  const SizedBox(height: 18),

                  Text(
                    fullName,
                    style: const TextStyle(
                      fontSize: 22,
                      fontWeight: FontWeight.bold,
                    ),
                  ),

                  const SizedBox(height: 5),

                  Text(
                    '@$username',
                    style: TextStyle(
                      color: Colors.grey.shade600,
                    ),
                  ),

                  const SizedBox(height: 30),

                  // INFORMASI PROFIL
                  Card(
                    elevation: 2,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(15),
                    ),
                    child: Column(
                      children: [
                        ListTile(
                          leading: const Icon(
                            Icons.person,
                            color: Colors.deepPurple,
                          ),
                          title: const Text('Nama Lengkap'),
                          subtitle: Text(fullName),
                          trailing: const Icon(Icons.edit),
                          onTap: editFullName,
                        ),

                        const Divider(height: 1),

                        ListTile(
                          leading: const Icon(
                            Icons.account_circle,
                            color: Colors.deepPurple,
                          ),
                          title: const Text('Username'),
                          subtitle: Text('@$username'),
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 20),

                  // TOMBOL EDIT PROFIL
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton.icon(
                      onPressed: editFullName,
                      icon: const Icon(Icons.edit),
                      label: const Text('Edit Profil'),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.deepPurple,
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.all(15),
                      ),
                    ),
                  ),

                  const SizedBox(height: 12),

                  // TOMBOL KELUAR
                  SizedBox(
                    width: double.infinity,
                    child: OutlinedButton.icon(
                      onPressed: logout,
                      icon: const Icon(Icons.logout),
                      label: const Text('Keluar'),
                      style: OutlinedButton.styleFrom(
                        foregroundColor: Colors.red,
                        padding: const EdgeInsets.all(15),
                      ),
                    ),
                  ),
                ],
              ),
            ),
    );
  }
}
