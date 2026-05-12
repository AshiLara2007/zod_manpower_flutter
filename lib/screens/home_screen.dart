import 'package:flutter/material.dart';
import 'package:cached_network_image/cached_network_image.dart';
import '../models/candidate.dart';
import '../services/api_service.dart';
import '../widgets/candidate_card.dart';
import 'saved_screen.dart';
import 'settings_screen.dart';

class HomeScreen extends StatefulWidget {
  @override
  _HomeScreenState createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int _currentIndex = 0;
  late ApiService _api;
  List<Candidate> _allCandidates = [];
  List<Candidate> _filteredCandidates = [];
  bool _isLoading = true;

  // Key to access SavedScreen state (using the public SavedScreenState)
  final GlobalKey<SavedScreenState> _savedScreenKey = GlobalKey<SavedScreenState>();

  // Filter variables
  String _selectedCategory = "All";
  String _selectedCountry = "All";
  String _searchQuery = "";
  bool _showReturnedOnly = false;

  final List<String> _categories = [
    "All", "House Maids", "Cooks", "Drivers",
    "Nurses", "Teachers", "Returned", "Recruitment"
  ];
  
  final List<String> _countries = [
    "All", "INDONESIA", "SRI LANKA", "PHILIPPINES",
    "BANGLADESH", "INDIA", "ETHIOPIA", "KENYA", "UGANDA"
  ];

  // Method to switch to Saved tab and refresh
  void _switchToSavedTab() {
    setState(() {
      _currentIndex = 1;
    });
    // Refresh saved screen after navigation
    Future.delayed(Duration(milliseconds: 150), () {
      _savedScreenKey.currentState?.refreshSaved();
    });
  }

  @override
  void initState() {
    super.initState();
    _api = ApiService();
    _loadCandidates();
  }

  Future<void> _loadCandidates() async {
    setState(() => _isLoading = true);
    try {
      final candidates = await _api.fetchTalents();
      setState(() {
        _allCandidates = candidates;
        _filteredCandidates = candidates;
        _isLoading = false;
      });
      
      Set<String> uniqueCountries = {};
      for (var c in candidates) {
        uniqueCountries.add(c.nationality.toUpperCase().trim());
      }
      print("Available countries in API: $uniqueCountries");
      
    } catch (e) {
      setState(() => _isLoading = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Error: $e"), backgroundColor: Colors.red),
      );
    }
  }

  void _applyFilters() {
    setState(() {
      _filteredCandidates = _allCandidates.where((candidate) {
        // 1. Search filter
        if (_searchQuery.isNotEmpty) {
          if (!candidate.name.toLowerCase().contains(_searchQuery.toLowerCase())) {
            return false;
          }
        }
        
        // 2. Category filter
        if (_selectedCategory != "All") {
          if (candidate.category != _selectedCategory) {
            return false;
          }
        }
        
        // 3. Country filter
        if (_selectedCountry != "All") {
          String candidateCountry = candidate.nationality.toUpperCase().trim();
          String selectedCountryUpper = _selectedCountry.toUpperCase().trim();
          
          if (candidateCountry != selectedCountryUpper) {
            return false;
          }
        }
        
        // 4. Returned Only filter
        if (_showReturnedOnly) {
          if (candidate.workerType != "Returned Housemaids") {
            return false;
          }
        }
        
        return true;
      }).toList();
    });
  }

  void _onCategoryChanged(String? value) {
    _selectedCategory = value ?? "All";
    _applyFilters();
  }

  void _onCountryChanged(String? value) {
    _selectedCountry = value ?? "All";
    _applyFilters();
  }

  void _onSearchChanged(String value) {
    _searchQuery = value;
    _applyFilters();
  }

  void _onReturnedOnlyChanged(bool value) {
    _showReturnedOnly = value;
    _applyFilters();
  }

  void _clearAllFilters() {
    setState(() {
      _selectedCategory = "All";
      _selectedCountry = "All";
      _showReturnedOnly = false;
      _searchQuery = "";
    });
    _applyFilters();
  }

