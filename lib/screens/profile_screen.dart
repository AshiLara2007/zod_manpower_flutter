import 'dart:io';
import 'package:flutter/material.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'dart:convert';
import '../models/candidate.dart';
import '../services/download_service.dart';
import '../screens/home_screen.dart';

class ProfileScreen extends StatefulWidget {
  final Candidate candidate;
  final Function? onSaved; // Callback to notify HomeScreen to switch to Saved tab
  const ProfileScreen({required this.candidate, this.onSaved});

  @override
  _ProfileScreenState createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  bool _isSaved = false;
  bool _isDownloading = false;

  @override
  void initState() {
    super.initState();
    _checkIfSaved();
  }

  void _checkIfSaved() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    String? savedJson = prefs.getString('saved_profiles');
    if (savedJson != null) {
      List<dynamic> list = json.decode(savedJson);
      setState(() {
        _isSaved = list.any((item) => item['id'] == widget.candidate.id);
      });
    }
  }

  Future<void> _saveProfile() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    String? savedJson = prefs.getString('saved_profiles');
    List<dynamic> list = savedJson != null ? json.decode(savedJson) : [];
    
    if (!_isSaved) {
      // Add to saved list
      list.add(widget.candidate.toJson());
      await prefs.setString('saved_profiles', json.encode(list));
      setState(() => _isSaved = true);
      
      // Show success message
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text("✓ Profile saved successfully!"),
          backgroundColor: Colors.green,
          duration: Duration(seconds: 1),
        ),
      );
      
      // Auto navigate to Saved tab in HomeScreen
      await Future.delayed(Duration(milliseconds: 500));
      if (mounted) {
        // Call callback to switch to Saved tab
        if (widget.onSaved != null) {
          widget.onSaved!();
        }
        // Go back to HomeScreen which now shows Saved tab
        Navigator.pop(context);
      }
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text("Profile already saved!"),
          backgroundColor: Colors.orange,
          duration: Duration(seconds: 1),
        ),
      );
    }
  }

  void _showPdfViewer() {
    if (widget.candidate.cvUrl.isEmpty || widget.candidate.cvUrl == "#") {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("CV not available"), backgroundColor: Colors.red),
      );
      return;
    }
    launchUrl(Uri.parse(widget.candidate.cvUrl), mode: LaunchMode.externalApplication);
  }

  Future<void> _downloadCV() async {
    if (widget.candidate.cvUrl.isEmpty || widget.candidate.cvUrl == "#") {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("CV not available"), backgroundColor: Colors.red),
      );
      return;
    }
    setState(() => _isDownloading = true);
    String fileName = "${widget.candidate.name}_CV.pdf";
    String? result = await DownloadService.downloadCv(widget.candidate.cvUrl, fileName);
    setState(() => _isDownloading = false);
    if (result != null && !result.contains("Error") && !result.contains("denied")) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Saved to ZOD Manpower folder"), backgroundColor: Colors.green),
      );
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(result ?? "Download failed"), backgroundColor: Colors.red),
      );
    }
  }

  void _openWhatsAppWithMessage() async {
    String name = widget.candidate.name;
    String age = widget.candidate.age;
    String gender = widget.candidate.gender;
    String marital = widget.candidate.maritalStatus ?? "N/A";
    String religion = widget.candidate.religion ?? "N/A";
    String job = widget.candidate.subCategory;
    String country = widget.candidate.nationality;
    String exp = widget.candidate.experience;
    String salary = widget.candidate.salary;
    String worker = widget.candidate.workerType;
    String cv = widget.candidate.cvUrl.isNotEmpty && widget.candidate.cvUrl != "#" 
        ? widget.candidate.cvUrl 
        : "Not Available";

    String message = """
╔══════════════════════════════════════════════════════════╗
║           🤝 ZOD MANPOWER RECRUITMENT - DOHA, QATAR 🤝          ║
╚══════════════════════════════════════════════════════════╝

┌─────────────────────────────────────────────────────────┐
│                    📋 CANDIDATE DETAILS                  │
└─────────────────────────────────────────────────────────┘

🔹 *Name:* $name
🔹 *Age:* $age years
🔹 *Gender:* $gender
🔹 *Marital Status:* $marital
🔹 *Religion:* $religion

┌─────────────────────────────────────────────────────────┐
│                    💼 JOB INFORMATION                    │
└─────────────────────────────────────────────────────────┘

🔹 *Position:* $job
🔹 *Country:* $country
🔹 *Experience:* $exp
🔹 *Salary:* $salary QAR
🔹 *Worker Type:* $worker

┌─────────────────────────────────────────────────────────┐
│                    📎 DOCUMENTS                         │
└─────────────────────────────────────────────────────────┘

🔹 *CV Link:* $cv

┌─────────────────────────────────────────────────────────┐
│                    🌐 WEBSITE                           │
└─────────────────────────────────────────────────────────┘

🔹 https://zodmanpower.info

──────────────────────────────────────────────────────────

📞 *Contact us:*
   • WhatsApp: +974 5535 5206
   • Email: info@zodmanpower.info

──────────────────────────────────────────────────────────

✅ *Reply "HIRE ${name.toUpperCase()} to proceed*
""";

    final Uri whatsappUri = Uri.parse(
      "https://wa.me/97455355206?text=${Uri.encodeComponent(message)}",
    );
    if (await canLaunchUrl(whatsappUri)) {
      await launchUrl(whatsappUri, mode: LaunchMode.externalApplication);
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Could not open WhatsApp"), backgroundColor: Colors.red),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              Colors.teal.shade700,
              Colors.teal.shade500,
              Colors.cyan.shade300,
            ],
          ),
        ),
        child: SafeArea(
          child: Column(
            children: [
              // Custom App Bar
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Container(
                      decoration: BoxDecoration(
                        color: Colors.white.withOpacity(0.2),
                        borderRadius: BorderRadius.circular(30),
                      ),
                      child: IconButton(
                        icon: Icon(Icons.arrow_back_ios, color: Colors.white, size: 20),
                        onPressed: () => Navigator.pop(context),
                      ),
                    ),
                    Text(
                      "Profile",
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 18,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    Container(
                      decoration: BoxDecoration(
                        color: Colors.white.withOpacity(0.2),
                        borderRadius: BorderRadius.circular(30),
                      ),
                      child: IconButton(
                        icon: Icon(
                          _isSaved ? Icons.favorite : Icons.favorite_border,
                          color: _isSaved ? Colors.red : Colors.white,
                          size: 22,
                        ),
                        onPressed: _saveProfile,
                      ),
                    ),
                  ],
                ),
              ),
              // Profile Header
              Transform.translate(
                offset: Offset(0, -20),
                child: Column(
                  children: [
                    Container(
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withOpacity(0.2),
                            blurRadius: 20,
                            offset: Offset(0, 10),
                          ),
                        ],
                      ),
                      child: CircleAvatar(
                        radius: 70,
                        backgroundColor: Colors.white,
                        child: CircleAvatar(
                          radius: 66,
                          backgroundImage: widget.candidate.imageUrl.isNotEmpty
                              ? CachedNetworkImageProvider(widget.candidate.imageUrl)
                              : null,
                          child: widget.candidate.imageUrl.isEmpty
                              ? Icon(Icons.person, size: 50, color: Colors.teal)
                              : null,
                        ),
                      ),
                    ),
                    SizedBox(height: 12),
                    Text(
                      widget.candidate.name,
                      style: TextStyle(
                        fontSize: 26,
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                        letterSpacing: 0.5,
                      ),
                    ),
                    SizedBox(height: 6),
                    Container(
                      padding: EdgeInsets.symmetric(horizontal: 16, vertical: 6),
                      decoration: BoxDecoration(
                        color: Colors.white.withOpacity(0.25),
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Text(
                        widget.candidate.subCategory,
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 14,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ),
                    SizedBox(height: 8),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(Icons.location_on, size: 16, color: Colors.white.withOpacity(0.8)),
                        SizedBox(width: 4),
                        Text(
                          widget.candidate.nationality,
                          style: TextStyle(color: Colors.white.withOpacity(0.9), fontSize: 14),
                        ),
                        SizedBox(width: 16),
                        Icon(Icons.attach_money, size: 16, color: Colors.white.withOpacity(0.8)),
                        SizedBox(width: 4),
                        Text(
                          "${widget.candidate.salary} QAR",
                          style: TextStyle(color: Colors.white.withOpacity(0.9), fontSize: 14),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              // Main Content Card
              Expanded(
                child: Container(
                  margin: EdgeInsets.only(top: 20),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.only(
                      topLeft: Radius.circular(35),
                      topRight: Radius.circular(35),
                    ),
                  ),
                  child: ClipRRect(
                    borderRadius: BorderRadius.only(
                      topLeft: Radius.circular(35),
                      topRight: Radius.circular(35),
                    ),
                    child: SingleChildScrollView(
                      padding: EdgeInsets.symmetric(horizontal: 20, vertical: 25),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          // Stats Row
                          Row(
                            children: [
                              _buildStatCard(Icons.work_history, "Experience", widget.candidate.experience),
                              SizedBox(width: 12),
                              _buildStatCard(Icons.family_restroom, "Status", widget.candidate.maritalStatus ?? "N/A"),
                              SizedBox(width: 12),
                              _buildStatCard(Icons.self_improvement, "Religion", widget.candidate.religion ?? "N/A"),
                            ],
                          ),
                          SizedBox(height: 24),
                          // Personal Details Section
                          _buildSectionTitle(Icons.person_outline, "Personal Details"),
                          SizedBox(height: 12),
                          _buildInfoCard([
                            _infoItem("Age", widget.candidate.age, Icons.cake),
                            _infoItem("Gender", widget.candidate.gender, Icons.people),
                            _infoItem("Marital Status", widget.candidate.maritalStatus ?? "N/A", Icons.family_restroom),
                            _infoItem("Religion", widget.candidate.religion ?? "N/A", Icons.self_improvement),
                          ]),
                          SizedBox(height: 20),
                          // Professional Details Section
                          _buildSectionTitle(Icons.business_center, "Professional Details"),
                          SizedBox(height: 12),
                          _buildInfoCard([
                            _infoItem("Position", widget.candidate.subCategory, Icons.work),
                            _infoItem("Nationality", widget.candidate.nationality, Icons.flag),
                            _infoItem("Experience", widget.candidate.experience, Icons.timeline),
                            _infoItem("Salary", "${widget.candidate.salary} QAR", Icons.attach_money),
                            _infoItem("Worker Type", widget.candidate.workerType, Icons.badge),
                          ]),
                          SizedBox(height: 30),
                          // Action Buttons
                          Row(
                            children: [
                              Expanded(
                                child: _buildActionButton(
                                  icon: Icons.picture_as_pdf,
                                  label: "View CV",
                                  color: Colors.teal,
                                  onPressed: _showPdfViewer,
                                ),
                              ),
                              SizedBox(width: 15),
                              Expanded(
                                child: _buildActionButton(
                                  icon: _isDownloading ? Icons.hourglass_empty : Icons.download,
                                  label: "Download CV",
                                  color: Colors.blue,
                                  onPressed: _downloadCV,
                                  isLoading: _isDownloading,
                                ),
                              ),
                            ],
                          ),
                          SizedBox(height: 12),
                          _buildActionButton(
                            icon: Icons.chat,
                            label: "Hire Now",
                            color: Colors.green,
                            onPressed: _openWhatsAppWithMessage,
                          ),
                          SizedBox(height: 20),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildStatCard(IconData icon, String label, String value) {
    return Expanded(
      child: Container(
        padding: EdgeInsets.symmetric(vertical: 12),
        decoration: BoxDecoration(
          color: Colors.teal.shade50,
          borderRadius: BorderRadius.circular(16),
        ),
        child: Column(
          children: [
            Icon(icon, size: 24, color: Colors.teal.shade600),
            SizedBox(height: 6),
            Text(
              value,
              style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
            ),
            Text(
              label,
              style: TextStyle(fontSize: 11, color: Colors.grey.shade600),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSectionTitle(IconData icon, String title) {
    return Row(
      children: [
        Icon(icon, size: 22, color: Colors.teal.shade600),
        SizedBox(width: 8),
        Text(
          title,
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.bold,
            color: Colors.grey.shade800,
          ),
        ),
      ],
    );
  }

  Widget _buildInfoCard(List<Widget> items) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.grey.shade50,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Column(
        children: items,
      ),
    );
  }

  Widget _infoItem(String label, String value, IconData icon) {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: BoxDecoration(
        border: Border(
          bottom: BorderSide(color: Colors.grey.shade200, width: 0.5),
        ),
      ),
      child: Row(
        children: [
          Container(
            padding: EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: Colors.teal.shade100,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(icon, size: 18, color: Colors.teal.shade700),
          ),
          SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: TextStyle(fontSize: 12, color: Colors.grey.shade500),
                ),
                SizedBox(height: 2),
                Text(
                  value,
                  style: TextStyle(fontSize: 15, fontWeight: FontWeight.w500),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildActionButton({
    required IconData icon,
    required String label,
    required Color color,
    required VoidCallback onPressed,
    bool isLoading = false,
  }) {
    return ElevatedButton(
      onPressed: onPressed,
      style: ElevatedButton.styleFrom(
        backgroundColor: color,
        padding: EdgeInsets.symmetric(vertical: 14),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        elevation: 2,
      ),
      child: isLoading
          ? SizedBox(
              width: 22,
              height: 22,
              child: CircularProgressIndicator(
                strokeWidth: 2,
                valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
              ),
            )
          : Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(icon, size: 20, color: Colors.white),
                SizedBox(width: 10),
                Text(
                  label,
                  style: TextStyle(fontSize: 15, fontWeight: FontWeight.w600),
                ),
              ],
            ),
    );
  }
}