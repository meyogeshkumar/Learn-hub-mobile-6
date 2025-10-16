import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:intl/intl.dart';
import 'package:learnhub/dimensions.dart';
import 'package:learnhub/url.dart';
import 'package:http/http.dart' as http;

class Quizzhistoryscreen extends StatefulWidget {
  final int selectedIndex;
  final Function(int, {bool navigateToQuizzhistory}) onItemTapped;

  const Quizzhistoryscreen({
    super.key,
    required this.selectedIndex,
    required this.onItemTapped,
  });

  @override
  State<Quizzhistoryscreen> createState() => _QuizzhistoryscreenState();
}

class _QuizzhistoryscreenState extends State<Quizzhistoryscreen> {
  final FlutterSecureStorage storage = const FlutterSecureStorage();
  String? token;
  String? email;
  List<Map<String, dynamic>> batches = [];
  List<dynamic> events = [];
  int? selectedBatchId;
  int itemsPerPage = 10;
  int totalPages = 0;
  String? percentage;
  Map<String, dynamic>? selectedQuiz;
  String? startat;
  String? submittedAt;
  String? scoremark;
  DateTime? dt;
  DateTime? dt1;
  bool isLoading = true;

  @override
  void initState() {
    super.initState();
    _fetchBatches();
  }

  Future<void> _fetchBatches() async {
    token = await storage.read(key: 'token');
    email = await storage.read(key: 'email');
    if (token == null || email == null) return;

    try {
      final response = await http.get(
        Uri.parse('$baseUrl/view/batch/$email'),
        headers: {'Authorization': token!},
      );

      if (response.statusCode == 200) {
        final data = json.decode(response.body) as List;
        setState(() {
          batches = data
              .map<Map<String, dynamic>>((batch) => {
                    'id': batch['id'],
                    'name': batch['name'],
                    'type': batch['type'] ?? '',
                  })
              .toList();

          if (batches.isNotEmpty) {
            selectedBatchId = batches[0]['id'];
            fetchQuizzHistory();
          }
        });
      } else {
        setState(() => isLoading = false);
      }
    } catch (e) {
      print("Error fetching batches: $e");
      setState(() => isLoading = false);
    }
  }

