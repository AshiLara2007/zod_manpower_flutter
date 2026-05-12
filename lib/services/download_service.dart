import 'dart:io';
import 'package:http/http.dart' as http;
import 'package:path_provider/path_provider.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:path/path.dart' as path;

class DownloadService {
  static Future<String?> downloadCv(String url, String fileName) async {
    // Request storage permission
    if (Platform.isAndroid) {
      PermissionStatus status = await Permission.storage.request();
      if (!status.isGranted) {
        return "Storage permission denied";
      }
    } else if (Platform.isIOS) {
      // iOS doesn't need storage permission for saving to Downloads
    }

    try {
      // Create directory "ZOD Manpower" in external storage (Downloads)
      Directory? directory;
      if (Platform.isAndroid) {
        directory = Directory('/storage/emulated/0/Download/ZOD Manpower');
      } else {
        // iOS - save to app's documents directory
        final appDir = await getApplicationDocumentsDirectory();
        directory = Directory('${appDir.path}/ZOD Manpower');
      }

      if (!await directory.exists()) {
        await directory.create(recursive: true);
      }

      String fullPath = '${directory.path}/$fileName';
      File file = File(fullPath);

      // Download file
      final response = await http.get(Uri.parse(url));
      if (response.statusCode == 200) {
        await file.writeAsBytes(response.bodyBytes);
        return fullPath;
      } else {
        return "Download failed";
      }
    } catch (e) {
      return "Error: $e";
    }
  }
}