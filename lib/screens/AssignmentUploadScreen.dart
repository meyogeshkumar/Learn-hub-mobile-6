import 'dart:convert';
import 'dart:io';

import 'package:dio/dio.dart';
import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:dotted_border/dotted_border.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:learnhub/screens/Assignfileview&download.dart';
import 'package:learnhub/url.dart';
import '../dimensions.dart';
import 'package:http/http.dart' as http;
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

class AssignmentUploadScreen extends StatefulWidget {
  final dynamic scheduleid;
  final dynamic assignmentId;
  final dynamic batchId;

  const AssignmentUploadScreen({
    super.key,
    required this.batchId,
    required this.assignmentId,
    required this.scheduleid,
  });

  @override
  State<AssignmentUploadScreen> createState() => _AssignmentUploadScreenState();
}

class _AssignmentUploadScreenState extends State<AssignmentUploadScreen> {
  final FlutterSecureStorage storage = FlutterSecureStorage();
  Map<String, dynamic> assignment = {};
  List<dynamic> question = [];
  bool _isUploading = true;
  bool _isBack = false;
  bool _isloading = true;
  String fileName = "";
  String fileUrl = "";
  String mimeType = "";
  String base64 = "";
  String? token;
  String? types;
  File? _selectedFile;

  @override
  void initState() {
    super.initState();

    _loadUserData();
    print("Batch ID: ${widget.batchId}");
    print("Assignment ID: ${widget.assignmentId}");
    print("Schedule ID: ${widget.scheduleid}");
  }

  void _onBackPressed() {
    if (_isUploading) {
      _showExitDialog();
    } else {
      Navigator.pop(context);
    }
  }

