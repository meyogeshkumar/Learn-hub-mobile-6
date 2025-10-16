import 'dart:async';
import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import '../url.dart';

class ForgotPasswordPage extends StatefulWidget {
  const ForgotPasswordPage({super.key});

  @override
  State<ForgotPasswordPage> createState() => _ForgotPasswordPageState();
}

class _ForgotPasswordPageState extends State<ForgotPasswordPage> {
  final _formKey = GlobalKey<FormState>();
  // bool _isSendingOtp = false;
  // bool _isOtpSent = false;
  bool _isOtp = false;
  bool _isverify = false;
  final TextEditingController _emailController = TextEditingController();
  // final TextEditingController _otpController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();
  final TextEditingController _confirmPasswordController =
      TextEditingController();

  final FocusNode _emailFocusNode = FocusNode();
  // final FocusNode _otpFocusNode = FocusNode();
  final FocusNode _passwordFocusNode = FocusNode();
  final FocusNode _confirmPasswordFocusNode = FocusNode();

  bool _isemailHintVisible = true;
  // bool _isOtpHintVisible = true;

  Timer? _emailHintTimer;
  bool _isAnyFieldFocused = false;

  final ScrollController _scrollController = ScrollController();

  @override
  void initState() {
    super.initState();
    _setupFocusListeners();
  }

  Future<void> forgotPassword() async {
    final email = _emailController.text.trim();
    if (email.isEmpty || !email.contains('@')) {
      setState(() {
        showDialog(
          context: context,
          builder: (context) => AlertDialog(
            icon: Icon(Icons.cancel_outlined, color: const Color.fromRGBO(242, 14, 10, 1), size: 48),
            title: Text("Check email"),
            content: Text("Enter a valid email address"),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(context),
                child: Text("OK"),
              ),
            ],
          ),
        );
        print("Enter a valid email address");
      });
      return;
    }
    try {
      final uri =
          Uri.parse("$baseUrl/forgetpassword").replace(queryParameters: {
        'email': email,
      });
      print(uri);
      final response = await http.post(uri);
      print(response.statusCode);
      if(response.statusCode == 200){
        setState(() {
          _isverify = true;
          // handleSendOtp();
        });
      }
    } catch (error) {
      setState(() {
        showDialog(
          context: context,
          builder: (context) => AlertDialog(
            icon: Icon(Icons.cancel_outlined,
                color: const Color.fromRGBO(253, 5, 5, 1), size: 48),
            content: Text("User not found"),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(context),
                child: Text("OK"),
              ),
            ],
          ),
        );
      });
    }
  }

//  Future<void> handleSendOtp() async {
//     final email = _emailController.text.trim();

//     if (email.isEmpty || !email.contains('@')) {
//       setState(() {
//         showDialog(
//           context: context,
//           builder: (context) => AlertDialog(
//             icon: Icon(Icons.cancel_outlined, color: const Color.fromRGBO(242, 13, 13, 1), size: 48),
//             title: Text("Check email"),
//             content: Text("Enter a valid email address"),
//             actions: [
//               TextButton(
//                 onPressed: () => Navigator.pop(context),
//                 child: Text("OK"),
//               ),
//             ],
//           ),
//         );
//         print("Enter a valid email address");
//       });
//       return;
//     }

//     setState(() {
//       _isSendingOtp = true;
//     });

