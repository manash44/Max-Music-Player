import 'dart:io';
import 'dart:async';
import 'package:dio/dio.dart';
import 'package:path_provider/path_provider.dart';
import 'package:permission_handler/permission_handler.dart';

class DownloadService {
  static final Dio _dio = Dio();

  // Using the hosted backend provided by the user
  static const String baseUrl = 'https://backend-iu1e.onrender.com';

  static Future<String?> downloadAudio(String mediaUrl, String title) async {
    try {
      // Request storage permission
      if (Platform.isAndroid) {
        var status = await Permission.storage.request();
        if (!status.isGranted) {
          var status2 = await Permission.manageExternalStorage.request();
          if (!status2.isGranted && !status.isGranted) {
            print("Permission denied");
            return null;
          }
        }
      }

      Directory? directory;
      if (Platform.isAndroid) {
        directory = await getExternalStorageDirectory();
      } else {
        directory = await getApplicationDocumentsDirectory();
      }

      if (directory == null) return null;

      // Start the download task on backend
      print("Requesting download from backend...");
      final reqResponse = await _dio.post(
        '$baseUrl/download',
        data: {'url': mediaUrl, 'format': 'audio', 'quality': 'best'},
        options: Options(headers: {'Content-Type': 'application/json'}),
      );

      if (reqResponse.statusCode != 200 ||
          reqResponse.data['task_id'] == null) {
        print("Backend failed to create task");
        return null;
      }

      final taskId = reqResponse.data['task_id'];
      print("Task created: $taskId. Polling for completion...");

      // Poll until ready
      bool isReady = false;
      String? errorMessage;
      String? remoteFileName;

      while (!isReady) {
        await Future.delayed(const Duration(seconds: 2));
        final statusRes = await _dio.get('$baseUrl/status/$taskId');
        if (statusRes.statusCode == 200) {
          final data = statusRes.data;
          final state = data['status'];
          if (state == 'ready') {
            isReady = true;
            remoteFileName = data['filename'];
          } else if (state == 'error') {
            errorMessage = data['message'];
            break;
          } else {
            print('Processing: ${data["progress"]}% - ${data["message"]}');
          }
        }
      }

      if (!isReady || errorMessage != null) {
        print("Backend processing error: $errorMessage");
        return null;
      }

      // Download the file from backend to device
      final safeTitle = title.replaceAll(RegExp(r'[^\w\s]+'), '').trim();
      final ext = remoteFileName?.split('.').last ?? 'mp3';
      final filePath = '${directory.path}/$safeTitle.$ext';

      print("Downloading file to device: $filePath");
      await _dio.download(
        '$baseUrl/file/$taskId',
        filePath,
        onReceiveProgress: (received, total) {
          if (total != -1) {
            // Print every 20%
            final pct = (received / total * 100);
            if (pct % 20 < 1) {
              print('Downloading to device: ${pct.toStringAsFixed(0)}%');
            }
          }
        },
      );

      print("File successfully saved to: $filePath");
      return filePath;
    } catch (e) {
      print('Download error: $e');
      return null;
    }
  }
}