  void _showExitDialog() {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          backgroundColor: Colors.white,
          shape:
              RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
          title: Column(
            children: [
              Icon(Icons.warning_rounded,
                  size: Dimensions.iconSize(context, 70),
                  color: const Color(0xFF4680FE)),
              SizedBox(height: Dimensions.fontSize(context, 10)),
              const Text(
                "Are You Sure Want to Exit?",
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w600,
                  fontFamily: 'Poppins',
                  color: Colors.black,
                ),
              ),
            ],
          ),
          content: const Text(
            "The assignment submission process will be cancelled. Click 'OK' to proceed",
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w400,
              fontFamily: 'Poppins',
              color: Color(0xFF929293),
            ),
          ),
          actions: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                ElevatedButton(
                  onPressed: () {
                    Navigator.of(context).pop(); // Close dialog
                    Navigator.of(context).pop(); // Go back
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Color(0xFFA3A3A5),
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(6)),
                  ),
                  child: Text(
                    "OK",
                    style: TextStyle(
                      color: Colors.white,
                      fontFamily: 'Poppins',
                      fontWeight: FontWeight.w400,
                      fontSize: 18,
                    ),
                  ),
                ),
                ElevatedButton(
                  onPressed: () {
                    Navigator.of(context).pop(); // Close dialog
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Color(0xFF4680FE),
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(6)),
                  ),
                  child: Text(
                    "Cancel",
                    style: TextStyle(
                      color: Colors.white,
                      fontFamily: 'Poppins',
                      fontWeight: FontWeight.w400,
                      fontSize: 18,
                    ),
                  ),
                ),
              ],
            ),
          ],
        );
      },
    );
  }

  void _submitDialog() {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          backgroundColor: Colors.white,
          shape:
              RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
          title: Column(
            children: [
              Icon(Icons.emoji_emotions_outlined,
                  size: Dimensions.iconSize(context, 70),
                  color: const Color(0xFF4680FE)),
              SizedBox(height: Dimensions.fontSize(context, 10)),
              const Text(
                "Are You submit?",
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w600,
                  fontFamily: 'Poppins',
                  color: Colors.black,
                ),
              ),
            ],
          ),
          content: const Text(
            "Click ok submit the assignment.",
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w400,
              fontFamily: 'Poppins',
              color: Color(0xFF929293),
            ),
          ),
          actions: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                ElevatedButton(
                  onPressed: () {
                    handleSubmit(token);
                    Navigator.pop(context);
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Color(0xFFA3A3A5),
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(6)),
                  ),
                  child: Text(
                    "OK",
                    style: TextStyle(
                      color: Colors.white,
                      fontFamily: 'Poppins',
                      fontWeight: FontWeight.w400,
                      fontSize: 18,
                    ),
                  ),
                ),
                ElevatedButton(
                  onPressed: () {
                    Navigator.of(context).pop(); // Close dialog
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Color(0xFF4680FE),
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(6)),
                  ),
                  child: Text(
                    "Cancel",
                    style: TextStyle(
                      color: Colors.white,
                      fontFamily: 'Poppins',
                      fontWeight: FontWeight.w400,
                      fontSize: 18,
                    ),
                  ),
                ),
              ],
            ),
          ],
        );
      },
    );
  }

  Future<void> _loadUserData() async {
    token = await storage.read(key: "token");
    // email = await storage.read(key: "email");
    print(token);
    await getAssignment(token);
  }

  Future<void> getAssignment(token) async {
    try {
      final response = await http.get(
        Uri.parse(
            '${baseUrl}/Assignment/getSubmission?assignmentId=${widget.assignmentId}&batchId=${widget.batchId}'),
        headers: {
          'Authorization': token, // Or 'Bearer $token' if needed
        },
      );
      if (response.statusCode == 200) {
        final Map<String, dynamic> data = json.decode(response.body);
        print('data:${data}');
        setState(() {
          mimeType = data['fileMimeType'] ?? "";
          base64 = data['fileBase64'] ?? "";
          assignment = data['assignment'];
          question = assignment['questions'] ?? [];

          if (data['existingSubmission'] != null) {
            Map<String, dynamic> submission =
                Map<String, dynamic>.from(data['existingSubmission']);
            print(submission);
            fileName = submission['fileName'] ?? "";
            fileUrl = submission['uploadedFileUrl'] ??
                ""; // This is backend relative path
            print("File Name: $fileName");
            print("File URL: $fileUrl");
            _isBack = true;
            _isUploading = false;
          }
        });
      } else if (response.statusCode == 204) {
        await showDialog(
          context: context,
          builder: (context) => AlertDialog(
            title: Text("Not Found!"),
            content: Text("Assignment Not Found"),
            actions: [
              TextButton(
                onPressed: () => {Navigator.pop(context)}, // close dialog
                child: Text("OK"),
              )
            ],
          ),
        );
      } else if (response.statusCode == 401) {
        await showDialog(
          context: context,
          builder: (context) => AlertDialog(
            title: Text("Not Found!"),
            content: Text("unauthorized"),
            actions: [
              TextButton(
                onPressed: () => {Navigator.pop(context)}, // close dialog
                child: Text("OK"),
              )
            ],
          ),
        );
      } else if (response.statusCode == 403) {
        final data = json.decode(response.body);
        await showDialog(
          context: context,
          builder: (context) => AlertDialog(
            title: Text("Forbidden!"),
            content: Text(data.toString()),
            actions: [
              TextButton(
                onPressed: () => {Navigator.pop(context)}, // close dialog
                child: Text("OK"),
              )
            ],
          ),
        );
      } else {
        Fluttertoast.showToast(msg: 'Unexpected error: ${response.statusCode}');
      }
    } catch (err) {
      print("Error: $err");
      Fluttertoast.showToast(msg: 'Connection failed: $err');
    } finally {
      _isloading = false;
    }
  }

  Future<void> handleSubmit(String? token) async {
    if (token == null || token.isEmpty) {
      Fluttertoast.showToast(msg: "No token found. Please log in again.");
      return;
    }

    try {
      Dio dio = Dio(); // link some axios. this is using js, react
      dio.options.headers['Authorization'] = token;

      FormData formData = FormData();
      // print(_selectedFile!.path.split("/").last);
      formData.fields
          .add(MapEntry("assignmentId", widget.assignmentId.toString()));
      formData.fields.add(MapEntry("batchId", widget.batchId.toString()));
      if (_selectedFile != null) {
        formData.files.add(
          MapEntry(
            "file",
            await MultipartFile.fromFile(
              _selectedFile!.path,
              filename: _selectedFile!.path.split('/').last,
            ),
          ),
        );
      }
       else {
  print(" File not added. types=$types, _selectedFile=$_selectedFile");
}

      print("Fields:");
      formData.fields.forEach((field) {
        print("${field.key}: ${field.value}");
      });
      print("Files:");
      formData.files.forEach((file) {
        print("${file.key}: ${file.value.filename}");
      });
      print("Files:");
formData.files.forEach((file) {
  print("KEY: ${file.key}");
  print("VALUE: ${file.value}"); // will show filename + size
});


      Response response = await dio.post(
        "${baseUrl}/Assignment/Submit",
        data: formData,
      );

      if (response.statusCode == 200) {
        Fluttertoast.showToast(msg: "Assignment submitted successfully!");
        setState(() {
          _isBack = true;
          _isUploading = false;
        });
      } else {
        Fluttertoast.showToast(msg: "Submission failed");
        print(response.statusCode);
      }
    } catch (error) {
      Fluttertoast.showToast(msg: "Error submitting");
      print(error);
    }
  }

  Future<void> pickFile() async {
    FilePickerResult? result = await FilePicker.platform.pickFiles(
      type: FileType.custom,
      allowedExtensions: [
        'pdf',
        'doc',
        'docx',
        'txt',
        'ppt',
        'pptx',
        'xls',
        'xlsx',
        'csv',
        'jpg',
        'jpeg',
        'png',
        'gif',
        'bmp',
        'tiff',
        'mp4',
        'mov',
        'avi',
        'webm',
        'zip'
      ],
    );
    print("result${result}");

    if (result != null) {
      setState(() {
        _isUploading = true;
        _selectedFile = File(result.files.single.path!);
        print(_selectedFile);
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
        backgroundColor: Colors.white,
        appBar: AppBar(
          leading: IconButton(
            icon: Icon(Icons.arrow_back_ios_new_rounded),
            // onPressed: Navigator.pop(context),// {}//=> widget.onItemTapped(3), // Go back to Profile Page
            // onPressed: () => Navigator.pop(context),
            onPressed: _onBackPressed,
          ),
          //   title: Center(
          //     child:  Row(
          //       children: [
          //         Icon(Icons.assignment_rounded, color: Colors.black),
          //         SizedBox(width: 8),
          //         Text(
          //           "Assignment",
          //           style: TextStyle(color: Colors.blue),
          //         ),
          //       ],
          //     ),
          //   ),

          //   // title: const Text("Assignment", style: TextStyle(color: Colors.blue)),
          //   backgroundColor: Colors.white,
          //   // leading: const BackButton(color: Colors.black),
          //   // leading: Icon(Icons.arrow_back_ios_rounded),
          //   elevation: 0,
          // ),
          title: Row(
            children: [
              SizedBox(width: Dimensions.fontSize(context, 55)),
              Icon(Icons.assignment_rounded, color: Colors.black),
              SizedBox(width: Dimensions.fontSize(context, 8)),
              Text(
                "Assignment",
                style: TextStyle(
                  color: Color(0xFF4680FE),
                  fontSize: Dimensions.fontSize(context, 24),
                  fontWeight: FontWeight.w600,
                  fontFamily: 'Poppins',
                ),
              ),
            ],
          ),
          // leading: IconButton(
          //   icon: Icon(Icons.arrow_back_ios_new_rounded),
          //   onPressed: () => widget.onItemTapped(3), // Go back to Profile Page
          // ),
          backgroundColor: Colors.white,
          elevation: 0,
        ),
        body: _isloading
            ? Center(
                child: CircularProgressIndicator(),
              )
            : fileName == ""
                ? Padding(
                    padding: const EdgeInsets.all(16),
                    child: SingleChildScrollView(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const SizedBox(height: 8),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text(
                                '${assignment['title']}',
                                style: const TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.bold,
                                  fontFamily: 'Poppins',
                                ),
                              ),
                              Text(
                                'Total Marks : ${assignment["totalMarks"]}',
                                style: TextStyle(
                                  fontSize: 14,
                                  fontFamily: 'Poppins',
                                  color: Colors.black87,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 10),
                          const Text(
                            '   Read the below questions carefully and answer the questions',
                            style: TextStyle(color: Colors.grey),
                          ),
                          const SizedBox(height: 20),
                          Text(
                              'Assignment Description  : ${assignment['description']}',
                              style: TextStyle(fontWeight: FontWeight.bold)),
                          const SizedBox(height: 60),
                          Center(
                              child: const Text('Submit your assignment here',
                                  style:
                                      TextStyle(fontWeight: FontWeight.bold))),
                          const SizedBox(height: 10),
                          Card(
                            color: Colors.white,
                            child: Container(
                              height: 300,
                              width: double.infinity,
                              child: Center(
                                child: Column(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    const Text(
                                      'Upload a File',
                                      style: TextStyle(
                                          fontWeight: FontWeight.bold),
                                    ),
                                    const SizedBox(height: 15),
                                    DottedBorder(
                                      color: Colors.grey,
                                      strokeWidth: 1,
                                      dashPattern: [5, 5],
                                      child: Container(
                                        height: 190,
                                        width: 350,
                                        alignment: Alignment.center,
                                        child: TextButton(
                                          onPressed: () async {
                                            await pickFile(); // file picker function
                                          },
                                          child: Column(
                                            mainAxisSize: MainAxisSize.min,
                                            children: [
                                              const Icon(Icons.upload_rounded,
                                                  size: 30,
                                                  color: Colors.black),
                                              const SizedBox(height: 20),
                                              Text(
                                                _selectedFile != null
                                                    ? 'File: ${_selectedFile!.path.split('/').last}'
                                                    : 'Click here or drag a file to upload\nMax File Size - ${assignment['maxFileSize']}MB',
                                                style: const TextStyle(
                                                    color: Colors.grey),
                                                textAlign: TextAlign.center,
                                              ),
                                            ],
                                          ),
                                        ),
                                      ),
                                    ),
                                    const SizedBox(height: 17),
                                    const Text(
                                      'Supported Formats - .pdf, .ppt & .docx',
                                      style: TextStyle(color: Colors.grey),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(height: 20),
                          Center(
                              child: !_isBack
                                  ? ElevatedButton(
                                      onPressed: () {
                                        _submitDialog();
                                      },
                                      style: ElevatedButton.styleFrom(
                                        backgroundColor:
                                            const Color(0xFF4680FE),
                                        padding: EdgeInsets.symmetric(
                                            horizontal: 15),
                                        shape: RoundedRectangleBorder(
                                          borderRadius:
                                              BorderRadius.circular(8),
                                        ),
                                      ),
                                      child: const Text(
                                        'Submit',
                                        style: TextStyle(
                                          fontSize: 18,
                                          fontFamily: 'Poppins',
                                          color: Colors.white,
                                          fontWeight: FontWeight.bold,
                                        ),
                                      ),
                                    )
                                  : ElevatedButton(
                                      onPressed: () {
                                        Navigator.pop(context);
                                      },
                                      style: ElevatedButton.styleFrom(
                                        backgroundColor:
                                            const Color(0xFF4680FE),
                                        padding: EdgeInsets.symmetric(
                                            horizontal: 15),
                                        shape: RoundedRectangleBorder(
                                          borderRadius:
                                              BorderRadius.circular(8),
                                        ),
                                      ),
                                      child: const Text(
                                        'Back',
                                        style: TextStyle(
                                          fontSize: 18,
                                          fontFamily: 'Poppins',
                                          color: Colors.white,
                                          fontWeight: FontWeight.bold,
                                        ),
                                      ),
                                    )),
                        ],
                      ),
                    ),
                  )
                : FileViewer(
                    mimeType: mimeType,
                    base64: base64,
                    fileName: fileName,
                    title: assignment["title"],
                  ));
  }
}
