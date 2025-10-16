import 'dart:convert';

import 'package:flutter/material.dart';
// import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:learnhub/dimensions.dart';
import 'package:http/http.dart' as http;
import 'package:learnhub/screens/Programcalender/TestInstructionsPage.dart';
import 'package:learnhub/url.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:url_launcher/url_launcher.dart';

class Programcalender extends StatefulWidget {
  final int selectedIndex;
  final Function(int, {bool navigateToProgramcalender}) onItemTapped;

  const Programcalender({
    super.key,
    required this.selectedIndex,
    required this.onItemTapped,
  });

  @override
  State<Programcalender> createState() => _ProgramcalenderState();
}

class _ProgramcalenderState extends State<Programcalender> {
  final FlutterSecureStorage storage = const FlutterSecureStorage();
  String? token;
  List<dynamic> events = [];
  bool isLoading = true;
  int? selectedBatchId;

  @override
  void initState() {
    super.initState();
    _loadUserData();
  }

  Future<void> _loadUserData() async {
    token = await storage.read(key: "token");
    print(token);

    await getscheduldetails();
  }

  Future<void> getscheduldetails() async {
    if (token == null) {
      print("token is invalid");
      return;
    }
    try {
      final response = await http.get(
        Uri.parse("${baseUrl}/Events/Get?pageNumber=1&pageSize=10"),
        headers: {
          "Authorization": token!,
        },
      );

      final data = json.decode(response.body); // decode JSON
      print("datas:${data}");
      setState(() {
        events = data["events"]; // store events list
        isLoading = false;
      });
    } catch (e) {
      print(e);
      setState(() {
        isLoading = false;
      });
    }
  }

  Future<void> _joinMeeting(BuildContext context, int meetingId) async {
    if (meetingId.isNaN) {
      print("meeting id is empty");
    }

    try {
      String? token = await storage.read(key: "token");
      if (token == null) {
        _showErrorDialog(context, "Authentication required");
        return;
      }

      // Check if we already have a join URL
      String? joinUrl;

      // Fetch join URL from backend
      final response = await http.get(
        Uri.parse('$baseUrl/api/zoom/Join/$meetingId'),
        headers: {'Authorization': token},
      );
      print(response.statusCode);
      if (response.statusCode == 200) {
        final body = response.body.trim();

  // Case 1: backend returned plain URL
  if (body.startsWith("http")) {
    joinUrl = body;
  }
  // Case 2: backend returned JSON
  else {
    final responseData = jsonDecode(body);
    if (responseData is String) {
      joinUrl = responseData;
    } else if (responseData is Map && responseData.containsKey('joinUrl')) {
      joinUrl = responseData['joinUrl'];
    }
  }
} else {
  _showErrorDialog(context, "Failed to get meeting link");
  return;
}

      // Validate URL
      if (joinUrl == null || joinUrl.isEmpty) {
        _showErrorDialog(context, "Ivanlid meeting link");
        return;
      }

      // Launch the meeting
      final uri = Uri.parse(joinUrl);
      if (await canLaunchUrl(uri)) {
        await launchUrl(
          uri,
          mode: LaunchMode.externalApplication,
        );
      } else {
        _showErrorDialog(context, "Could not launch Zoom app");
      }
    } catch (e) {
      debugPrint("Error joining meeting: $e");
      _showErrorDialog(context, "An error occurred while joining");
    }
  }

  void _showErrorDialog(BuildContext context, String message) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text("Error"),
        content: Text(message),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text("OK"),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    // ✅ Extract unique batch list
    final batches = {for (var e in events) e["batchid"]: e["batchName"]};

    // ✅ Filter events based on dropdown
    final filteredEvents = selectedBatchId == null
        ? events
        : events.where((e) => e["batchid"] == selectedBatchId).toList();

