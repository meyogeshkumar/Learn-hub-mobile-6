import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:intl/intl.dart';
import 'package:learnhub/dimensions.dart';
import 'package:learnhub/url.dart';
import 'package:http/http.dart' as http;

class Testhistoryscreen extends StatefulWidget {
  final int selectedIndex;
  final Function(int, {bool navigateToQuizzhistory}) onItemTapped;
  const Testhistoryscreen(
      {super.key, required this.selectedIndex, required this.onItemTapped});

  @override
  State<Testhistoryscreen> createState() => _TesthistoryscreenState();
}

class _TesthistoryscreenState extends State<Testhistoryscreen> {
  final FlutterSecureStorage storage = const FlutterSecureStorage();
  String? token;
  String? email;
  List<Map<String, dynamic>> batches = [];
  List<dynamic> events = [];
  int? selectedBatchId;
  int itemsPerPage = 10;
  int totalPages = 0;
  String? percentage;
  Map<String, dynamic>? selectedTest;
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
            fetchTestHistory();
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

  Future<void> fetchTestHistory() async {
    if (selectedBatchId == null) return; // like your "if(!batchId)" check

    final token = await storage.read(key: 'token');
    final email = await storage.read(key: 'email');
    if (token == null || email == null) return;
    print(email);
    print(selectedBatchId);
    try {
      final response = await http.get(
        Uri.parse(
          "$baseUrl/get/TestHistory/$selectedBatchId"
          "?pageNumber=0&pageSize=10",
        ),
        headers: {
          "Authorization": token,
        },
      );

      if (response.statusCode == 200) {
        final decoded = json.decode(response.body);
        print(decoded);
        final data = decoded["test"];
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
            Icon(Icons.history, color: Colors.black),
            SizedBox(width: Dimensions.fontSize(context, 8)),
            Text(
              "Test History",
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
              ? Center(child: Text("No batch available"))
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
                            child: Container(
                              child: DropdownButton<int>(
                                value: selectedBatchId,
                                borderRadius: BorderRadius.circular(10),
                                isExpanded: true,
                                dropdownColor: const Color.fromRGBO(
                                    48, 201, 108, 1), // dropdown menu background
                                underline:
                                    SizedBox(), // removes the default underline
                                style: TextStyle(
                                    color: Colors.white,
                                    fontSize: 15,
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
                                    fetchTestHistory();
                                  });
                                  print("Selected batchId: $selectedBatchId");
                                  // call fetch quiz history here
                                },
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                    SizedBox(height: 9,),
                    events.isEmpty
                        ? Center(
                            child: Text("No events available"),
                          )
                        : SizedBox(height: Dimensions.fontSize(context, 12)),
                    SingleChildScrollView(
                      scrollDirection:
                          Axis.horizontal, //  allow horizontal scroll
                      child: SingleChildScrollView(
                        scrollDirection:
                            Axis.vertical, //  allow vertical scroll
                        child: DataTable(
                          dataRowMinHeight:  Dimensions.fontSize(context, 30),
                          dataRowMaxHeight:  Dimensions.fontSize(context, 40),
                          columnSpacing:    Dimensions.fontSize(context,30 ),
                          horizontalMargin:  Dimensions.fontSize(context, 18),
                          headingRowHeight:  Dimensions.fontSize(context, 40),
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
                                    Alignment.centerLeft, // align header left
                                child: Text(
                                  "COURSE NAME",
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
                                  "TEST NAME",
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
                          rows: events.map((test) {
                            return DataRow(cells: [
                              DataCell(
                                Align(
                                  alignment:
                                      Alignment.centerLeft, // ✅ align cell left
                                  child: Text(
                                    test["courseName"] ?? "",
                                    style: const TextStyle(
                                        color: Colors.black, fontSize: 15),
                                  ),
                                ),
                              ),
                              DataCell(
                                Align(
                                  alignment: Alignment.centerLeft,
                                  child: Text(
                                    test["testName"] ?? "",
                                    style: const TextStyle(
                                        color: Colors.black, fontSize: 15),
                                  ),
                                ),
                              ),
                              DataCell(
                                SizedBox(
                                  child: Row(
                                    mainAxisAlignment:
                                        MainAxisAlignment.spaceBetween,
                                    mainAxisSize: MainAxisSize.max,
                                    children: [
                                      SizedBox(
                                        child: Text(
                                          test["status"] ?? "",
                                          style: TextStyle(
                                            color: test["status"] == "PASS"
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
                                            selectedTest = test;
                                          });
                                          print(selectedTest);
                                          if (selectedTest?['testDate'] !=
                                              null) {
                                            dt = DateTime.tryParse(
                                                selectedTest?['testDate']);
                                          }

                                          double score =
                                              selectedTest?["percentage"] ??
                                                  0.0;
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
                    "Test Name",
                    style: TextStyle(fontSize: 13),
                  ),
                  Text(
                    "${selectedTest?['testName']}",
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
                    "${selectedTest?['courseName']}",
                    style: TextStyle(fontSize: 15, fontWeight: FontWeight.bold),
                  ),
                ),
              ),
            ],
          ),
          content: SizedBox(
            width: 320,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      "Attempt",
                      style: const TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                        color: Colors.black,
                      ),
                    ),
                    Text(
                      "${selectedTest?['nthAttempt']}",
                      style: const TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.bold,
                        color: Colors.blueAccent,
                      ),
                    ),
                  ],
                ),
                const Divider(height: 8, color: Color.fromRGBO(158, 158, 158, 1)),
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
                      dt != null
                          ? DateFormat('dd-MM-yyyy').format(dt!)
                          : "Not Started",
                      style: const TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.bold,
                        color: Colors.blueAccent,
                      ),
                    ),
                  ],
                ),
                const Divider(height: 8, color:Color.fromRGBO(158, 158, 158, 1)),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      "Test Score",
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
                const Divider(height: 8, color: Color.fromRGBO(158, 158, 158, 1)),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      "Type",
                      style: const TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                        color: Colors.black,
                      ),
                    ),
                    Text(
                      selectedTest?['type'] == "MTEST" ? "Module Test" : "Test",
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
                        color: (selectedTest?["status"] == "PASS")
                            ? const Color.fromRGBO(48, 201, 108, 1)
                            : Colors.red,
                        width: 2,
                      ),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Text(
                      selectedTest?["status"] ?? "",
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        color: (selectedTest?["status"] == "PASS")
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
