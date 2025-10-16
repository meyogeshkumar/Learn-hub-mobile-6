import 'dart:io';
import 'dart:ui';
import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:http/http.dart' as http;
import 'package:learnhub/url.dart';
import '../dimensions.dart';
import 'package:file_picker/file_picker.dart';
import 'dart:convert';

class AssignmentQnAScreen extends StatefulWidget {
  final dynamic batchId;
  final dynamic assignmentId;
  final dynamic scheduleid;

  const AssignmentQnAScreen(
      {super.key,
      required this.batchId,
      required this.assignmentId,
      required this.scheduleid});

  @override
  State<AssignmentQnAScreen> createState() => _AssignmentQnAScreenState();
}

class _AssignmentQnAScreenState extends State<AssignmentQnAScreen> {
  final FlutterSecureStorage storage = const FlutterSecureStorage();
  Map<String, dynamic> assignment = {};
  List<dynamic> question = [];
  // List<Map<String, dynamic>> answers = [];
  List<Map<String, dynamic>> existingSubmission = [];
  bool _isReadOnly = false;
  bool _isloading = true;
  bool _isEdited = false;
  bool _isBack = false;
  String fileName = "";
  String fileUrl = "";
  String mimeType = "";
  String base64 = "";
  File? _selectedFile;
  String? token;
  String? email;
  dynamic types;

  final List<TextEditingController> _controllers =
      List.generate(6, (_) => TextEditingController());

  @override
  void dispose() {
    for (var controller in _controllers) {
      controller.dispose();
    }
    super.dispose();
  }

  @override
  void initState() {
    super.initState();
    for (int i = 0; i < 5; i++) {
      _controllers.add(TextEditingController());
    }
    _loadUserData();
    print("Batch ID: ${widget.batchId}");
    print("Assignment ID: ${widget.assignmentId}");
    print("Schedule ID: ${widget.scheduleid}");
  }

  void _onBackPressed() {
    if (_isEdited) {
      _showExitDialog();
    } else {
      Navigator.pop(context);
      // widget.onItemTapped(3);
    }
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
          types = assignment['type'];
          print(types);
          _controllers.clear(); // reset controllers

          if (data['existingSubmission'] != null) {
            Map<String, dynamic> submission =
                Map<String, dynamic>.from(data['existingSubmission']);
            print(submission);
            Map<String, dynamic> apiAnswers = {};
            if (submission['answers'] != null) {
              apiAnswers = Map<String, dynamic>.from(
                  submission['answers']); //get the API answer
              print(apiAnswers);
            }
            for (final controller in _controllers) {
              controller.dispose();
            }
            _controllers.clear();
            for (var q in question) {
              final qId = q['id'].toString();
              _controllers.add(TextEditingController(
                  text: apiAnswers[qId] ?? '')); //showing on textfiled
            }

            _isReadOnly = true;
            _isBack = true;
          } else {
            // No submission yet
            _controllers.clear();
            for (var q in question) {
              _controllers.add(TextEditingController());
            }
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
      Dio dio = Dio();
      dio.options.headers['Authorization'] = token;

      FormData formData = FormData();

      formData.fields
          .add(MapEntry("assignmentId", widget.assignmentId.toString()));
      formData.fields.add(MapEntry("batchId", widget.batchId.toString()));

      if (types == "QA") {
        final Map<String, dynamic> answers = {};
        for (int i = 0; i < question.length; i++) {
          final qid = question[i]["id"].toString();
          final ans = _controllers[i].text.trim();
          answers[qid] = ans;
        }
        formData.fields.add(MapEntry("answers", jsonEncode(answers)));
      }

      Response response = await dio.post(
        "${baseUrl}/Assignment/Submit",
        data: formData,
      );

      if (response.statusCode == 200) {
        successsubmit();
        setState(() {
          _isReadOnly = true;
          _isBack = true;
          _isEdited = false;
        });
      } else {
        Fluttertoast.showToast(msg: "Submission failed");
      }
    } catch (error) {
      Fluttertoast.showToast(msg: "Error submitting");
    }
  }

// exit dialog box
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

// click submit button showing on dialog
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

    if (result != null) {
      setState(() {
        _isEdited = true;
        _selectedFile = File(result.files.single.path!);
        print(_selectedFile);
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    print("AssignmentQnAscreen");
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        leading: IconButton(
          icon: Icon(Icons.arrow_back_ios_new_rounded),
          // onPressed: () {}//=> widget.onItemTapped(3), // Go back to Profile Page
          onPressed: _onBackPressed, //() => Navigator.pop(context),
        ),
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
        backgroundColor: Colors.white,
        elevation: 0,
      ),
      body: _isloading
          ? Center(
              child: CircularProgressIndicator(),
            )
          : QAmethod(context),
    );
  }

