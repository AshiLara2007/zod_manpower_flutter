import 'dart:convert';

class Candidate {
  final String id;
  final String name;
  final String age;
  final String gender;
  final String subCategory;
  final String nationality;
  final String experience;
  final String salary;
  final String workerType;
  final String cvUrl;
  final String imageUrl;
  final String? maritalStatus;
  final String? religion;
  final String category;
  final String status;

  Candidate({
    required this.id,
    required this.name,
    required this.age,
    required this.gender,
    required this.subCategory,
    required this.nationality,
    required this.experience,
    required this.salary,
    required this.workerType,
    required this.cvUrl,
    required this.imageUrl,
    this.maritalStatus,
    this.religion,
    required this.category,
    required this.status,
  });

  // Helper function to safely convert any value to String
  static String _toStringSafe(dynamic value) {
    if (value == null) return '';
    if (value is String) return value;
    if (value is int) return value.toString();
    if (value is double) return value.toString();
    if (value is bool) return value.toString();
    return value.toString();
  }

  factory Candidate.fromJson(Map<String, dynamic> json) {
    // Safe extraction with type conversion
    final String id = _toStringSafe(json['id']);
    final String name = _toStringSafe(json['name']);
    final String age = _toStringSafe(json['age']);
    final String gender = _toStringSafe(json['gender']);
    final String job = _toStringSafe(json['job']);
    final String country = _toStringSafe(json['country']);
    final String experience = _toStringSafe(json['experience']);
    final String salary = _toStringSafe(json['salary']);
    final String workerType = _toStringSafe(json['workerType']);
    final String cv = _toStringSafe(json['cv']);
    final String pic = _toStringSafe(json['pic']);
    final String maritalStatus = _toStringSafe(json['maritalStatus']);
    final String religion = _toStringSafe(json['religion']);

    String category;
    if (workerType == "Returned Housemaids") {
      category = "Returned";
    } else {
      String jobLower = job.toLowerCase();
      if (jobLower.contains('maid') || jobLower.contains('domestic')) {
        category = "House Maids";
      } else if (jobLower.contains('cook')) {
        category = "Cooks";
      } else if (jobLower.contains('driver')) {
        category = "Drivers";
      } else if (jobLower.contains('nurse')) {
        category = "Nurses";
      } else if (jobLower.contains('teacher')) {
        category = "Teachers";
      } else {
        category = "Recruitment";
      }
    }

    return Candidate(
      id: id,
      name: name,
      age: age,
      gender: gender,
      subCategory: job,
      nationality: country,
      experience: experience,
      salary: salary,
      workerType: workerType,
      cvUrl: cv,
      imageUrl: pic,
      maritalStatus: maritalStatus,
      religion: religion,
      category: category,
      status: "Available",
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'age': age,
        'gender': gender,
        'job': subCategory,
        'country': nationality,
        'experience': experience,
        'salary': salary,
        'workerType': workerType,
        'cv': cvUrl,
        'pic': imageUrl,
        'maritalStatus': maritalStatus,
        'religion': religion,
        'category': category,
        'status': status,
      };
}