  Widget _buildDropdown(List<String> items, String selectedValue, Function(String?) onChanged, String label) {
    return DropdownButtonFormField<String>(
      value: selectedValue,
      items: items.map((e) => DropdownMenuItem(value: e, child: Text(e))).toList(),
      onChanged: onChanged,
      decoration: InputDecoration(
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
        labelText: label,
        filled: true,
        fillColor: Colors.grey.shade50,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            CachedNetworkImage(
              imageUrl: "https://raw.githubusercontent.com/AshiLara2007/ZOD-Photos/main/ZOD%20LOGO%20(1).png",
              height: 35,
              width: 35,
              imageBuilder: (context, imageProvider) => CircleAvatar(
                backgroundImage: imageProvider,
                radius: 17.5,
              ),
              placeholder: (context, url) => CircleAvatar(
                radius: 17.5,
                backgroundColor: Colors.white,
                child: CircularProgressIndicator(strokeWidth: 2),
              ),
              errorWidget: (context, url, error) => CircleAvatar(
                radius: 17.5,
                backgroundColor: Colors.white,
                child: Icon(Icons.error, size: 20),
              ),
            ),
            SizedBox(width: 10),
            Text("ZOD Manpower", style: TextStyle(fontWeight: FontWeight.bold)),
          ],
        ),
        backgroundColor: Colors.teal,
        elevation: 0,
        centerTitle: true,
        flexibleSpace: Container(
          decoration: BoxDecoration(
            gradient: LinearGradient(colors: [Colors.teal.shade700, Colors.teal.shade400]),
          ),
        ),
      ),
      body: IndexedStack(
        index: _currentIndex,
        children: [
          // Home Content (index 0)
          Column(
            children: [
              Container(
                padding: EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Colors.white,
                  boxShadow: [BoxShadow(color: Colors.grey.shade200, blurRadius: 4)],
                ),
                child: TextField(
                  decoration: InputDecoration(
                    hintText: "Search by name...",
                    prefixIcon: Icon(Icons.search, color: Colors.teal),
                    suffixIcon: _searchQuery.isNotEmpty
                        ? IconButton(
                            icon: Icon(Icons.clear, color: Colors.grey),
                            onPressed: () {
                              _searchQuery = "";
                              _applyFilters();
                            },
                          )
                        : null,
                    border: OutlineInputBorder(borderRadius: BorderRadius.circular(30), borderSide: BorderSide.none),
                    filled: true,
                    fillColor: Colors.grey.shade100,
                  ),
                  onChanged: _onSearchChanged,
                ),
              ),
              Expanded(
                child: _isLoading
                    ? Center(child: CircularProgressIndicator(color: Colors.teal))
                    : SingleChildScrollView(
                        child: Column(
                          children: [
                            Padding(
                              padding: const EdgeInsets.fromLTRB(12, 12, 12, 0),
                              child: _buildDropdown(_categories, _selectedCategory, _onCategoryChanged, "Category"),
                            ),
                            Padding(
                              padding: const EdgeInsets.fromLTRB(12, 12, 12, 0),
                              child: _buildDropdown(_countries, _selectedCountry, _onCountryChanged, "Country"),
                            ),
                            SwitchListTile(
                              title: Text("Returned Housemaids only", style: TextStyle(fontWeight: FontWeight.w500)),
                              value: _showReturnedOnly,
                              onChanged: _onReturnedOnlyChanged,
                              activeColor: Colors.teal,
                              secondary: Icon(
                                _showReturnedOnly ? Icons.check_circle : Icons.circle_outlined,
                                color: Colors.teal,
                              ),
                            ),
                            Divider(height: 20, thickness: 1, color: Colors.grey.shade200),
                            Padding(
                              padding: const EdgeInsets.symmetric(horizontal: 12),
                              child: Row(
                                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                children: [
                                  Text(
                                    "📊 ${_filteredCandidates.length} candidates found",
                                    style: TextStyle(fontWeight: FontWeight.w600, fontSize: 16),
                                  ),
                                  if (_selectedCategory != "All" || _selectedCountry != "All" || _showReturnedOnly || _searchQuery.isNotEmpty)
                                    TextButton(
                                      onPressed: _clearAllFilters,
                                      child: Text("Clear All", style: TextStyle(color: Colors.teal)),
                                    ),
                                ],
                              ),
                            ),
                            _filteredCandidates.isEmpty
                                ? Container(
                                    padding: EdgeInsets.all(50),
                                    child: Column(
                                      children: [
                                        Icon(Icons.search_off, size: 80, color: Colors.grey),
                                        SizedBox(height: 16),
                                        Text("No candidates found", style: TextStyle(fontSize: 18, color: Colors.grey)),
                                        Text("Try changing your filters", style: TextStyle(fontSize: 14, color: Colors.grey.shade500)),
                                      ],
                                    ),
                                  )
                                : ListView.builder(
                                    shrinkWrap: true,
                                    physics: NeverScrollableScrollPhysics(),
                                    itemCount: _filteredCandidates.length,
                                    itemBuilder: (ctx, i) {
                                      return CandidateCard(
                                        candidate: _filteredCandidates[i],
                                        onSavedCallback: _switchToSavedTab,
                                      );
                                    },
                                  ),
                            SizedBox(height: 20),
                          ],
                        ),
                      ),
              ),
            ],
          ),
          // Saved Screen (index 1)
          SavedScreen(key: _savedScreenKey),
          // Settings Screen (index 2)
          SettingsScreen(),
        ],
      ),
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _currentIndex,
        onTap: (index) => setState(() => _currentIndex = index),
        type: BottomNavigationBarType.fixed,
        selectedItemColor: Colors.teal,
        items: [
          BottomNavigationBarItem(icon: Icon(Icons.home), label: "Home"),
          BottomNavigationBarItem(icon: Icon(Icons.favorite), label: "Saved"),
          BottomNavigationBarItem(icon: Icon(Icons.settings), label: "Settings"),
        ],
      ),
    );
  }
}