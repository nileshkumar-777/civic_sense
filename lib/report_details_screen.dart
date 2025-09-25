import 'dart:io';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:geolocator/geolocator.dart';
import 'package:geocoding/geocoding.dart';
import 'package:civic/home_screen.dart'; // Import this to use the Issue class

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
  bool _isSubmitted = false;

  // --- ADD THIS ---
  // This will hold the report data after the user clicks "Submit"
  Issue? _createdIssue;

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
  
  // --- HELPER FUNCTION TO GET ICON ---
  IconData _getIconForIssueType(String issueType) {
    switch (issueType) {
      case 'Pothole':
        return Icons.traffic_outlined;
      case 'Streetlight Outage':
        return Icons.lightbulb_outline;
      case 'Garbage Overflow':
        return Icons.delete_outline;
      case 'Graffiti':
        return Icons.format_paint_outlined;
      case 'Water Logging':
        return Icons.water_drop_outlined;
      default:
        return Icons.report_problem_outlined;
    }
  }

  // --- UPDATED SUBMIT FUNCTION ---
  void _submitReport() {
    if (_selectedIssueType == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text("Please select an issue type before submitting."),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }

    // 1. Create the new Issue object
    final newReport = Issue(
      title: _selectedIssueType!,
      status: "In Review",
      icon: _getIconForIssueType(_selectedIssueType!),
      statusColor: Colors.orange,
    );

    // 2. Store it and change the view to the success screen
    setState(() {
      _createdIssue = newReport;
      _isSubmitted = true;
    });
  }

  Future<void> _getCurrentLocation() async {
    setState(() {
      _isLoading = true;
      _currentLocation = "Fetching location...";
    });

    try {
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
          _isSubmitted ? "Report Submitted" : "Report an Issue",
          style: GoogleFonts.montserrat(fontWeight: FontWeight.bold),
        ),
        backgroundColor: Colors.white,
        foregroundColor: Colors.black87,
        elevation: 1,
      ),
      backgroundColor: const Color(0xFFF8F9FA),
      body: _isSubmitted ? _buildSuccessView() : _buildReportForm(),
      bottomNavigationBar: _isSubmitted ? null : _buildSubmitButton(),
    );
  }

  Widget _buildReportForm() {
    return ListView(
      padding: const EdgeInsets.all(16.0),
      children: [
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
        Text("Issue Type", style: _buildLabelStyle()),
        const SizedBox(height: 8),
        DropdownButtonFormField<String>(
          value: _selectedIssueType,
          hint: const Text('Select the type of issue'),
          decoration: _buildInputDecoration(),
          items: _issueTypes.map((String value) {
            return DropdownMenuItem<String>(value: value, child: Text(value));
          }).toList(),
          onChanged: (newValue) {
            setState(() {
              _selectedIssueType = newValue;
            });
          },
        ),
        const SizedBox(height: 24),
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
        Text("Location", style: _buildLabelStyle()),
        const SizedBox(height: 15),
        Container(
            height: 150,
            decoration: BoxDecoration(
                color: Colors.grey[300],
                borderRadius: BorderRadius.circular(15),
                image: const DecorationImage(
                  image: NetworkImage("https://placehold.co/600x400/EFEFEF/png?text=Map+Placeholder"),
                  fit: BoxFit.cover,
                  opacity: 0.7,
                )),
            child: const Center(child: Icon(Icons.map_outlined, color: Colors.black45, size: 50))),
        const SizedBox(height: 15),
        _isLoading
            ? const Center(child: CircularProgressIndicator())
            : Text(_currentLocation,
                textAlign: TextAlign.center,
                style: GoogleFonts.openSans(fontSize: 16, color: Colors.black54, fontWeight: FontWeight.w600)),
        const SizedBox(height: 10),
        ElevatedButton.icon(
          onPressed: _getCurrentLocation,
          icon: const Icon(Icons.my_location),
          label: const Text("Fetch Current Location"),
          style: ElevatedButton.styleFrom(
            padding: const EdgeInsets.symmetric(vertical: 12),
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          ),
        ),
      ],
    );
  }

  Widget _buildSubmitButton() {
    return Padding(
      padding: const EdgeInsets.all(16.0),
      child: ElevatedButton(
        onPressed: _submitReport,
        style: ElevatedButton.styleFrom(
          backgroundColor: Colors.blue,
          padding: const EdgeInsets.symmetric(vertical: 16),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        ),
        child: Text(
          "Submit Report",
          style: GoogleFonts.montserrat(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 18),
        ),
      ),
    );
  }

  Widget _buildSuccessView() {
    return Padding(
      padding: const EdgeInsets.all(20.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          const SizedBox(height: 20),
          const Icon(Icons.check_circle_outline, color: Colors.green, size: 80),
          const SizedBox(height: 20),
          Text(
            "Thank you for your report!",
            textAlign: TextAlign.center,
            style: GoogleFonts.montserrat(fontSize: 24, fontWeight: FontWeight.bold, color: Colors.black87),
          ),
          const SizedBox(height: 10),
          Text(
            "Your report has been successfully submitted. We appreciate your contribution to improving our community.",
            textAlign: TextAlign.center,
            style: GoogleFonts.openSans(fontSize: 16, color: Colors.black54),
          ),
          const SizedBox(height: 30),
          _buildReportSummary(),
          const Spacer(),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              // --- UPDATED BUTTON LOGIC ---
              onPressed: () {
                // Pop the screen and pass the created issue back
                Navigator.of(context).pop(_createdIssue);
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.blue,
                padding: const EdgeInsets.symmetric(vertical: 16),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              ),
              child: Text(
                "Back to Home",
                style: GoogleFonts.montserrat(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 18),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildReportSummary() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(15),
        border: Border.all(color: Colors.grey[200]!),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            "Report Summary",
            style: GoogleFonts.montserrat(fontSize: 20, fontWeight: FontWeight.bold, color: Colors.black87),
          ),
          const Divider(height: 20, thickness: 1),
          _buildSummaryRow("Issue Type", _selectedIssueType ?? "Not specified"),
          _buildSummaryRow("Description", _descriptionController.text.isNotEmpty ? _descriptionController.text : "No description provided."),
          const Divider(height: 20, thickness: 1),
          _buildSummaryRow("Location", _currentLocation),
        ],
      ),
    );
  }

  Widget _buildSummaryRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8.0),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 100,
            child: Text(
              label,
              style: GoogleFonts.openSans(color: Colors.grey[600], fontWeight: FontWeight.bold),
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              value,
              style: GoogleFonts.openSans(color: Colors.black87, fontSize: 15),
            ),
          ),
        ],
      ),
    );
  }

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