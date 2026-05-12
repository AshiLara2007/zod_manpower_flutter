import 'package:flutter/material.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'dart:convert';
import '../models/candidate.dart';
import 'profile_screen.dart';

class SavedScreenState extends State<SavedScreen> {
  List<Candidate> _saved = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadSaved();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _loadSaved();
  }

  Future<void> _loadSaved() async {
    setState(() => _isLoading = true);
    SharedPreferences prefs = await SharedPreferences.getInstance();
    String? jsonStr = prefs.getString('saved_profiles');
    if (jsonStr != null && jsonStr.isNotEmpty) {
      List<dynamic> list = json.decode(jsonStr);
      setState(() {
        _saved = list.map((item) => Candidate.fromJson(item)).toList();
        _isLoading = false;
      });
    } else {
      setState(() {
        _saved = [];
        _isLoading = false;
      });
    }
  }

  void refreshSaved() {
    _loadSaved();
  }

  Future<void> _removeFromSaved(Candidate candidate) async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    String? jsonStr = prefs.getString('saved_profiles');
    if (jsonStr != null) {
      List<dynamic> list = json.decode(jsonStr);
      list.removeWhere((item) => item['id'] == candidate.id);
      await prefs.setString('saved_profiles', json.encode(list));
      _loadSaved();
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Removed from saved"), backgroundColor: Colors.orange),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      // No AppBar - completely removed
      body: _isLoading
          ? Center(child: CircularProgressIndicator(color: Colors.teal))
          : _saved.isEmpty
              ? Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(Icons.favorite_border, size: 80, color: Colors.grey),
                      SizedBox(height: 16),
                      Text(
                        "No saved profiles yet",
                        style: TextStyle(fontSize: 18, color: Colors.grey),
                      ),
                      Text(
                        "Save profiles from the home screen",
                        style: TextStyle(fontSize: 14, color: Colors.grey.shade500),
                      ),
                    ],
                  ),
                )
              : RefreshIndicator(
                  onRefresh: _loadSaved,
                  child: ListView.builder(
                    padding: EdgeInsets.all(12),
                    itemCount: _saved.length,
                    itemBuilder: (ctx, i) => Card(
                      margin: EdgeInsets.only(bottom: 12),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
                      elevation: 3,
                      child: ListTile(
                        leading: CircleAvatar(
                          radius: 30,
                          backgroundImage: _saved[i].imageUrl.isNotEmpty
                              ? NetworkImage(_saved[i].imageUrl)
                              : null,
                          child: _saved[i].imageUrl.isEmpty ? Icon(Icons.person) : null,
                        ),
                        title: Text(
                          _saved[i].name,
                          style: TextStyle(fontWeight: FontWeight.bold),
                        ),
                        subtitle: Text("${_saved[i].subCategory} | ${_saved[i].nationality}"),
                        trailing: IconButton(
                          icon: Icon(Icons.delete, color: Colors.red),
                          onPressed: () => _removeFromSaved(_saved[i]),
                        ),
                        onTap: () async {
                          await Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) => ProfileScreen(
                                candidate: _saved[i],
                                onSaved: () {
                                  _loadSaved();
                                },
                              ),
                            ),
                          );
                          _loadSaved();
                        },
                      ),
                    ),
                  ),
                ),
    );
  }
}

class SavedScreen extends StatefulWidget {
  const SavedScreen({super.key});

  @override
  SavedScreenState createState() => SavedScreenState();
}