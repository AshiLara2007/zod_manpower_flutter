import 'dart:convert';
import 'dart:math';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import '../models/candidate.dart';

class ApiService {
  static const String apiUrl = "https://zodmanpower.info/api/talents";
  static const String cacheKey = "zod_candidates_cache";

  Future<List<Candidate>> fetchTalents({bool useOffline = false}) async {
    try {
      // 1. Try cache first
      List<Candidate>? cached = await _getCachedCandidates();
      if (cached != null && cached.isNotEmpty) {
        print("✅ Using cached data (${cached.length} candidates)");
        _fetchAndUpdateCache();
        return cached;
      }
      // 2. No cache: fetch fresh
      print("🔄 Fetching fresh data from API...");
      return await _fetchFromNetwork();
    } catch (e) {
      print("❌ Error in fetchTalents: $e");
      if (useOffline) {
        List<Candidate>? cached = await _getCachedCandidates();
        if (cached != null && cached.isNotEmpty) {
          print("📦 Using cache after network error");
          return cached;
        }
      }
      throw Exception("Network error: $e");
    }
  }

  Future<List<Candidate>> _fetchFromNetwork() async {
    try {
      final response = await http.get(Uri.parse(apiUrl));
      print("📡 API Response Status: ${response.statusCode}");
      
      if (response.statusCode == 200) {
        String responseBody = response.body;
        print("📄 API Response length: ${responseBody.length} characters");
        
        // Print sample of response (first 500 chars)
        if (responseBody.length > 500) {
          print("📋 API Response Sample: ${responseBody.substring(0, 500)}...");
        } else {
          print("📋 API Response: $responseBody");
        }
        
        List<dynamic> jsonList = json.decode(responseBody);
        print("📊 Total items from API: ${jsonList.length}");
        
        List<Candidate> candidates = jsonList.map((j) => Candidate.fromJson(j)).toList();
        
        // Print unique countries from API for debugging
        Set<String> uniqueCountries = {};
        Set<String> uniqueCategories = {};
        for (var c in candidates) {
          uniqueCountries.add(c.nationality.toUpperCase().trim());
          uniqueCategories.add(c.category);
        }
        print("🌍 Unique Countries from API: $uniqueCountries");
        print("📂 Unique Categories from API: $uniqueCategories");
        
        // Print first candidate as sample
        if (candidates.isNotEmpty) {
          print("👤 Sample Candidate - Name: ${candidates[0].name}, Country: '${candidates[0].nationality}', Category: ${candidates[0].category}");
        }
        
        await _saveToCache(candidates);
        return candidates;
      } else {
        print("❌ API Error: ${response.statusCode}");
        throw Exception("Failed to load data: ${response.statusCode}");
      }
    } catch (e) {
      print("❌ Network request failed: $e");
      throw Exception("Network error: $e");
    }
  }

  Future<void> _fetchAndUpdateCache() async {
    try {
      print("🔄 Background update starting...");
      await _fetchFromNetwork();
      print("✅ Background update completed");
    } catch (e) {
      print("⚠️ Background update failed: $e");
    }
  }

  Future<void> _saveToCache(List<Candidate> candidates) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      List<String> jsonList = candidates.map((c) => json.encode(c.toJson())).toList();
      await prefs.setStringList(cacheKey, jsonList);
      print("💾 Cache saved with ${candidates.length} candidates");
    } catch (e) {
      print("❌ Failed to save cache: $e");
    }
  }

  Future<List<Candidate>?> _getCachedCandidates() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      List<String>? jsonList = prefs.getStringList(cacheKey);
      if (jsonList == null || jsonList.isEmpty) {
        print("📭 No cache found");
        return null;
      }
      List<Candidate> candidates = jsonList.map((str) => Candidate.fromJson(json.decode(str))).toList();
      print("📦 Cache loaded with ${candidates.length} candidates");
      return candidates;
    } catch (e) {
      print("❌ Failed to load cache: $e");
      return null;
    }
  }
}