  Future<void> fetchQuizzHistory() async {
    if (selectedBatchId == null) return; // like your "if(!batchId)" check

    final token = await storage.read(key: 'token');
    final email = await storage.read(key: 'email');
    if (token == null || email == null) return;
    print(email);
    print(selectedBatchId);
    try {
      final response = await http.get(
        Uri.parse(
          "$baseUrl/get/QuizzHistory/$selectedBatchId"
          "?pageNumber=0&pageSize=10",
        ),
        headers: {
          "Authorization": token,
        },
      );

      if (response.statusCode == 200) {
        final decoded = json.decode(response.body);

        final data = decoded["quizz"];
        print(data);
        if (data == null || data["content"] == null) {
          setState(() {
            events = []; // like setscore([])
            totalPages;
          });
          return;
        }

        setState(() {
          events = data["content"];
          // your quiz history list
          totalPages = data["totalPages"];
          percentage = decoded["percentage"];
          isLoading = false;
        });
        print(events);
      } else {
        print("Failed: ${response.statusCode} ${response.body}");
      }
    } catch (e) {
      print("Error fetching quiz history: $e");
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        title: Row(
          children: [
            SizedBox(width: Dimensions.fontSize(context, 45)),
            Icon(Icons.help_outline_outlined, color: Colors.black),
            SizedBox(width: Dimensions.fontSize(context, 8)),
            Text(
              "Quizz History",
              style: TextStyle(
                color: Color(0xFF4680FE),
                fontSize: Dimensions.fontSize(context, 24),
                fontWeight: FontWeight.w600,
                fontFamily: 'Poppins',
              ),
            ),
          ],
        ),
        leading: IconButton(
          icon: Icon(Icons.arrow_back_ios_new_rounded),
          onPressed: () => widget.onItemTapped(3),
        ),
      ),
      body: isLoading
          ? Center(child: CircularProgressIndicator())
          : batches.isEmpty
              ? Center(child: Text("No batches available"))
              : Padding(
                  padding: EdgeInsets.all(Dimensions.fontSize(context, 13)),
                  child: Column(children: [
                    Row(
                      children: [
                        Text(
                          "Total Attendance : ",
                          style: TextStyle(
                              fontSize: 18,
                              color: const Color.fromARGB(255, 0, 0, 0),
                              fontWeight: FontWeight.bold),
                        ),
                        Text(
                          "${percentage}%",
                          style: TextStyle(
                              fontSize: 18,
                              color: const Color.fromARGB(255, 255, 0, 1),
                              fontWeight: FontWeight.bold),
                        ),
                        SizedBox(
                          width: Dimensions.fontSize(context, 40),
                        ),
                        Expanded(
                          child: Container(
                            padding: EdgeInsets.symmetric(horizontal: 7),
                            decoration: BoxDecoration(
                              color: const Color.fromRGBO(
                                  48, 201, 108, 1), // background color
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: DropdownButton<int>(
                              value: selectedBatchId,
                              isExpanded: true,
                              dropdownColor: const Color.fromRGBO(
                                  48, 201, 108, 1), // dropdown menu background
                              underline: SizedBox(),
                              borderRadius: BorderRadius.circular(10),
                              style: TextStyle(
                                  color: Colors.white,
                                  fontSize: 18,
                                  fontWeight: FontWeight.bold), // text style
                              items: batches.map((batch) {
                                return DropdownMenuItem<int>(
                                  value: batch['id'],
                                  child: Text(
                                    batch['name'],
                                    style: TextStyle(
                                        color: Colors
                                            .white), // dropdown text color
                                  ),
                                );
                              }).toList(),
                              onChanged: (value) {
                                setState(() {
                                  selectedBatchId = value;
                                  fetchQuizzHistory();
                                });
                                print("Selected batchId: $selectedBatchId");
                                // call fetch quiz history here
                              },
                            ),
                          ),
                        ),
                      ],
                    ),
                    events.isEmpty
                        ? SizedBox(
                            height: 5,
                            child: Center(
                              child: Text("No events Available"),
                            ),
                          )
                        : SizedBox(height: Dimensions.fontSize(context, 12)),
                    SingleChildScrollView(
                      scrollDirection:
                          Axis.horizontal, //  allow horizontal scroll
                      child: SingleChildScrollView(
                        scrollDirection:
                            Axis.vertical, //  allow vertical scroll
                        child: DataTable(
                          dataRowMinHeight: Dimensions.fontSize(context, 30),
                          dataRowMaxHeight: Dimensions.fontSize(context, 40),
                          columnSpacing: Dimensions.fontSize(context, 27),
                          horizontalMargin: Dimensions.fontSize(context, 18),
                          headingRowHeight: Dimensions.fontSize(context, 40),
                          headingRowColor: WidgetStateProperty.all(
                            const Color.fromRGBO(70, 124, 252, 1),
                          ),
                          border: const TableBorder(
                              horizontalInside: BorderSide(color: Colors.blue),
                              bottom: BorderSide(color: Colors.blue, width: 2),
                              left: BorderSide(
                                  color: Color.fromRGBO(70, 124, 252, 1),
                                  style: BorderStyle.solid),
                              right: BorderSide(
                                  color: Color.fromRGBO(70, 124, 252, 1),
                                  style: BorderStyle.solid)),
                          columns: const [
                            DataColumn(
                              label: Align(
                                alignment:
                                    Alignment.centerLeft, //  align header left
                                child: Text(
                                  "QUIZZ NAME",
                                  style: TextStyle(
                                    fontWeight: FontWeight.bold,
                                    color: Colors.white,
                                  ),
                                ),
                              ),
                            ),
                            DataColumn(
                              label: Align(
                                alignment: Alignment.centerLeft,
                                child: Text(
                                  "DATE",
                                  style: TextStyle(
                                    fontWeight: FontWeight.bold,
                                    color: Colors.white,
                                  ),
                                ),
                              ),
                            ),
                            DataColumn(
                              label: Align(
                                alignment: Alignment.centerLeft,
                                child: Text(
                                  "STATUS",
                                  style: TextStyle(
                                    fontWeight: FontWeight.bold,
                                    color: Colors.white,
                                  ),
                                ),
                              ),
                            ),
                          ],
                          rows: events.map((quiz) {
                            return DataRow(cells: [
                              DataCell(
                                Align(
                                  alignment:
                                      Alignment.centerLeft, // ✅ align cell left
                                  child: Text(
                                    quiz["quizzName"] ?? "",
                                    style: const TextStyle(
                                        color: Colors.black, fontSize: 15),
                                  ),
                                ),
                              ),
                              DataCell(
                                Align(
                                  alignment: Alignment.centerLeft,
                                  child: Text(
                                    quiz["quizzDate"] ?? "",
                                    style: const TextStyle(
                                        color: Colors.black, fontSize: 15),
                                  ),
                                ),
                              ),
                              DataCell(
                                SizedBox(
                                  child: Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      SizedBox(
                                        child: Text(
                                          quiz["status"] ?? "",
                                          style: TextStyle(
                                            color: quiz["status"] == "PRESENT"
                                                ? const Color.fromRGBO(
                                                    48, 201, 108, 1)
                                                : Colors.red,
                                            fontWeight: FontWeight.bold,
                                          ),
                                        ),
                                      ),
                                      ElevatedButton(
                                        onPressed: () {
                                          setState(() {
                                            selectedQuiz = quiz;
                                          });
                                          print(selectedQuiz);
                                          if (selectedQuiz?['startedAt'] !=
                                              null) {
                                            dt = DateTime.tryParse(
                                                selectedQuiz?['startedAt']);
                                          }
                                          if (selectedQuiz?['submittedAt'] !=
                                              null) {
                                            dt1 = DateTime.tryParse(
                                                selectedQuiz?['submittedAt']);
                                          }

                                          double score =
                                              selectedQuiz?["score"] ?? 0.0;
                                          String scoreStr = score.toString();
                                          List<String> part =
                                              scoreStr.split(".");
                                          scoremark = part[0];
                                          detailbox(context);
                                        },
                                        style: ElevatedButton.styleFrom(
                                          minimumSize: const Size(26, 26),
                                          padding: EdgeInsets.zero,
                                          shape: const CircleBorder(),
                                          backgroundColor:
                                              Colors.white, // ✅ blue button
                                        ),
                                        child: const Icon(
                                          Icons.arrow_forward_ios_rounded,
                                          size: 18,
                                          color: Colors
                                              .blue, // ✅ white arrow on blue bg
                                        ),
                                      )
                                    ],
                                  ),
                                ),
                              ),
                            ]);
                          }).toList(),
                        ),
                      ),
                    ),
                  ]),
                ),
    );
  }

  Future<dynamic> detailbox(BuildContext context) {
    return showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          backgroundColor: Colors.white,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          title: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    "Quizz Name",
                    style: TextStyle(fontSize: 13),
                  ),
                  Text(
                    "${selectedQuiz?['quizzName']}",
                    style: TextStyle(
                        fontSize: 18,
                        color: Colors.black,
                        fontWeight: FontWeight.bold),
                  ),
                ],
              ),
              Container(
                decoration: BoxDecoration(
                    color: const Color.fromARGB(255, 255, 189, 74),
                    borderRadius: BorderRadius.circular(20)),
                child: Padding(
                  padding: const EdgeInsets.all(8.0),
                  child: Text(
                    "${selectedQuiz?['quizzDate']}",
                    style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold),
                  ),
                ),
              ),
            ],
          ),
          content: SizedBox(
            width: Dimensions.fontSize(context, 320),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      "Started At",
                      style: const TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                        color: Colors.black,
                      ),
                    ),
                    Text(
                      dt != null
                          ? DateFormat('dd-MM-yyyy, HH:mm').format(dt!)
                          : "Not Started",
                      style: const TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.bold,
                        color: Colors.blueAccent,
                      ),
                    ),
                  ],
                ),
                Divider(height: 8, color: Color.fromRGBO(158, 158, 158, 1)),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      "Submitted At",
                      style: const TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                        color: Colors.black,
                      ),
                    ),
                    Text(
                      dt1 != null
                          ? DateFormat('dd-MM-yyyy, HH:mm').format(dt1!)
                          : "Not Started",
                      style: const TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.bold,
                        color: Colors.blueAccent,
                      ),
                    ),
                  ],
                ),
                Divider(height: 8, color:  Color.fromRGBO(158, 158, 158, 1)),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      "Score",
                      style: const TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                        color: Colors.black,
                      ),
                    ),
                    Text(
                      "$scoremark",
                      style: TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.bold,
                        color: (scoremark == "0")
                            ? Colors.red
                            : const Color.fromRGBO(48, 201, 108, 1),
                      ),
                    ),
                  ],
                ),
                Divider(height: 8, color: Color.fromRGBO(158, 158, 158, 1)),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      "Max Score",
                      style: const TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                        color: Colors.black,
                      ),
                    ),
                    Text(
                      "100",
                      style: const TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.bold,
                        color: Colors.deepPurple,
                      ),
                    ),
                  ],
                ),
                SizedBox(height: Dimensions.fontSize(context, 15)),
                Center(
                  child: Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 47, vertical: 2),
                    decoration: BoxDecoration(
                      border: Border.all(
                        color: (selectedQuiz?["status"] == "PRESENT")
                            ? const Color.fromRGBO(48, 201, 108, 1)
                            : Colors.red,
                        width: 2,
                      ),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Text(
                      selectedQuiz?["status"] ?? "",
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        color: (selectedQuiz?["status"] == "PRESENT")
                            ? const Color.fromRGBO(48, 201, 108, 1)
                            : Colors.red,
                      ),
                    ),
                  ),
                )
              ],
            ),
          ),
        );
      },
    );
  }
}