//     try {
//       final uri = Uri.parse('$baseUrl/auth/send-otp').replace(queryParameters: {
//         'email': email,
//       });
//       print(uri);
//       final response = await http.post(uri);
//       print(response.statusCode);
//       if (response.statusCode == 200) {
//         setState(() {
//           _isOtpSent = true;
//         });
//         showDialog(
//           context: context,
//           builder: (context) => AlertDialog(
//             icon: Icon(Icons.check_circle, color: Colors.green, size: 48),
//             title: Text("OTP Sent!"),
//             content: Text("Please check your email for the OTP."),
//             actions: [
//               TextButton(
//                 onPressed: () => Navigator.pop(context),
//                 child: Text("OK"),
//               ),
//             ],
//           ),
//         );
//       } else if (response.statusCode == 400 && response.body == "EMAIL") {
//         setState(() {
//           showDialog(
//             context: context,
//             builder: (context) => AlertDialog(
//               icon: Icon(Icons.cancel_outlined,
//                   color: const Color.fromRGBO(253, 5, 5, 1), size: 48),
//               content: Text("This email is already registered"),
//               actions: [
//                 TextButton(
//                   onPressed: () => Navigator.pop(context),
//                   child: Text("OK"),
//                 ),
//               ],
//             ),
//           );
//         });
//       } else {
//         setState(() {
//           showDialog(
//             context: context,
//             builder: (context) => AlertDialog(
//               icon: Icon(Icons.cancel_outlined,
//                   color: const Color.fromRGBO(253, 5, 5, 1), size: 48),
//               content: Text("Failed to send OTP. Please try again."),
//               actions: [
//                 TextButton(
//                   onPressed: () => Navigator.pop(context),
//                   child: Text("OK"),
//                 ),
//               ],
//             ),
//           );
//           print("Failed to send OTP. Please try again.");
//         });
//       }
//     } catch (e) {
//       setState(() {
//         showDialog(
//           context: context,
//           builder: (context) => AlertDialog(
//             icon: Icon(Icons.cancel_outlined,
//                 color: const Color.fromRGBO(253, 5, 5, 1), size: 48),
//             content: Text("Failed to send OTP. Please try again."),
//             actions: [
//               TextButton(
//                 onPressed: () => Navigator.pop(context),
//                 child: Text("OK"),
//               ),
//             ],
//           ),
//         );
//       });
//     } finally {
//       setState(() {
//         _isSendingOtp = false;
//       });
//     }
//   }

//  Future<void> otpverify() async {
//     final email = _emailController.text.trim();
//     final otp = _otpController.text.trim();

//     if (email.isEmpty || !email.contains('@') || otp.isEmpty) {
//       setState(() {
//         showDialog(
//           context: context,
//           builder: (context) => AlertDialog(
//             icon: Icon(Icons.cancel_outlined, color: const Color.fromRGBO(255, 42, 9, 1), size: 48),
//             title: Text("Check email"),
//             content: Text("Enter a valid email address and OTP"),
//             actions: [
//               TextButton(
//                 onPressed: () => Navigator.pop(context),
//                 child: Text("OK"),
//               ),
//             ],
//           ),
//         );
//         print("Enter a valid email address");
//       });
//       return;
//     }

//     try {
//       final uri = Uri.parse('$baseUrl/auth/verify-otp').replace(queryParameters: {
//         'email': email,
//         'otp': otp,
//       });
//       print(uri);
//       final response = await http.post(uri);
//       print(response.statusCode);
//       if (response.statusCode == 200) {
//         setState(() {
//           _isOtp = true;
//         });
//         showDialog(
//           context: context,
//           builder: (context) => AlertDialog(
//             icon: Icon(Icons.check_circle, color: Colors.green, size: 48),
//             title: Text("Successfully"),
//             content: Text("OTP Varification Successfully"),
//             actions: [
//               TextButton(
//                 onPressed: () => Navigator.pop(context),
//                 child: Text("OK"),
//               ),
//             ],
//           ),
//         );
//       } else if (response.statusCode == 400 && response.body == "EMAIL") {
//         setState(() {
//           showDialog(
//             context: context,
//             builder: (context) => AlertDialog(
//               icon: Icon(Icons.cancel_outlined,
//                   color: const Color.fromRGBO(253, 5, 5, 1), size: 48),
//               content: Text("Invalid or expired OTP"),
//               actions: [
//                 TextButton(
//                   onPressed: () => Navigator.pop(context),
//                   child: Text("OK"),
//                 ),
//               ],
//             ),
//           );
//         });
//       } else {
//         setState(() {
//           showDialog(
//             context: context,
//             builder: (context) => AlertDialog(
//               icon: Icon(Icons.cancel_outlined,
//                   color: const Color.fromRGBO(253, 5, 5, 1), size: 48),
//               content: Text("Please try again."),
//               actions: [
//                 TextButton(
//                   onPressed: () => Navigator.pop(context),
//                   child: Text("OK"),
//                 ),
//               ],
//             ),
//           );
//           print("Failed to send OTP. Please try again.");
//         });
//       }
//     } catch (e) {
//       setState(() {
//         showDialog(
//           context: context,
//           builder: (context) => AlertDialog(
//             icon: Icon(Icons.cancel_outlined,
//                 color: const Color.fromRGBO(253, 5, 5, 1), size: 48),
//             content: Text("Please try again."),
//             actions: [
//               TextButton(
//                 onPressed: () => Navigator.pop(context),
//                 child: Text("OK"),
//               ),
//             ],
//           ),
//         );
//       });
//     } finally {
//       setState(() {
//         _isSendingOtp = false;
//       });
//     }
//   }

