

import 'dart:convert';
import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:learnhub/dimensions.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:http/http.dart' as http;
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:learnhub/url.dart';

class Assignmentquiz extends StatefulWidget {
  final dynamic assignmentId;
  final dynamic scheduleid;
  final dynamic batchId;

  const Assignmentquiz(
      {super.key,
      required this.batchId,
      required this.assignmentId,
      required this.scheduleid});

  @override
  State<Assignmentquiz> createState() => _AssignmentquizState();
}

class _AssignmentquizState extends State<Assignmentquiz> {
  final FlutterSecureStorage storage = const FlutterSecureStorage();
  Map<String, dynamic> assignment = {};
  Map<String, dynamic> currentQuestion = {};
  Map<String, dynamic> answersMap = {};
  List<dynamic> question = [];
  List<int?> selectedAnswers = [];
  List<dynamic> options = [];
  String? studentgetmark;
  bool _isUploading = false;
  bool _isloading = true;
  String? token;
  int _currentIndex = 0;
  int selectedOption = 0;
  bool _isSubmitted = false;
  bool waiting = false;

  @override
  void initState() {
    super.initState();
    _loadUserData();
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
          assignment = data['assignment'];
          final q = assignment['questions'];
          print(q);
          if (q != null && q is List) {
            question = q.map((e) => Map<String, dynamic>.from(e)).toList();
          } else {
            question = [];
          }

          selectedAnswers = List<int?>.filled(question.length, null);

          if (data['existingSubmission'] != null) {
            Map<String, dynamic> submission =
                Map<String, dynamic>.from(data['existingSubmission']);
            Map<String, dynamic> apiAnswers = {};
            if (submission['answers'] != null) {
              apiAnswers = Map<String, dynamic>.from(
                  submission['answers']); //get the API answer
              print("get Answers${apiAnswers}");

              for (int i = 0; i < question.length; i++) {
                final qid = question[i]['id'].toString();
                if (apiAnswers.containsKey(qid)) {
                  final answerText = apiAnswers[qid];
                  print(answerText);
                  // Make sure options exist
                  final questionOptions = [
                    question[i]['option1'],
                    question[i]['option2'],
                    question[i]['option3'],
                    question[i]['option4'],
                    question[i]['answer']
                  ].whereType<String>().toList();

                  final index = questionOptions.indexWhere(
                    (opt) =>
                        opt.trim().toLowerCase() ==
                        answerText.trim().toLowerCase(),
                  );

                  if (index != -1) {
                    selectedAnswers[i] = index;
                    answersMap[qid] = questionOptions[4];
                    print(answersMap);
                  }
                }
              }

              _isSubmitted = true;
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

  void _onBackPressed() {
    if (_isUploading) {
      _showExitDialog();
    } else {
      Navigator.pop(context);
    }
  }

  Future<void> _submitAnswer(String? token) async {
    waiting = true;
    if (token == null || token.isEmpty) {
      Fluttertoast.showToast(msg: "No token found. Please log in again.");
      return;
    }
    try {
      Dio dio = Dio(); // link some axios. this is using js, react
      dio.options.headers['Authorization'] = token;

      FormData formData = FormData();

      formData.fields
          .add(MapEntry("assignmentId", widget.assignmentId.toString()));
      formData.fields.add(MapEntry("batchId", widget.batchId.toString()));

      for (int i = 0; i < question.length; i++) {
        final selectedIndex = selectedAnswers[i];
        if (selectedIndex == null) {
          Fluttertoast.showToast(msg: "pls answer the question ${i + 1}");
          return;
        }
      }

      formData.fields.add(MapEntry("answers", jsonEncode(answersMap)));
      Response response = await dio.post(
        "${baseUrl}/Assignment/Submit",
        data: formData,
      );

      if (response.statusCode == 200) {
        Fluttertoast.showToast(msg: "Assignment submitted successfully!");
        
        _isUploading = false;
      } else {
        Fluttertoast.showToast(
            msg: "Submission failed:");
      }
    } catch (error) {
      Fluttertoast.showToast(msg: "Error submitting:");
    } finally {
      waiting = false;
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
                    _submitAnswer(token);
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


  void _prevQuestion() {
    setState(() {
      if (_currentIndex > 0) {
        _currentIndex--;
      }
    });
  }

  void _nextQuestion() {
    setState(() {
      if (_currentIndex < question.length - 1) {
        _currentIndex++;
      }
    });
  }


  @override
  Widget build(BuildContext context) {
    if (_isloading || question.isEmpty) {
      return Scaffold(
        body: Center(child: CircularProgressIndicator()),
      );
    }
    final currentQuestion = question[_currentIndex];
    print('currentquestion${currentQuestion}');
    options = [
      currentQuestion['option1'],
      currentQuestion['option2'],
      currentQuestion['option3'],
      currentQuestion['option4'],
    ].whereType<String>().toList();
    
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        leading: IconButton(
          icon: Icon(Icons.arrow_back_ios_new_rounded),
          // onPressed: Navigator.pop(context),// {}//=> widget.onItemTapped(3), // Go back to Profile Page
          // onPressed: () => Navigator.pop(context),
          onPressed: _onBackPressed,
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
          : SingleChildScrollView(
              child: Padding(
                padding:
                    EdgeInsetsGeometry.all(Dimensions.fontSize(context, 16)),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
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
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                        Text(
                          'Total Marks : ${assignment['totalMarks']}',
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
                      'Read the below questions carefully and answer the questions',
                      style: TextStyle(
                        color: Colors.grey,
                        fontSize: 15,
                        fontFamily: 'Poppins',
                      ),
                    ),
                    SizedBox(
                      height: Dimensions.fontSize(context, 26),
                    ),
                    Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      crossAxisAlignment: CrossAxisAlignment.center,
                      children: [
                        Card(
                          color: Colors.white,
                          elevation: 4,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadiusGeometry.circular(12),
                          ),
                          child: Padding(
                            padding: EdgeInsets.all(
                                Dimensions.fontSize(context, 12)),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Text(
                                  "${_currentIndex + 1}. ${currentQuestion['questionText'] ?? "No question"}",
                                  style: TextStyle(
                                      fontSize:
                                          Dimensions.fontSize(context, 18),
                                      fontWeight: FontWeight.bold),
                                ),
                                SizedBox(
                                  height: Dimensions.fontSize(context, 16),
                                ),
                                Column(
                                    children:
                                        List.generate(options.length, (index) {
                                  return RadioListTile(
                                    title: Text('${options[index]}'),
                                    value: index,
                                    // ignore: deprecated_member_use
                                    groupValue: selectedAnswers[_currentIndex],
                                    enableFeedback: !_isSubmitted,
                                    // ignore: deprecated_member_use
                                    onChanged: _isSubmitted
                                        ? null
                                        : (value) {
                                            setState(() {
                                              final selectedIndex =
                                                  value as int;
                                              selectedAnswers[_currentIndex] =
                                                  selectedIndex;
                                              final qid =
                                                  question[_currentIndex]['id']
                                                      .toString();
                                              answersMap[qid] = options[
                                                  selectedIndex]; // store answer text
                                              _isUploading = true;
                                            });
                                          },
                                  );
                                })),
                                if (_isSubmitted &&
                                    answersMap.containsKey(
                                        currentQuestion['id'].toString()))
                                  Card(
                                    color: Colors.grey.shade100,
                                    elevation: 2,
                                    margin: EdgeInsets.only(top: 10),
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(8),
                                    ),
                                    child: Padding(
                                      padding: const EdgeInsets.all(12),
                                      child: Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          Text(
                                            "Answer:",
                                            style: TextStyle(
                                                fontWeight: FontWeight.bold),
                                          ),
                                          Text(
                                            answersMap[currentQuestion['id']
                                                    .toString()] ??
                                                "Not answered",
                                            style: TextStyle(
                                                color: Colors.black87,
                                                fontSize: 14),
                                          ),
                                        ],
                                      ),
                                    ),
                                  ),
                              ],
                            ),
                          ),
                        ),
                        SizedBox(
                          height: Dimensions.fontSize(context, 20),
                        ),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            ElevatedButton.icon(
                                style: ElevatedButton.styleFrom(
                                  backgroundColor:
                                      Color.fromARGB(244, 133, 133, 134),
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(4),
                                  ),
                                ),
                                onPressed: _currentIndex == 0
                                    ? null
                                    : () {
                                        _prevQuestion();
                                      },
                                icon: Icon(Icons.arrow_back_ios_rounded,
                                    color: Colors.white),
                                label: Text(
                                  "Previous",
                                  style: TextStyle(color: Colors.white),
                                )),

                            //next button and submit
                            ElevatedButton(
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: Color(0xFF45680FE),
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(4),
                                  ),
                                ),
                                onPressed: () {
                                  if (_currentIndex == question.length - 1) {
                                    _isSubmitted
                                        ? Navigator.pop(context)
                                        : _submitDialog();
                                  } else {
                                    _nextQuestion();
                                  }
                                },
                                child: Row(
                                  children: [
                                    Text(
                                            _currentIndex == question.length - 1
                                                ? _isSubmitted
                                                    ? "Back"
                                                    : "Submit"
                                                : "Next",
                                            style:
                                                TextStyle(color: Colors.white),
                                          ),
                                    if (_currentIndex !=
                                        question.length - 1) ...[
                                      SizedBox(
                                          width:
                                              Dimensions.fontSize(context, 5)),
                                      Icon(Icons.arrow_forward_ios_rounded,
                                          color: Colors.white),
                                    ]
                                  ],
                                )),
                          ],
                        ),
                      ],
                    )
                  ],
                ),
              ),
            ),
    );
  }
}
