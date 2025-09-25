import 'dart:io';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:geolocator/geolocator.dart';
import 'package:geocoding/geocoding.dart';

class ReportDetailsScreen extends StatefulWidget {
  final String imagePath;

  const ReportDetailsScreen({super.key, required this.imagePath});

  @override
  State<ReportDetailsScreen> createState() => _ReportDetailsScreenState();
}

class _ReportDetailsScreenState extends State<ReportDetailsScreen> {
  final _descriptionController = TextEditingController();
  String? _selectedIssueType;
  String _currentLocation = "Location not fetched yet";
  bool _isLoading = false;

  final List<String> _issueTypes = [
    'Pothole',
    'Streetlight Outage',
    'Garbage Overflow',
    'Graffiti',
    'Broken Signage',
    'Water Logging',
    'Other'
  ];

  @override
  void dispose() {
    _descriptionController.dispose();
    super.dispose();
  }

  // --- NEW FUNCTION TO GET CURRENT LOCATION ---
  Future<void> _getCurrentLocation() async {
    setState(() {
      _isLoading = true;
      _currentLocation = "Fetching location...";
    });

    try {
      // Check for permissions
      LocationPermission permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
        if (permission == LocationPermission.denied) {
          setState(() {
            _currentLocation = "Location permission denied.";
            _isLoading = false;
          });
          return;
        }
      }

      if (permission == LocationPermission.deniedForever) {
        setState(() {
          _currentLocation = "Location permissions are permanently denied.";
          _isLoading = false;
        });
        return;
      }

      // Fetch position and placemark
      Position position = await Geolocator.getCurrentPosition(
          desiredAccuracy: LocationAccuracy.high);
      List<Placemark> placemarks =
          await placemarkFromCoordinates(position.latitude, position.longitude);

      if (placemarks.isNotEmpty) {
        Placemark place = placemarks[0];
        setState(() {
          _currentLocation =
              "${place.street}, ${place.locality}, ${place.postalCode}";
        });
      }
    } catch (e) {
      setState(() {
        _currentLocation = "Failed to get location.";
      });
    } finally {
      setState(() {
        _isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(
          "Report an Issue",
          style: GoogleFonts.montserrat(fontWeight: FontWeight.bold),
        ),
        backgroundColor: Colors.white,
        foregroundColor: Colors.black87,
        elevation: 1,
      ),
      backgroundColor: const Color(0xFFF8F9FA),
      body: ListView(
        padding: const EdgeInsets.all(16.0),
        children: [
          // 1. Display the captured image
          ClipRRect(
            borderRadius: BorderRadius.circular(15.0),
            child: Image.file(
              File(widget.imagePath),
              fit: BoxFit.cover,
              width: double.infinity,
              height: 250,
            ),
          ),
          const SizedBox(height: 24),

          // 2. Issue Type Dropdown
          Text("Issue Type", style: _buildLabelStyle()),
          const SizedBox(height: 8),
          DropdownButtonFormField<String>(
            value: _selectedIssueType,
            hint: const Text('Select the type of issue'),
            decoration: _buildInputDecoration(),
            items: _issueTypes.map((String value) {
              return DropdownMenuItem<String>(
                value: value,
                child: Text(value),
              );
            }).toList(),
            onChanged: (newValue) {
              setState(() {
                _selectedIssueType = newValue;
              });
            },
          ),
          const SizedBox(height: 24),

          // 3. Description Field
          Text("Description", style: _buildLabelStyle()),
          const SizedBox(height: 8),
          TextFormField(
            controller: _descriptionController,
            maxLines: 4,
            decoration: _buildInputDecoration().copyWith(
              hintText: 'Provide a brief description of the issue...',
            ),
          ),
          const SizedBox(height: 24),

          // 4. Location Section
          Text("Location", style: _buildLabelStyle()),
          const SizedBox(height: 15),
          Container(
            height: 150,
            decoration: BoxDecoration(
              color: Colors.grey[300],
              borderRadius: BorderRadius.circular(15),
              // This is a placeholder for the map
              image: const DecorationImage(
                image: NetworkImage("https://placehold.co/600x400/EFEFEF/png?text=Map+Placeholder"),
                fit: BoxFit.cover,
                opacity: 0.7,
              )
            ),
            child: const Center(
              child: Icon(Icons.map_outlined, color: Colors.black45, size: 50),
            )
          ),
          const SizedBox(height: 15),
          _isLoading
              ? const Center(child: CircularProgressIndicator())
              : Text(_currentLocation,
                  textAlign: TextAlign.center,
                  style: GoogleFonts.openSans(
                      fontSize: 16,
                      color: Colors.black54,
                      fontWeight: FontWeight.w600)),
          const SizedBox(height: 10),
          ElevatedButton.icon(
            onPressed: _getCurrentLocation,
            icon: const Icon(Icons.my_location),
            label: const Text("Fetch Current Location"),
            style: ElevatedButton.styleFrom(
              padding: const EdgeInsets.symmetric(vertical: 12),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
          ),
        ],
      ),
      bottomNavigationBar: Padding(
        padding: const EdgeInsets.all(16.0),
        child: ElevatedButton(
          onPressed: () {
            // Logic to submit the final report will go here
          },
          style: ElevatedButton.styleFrom(
            backgroundColor: Colors.blue,
            padding: const EdgeInsets.symmetric(vertical: 16),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
          ),
          child: Text(
            "Submit Report",
            style: GoogleFonts.montserrat(
                color: Colors.white,
                fontWeight: FontWeight.bold,
                fontSize: 18),
          ),
        ),
      ),
    );
  }

  // Helper methods for consistent styling
  InputDecoration _buildInputDecoration() {
    return InputDecoration(
      filled: true,
      fillColor: Colors.white,
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: BorderSide(color: Colors.grey[300]!),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: BorderSide(color: Colors.grey[300]!),
      ),
    );
  }

  TextStyle _buildLabelStyle() {
    return GoogleFonts.montserrat(
      fontSize: 18,
      fontWeight: FontWeight.bold,
      color: Colors.black87,
    );
  }
}