    //   return Scaffold(
    //     backgroundColor: Colors.white,
    //     appBar: AppBar(
    //       backgroundColor: Colors.white,
    //       title: Row(
    //         children: [
    //           SizedBox(width: Dimensions.fontSize(context, 45)),
    //           Icon(
    //             Icons.event,
    //             color: Colors.black,
    //           ),
    //           SizedBox(width: Dimensions.fontSize(context, 8)),
    //           Text(
    //             "Program calender",
    //             style: TextStyle(
    //               color: Color(0xFF4680FE),
    //               fontSize: Dimensions.fontSize(context, 24),
    //               fontWeight: FontWeight.w600,
    //               fontFamily: 'Poppins',
    //             ),
    //           ),
    //         ],
    //       ),
    //       leading: IconButton(
    //         icon: Icon(Icons.arrow_back_ios_new_rounded),
    //         onPressed: () => widget.onItemTapped(3), // Go back to Profile Page
    //       ),
    //     ),
    //     body: isLoading
    //         ? Center(child: CircularProgressIndicator())
    //         : events.isEmpty
    //             ? Center(child: Text("No events found"))
    //             : ListView.builder(
    //                 itemCount: events.length,
    //                 itemBuilder: (context, index) {
    //                   final event = events[index];
    //                   return Card(
    //                     margin: EdgeInsets.symmetric(horizontal: 12, vertical: 6),
    //                     child: ListTile(
    //                       leading: Icon(Icons.event, color: Colors.blue),
    //                       title: Text(event["title"] ?? "No Title",style: TextStyle(color: Colors.black,fontSize: 18,fontWeight: FontWeight.bold),),
    //                       subtitle: Text(
    //                         "Batch: ${event["batchName"]}\nDate: ${event["quizzDate"] ?? "no date"}",style: TextStyle(fontWeight: FontWeight.bold),
    //                       ),
    //                       trailing:event["type"]== "MEET" ? TextButton(onPressed: (){_joinMeeting(context, event["meetingId"]);
    //                       print(event["meetingId"]);}, child: Text("Join",style: TextStyle(color: Colors.blue,fontSize: 18,fontWeight: FontWeight.bold),) )
    //                       : TextButton(onPressed: (){Navigator.push(context, MaterialPageRoute(builder: (context)=>TestInstructionsPage(mtestId: event['quizzid'],batchId: event['batchid'],type:event['type'])));}, child: Text("Start",style: TextStyle(color: Colors.blue,fontSize: 18,fontWeight: FontWeight.bold),) )
    //                     ),
    //                   );
    //                 },
    //               ),
    //   );
    // }

    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        title: Row(
          children: [
            SizedBox(width: Dimensions.fontSize(context, 45)),
            Icon(Icons.event, color: Colors.black),
            SizedBox(width: Dimensions.fontSize(context, 8)),
            Text(
              "Program calender",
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
          : events.isEmpty
              ? Center(child: Text("No events found"))
              : Column(
                  children: [
                    // ✅ Dropdown for batch filter
                    Padding(
                        padding: const EdgeInsets.all(12.0),
                        child: DropdownButtonFormField<int>(
                          decoration: InputDecoration(
                            contentPadding: EdgeInsets.symmetric(
                                horizontal: 12, vertical: 10),
                            border: OutlineInputBorder(
                              borderRadius:
                                  BorderRadius.circular(8), // rounded corners
                            ),
                            focusedBorder: OutlineInputBorder(
                              borderSide:
                                  BorderSide(color: Colors.blue, width: 2),
                              borderRadius: BorderRadius.circular(8),
                            ),
                          ),
                          isExpanded: true,
                          hint: Text("Select Batch"),
                          initialValue: selectedBatchId,
                          items: batches.entries.map((entry) {
                            return DropdownMenuItem<int>(
                              value: entry.key,
                              child: Text(entry.value),
                            );
                          }).toList(),
                          onChanged: (value) {
                            setState(() {
                              selectedBatchId = value;
                            });
                          },
                        )),
                    Expanded(
                      child: ListView.builder(
                        itemCount: filteredEvents.length,
                        itemBuilder: (context, index) {
                          final event = filteredEvents[index];
                          return Card(
                            margin: EdgeInsets.symmetric(
                                horizontal: 12, vertical: 6),
                            child: ListTile(
                              leading: Icon(Icons.event, color: Colors.blue),
                              title: Text(
                                "${event["title"]}(${event['type']})",
                                style: TextStyle(
                                    color: Colors.black,
                                    fontSize: 18,
                                    fontWeight: FontWeight.bold),
                              ),
                              subtitle: Text(
                                "Batch: ${event["batchName"]}\nDate: ${event["quizzDate"] ?? "no date"}",
                                style: TextStyle(fontWeight: FontWeight.bold),
                              ),
                              trailing: event["type"] == "MEET"
                                  ? TextButton(
                                      onPressed: () {
                                        _joinMeeting(
                                            context, event["meetingId"]);
                                        print(event["meetingId"]);
                                      },
                                      child: Text(
                                        "Join",
                                        style: TextStyle(
                                            color: Colors.blue,
                                            fontSize: 18,
                                            fontWeight: FontWeight.bold),
                                      ),
                                    )
                                  : TextButton(
                                      onPressed: () {
                                        Navigator.push(
                                          context,
                                          MaterialPageRoute(
                                            builder: (context) =>
                                                TestInstructionsPage(
                                              mtestId: event['quizzid'],
                                              batchId: event['batchid'],
                                              type: event['type'],
                                            ),
                                          ),
                                        );
                                      },
                                      child: Text(
                                        "Start",
                                        style: TextStyle(
                                            color: Colors.blue,
                                            fontSize: 18,
                                            fontWeight: FontWeight.bold),
                                      ),
                                    ),
                            ),
                          );
                        },
                      ),
                    ),
                  ],
                ),
    );
  }
}
