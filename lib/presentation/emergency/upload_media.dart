import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter/cupertino.dart'; // iOS style action sheet එකට
import 'package:google_fonts/google_fonts.dart';
import 'package:image_picker/image_picker.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

class UploadMediaScreen extends StatefulWidget {
  final String category;
  final String description;

  const UploadMediaScreen({super.key, required this.category, required this.description});

  @override
  State<UploadMediaScreen> createState() => _UploadMediaScreenState();
}

class _UploadMediaScreenState extends State<UploadMediaScreen> {
  File? _selectedMedia;
  String _mediaType = 'none';
  bool _isUploading = false;
  final ImagePicker _picker = ImagePicker();

  // --- Source එක තෝරන්න (Camera/Gallery) ---
  void _showPicker(BuildContext context, String type) {
    showCupertinoModalPopup(
      context: context,
      builder: (BuildContext context) => CupertinoActionSheet(
        title: Text('Select Source for $type'),
        actions: [
          CupertinoActionSheetAction(
            child: const Text('Camera'),
            onPressed: () {
              Navigator.pop(context);
              _pickMedia(type == 'Photo' ? ImageSource.camera : ImageSource.camera, type);
            },
          ),
          CupertinoActionSheetAction(
            child: const Text('Gallery'),
            onPressed: () {
              Navigator.pop(context);
              _pickMedia(type == 'Photo' ? ImageSource.gallery : ImageSource.gallery, type);
            },
          ),
        ],
        cancelButton: CupertinoActionSheetAction(
          child: const Text('Cancel'),
          onPressed: () => Navigator.pop(context),
        ),
      ),
    );
  }

  // --- Media එක Pick කරගැනීම ---
  Future<void> _pickMedia(ImageSource source, String type) async {
    XFile? pickedFile;
    if (type == 'Photo') {
      pickedFile = await _picker.pickImage(source: source);
    } else if (type == 'Video') {
      pickedFile = await _picker.pickVideo(source: source);
    }

    if (pickedFile != null) {
      setState(() {
        _selectedMedia = File(pickedFile!.path);
        _mediaType = type.toLowerCase();
      });
    }
  }

  // --- Firebase එකට Upload කිරීම ---
  Future<void> _submitReport() async {
    if (_selectedMedia == null) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("Please add proof first!")));
      return;
    }

    setState(() => _isUploading = true);

    try {
      String userId = FirebaseAuth.instance.currentUser?.uid ?? "unknown";
      String fileName = 'emergencies/${DateTime.now().millisecondsSinceEpoch}';
      
      Reference storageRef = FirebaseStorage.instance.ref().child(fileName);
      await storageRef.putFile(_selectedMedia!);
      String downloadUrl = await storageRef.getDownloadURL();

      await FirebaseFirestore.instance.collection('emergency_reports').add({
        'category': widget.category,
        'description': widget.description,
        'mediaUrl': downloadUrl,
        'mediaType': _mediaType,
        'reportedAt': FieldValue.serverTimestamp(),
        'userId': userId,
        'status': 'Active',
        'locationName': "Galle Road, Colombo", // Static placeholder
      });

      // Success screen එකට යන්න
      if (mounted) Navigator.pushNamed(context, '/success');
    } catch (e) {
      debugPrint("Upload Error: $e");
    } finally {
      if (mounted) setState(() => _isUploading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        leading: IconButton(icon: const Icon(Icons.arrow_back_ios, color: Colors.black), onPressed: () => Navigator.pop(context)),
        backgroundColor: Colors.white, elevation: 0,
      ),
      body: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 25),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text("Report Emergency", style: GoogleFonts.poppins(fontSize: 28, fontWeight: FontWeight.bold)),
            const SizedBox(height: 30),
            
            Text("Attach Proof", style: GoogleFonts.poppins(fontSize: 18, fontWeight: FontWeight.w600)),
            const SizedBox(height: 15),
            
            // Photo, Video, Voice Cards
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                _buildSquareOption(Icons.camera_alt_outlined, "Click\nPictures", () => _showPicker(context, 'Photo'), _mediaType == 'photo'),
                _buildSquareOption(Icons.videocam_outlined, "Video\nRecording", () => _showPicker(context, 'Video'), _mediaType == 'video'),
                _buildSquareOption(Icons.mic_none_rounded, "Voice\nRecording", () {}, _mediaType == 'voice'),
              ],
            ),
            
            const SizedBox(height: 40),
            
            // Preview Area (තෝරපු පින්තූරය මෙතන පේනවා)
            if (_selectedMedia != null)
              ClipRRect(
                borderRadius: BorderRadius.circular(20),
                child: Container(
                  height: 200, width: double.infinity,
                  color: Colors.grey[100],
                  child: _mediaType == 'photo' 
                    ? Image.file(_selectedMedia!, fit: BoxFit.cover)
                    : const Center(child: Icon(Icons.play_circle_fill, size: 50, color: Colors.red)),
                ),
              ),

            const Spacer(),
            
            // Submit Button
            SizedBox(
              width: double.infinity, height: 60,
              child: ElevatedButton(
                onPressed: _isUploading ? null : _submitReport,
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFFC40000), // Red Color
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
                ),
                child: _isUploading 
                  ? const CircularProgressIndicator(color: Colors.white)
                  : Text("Submit", style: GoogleFonts.poppins(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold)),
              ),
            ),
            const SizedBox(height: 30),
          ],
        ),
      ),
    );
  }

  // අර කොටු 3 හදන function එක
  Widget _buildSquareOption(IconData icon, String label, VoidCallback onTap, bool isSelected) {
    return InkWell(
      onTap: onTap,
      child: Container(
        height: 110, width: 100,
        decoration: BoxDecoration(
          color: isSelected ? const Color(0xFFFFEBEA) : Colors.white,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: isSelected ? Colors.red : Colors.grey.shade200, width: 2),
          boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.03), blurRadius: 10, offset: const Offset(0, 5))],
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, color: Colors.red, size: 30),
            const SizedBox(height: 8),
            Text(label, textAlign: TextAlign.center, style: GoogleFonts.poppins(fontSize: 12, fontWeight: FontWeight.w500, color: Colors.red)),
          ],
        ),
      ),
    );
  }
}