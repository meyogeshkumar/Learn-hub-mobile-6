import 'dart:convert';
import 'dart:io';
import 'package:flutter/material.dart';
// import 'package:flutter_pdfview/flutter_pdfview.dart';
import 'package:learnhub/dimensions.dart';
// import 'package:open_file/open_file.dart';
import 'package:path_provider/path_provider.dart';
// import 'package:permission_handler/permission_handler.dart';
// import 'package:video_player/video_player.dart';
import 'package:open_filex/open_filex.dart'; // use open_filex (newer) instead of open_file

class FileViewer extends StatefulWidget {
  final String mimeType;
  final String base64;
  final String fileName;
  final String title;

  const FileViewer({
    Key? key,
    required this.mimeType,
    required this.base64,
    required this.fileName,
    required this.title,
  }) : super(key: key);

  @override
  State<FileViewer> createState() => _FileViewerState();
}

class _FileViewerState extends State<FileViewer> {
  // VideoPlayerController? _videoController;

  @override
  void initState() {
    super.initState();
    if (widget.mimeType.startsWith("video/")) {
      // _initVideoFromBase64();
    }
  }

  // Future<void> _initVideoFromBase64() async {
  //   try {
  //     final bytes = base64Decode(widget.base64);

  //     // create a temporary file
  //     final tempDir = await getTemporaryDirectory();
  //     final tempFile = File("${tempDir.path}/${widget.fileName}");

  //     await tempFile.writeAsBytes(bytes);

  //     _videoController = VideoPlayerController.file(tempFile)
  //       ..initialize().then((_) {
  //         setState(() {});
  //       });
  //   } catch (e) {
  //     print("Error loading video: $e");
  //   }
  // }

  // @override
  // void dispose() {
  //   _videoController?.dispose();
  //   super.dispose();
  // }

  /// helper for download
Future<void> _downloadFile() async {
  try {
    // Decode base64 to bytes
    final bytes = base64Decode(widget.base64);

    Directory? dir;
    if (Platform.isAndroid) {
      dir = await getExternalStorageDirectory(); // app-specific folder
    } else {
      dir = await getApplicationDocumentsDirectory();
    }

    if (dir == null) throw Exception("Storage directory not found");

    final file = File("${dir.path}/${widget.fileName}");
    await file.writeAsBytes(bytes);

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text("File saved")),
    );

    // Open the file
    await OpenFilex.open(file.path);
  } catch (e) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text("Error saving file: $e")),
    );
  }
}


  // String _getExtension(String mimeType) {
  //   switch (mimeType) {
  //     case "application/pdf":
  //       return "pdf";
  //     case "image/png":
  //       return "png";
  //     case "image/jpeg":
  //       return "jpg";
  //     case "video/mp4":
  //       return "mp4";
  //     default:
  //       return "dat";
  //   }
  // }

  @override
  Widget build(BuildContext context) {
    final bytes = base64Decode(widget.base64);
    final file = widget.fileName.split("_");
    print(file);
    return SingleChildScrollView(
      child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text("Title: ${widget.title}",
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
              SizedBox(
                height: Dimensions.fontSize(context, 12),
              ),
              Text(
                "Click here to download the File",
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
              ),
              SizedBox(
                height: Dimensions.fontSize(context, 12),
              ),
              _buildDownloadButton(file),
            ],
          )),
    );
  }

  Widget _buildDownloadButton(file) {
    return Center(
      child: Container(
        decoration: BoxDecoration(
          border: Border.all(color: Colors.black, width: 1),
          borderRadius: BorderRadius.circular(12),
        ),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.insert_drive_file,
                color: Colors.blueAccent, size: 26),
            const SizedBox(width: 10),
            Expanded(
              child: Text(
                "${file[1]}",
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w500,
                  color: Colors.black87,
                ),
                overflow: TextOverflow.ellipsis,
              ),
            ),
            const SizedBox(width: 10),
            TextButton.icon(
              onPressed: _downloadFile,
              icon: const Icon(Icons.download, size: 18, color: Colors.blue),
              label: const Text(
                "Download",
                style: TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w600,
                  color: Colors.blue,
                ),
              ),
              style: TextButton.styleFrom(
                padding:
                    const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                foregroundColor: Colors.blue,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
