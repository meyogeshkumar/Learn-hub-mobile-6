import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:http/http.dart' as http;
import 'package:learnhub/screens/AssignmentQnAScreen.dart';
import 'package:learnhub/screens/AssignmentQuiz.dart';
import 'package:learnhub/screens/AssignmentUploadScreen.dart';
import 'package:learnhub/url.dart';

class Assignmenttype extends StatefulWidget {
  final dynamic assignmentId;
  final dynamic batchId;
  final dynamic scheduleid;
  const Assignmenttype({super.key, required this.assignmentId, required this.batchId,required this.scheduleid});

  @override
  State<Assignmenttype> createState() => _AssignmenttypeState();
}




class _AssignmenttypeState extends State<Assignmenttype> {
  final FlutterSecureStorage storage = const FlutterSecureStorage();
  String? token; 
  Map<String,dynamic> assignment = {};
  String? types;

  @override
void initState(){
    super.initState();
    _loadUserData();
    print("Batch ID: ${widget.batchId}");
    print("Assignment ID: ${widget.assignmentId}");
    print("Schedule ID: ${widget.scheduleid}");
}

  Future<void> _loadUserData() async {
    token = await storage.read(key: "token");
    // email = await storage.read(key: "email");
    print(token);
    await getAssignment(token);
  }

  Future<void> getAssignment(token) async{
    try{
      final response = await http.get(Uri.parse(
         '${baseUrl}/Assignment/getSubmission?assignmentId=${widget.assignmentId}&batchId=${widget.batchId}'),
        headers: {
          'Authorization': token, // Or 'Bearer $token' if needed
        },
      );
      if(response.statusCode == 200){
        final Map<String, dynamic> data = json.decode(response.body);
        print(data);
        setState(() {
          assignment = data['assignment'];
          types = assignment['type'];
        });
      }
    } catch (err) {
      print("Error: $err");
      Fluttertoast.showToast(msg: 'Connection failed');
    }

  }
  @override
  Widget build(BuildContext context) {
    if (types == "QA") {
      return AssignmentQnAScreen(batchId: widget.batchId, assignmentId: widget.assignmentId, scheduleid: widget.scheduleid);
    } 
    else if(types == "FILE_UPLOAD"){
      return AssignmentUploadScreen(batchId: widget.batchId, assignmentId: widget.assignmentId, scheduleid: widget.scheduleid,);
    }
    else if(types == "QUIZ"){
      return Assignmentquiz(batchId: widget.batchId, assignmentId: widget.assignmentId, scheduleid: widget.scheduleid, );
    }
    else {
      return Scaffold(
        body: Container(
          color: Colors.white,
          child: Center(
            child: CircularProgressIndicator(),
          ),
        ),
      );
    }
    
  }
}