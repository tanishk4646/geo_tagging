
import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';
import 'dart:ui' as ui;
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import '../../../core/services/auth_provider.dart';

class ChangePhotoScreen extends StatefulWidget {
  const ChangePhotoScreen({super.key});

  @override
  State<ChangePhotoScreen> createState() => _ChangePhotoScreenState();
}

class _ChangePhotoScreenState extends State<ChangePhotoScreen> {
  File? _image;
  bool _uploading = false;
  String? _imageInfo;

  final ImagePicker _picker = ImagePicker();

  Future<void> _pickImage(ImageSource source) async {
    try {
      final picked = await _picker.pickImage(
        source: source,
        maxWidth: 1080,
        maxHeight: 1440,
        imageQuality: 85,
      );
      if (picked == null) return;
      File file = File(picked.path);
      Uint8List imageBytes = await file.readAsBytes();

      final ui.Image decodedImage = await decodeImageFromList(imageBytes);
      final sizeKB = await file.length() / 1024;

      setState(() {
        _image = file;
        _imageInfo =
        "Resolution: ${decodedImage.width} x ${decodedImage.height} px\nSize: ${sizeKB.toStringAsFixed(1)} KB";
      });
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text("Error picking image: $e"),
          behavior: SnackBarBehavior.floating,
          backgroundColor: Colors.red.shade700,
        ),
      );
    }
  }

  // Future<void> _uploadImage() async {
  //   if (_image == null) {
  //     ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
  //       content: Text("Please select an image first."),
  //       behavior: SnackBarBehavior.floating,
  //       backgroundColor: Colors.red,
  //     ));
  //     return;
  //   }
  //   setState(() => _uploading = true);

  //   try {
  //     // You need to replace this with your actual upload logic
  //     String photoUrl = await _uploadImageFileToServer(_image!);

  //     final auth = Provider.of<AuthProvider>(context, listen: false);
  //     final success = await auth.uploadProfilePhoto(photoUrl);

  //     if (success) {
  //       await auth.fetchCurrentProfile(); // Refresh profile to get updated photo
  //       ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
  //         content: Text("Photo uploaded successfully!"),
  //         behavior: SnackBarBehavior.floating,
  //         backgroundColor: Color(0xFF2E7D32),
  //       ));
  //       Navigator.pop(context);
  //     } else {
  //       ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
  //         content: Text("Photo upload failed."),
  //         behavior: SnackBarBehavior.floating,
  //         backgroundColor: Colors.red,
  //       ));
  //     }
  //   } catch (e) {
  //     ScaffoldMessenger.of(context).showSnackBar(SnackBar(
  //       content: Text("Upload error: $e"),
  //       behavior: SnackBarBehavior.floating,
  //       backgroundColor: Colors.red,
  //     ));
  //   } finally {
  //     setState(() => _uploading = false);
  //   }
  // }
  Future<void> _uploadImage() async {
  if (_image == null) {
    ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
      content: Text("Please select an image first."),
      behavior: SnackBarBehavior.floating,
      backgroundColor: Colors.red,
    ));
    return;
  }
  setState(() => _uploading = true);

  try {
    final auth = Provider.of<AuthProvider>(context, listen: false);

    // Convert file to Base64
    final bytes = await _image!.readAsBytes();
    final base64Str = base64Encode(bytes);

    // Send Base64 to backend via AuthProvider (already using /profile/me/photo)
    final success = await auth.uploadProfilePhoto(base64Str);

    if (success) {
      await auth.fetchCurrentProfile(); // Refresh profile to get updated photo
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
        content: Text("Photo uploaded successfully!"),
        behavior: SnackBarBehavior.floating,
        backgroundColor: Color(0xFF2E7D32),
      ));
      Navigator.pop(context);
    } else {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
        content: Text("Photo upload failed."),
        behavior: SnackBarBehavior.floating,
        backgroundColor: Colors.red,
      ));
    }
  } catch (e) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(
      content: Text("Upload error: $e"),
      behavior: SnackBarBehavior.floating,
      backgroundColor: Colors.red,
    ));
  } finally {
    setState(() => _uploading = false);
  }
}


  Future<String> _uploadImageFileToServer(File imageFile) async {
    // TODO: Replace this stub code with your real upload logic
    // For example, upload imageFile to a cloud storage and get a public URL back
    await Future.delayed(const Duration(seconds: 2));
    return "https://your.cdn.com/path/to/uploaded_image.jpg";
  }

  void _resetImage() {
    setState(() {
      _image = null;
      _imageInfo = null;
    });
  }

  @override
  Widget build(BuildContext context) {
    final userPhoto = context.watch<AuthProvider>().user?.profilePhoto;
    Uint8List? userPhotoBytes;
if (userPhoto != null && userPhoto.isNotEmpty) {
  try {
    userPhotoBytes = base64Decode(userPhoto);
  } catch (_) {
    userPhotoBytes = null;
  }
}


    return Scaffold(
      appBar: AppBar(
        title: Text(
          "Change Profile Photo",
          style: GoogleFonts.poppins(
            color: const Color(0xFF2E7D32),
            fontWeight: FontWeight.bold,
          ),
        ),
        backgroundColor: Colors.white.withOpacity(0.94),
        elevation: 2,
        iconTheme: const IconThemeData(color: Color(0xFF2E7D32)),
        centerTitle: true,
      ),
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            colors: [Color(0xFFE8F5E9), Color(0xFFC8E6C9)],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
        ),
        child: SafeArea(
          child: Center(
            child: SingleChildScrollView(
              padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 32),
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 430),
                child: Card(
                  color: Colors.white.withOpacity(0.98),
                  elevation: 14,
                  shadowColor: const Color(0xFF2E7D32).withOpacity(0.11),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(22),
                  ),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(vertical: 30, horizontal: 24),
                    child: Column(
                      children: [
                        Stack(
                          alignment: Alignment.bottomRight,
                          children: [
                           CircleAvatar(
  radius: 64,
  backgroundColor: Colors.green.shade100,
  backgroundImage: _image != null
      ? FileImage(_image!)
      : (userPhotoBytes != null ? MemoryImage(userPhotoBytes) : null),
  child: (_image == null && userPhotoBytes == null)
      ? const Icon(
          Icons.person,
          size: 66,
          color: Color(0xFF2E7D32),
        )
      : null,
),

                            Positioned(
                              bottom: 7,
                              right: 6,
                              child: InkWell(
                                onTap: () => _pickImage(ImageSource.gallery),
                                borderRadius: BorderRadius.circular(50),
                                child: Container(
                                  padding: const EdgeInsets.all(9),
                                  decoration: BoxDecoration(
                                    color: const Color(0xFF2E7D32),
                                    shape: BoxShape.circle,
                                    boxShadow: [
                                      BoxShadow(
                                        color: Colors.black.withOpacity(0.10),
                                        blurRadius: 6,
                                        offset: const Offset(2, 2),
                                      )
                                    ],
                                  ),
                                  child: const Icon(Icons.camera_alt,
                                      color: Colors.white, size: 22),
                                ),
                              ),
                            ),
                            if (_image != null)
                              Positioned(
                                top: -4,
                                right: -4,
                                child: IconButton(
                                  icon: const Icon(Icons.close,
                                      color: Colors.red, size: 28),
                                  onPressed: _resetImage,
                                  tooltip: "Remove selected image",
                                ),
                              ),
                          ],
                        ),
                        const SizedBox(height: 18),
                        Text(
                          "Select or capture a new profile photo.",
                          style: GoogleFonts.poppins(
                            color: const Color(0xFF2E7D32),
                            fontWeight: FontWeight.bold,
                            fontSize: 17,
                          ),
                          textAlign: TextAlign.center,
                        ),
                        if (_imageInfo != null) ...[
                          const SizedBox(height: 16),
                          Container(
                            padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 14),
                            decoration: BoxDecoration(
                              color: Colors.white.withOpacity(0.97),
                              borderRadius: BorderRadius.circular(14),
                              boxShadow: [
                                BoxShadow(
                                  color: Colors.black.withOpacity(0.06),
                                  blurRadius: 7,
                                  offset: const Offset(2, 4),
                                )
                              ],
                            ),
                            child: Text(
                              _imageInfo!,
                              textAlign: TextAlign.center,
                              style: GoogleFonts.poppins(
                                fontSize: 14,
                                fontWeight: FontWeight.w600,
                                color: Colors.green.shade800,
                              ),
                            ),
                          ),
                        ],
                        const SizedBox(height: 22),
                        AnimatedSwitcher(
                          duration: const Duration(milliseconds: 350),
                          child: _image == null
                              ? Column(
                            key: const ValueKey('choose'),
                            children: [
                              ElevatedButton.icon(
                                icon: const Icon(Icons.photo_library, size: 23),
                                label: Text(
                                  "Choose from Gallery",
                                  style: GoogleFonts.poppins(
                                    fontWeight: FontWeight.w700,
                                    fontSize: 18,
                                    color: Colors.white,
                                  ),
                                ),
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: const Color(0xFF66BB6A),
                                  padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 24),
                                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
                                  elevation: 8,
                                ),
                                onPressed: () => _pickImage(ImageSource.gallery),
                              ),
                              const SizedBox(height: 13),
                              ElevatedButton.icon(
                                icon: const Icon(Icons.camera_alt, size: 23),
                                label: Text(
                                  "Take a New Photo",
                                  style: GoogleFonts.poppins(
                                    fontWeight: FontWeight.w700,
                                    fontSize: 18,
                                    color: Colors.white,
                                  ),
                                ),
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: const Color(0xFF2E7D32),
                                  padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 24),
                                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
                                  elevation: 8,
                                ),
                                onPressed: () => _pickImage(ImageSource.camera),
                              ),
                            ],
                          )
                              : ElevatedButton.icon(
                            key: const ValueKey('upload'),
                            icon: _uploading
                                ? const SizedBox(
                              width: 22,
                              height: 22,
                              child: CircularProgressIndicator(color: Colors.white, strokeWidth: 3),
                            )
                                : const Icon(Icons.cloud_upload_rounded, color: Colors.white),
                            label: Text(
                              _uploading ? "Uploading..." : "Upload Photo",
                              style: GoogleFonts.poppins(fontWeight: FontWeight.w700, fontSize: 18),
                            ),
                            style: ElevatedButton.styleFrom(
                              backgroundColor: const Color(0xFF2E7D32),
                              padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 24),
                              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
                              elevation: 10,
                            ),
                            onPressed: _uploading ? null : _uploadImage,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
