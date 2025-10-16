import 'package:flutter/material.dart';
import 'package:learnhub/screens/Programcalender/ProgramModultest.dart';
import 'package:learnhub/screens/Programcalender/ProgramQuizztest.dart';

class TestInstructionsPage extends StatefulWidget {
  final int? mtestId;
  final int? batchId;
  final String? type;
  const TestInstructionsPage({super.key, this.mtestId, this.batchId, this.type});

  @override
  State<TestInstructionsPage> createState() => _TestInstructionsPageState();
}

class _TestInstructionsPageState extends State<TestInstructionsPage> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Test Instructions"),
        backgroundColor: Colors.blue,
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            Expanded(
              child: SingleChildScrollView(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: const [
                    Text(
                      "Notice",
                      style: TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                        color: Colors.red,
                      ),
                    ),
                    SizedBox(height: 10),
                    Text(
                      "Welcome for the online Module Test of demo. Please Read the Following Information Carefully before Proceeding",
                      style: TextStyle(fontSize: 16),
                    ),
                    SizedBox(height: 20),

                    Text("Instruction :", style: sectionTitle),
                    SizedBox(height: 8),
                    Text(
                      "• Ensure you have a stable internet connection throughout the duration of the Test.\n"
                      "• Use a Desktop or Laptop with a compatible browser (Google Chrome, Mozilla Firefox, Safari, or Microsoft Edge).\n"
                      "• Disable any pop-up blockers and ensure JavaScript is enabled in your Browser Settings.",
                      style: normalText,
                    ),
                    SizedBox(height: 16),

                    Text("Test Environment :", style: sectionTitle),
                    SizedBox(height: 8),
                    Text(
                      "• Find a Quiet and Comfortable environment to take the Test.\n"
                      "• Avoid distractions and interruptions during the Test duration.\n"
                      "• Make sure your surroundings are well-lighted and your screen is easily readable.",
                      style: normalText,
                    ),
                    SizedBox(height: 16),

                    Text("Test Format :", style: sectionTitle),
                    SizedBox(height: 8),
                    Text(
                      "• The Test consists of 1 Multiple-choice Question.\n"
                      "• This Test allows one attempt only.\n"
                      "• Each question carries one mark.\n"
                      "• Read the question carefully and select your answer.",
                      style: normalText,
                    ),
                    SizedBox(height: 16),

                    Text("Submission :", style: sectionTitle),
                    SizedBox(height: 8),
                    Text(
                      "• Once you have answered all the questions, click on the 'Submit' button to submit your test.\n"
                      "• You will not be able to make any changes after the test is submitted.\n"
                      "• By proceeding, you acknowledge that you have read and understood the instructions provided above.",
                      style: normalText,
                    ),
                    SizedBox(height: 20),

                    Center(
                      child: Text(
                        "Good Luck!",
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                          color: Colors.green,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 10),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: () {
                  // Navigate to test page
                  widget.type == "MTEST" ?
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => Programmodultext(mtestid: widget.mtestId, batchid: widget.batchId,),
                    ),
                  ) : Navigator.push(context, MaterialPageRoute(builder: (context)=> ProgramQuizztest(mtestid: widget.mtestId,batchid: widget.batchId,)));
                },
                style: ElevatedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  backgroundColor: Colors.blue,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(10),
                  ),
                ),
                child: const Text(
                  "Start Test",
                  style: TextStyle(color: Colors.white,fontSize: 18, fontWeight: FontWeight.bold,),
                ),
              ),
            )
          ],
        ),
      ),
    );
  }
}

const TextStyle sectionTitle = TextStyle(
  fontSize: 18,
  fontWeight: FontWeight.bold,
  color: Colors.blue,
);

const TextStyle normalText = TextStyle(
  fontSize: 16,
);


