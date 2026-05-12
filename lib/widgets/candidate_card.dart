import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:url_launcher/url_launcher.dart';
import '../models/candidate.dart';
import '../screens/profile_screen.dart';

class CandidateCard extends StatelessWidget {
  final Candidate candidate;
  final VoidCallback? onSavedCallback;

  const CandidateCard({super.key, required this.candidate, this.onSavedCallback});

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      elevation: 3,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
      child: InkWell(
        onTap: () {
          HapticFeedback.lightImpact();
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (_) => ProfileScreen(
                candidate: candidate,
                onSaved: onSavedCallback,
              ),
            ),
          );
        },
        borderRadius: BorderRadius.circular(15),
        child: Padding(
          padding: const EdgeInsets.all(12.0),
          child: Row(
            children: [
              CircleAvatar(
                radius: 40,
                backgroundImage: candidate.imageUrl.isNotEmpty
                    ? CachedNetworkImageProvider(candidate.imageUrl)
                    : null,
                child: candidate.imageUrl.isEmpty
                    ? Icon(Icons.person, size: 40, color: Colors.teal)
                    : null,
                backgroundColor: Colors.teal.shade50,
              ),
              SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      candidate.name,
                      style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18),
                    ),
                    SizedBox(height: 4),
                    Text(
                      candidate.subCategory,
                      style: TextStyle(color: Colors.grey.shade600),
                    ),
                    Text(
                      "${candidate.nationality} | ${candidate.salary} QAR",
                      style: TextStyle(fontSize: 13),
                    ),
                    SizedBox(height: 8),
                    ElevatedButton.icon(
                      onPressed: () async {
                        HapticFeedback.lightImpact();
                        String message =
                            "Hi, I'm interested in hiring ${candidate.name} (${candidate.subCategory}) from ${candidate.nationality}";
                        await launchUrl(Uri.parse(
                            "https://wa.me/97455355206?text=${Uri.encodeComponent(message)}"));
                      },
                      icon: Icon(Icons.chat, size: 18),
                      label: Text("Hire"),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.teal,
                        shape: StadiumBorder(),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}