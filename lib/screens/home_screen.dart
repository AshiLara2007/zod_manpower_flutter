import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter_staggered_animations/flutter_staggered_animations.dart';
import 'package:shimmer/shimmer.dart';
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
  final RefreshIndicatorKey = GlobalKey<RefreshIndicatorState>();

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

  final GlobalKey<SavedScreenState> _savedScreenKey = GlobalKey<SavedScreenState>();

  void _switchToSavedTab() {
    setState(() => _currentIndex = 1);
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
    } catch (e) {
      setState(() => _isLoading = false);
      _showToast("Error: $e");
    }
  }

  Future<void> _refreshCandidates() async {
    try {
      final candidates = await _api.fetchTalents();
      setState(() {
        _allCandidates = candidates;
        _filteredCandidates = candidates;
      });
      _showToast("Refreshed successfully");
    } catch (e) {
      _showToast("Error refreshing");
    }
  }

  void _showToast(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: Colors.teal,
        duration: Duration(seconds: 1),
        behavior: SnackBarBehavior.floating,
      ),
    );
    // Haptic feedback for iOS
    HapticFeedback.lightImpact();
  }

  void _openFilterSheet() {
    showModalBottomSheet(
      context: context,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(20))),
      builder: (context) => StatefulBuilder(
        builder: (context, setStateSheet) {
          return Container(
            padding: EdgeInsets.all(20),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text("Filters", style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
                SizedBox(height: 20),
                _buildBottomSheetDropdown(_categories, _selectedCategory, (val) {
                  setStateSheet(() => _selectedCategory = val ?? "All");
                  _onCategoryChanged(val);
                }, "Category"),
                SizedBox(height: 15),
                _buildBottomSheetDropdown(_countries, _selectedCountry, (val) {
                  setStateSheet(() => _selectedCountry = val ?? "All");
                  _onCountryChanged(val);
                }, "Country"),
                SizedBox(height: 15),
                SwitchListTile(
                  title: Text("Returned Housemaids only"),
                  value: _showReturnedOnly,
                  onChanged: (val) {
                    setStateSheet(() => _showReturnedOnly = val);
                    _onReturnedOnlyChanged(val);
                  },
                  activeColor: Colors.teal,
                ),
                SizedBox(height: 20),
                ElevatedButton(
                  onPressed: () => Navigator.pop(context),
                  child: Text("Apply Filters"),
                  style: ElevatedButton.styleFrom(backgroundColor: Colors.teal, minimumSize: Size(double.infinity, 45)),
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _buildBottomSheetDropdown(List<String> items, String selectedValue, Function(String?) onChanged, String label) {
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

  void _applyFilters() {
    setState(() {
      _filteredCandidates = _allCandidates.where((candidate) {
        if (_searchQuery.isNotEmpty && !candidate.name.toLowerCase().contains(_searchQuery.toLowerCase())) return false;
        if (_selectedCategory != "All" && candidate.category != _selectedCategory) return false;
        if (_selectedCountry != "All") {
          if (candidate.nationality.toUpperCase().trim() != _selectedCountry.toUpperCase().trim()) return false;
        }
        if (_showReturnedOnly && candidate.workerType != "Returned Housemaids") return false;
        return true;
      }).toList();
    });
  }

  void _onCategoryChanged(String? value) { _selectedCategory = value ?? "All"; _applyFilters(); }
  void _onCountryChanged(String? value) { _selectedCountry = value ?? "All"; _applyFilters(); }
  void _onSearchChanged(String value) { _searchQuery = value; _applyFilters(); }
  void _onReturnedOnlyChanged(bool value) { _showReturnedOnly = value; _applyFilters(); }
  void _clearAllFilters() {
    setState(() {
      _selectedCategory = "All";
      _selectedCountry = "All";
      _showReturnedOnly = false;
      _searchQuery = "";
    });
    _applyFilters();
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
              imageBuilder: (context, imageProvider) => CircleAvatar(backgroundImage: imageProvider, radius: 17.5),
              placeholder: (context, url) => CircleAvatar(radius: 17.5, backgroundColor: Colors.white, child: CircularProgressIndicator(strokeWidth: 2)),
              errorWidget: (context, url, error) => CircleAvatar(radius: 17.5, backgroundColor: Colors.white, child: Icon(Icons.error, size: 20)),
            ),
            SizedBox(width: 10),
            Text("ZOD Manpower", style: TextStyle(fontWeight: FontWeight.bold)),
          ],
        ),
        backgroundColor: Colors.teal,
        elevation: 0,
        centerTitle: true,
        actions: [
          IconButton(icon: Icon(Icons.filter_list), onPressed: _openFilterSheet),
        ],
        flexibleSpace: Container(decoration: BoxDecoration(gradient: LinearGradient(colors: [Colors.teal.shade700, Colors.teal.shade400]))),
      ),
      body: IndexedStack(
        index: _currentIndex,
        children: [
          RefreshIndicator(
            key: RefreshIndicatorKey,
            onRefresh: _refreshCandidates,
            child: Column(
              children: [
                Container(
                  padding: EdgeInsets.all(12),
                  child: TextField(
                    decoration: InputDecoration(
                      hintText: "Search by name...",
                      prefixIcon: Icon(Icons.search, color: Colors.teal),
                      suffixIcon: _searchQuery.isNotEmpty ? IconButton(icon: Icon(Icons.clear), onPressed: _clearAllFilters) : null,
                      border: OutlineInputBorder(borderRadius: BorderRadius.circular(30), borderSide: BorderSide.none),
                      filled: true,
                      fillColor: Colors.grey.shade100,
                    ),
                    onChanged: _onSearchChanged,
                  ),
                ),
                Expanded(
                  child: _isLoading
                      ? _buildShimmerLoading()
                      : _filteredCandidates.isEmpty
                          ? Center(child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [Icon(Icons.search_off, size: 80, color: Colors.grey), Text("No candidates found", style: TextStyle(fontSize: 18))]))
                          : AnimationLimiter(
                              child: ListView.builder(
                                padding: EdgeInsets.all(12),
                                itemCount: _filteredCandidates.length,
                                itemBuilder: (ctx, i) => AnimationConfiguration.staggeredList(
                                  position: i,
                                  duration: Duration(milliseconds: 500),
                                  child: SlideAnimation(verticalOffset: 50, child: FadeInAnimation(child: CandidateCard(candidate: _filteredCandidates[i], onSavedCallback: _switchToSavedTab))),
                                ),
                              ),
                            ),
                ),
              ],
            ),
          ),
          SavedScreen(key: _savedScreenKey),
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

  Widget _buildShimmerLoading() {
    return ListView.builder(
      itemCount: 6,
      itemBuilder: (_, __) => Shimmer.fromColors(
        baseColor: Colors.grey.shade300,
        highlightColor: Colors.grey.shade100,
        child: Card(margin: EdgeInsets.all(12), child: Container(height: 100)),
      ),
    );
  }
}