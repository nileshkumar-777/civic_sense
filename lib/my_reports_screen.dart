import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

// Data model for a report (can be moved to a separate file later)
class Report {
  final String title;
  final String status;
  final IconData icon;
  final Color statusColor;

  Report({
    required this.title,
    required this.status,
    required this.icon,
    required this.statusColor,
  });
}

class MyReportsScreen extends StatefulWidget {
  const MyReportsScreen({super.key});

  @override
  State<MyReportsScreen> createState() => _MyReportsScreenState();
}

class _MyReportsScreenState extends State<MyReportsScreen> {
  // Dummy data for previously submitted reports
  final List<Report> _reports = [
    Report(
      title: "Pothole on Elm Street",
      status: "In Review",
      icon: Icons.traffic_outlined,
      statusColor: Colors.orange,
    ),
    Report(
      title: "Streetlight Outage",
      status: "Resolved",
      icon: Icons.lightbulb_outline,
      statusColor: Colors.green,
    ),
    Report(
      title: "Graffiti on Building",
      status: "In Progress",
      icon: Icons.format_paint_outlined,
      statusColor: Colors.blue,
    ),
    Report(
      title: "Water Logging near park",
      status: "Submitted",
      icon: Icons.water_drop_outlined,
      statusColor: Colors.grey,
    ),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: const Color(0xFFF8F9FA),
        elevation: 0,
        title: Text(
          "My Reports",
          style: GoogleFonts.montserrat(
            color: Colors.black87,
            fontWeight: FontWeight.bold,
            fontSize: 24,
          ),
        ),
      ),
      backgroundColor: const Color(0xFFF8F9FA),
      body: _reports.isEmpty
          ? _buildEmptyState()
          : _buildReportsList(),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.article_outlined, size: 80, color: Colors.grey[400]),
          const SizedBox(height: 20),
          Text(
            'No reports yet.',
            style: GoogleFonts.montserrat(
              fontSize: 18,
              color: Colors.grey[600],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildReportsList() {
    return ListView.separated(
      padding: const EdgeInsets.all(16.0),
      itemCount: _reports.length,
      itemBuilder: (context, index) {
        return _buildReportTile(_reports[index]);
      },
      separatorBuilder: (context, index) => const SizedBox(height: 12),
    );
  }

  Widget _buildReportTile(Report report) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(15),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 10,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: Colors.blue.withOpacity(0.1),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(report.icon, color: Colors.blue, size: 24),
          ),
          const SizedBox(width: 15),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  report.title,
                  style: GoogleFonts.montserrat(
                    fontWeight: FontWeight.w600,
                    fontSize: 16,
                    color: Colors.black87,
                  ),
                ),
                const SizedBox(height: 4),
                Row(
                  children: [
                    Text(
                      "Status: ",
                      style: GoogleFonts.openSans(color: Colors.grey[600], fontSize: 14),
                    ),
                    Text(
                      report.status,
                      style: GoogleFonts.openSans(
                        color: report.statusColor,
                        fontWeight: FontWeight.bold,
                        fontSize: 14,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

