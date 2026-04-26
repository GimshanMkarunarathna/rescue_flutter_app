import 'dart:io';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:image_picker/image_picker.dart';
import 'package:geolocator/geolocator.dart';
import 'package:geocoding/geocoding.dart'; // pubspec.yaml එකට geocoding: ^3.0.0 දාලා තියෙන්න ඕනේ
import 'package:dotted_border/dotted_border.dart';

class CreatePostScreen extends StatefulWidget {
  const CreatePostScreen({super.key});

  @override
  State<CreatePostScreen> createState() => _CreatePostScreenState();
}

class _CreatePostScreenState extends State<CreatePostScreen> {
  final TextEditingController _titleController = TextEditingController();
  final TextEditingController _descController = TextEditingController();
  
  File? _image;
  String _currentAddress = "Tap 'Change' to get location";
  bool _isLocationLoading = false;

  @override
  void initState() {
    super.initState();
    // Screen එකට ආපු ගමන් auto location ගන්න ට්‍රයි කරනවා
    _getCurrentLocation();
  }

  // 1. පින්තූරයක් තෝරාගැනීම (Gallery)
  Future<void> _pickImage() async {
    try {
      final ImagePicker picker = ImagePicker();
      final XFile? pickedFile = await picker.pickImage(
        source: ImageSource.gallery,
        imageQuality: 80, // පින්තූරයේ size එක අඩු කරන්න
      );
      
      if (pickedFile != null) {
        setState(() {
          _image = File(pickedFile.path);
        });
      }
    } catch (e) {
      debugPrint("Image Picker Error: $e");
      _showSnackBar("Could not open gallery. Check permissions.");
    }
  }

  // 2. Current Location එක සහ Address එක ලබා ගැනීම
  Future<void> _getCurrentLocation() async {
    setState(() => _isLocationLoading = true);
    
    try {
      // Permission Check
      LocationPermission permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
        if (permission == LocationPermission.denied) {
          setState(() {
            _currentAddress = "Location permission denied";
            _isLocationLoading = false;
          });
          return;
        }
      }

      // Get Coordinates
      Position position = await Geolocator.getCurrentPosition(
        desiredAccuracy: LocationAccuracy.high
      );

      // Get Address Name (Geocoding)
      List<Placemark> placemarks = await placemarkFromCoordinates(
        position.latitude, 
        position.longitude
      );

      if (placemarks.isNotEmpty) {
        Placemark place = placemarks[0];
        setState(() {
          _currentAddress = "${place.name}, ${place.locality}, ${place.country}";
          _isLocationLoading = false;
        });
      }
    } catch (e) {
      debugPrint("Location/Geocoding Error: $e");
      setState(() {
        _currentAddress = "Galle Road, Colombo (Default)"; // Error එකක් ආවොත් පෙන්වන default එක
        _isLocationLoading = false;
      });
    }
  }

  void _showSnackBar(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message), behavior: SnackBarBehavior.floating),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8F9FB),
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        centerTitle: true,
        title: Text("Community Post", 
          style: GoogleFonts.poppins(color: Colors.black, fontWeight: FontWeight.bold, fontSize: 18)),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new, color: Colors.black, size: 20),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Image Upload Section
            GestureDetector(
              onTap: _pickImage,
              child: DottedBorder(
                borderType: BorderType.RRect,
                radius: const Radius.circular(24),
                dashPattern: const [8, 4],
                color: Colors.black12,
                strokeWidth: 2,
                child: Container(
                  height: 180,
                  width: double.infinity,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(24),
                    color: Colors.white,
                  ),
                  child: _image != null
                      ? ClipRRect(
                          borderRadius: BorderRadius.circular(24),
                          child: Image.file(_image!, fit: BoxFit.cover),
                        )
                      : Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            const Icon(Icons.image_outlined, size: 40, color: Colors.black26),
                            const SizedBox(height: 10),
                            Text("Upload Photo/ Video", 
                              style: GoogleFonts.poppins(color: Colors.black26, fontWeight: FontWeight.w500)),
                          ],
                        ),
                ),
              ),
            ),
            const SizedBox(height: 25),
            _buildLabel("Title"),
            _buildInputField(_titleController, "Stay Safe These Days"),
            const SizedBox(height: 20),
            _buildLabel("Description"),
            _buildInputField(_descController, "If you are in the affected area...", maxLines: 4),
            const SizedBox(height: 20),
            _buildLabel("Location"),
            _buildLocationField(),
            const SizedBox(height: 40),
            
            // Publish Button
            SizedBox(
              width: double.infinity,
              height: 58,
              child: ElevatedButton(
                onPressed: () {
                  if (_titleController.text.isEmpty || _image == null) {
                    _showSnackBar("Please add a title and an image");
                  } else {
                    _showSnackBar("Publishing post...");
                    // Backend logic මෙතනට එන්න ඕනේ
                  }
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFFD30000),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                  elevation: 0,
                ),
                child: Text("Publish", 
                  style: GoogleFonts.poppins(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 18)),
              ),
            )
          ],
        ),
      ),
    );
  }

  Widget _buildLabel(String text) => Padding(
    padding: const EdgeInsets.only(left: 4, bottom: 8),
    child: Text(text, style: GoogleFonts.poppins(fontWeight: FontWeight.w600, fontSize: 15, color: Colors.black87)),
  );

  Widget _buildInputField(TextEditingController controller, String hint, {int maxLines = 1}) {
    return TextField(
      controller: controller,
      maxLines: maxLines,
      style: GoogleFonts.poppins(fontSize: 14),
      decoration: InputDecoration(
        hintText: hint,
        hintStyle: GoogleFonts.poppins(color: Colors.black26, fontSize: 14),
        filled: true,
        fillColor: Colors.white,
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(16), borderSide: BorderSide.none),
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
      ),
    );
  }

  Widget _buildLocationField() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 15),
      decoration: BoxDecoration(
        color: Colors.white, 
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        children: [
          const Icon(Icons.location_on, color: Color(0xFFD30000), size: 22),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              _isLocationLoading ? "Getting current location..." : _currentAddress,
              style: GoogleFonts.poppins(color: Colors.black87, fontSize: 13),
              overflow: TextOverflow.ellipsis,
            ),
          ),
          GestureDetector(
            onTap: _getCurrentLocation,
            child: Text(
              "Change",
              style: GoogleFonts.poppins(color: const Color(0xFFD30000), fontWeight: FontWeight.bold, fontSize: 13),
            ),
          ),
        ],
      ),
    );
  }
}