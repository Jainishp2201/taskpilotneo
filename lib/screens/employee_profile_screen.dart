import 'dart:io';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:image_picker/image_picker.dart';
import 'package:provider/provider.dart';
import '../providers/auth_provider.dart';
import '../providers/ui_state_provider.dart';
import '../widgets/neo_container.dart';
import '../utils/toast_utils.dart';

class EmployeeProfileScreen extends StatefulWidget {
  const EmployeeProfileScreen({super.key});

  @override
  State<EmployeeProfileScreen> createState() => _EmployeeProfileScreenState();
}

class _EmployeeProfileScreenState extends State<EmployeeProfileScreen> {
  final ImagePicker _picker = ImagePicker();

  Future<void> _pickFromGallery() async {
    final image = await _picker.pickImage(source: ImageSource.gallery, imageQuality: 70);
    if (image == null) return;
    if (!mounted) return;
    context.read<UiStateProvider>().setProfileDraftPhotoPath(image.path);
  }

  void _saveProfile() {
    final auth = context.read<AuthProvider>();
    final pathToSave = context.read<UiStateProvider>().profileDraftPhotoPath ?? auth.savedProfilePhotoPath;
    if (pathToSave == null || pathToSave.isEmpty) {
      ToastUtils.showCustomToast(context, "Please upload a profile photo first", isError: true);
      return;
    }
    auth.saveProfilePhotoPath(pathToSave);
    context.read<UiStateProvider>().clearProfileDraftPhotoPath();
    ToastUtils.showCustomToast(context, "Profile saved");
  }

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();
    final uiState = context.watch<UiStateProvider>();
    final username = auth.user?.username ?? "emp1";
    final visibleImagePath = uiState.profileDraftPhotoPath ?? auth.savedProfilePhotoPath;

    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(20, 50, 20, 110),
      child: NeoContainer(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            Text(
              "Profile Settings",
              style: GoogleFonts.syne(fontSize: 24, fontWeight: FontWeight.w800),
            ),
            const SizedBox(height: 24),
            _buildAvatar(visibleImagePath),
            const SizedBox(height: 16),
            OutlinedButton(
              onPressed: _pickFromGallery,
              style: OutlinedButton.styleFrom(
                foregroundColor: const Color(0xFF111111),
                side: const BorderSide(color: Color(0xFF111111), width: 2),
                backgroundColor: const Color(0xFFFFF7D6),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
              ),
              child: const Text("UPLOAD FROM GALLERY"),
            ),
            const SizedBox(height: 28),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
              decoration: BoxDecoration(
                color: const Color(0xFFFDFDF8),
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: const Color(0xFF111111), width: 2),
              ),
              child: Text(
                "Username: $username",
                style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
              ),
            ),
            const SizedBox(height: 24),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: _saveProfile,
                child: const Text(
                  "SAVE PROFILE",
                  style: TextStyle(fontWeight: FontWeight.w800, letterSpacing: 1),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildAvatar(String? imagePath) {
    final avatar = Container(
      width: 124,
      height: 124,
      decoration: BoxDecoration(
        color: const Color(0xFFFDFDF8),
        borderRadius: BorderRadius.circular(999),
        border: Border.all(color: const Color(0xFF111111), width: 2.2),
        boxShadow: const [
          BoxShadow(
            color: Color(0xFF111111),
            offset: Offset(4, 4),
            blurRadius: 0,
          )
        ],
      ),
      clipBehavior: Clip.antiAlias,
      child: imagePath == null
          ? const Icon(Icons.person, size: 62, color: Color(0xFF111111))
          : (kIsWeb
              ? Image.network(imagePath, fit: BoxFit.cover)
              : Image.file(File(imagePath), fit: BoxFit.cover)),
    );
    return avatar;
  }
}

