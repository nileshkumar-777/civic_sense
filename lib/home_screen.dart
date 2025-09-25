import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:image_picker/image_picker.dart';
import 'package:civic/report_details_screen.dart'; // Make sure this import is correct

// The data model for an issue. ReportDetailsScreen will also use this class.
class Issue {
  final String title;
  final String status;
  final IconData icon;
  final Color statusColor;

  Issue({
    required this.title,
    required this.status,
    required this.icon,
    required this.statusColor,
  });
}

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final List<Issue> _issues = [
    Issue(title: "Pothole on Elm Street", status: "In Review", icon: Icons.traffic_outlined, statusColor: Colors.orange),
    Issue(title: "Streetlight Outage", status: "Resolved", icon: Icons.lightbulb_outline, statusColor: Colors.green),
    Issue(title: "Graffiti on Building", status: "In Progress", icon: Icons.format_paint_outlined, statusColor: Colors.blue),
  ];

  /// This function now handles waiting for the new issue from the details screen.
  Future<void> _pickImage(ImageSource source) async {
    final ImagePicker picker = ImagePicker();
    final XFile? imageFile = await picker.pickImage(
      source: source,
      imageQuality: 85,
    );

    if (imageFile != null && mounted) {
      // 1. AWAIT the result from the details screen
      final newIssue = await Navigator.push(
        context,
        MaterialPageRoute(
          builder: (context) => ReportDetailsScreen(imagePath: imageFile.path),
        ),
      );

      // 2. CHECK if a new issue was returned and UPDATE the list
      if (newIssue != null && newIssue is Issue) {
        setState(() {
          // Add the new report to the beginning of the list to show it first
          _issues.insert(0, newIssue);
        });
      }
    }
  }

  /// This function shows the "Take Photo" or "Choose from Gallery" options.
  void _showImageSourceActionSheet() {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (BuildContext context) {
        return SafeArea(
          child: Wrap(
            children: <Widget>[
              ListTile(
                leading: const Icon(Icons.photo_camera_outlined),
                title: Text('Take Photo', style: GoogleFonts.montserrat()),
                onTap: () {
                  Navigator.of(context).pop();
                  _pickImage(ImageSource.camera);
                },
              ),
              ListTile(
                leading: const Icon(Icons.photo_library_outlined),
                title: Text('Choose from Gallery', style: GoogleFonts.montserrat()),
                onTap: () {
                  Navigator.of(context).pop();
                  _pickImage(ImageSource.gallery);
                },
              ),
            ],
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8F9FA),
      appBar: AppBar(
        backgroundColor: const Color(0xFFF8F9FA),
        elevation: 0,
        automaticallyImplyLeading: false,
        title: Text("Home", style: GoogleFonts.montserrat(color: Colors.black87, fontWeight: FontWeight.bold, fontSize: 24)),
        actions: [
          IconButton(icon: const Icon(Icons.settings_outlined, color: Colors.black54, size: 26), onPressed: () {}),
          const SizedBox(width: 10),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.symmetric(horizontal: 16.0),
        children: [
          const SizedBox(height: 10),
          _buildReportNewIssueSection(),
          const SizedBox(height: 30),
          _buildPreviousReportsSection(),
        ],
      ),
    );
  }

  Widget _buildReportNewIssueSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text("Report New Issue", style: GoogleFonts.montserrat(fontSize: 22, fontWeight: FontWeight.bold, color: Colors.black87)),
        const SizedBox(height: 15),
        Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(20),
            boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 15, offset: const Offset(0, 5))],
          ),
          child: Column(
            children: [
              Container(
                height: 150,
                decoration: BoxDecoration(color: Colors.grey[200], borderRadius: BorderRadius.circular(15)),
                child: Center(child: Icon(Icons.add_a_photo_outlined, size: 50, color: Colors.grey[400])),
              ),
              const SizedBox(height: 20),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: _showImageSourceActionSheet,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.blue,
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                    elevation: 2,
                  ),
                  child: Text("Report New Issue", style: GoogleFonts.montserrat(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 16)),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildPreviousReportsSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text("My Previous Reports", style: GoogleFonts.montserrat(fontSize: 22, fontWeight: FontWeight.bold, color: Colors.black87)),
        const SizedBox(height: 15),
        ListView.separated(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          itemCount: _issues.length,
          itemBuilder: (context, index) => _buildIssueTile(_issues[index]),
          separatorBuilder: (context, index) => const SizedBox(height: 10),
        ),
      ],
    );
  }

  Widget _buildIssueTile(Issue issue) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(15),
        boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.04), blurRadius: 10)],
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(color: Colors.blue.withOpacity(0.1), borderRadius: BorderRadius.circular(10)),
            child: Icon(issue.icon, color: Colors.blue, size: 24),
          ),
          const SizedBox(width: 15),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(issue.title, style: GoogleFonts.montserrat(fontWeight: FontWeight.w600, fontSize: 16, color: Colors.black87)),
                const SizedBox(height: 4),
                Row(
                  children: [
                    Text("Status: ", style: GoogleFonts.openSans(color: Colors.grey[600], fontSize: 14)),
                    Text(issue.status, style: GoogleFonts.openSans(color: issue.statusColor, fontWeight: FontWeight.bold, fontSize: 14)),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}  //nilesh8kumar76@gmail.com