  Padding QAmethod(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header: Title and Marks
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Title:${assignment['title']}',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  fontFamily: 'Poppins',
                  color: Color(0xFF000000),
                ),
              ),
              Text(
                'Total Marks : ${assignment["totalMarks"]}',
                style: TextStyle(
                  fontSize: 15,
                  fontFamily: 'Poppins',
                  color: Color(0xFF000000),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),

          // Instructions
          const Text(
            '   Read the below questions carefully and answer the questions',
            style: TextStyle(
              color: Colors.grey,
              fontSize: 15,
              fontFamily: 'Poppins',
            ),
          ),
          const SizedBox(height: 16),
          Expanded(
            child: ListView.builder(
              itemCount: question.length,
              itemBuilder: (context, index) {
                return Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('${index + 1}.${question[index]['questionText']}',
                        style: TextStyle(
                            fontWeight: FontWeight.bold,
                            color: Color(0xFF808080),
                            fontSize: Dimensions.fontSize(context, 16))),
                    TextField(
                      controller: _controllers[index],
                      cursorColor: const Color(0xFFA3A3A5),
                      readOnly: _isReadOnly,
                      onChanged: (value) {
                        if (!_isBack) {
                          setState(() {
                            _isEdited = true;
                          });
                        }
                      },
                      decoration: const InputDecoration(
                        hintText: "Type your answer here...",
                        hintStyle:
                            TextStyle(color: Color(0xFF808080), fontSize: 15),
                        enabledBorder: UnderlineInputBorder(
                          borderSide: BorderSide(
                            color: Color(0xFFA3A3A5),
                            width: 1.5,
                          ),
                        ),
                        focusedBorder: UnderlineInputBorder(
                          borderSide: BorderSide(
                            color: Color(0xFFA3A3A5),
                            width: 2.0,
                          ),
                        ),
                        border: UnderlineInputBorder(
                          borderSide: BorderSide(
                            color: Color(0xFFA3A3A5),
                            width: 3.5,
                          ),
                        ),
                      ),
                      minLines: 3,
                      maxLines: 6,
                    ),
                    // const Divider(height: 30),
                    SizedBox(height: 20),
                  ],
                );
              },
            ),
          ),
          // const SizedBox(height: 20),
          Center(
              child: !_isBack
                  ? ElevatedButton(
                      onPressed: () {
                        _submitDialog();
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFF4680FE),
                        padding: EdgeInsets.symmetric(horizontal: 15),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(8),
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
                        backgroundColor: const Color(0xFF4680FE),
                        padding: EdgeInsets.symmetric(horizontal: 15),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(8),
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
    );
  }

  void successsubmit() {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) {
        return Stack(
          children: [
            BackdropFilter(
              filter: ImageFilter.blur(sigmaX: 2, sigmaY: 2),
              child: ModalBarrier(
                dismissible: false,
                // ignore: deprecated_member_use
                color: Colors.black.withOpacity(0.0),
              ),
            ),
            Dialog(
              backgroundColor: Color(0xFFFFFFFF),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(30),
              ),
              child: Padding(
                padding: EdgeInsets.all(Dimensions.fontSize(context, 30)),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Image.asset(
                      'assets/Icon_1.png', // Replace with your image path
                      height: Dimensions.iconSize(context, 202),
                      width: Dimensions.iconSize(context, 205),
                    ),
                    SizedBox(height: Dimensions.fontSize(context, 20)),
                    Text(
                      "Submitted Successfully",
                      textAlign: TextAlign.center,
                      style: TextStyle(
                          fontSize: Dimensions.fontSize(context, 20),
                          fontWeight: FontWeight.w600,
                          fontFamily: 'Poppins',
                          color: Color(0xFF000000)),
                    ),
                    SizedBox(height: Dimensions.fontSize(context, 20)),
                    ElevatedButton(
                      onPressed: () {
                        Navigator.pop(context); // Close success dialog
                      }, // Navigate to ProfilePage

                      style: ElevatedButton.styleFrom(
                        backgroundColor: Color(0xFFFFFFFF),
                        elevation: 3,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(8),
                        ),
                      ),
                      child: Text(
                        "OK",
                        style: TextStyle(
                          color: Color(0xFF4680FE),
                          fontFamily: 'Poppins',
                          fontWeight: FontWeight.w600,
                          fontSize: Dimensions.fontSize(context, 20),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        );
      },
    );
  }
}