Future<void> resetpassword() async{
  final email = _emailController.text.trim();
  final password = _passwordController.text.trim();
  if(email.isEmpty && password.isEmpty){

    return;
  }

  try{
    final uri = Uri.parse("$baseUrl/resetpassword").replace( queryParameters: {
      "email":email,
      "password":password
    });
    final response = await http.post(uri);
    print(response.statusCode);
    if(response.statusCode == 200){
      showSuccessDialog(context,"Your password has been reset successfully");
    }
    if(response.statusCode== 404){
      showDialog(
          context: context,
          builder: (context) => AlertDialog(
            icon: Icon(Icons.cancel_outlined,
                color: const Color.fromRGBO(253, 5, 5, 1), size: 48),
            content: Text("User not found"),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(context),
                child: Text("OK"),
              ),
            ],
          ),
        );
    }
  }
  catch(e){
    print("Error message:$e");
  }
}

  void _setupFocusListeners() {
    _emailFocusNode.addListener(() {
      _updateFocusState(_emailFocusNode);
      _handleFocusChange(_emailFocusNode, _emailController,
          (visible) => setState(() => _isemailHintVisible = visible));
    });

    // _otpFocusNode.addListener(() {
    //   _updateFocusState(_otpFocusNode);
    //   _handleFocusChange(_otpFocusNode, _otpController,
    //       (visible) => setState(() => _isOtpHintVisible = visible));
    // });

    _passwordFocusNode.addListener(() {
      _updateFocusState(_passwordFocusNode);
    });

    _confirmPasswordFocusNode.addListener(() {
      _updateFocusState(_confirmPasswordFocusNode);
    });
  }

  void _updateFocusState(FocusNode focusNode) {
    setState(() {
      _isAnyFieldFocused = focusNode.hasFocus;
    });

    Future.delayed(Duration(milliseconds: 300), () {
      if (_scrollController.hasClients && focusNode.hasFocus) {
        _scrollController.animateTo(
          _scrollController.offset + 100, // push upward
          duration: Duration(milliseconds: 400),
          curve: Curves.easeOut,
        );
      }
    });
  }

  void _handleFocusChange(FocusNode focusNode, TextEditingController controller,
      void Function(bool visible) updateHintVisibility) {
    if (focusNode.hasFocus) {
      updateHintVisibility(false);
      _startHintTimer(controller, updateHintVisibility);
    } else if (controller.text.isEmpty) {
      updateHintVisibility(true);
      _cancelHintTimer();
    }
  }

  void _startHintTimer(TextEditingController controller,
      void Function(bool visible) updateHintVisibility) {
    _cancelHintTimer();
    if (controller.text.isEmpty) {
      _emailHintTimer = Timer(Duration(seconds: 2), () {
        updateHintVisibility(true);
      });
    }
  }

  void _cancelHintTimer() {
    _emailHintTimer?.cancel();
  }

  void _submit() {
    if (_formKey.currentState!.validate()) {
      resetpassword();
    }
  }

  @override
  void dispose() {
    _emailFocusNode.dispose();
    // _otpFocusNode.dispose();
    _passwordFocusNode.dispose();
    _confirmPasswordFocusNode.dispose();

    _cancelHintTimer();
    _scrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final screenHeight = MediaQuery.of(context).size.height;

    return Scaffold(
      resizeToAvoidBottomInset: true,
      appBar: AppBar(
        title: Text(
          "Forgot Password",
          style: TextStyle(
            color: Color(0xFF000000),
            fontWeight: FontWeight.w600,
            fontFamily: 'Poppins',
            fontSize: 24,
          ),
        ),
        backgroundColor: Colors.white,
        leading: IconButton(
          icon: Icon(Icons.arrow_back_ios_new_rounded, color: Colors.black),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: Container(
        color: Colors.white,
        child: SingleChildScrollView(
          controller: _scrollController,
          child: ConstrainedBox(
            constraints: BoxConstraints(minHeight: screenHeight),
            child: Padding(
              padding: const EdgeInsets.all(30.0),
              child: Form(
                key: _formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    CircleAvatar(
                      radius: 75,
                      backgroundImage: AssetImage('assets/profile_pic.png'),
                    ),
                    SizedBox(height: 20),
                    emailtextbox(),
                    // SizedBox(height: 20),
                    // otpverifytextbox(),
                    SizedBox(height: 20),
                    if(_isverify)passwordTextBox(),
                    SizedBox(height: 20),
                    if(_isverify)confirmPasswordTextBox(),
                    SizedBox(height: 30),
                    if(_isverify)buttonvalided(),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget emailtextbox() {
    return TextFormField(
      controller: _emailController,
      focusNode: _emailFocusNode,
      readOnly: _isOtp,
      textInputAction: TextInputAction.next,
      onFieldSubmitted: (_) =>
          FocusScope.of(context).requestFocus(_passwordFocusNode),
      decoration: InputDecoration(
        labelText: "Email Id",
        hintText: _isemailHintVisible ? "Email Id" : null,
        suffixIcon: TextButton(
          onPressed: () {
            forgotPassword();
          },
          child: Text("Verify email"),
      //     child: Text(_isSendingOtp
      //                 ? "Sending..."
      //                 : _isOtpSent
      //                     ? "Resend OTP"
      //                     : "Send OTP", style: TextStyle(color: Colors.blue)),
       ),
      ),
      
      keyboardType: TextInputType.emailAddress,
      validator: (value) {
        if (value == null || value.isEmpty) return "Email cannot be empty";
        if (!RegExp(r"^[\w-.]+@([\w-]+\.)+[\w-]{2,4}$").hasMatch(value)) {
          return "Enter a valid email";
        }
        return null;
      },
    );
  }

  // Widget otpverifytextbox() {
  //   return TextFormField(
  //     controller: _otpController,
  //     focusNode: _otpFocusNode,
  //     obscureText: true,
  //     readOnly: _isOtp,
  //     textInputAction: TextInputAction.next,
  //     onFieldSubmitted: (_) =>
  //         FocusScope.of(context).requestFocus(_passwordFocusNode),
  //     decoration: InputDecoration(
  //       labelText: "Verify OTP",
  //       hintText: _isOtpHintVisible ? "Verify OTP" : null,
  //       suffixIcon: TextButton(
  //         onPressed: () {
  //           otpverify();
  //         },
  //         child: Text("Verify OTP", style: TextStyle(color: Colors.blue)),
  //       ),
  //     ),
  //     validator: (value) =>
  //         value == null || value.isEmpty ? "Enter your OTP" : null,
  //   );
  // }

  /// 🔹 Password field
  Widget passwordTextBox() {
    return TextFormField(
      controller: _passwordController,
      focusNode: _passwordFocusNode,
      obscureText: true,
      textInputAction: TextInputAction.next,
      onFieldSubmitted: (_) =>
          FocusScope.of(context).requestFocus(_confirmPasswordFocusNode),
      decoration: InputDecoration(labelText: "New Password"),
      validator: (value) {
        if (value == null || value.isEmpty) return "Password cannot be empty";
        if (value.length < 6) return "Password must be at least 6 chars";
        return null;
      },
    );
  }

  /// 🔹 Confirm Password field
  Widget confirmPasswordTextBox() {
    return TextFormField(
      controller: _confirmPasswordController,
      focusNode: _confirmPasswordFocusNode,
      obscureText: true,
      decoration: InputDecoration(labelText: "Confirm Password"),
      validator: (value) {
        if (value == null || value.isEmpty) {
          return "Confirm your password";
        }
        if (value != _passwordController.text) {
          return "Passwords do not match";
        }
        return null;
      },
    );
  }

  Widget buttonvalided() {
    return ElevatedButton(
      onPressed: _submit,
      style: ElevatedButton.styleFrom(
        backgroundColor: Color(0xFF4680FE),
        padding: EdgeInsets.symmetric(vertical: 13),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
      ),
      child: Text(
        "Reset Password",
        style: TextStyle(
          fontSize: 22,
          color: Colors.white,
          fontWeight: FontWeight.w500,
          fontFamily: 'Poppins',
        ),
      ),
    );
  }

  void showSuccessDialog(BuildContext context,meg) {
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
                color: Colors.black,
              ),
            ),
            Dialog(
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(30),
              ),
              child: Padding(
                padding: const EdgeInsets.all(30.0),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Image.asset('assets/Icon_1.png', height: 202, width: 205),
                    SizedBox(height: 20),
                    Text(
                      meg,
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.w600,
                        fontFamily: 'Poppins',
                        color: Colors.black,
                      ),
                    ),
                    SizedBox(height: 20),
                    ElevatedButton(
                      onPressed: () => {
                        Navigator.pop(context),
                        Navigator.pop(context)
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.white,
                        elevation: 3,
                      ),
                      child: Text(
                        "OK",
                        style: TextStyle(
                          color: Color(0xFF4680FE),
                          fontFamily: 'Poppins',
                          fontWeight: FontWeight.w600,
                          fontSize: 20,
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
