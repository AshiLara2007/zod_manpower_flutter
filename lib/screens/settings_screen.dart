import 'package:flutter/material.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:url_launcher/url_launcher.dart';
import 'language_screen.dart';

class SettingsScreen extends StatelessWidget {
  void _clearCache(BuildContext context) async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    await prefs.remove('zod_candidates_cache');
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text("Cache cleared"), backgroundColor: Colors.teal),
    );
  }

  void _changeLanguage(BuildContext context) async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    await prefs.remove('isLanguageSelected');
    Navigator.pushReplacement(context, MaterialPageRoute(builder: (_) => LanguageScreen()));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      // No AppBar - completely removed
      body: ListView(
        padding: EdgeInsets.symmetric(vertical: 20),
        children: [
          // Header with logo and text (optional - add if you want)
          Padding(
            padding: EdgeInsets.symmetric(horizontal: 20, vertical: 10),
            child: Row(
              children: [
                CachedNetworkImage(
                  imageUrl: "https://raw.githubusercontent.com/AshiLara2007/ZOD-Photos/main/ZOD%20LOGO%20(1).png",
                  height: 40,
                  width: 40,
                  imageBuilder: (context, imageProvider) => CircleAvatar(
                    backgroundImage: imageProvider,
                    radius: 20,
                  ),
                  placeholder: (context, url) => CircleAvatar(
                    radius: 20,
                    backgroundColor: Colors.teal.shade100,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  ),
                  errorWidget: (context, url, error) => CircleAvatar(
                    radius: 20,
                    backgroundColor: Colors.teal.shade100,
                    child: Icon(Icons.error, size: 20),
                  ),
                ),
                SizedBox(width: 12),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      "ZOD Manpower",
                      style: TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                        color: Colors.teal.shade700,
                      ),
                    ),
                    Text(
                      "Version 1.0.1",
                      style: TextStyle(fontSize: 12, color: Colors.grey.shade500),
                    ),
                  ],
                ),
              ],
            ),
          ),
          Divider(height: 30, thickness: 1, color: Colors.grey.shade200),
          // Settings Tiles
          _buildSettingsTile(Icons.language, "Change Language", () => _changeLanguage(context), context),
          _buildSettingsTile(Icons.delete_sweep, "Clear Cache", () => _clearCache(context), context),
          _buildSettingsTile(Icons.share, "Share App", () {}, context),
          Divider(height: 20, thickness: 1, color: Colors.grey.shade200),
          _buildSettingsTile(Icons.email, "info@zodmanpower.info", () => launchUrl(Uri.parse("mailto:info@zodmanpower.info")), context),
          _buildSettingsTile(Icons.phone, "+974 5535 5206", () => launchUrl(Uri.parse("tel:+97455355206")), context),
          _buildSettingsTile(Icons.web, "Website", () => launchUrl(Uri.parse("https://zodmanpower.info")), context),
          Divider(height: 20, thickness: 1, color: Colors.grey.shade200),
          _buildSettingsTile(Icons.facebook, "Facebook", () => launchUrl(Uri.parse("https://www.facebook.com/profile.php?id=61573964615952")), context),
          _buildSettingsTile(Icons.tiktok, "TikTok", () => launchUrl(Uri.parse("https://www.tiktok.com/@zodmanpower")), context),
          _buildSettingsTile(Icons.verified, "Twitter", () => launchUrl(Uri.parse("https://twitter.com/zodmanpower")), context),
        ],
      ),
    );
  }

  Widget _buildSettingsTile(IconData icon, String title, VoidCallback onTap, BuildContext context) {
    return ListTile(
      leading: Icon(icon, color: Colors.teal),
      title: Text(title),
      trailing: Icon(Icons.chevron_right, color: Colors.grey),
      onTap: onTap,
      contentPadding: EdgeInsets.symmetric(horizontal: 20, vertical: 4),
    );
  }
}