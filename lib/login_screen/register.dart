// ignore_for_file: use_key_in_widget_constructors, library_private_types_in_public_api, deprecated_member_use, curly_braces_in_flow_control_structures, use_build_context_synchronously

import 'dart:async';
import 'dart:ui';
import 'package:ezoo/login_screen/login_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:firebase_auth/firebase_auth.dart';

class Register extends StatefulWidget {
  @override
  _Register createState() => _Register();
}

class _Register extends State<Register> with TickerProviderStateMixin {
  late AnimationController controller1;
  late AnimationController controller2;
  late Animation<double> animation1;
  late Animation<double> animation2;
  late Animation<double> animation3;
  late Animation<double> animation4;

  late TextEditingController _usernameController;
  late TextEditingController _emailController;
  late TextEditingController _passwordController;

  bool _isLoading = false; 

  @override
  void initState() {
    super.initState();

    _usernameController = TextEditingController();
    _emailController = TextEditingController();
    _passwordController = TextEditingController();

    controller1 = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 2),
    );
    animation1 = Tween<double>(begin: .1, end: .15).animate(
      CurvedAnimation(parent: controller1, curve: Curves.easeInOut),
    )
      ..addListener(() => setState(() {}))
      ..addStatusListener((status) {
        if (status == AnimationStatus.completed) controller1.reverse();
        else if (status == AnimationStatus.dismissed) controller1.forward();
      });

    animation2 = Tween<double>(begin: .02, end: .04).animate(
      CurvedAnimation(parent: controller1, curve: Curves.easeInOut),
    )..addListener(() => setState(() {}));

    controller2 = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 2),
    );
    animation3 = Tween<double>(begin: .41, end: .38).animate(
      CurvedAnimation(parent: controller2, curve: Curves.easeInOut),
    )
      ..addListener(() => setState(() {}))
      ..addStatusListener((status) {
        if (status == AnimationStatus.completed) controller2.reverse();
        else if (status == AnimationStatus.dismissed) controller2.forward();
      });

    animation4 = Tween<double>(begin: 170, end: 190).animate(
      CurvedAnimation(parent: controller2, curve: Curves.easeInOut),
    )..addListener(() => setState(() {}));

    Timer(const Duration(milliseconds: 2500), () => controller1.forward());
    controller2.forward();
  }

  @override
  void dispose() {
    _usernameController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    controller1.dispose();
    controller2.dispose();
    super.dispose();
  }

  Future<void> _registerUser() async {
    if (_isLoading) return;

    setState(() => _isLoading = true);

    HapticFeedback.lightImpact();

    final email = _emailController.text.trim();
    final password = _passwordController.text.trim();
    final username = _usernameController.text.trim();

    if (email.isEmpty || password.isEmpty || username.isEmpty) {
      Fluttertoast.showToast(
        msg: 'الرجاء ملء جميع الحقول',
        backgroundColor: Colors.red,
        textColor: Colors.white,
      );
      setState(() => _isLoading = false);
      return;
    }

    if (password.length < 6) {
      Fluttertoast.showToast(
        msg: 'يجب أن تكون كلمة المرور 6 أحرف على الأقل',
        backgroundColor: Colors.orange,
        textColor: Colors.white,
      );
      setState(() => _isLoading = false);
      return;
    }

    try {
      final userCredential = await FirebaseAuth.instance.createUserWithEmailAndPassword(
        email: email,
        password: password,
      );

      final user = userCredential.user!;
      await user.updateDisplayName(username);

      Fluttertoast.showToast(
        msg: 'تم التسجيل بنجاح!',
        backgroundColor: Colors.green,
        textColor: Colors.white,
      );

      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (_) => LoginScreen()),
      );
    } catch (e) {
      String message = 'حدث خطأ أثناء التسجيل';
      if (e is FirebaseAuthException) {
        switch (e.code) {
          case 'email-already-in-use':
            message = 'البريد الإلكتروني مستخدم بالفعل';
            break;
          case 'invalid-email':
            message = 'بريد إلكتروني غير صالح';
            break;
          case 'weak-password':
            message = 'كلمة مرور ضعيفة (6 أحرف على الأقل)';
            break;
          default:
            message = 'خطأ غير معروف';
        }
      }
      Fluttertoast.showToast(
        msg: message,
        backgroundColor: Colors.red,
        textColor: Colors.white,
      );
    } finally {
      setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    Size size = MediaQuery.of(context).size;
    return Scaffold(
      backgroundColor: Color(0xFF1A73E8),
      body: ScrollConfiguration(
        behavior: MyBehavior(),
        child: SingleChildScrollView(
          child: SizedBox(
            height: size.height,
            child: Stack(
              children: [
                Positioned(
                  top: size.height * (animation2.value + .58),
                  left: size.width * .21,
                  child: CustomPaint(painter: MyPainter(50)),
                ),
                Positioned(
                  top: size.height * .98,
                  left: size.width * .1,
                  child: CustomPaint(painter: MyPainter(animation4.value - 30)),
                ),
                Positioned(
                  top: size.height * .5,
                  left: size.width * (animation2.value + .8),
                  child: CustomPaint(painter: MyPainter(30)),
                ),
                Positioned(
                  top: size.height * animation3.value,
                  left: size.width * (animation1.value + .1),
                  child: CustomPaint(painter: MyPainter(60)),
                ),
                Positioned(
                  top: size.height * .1,
                  left: size.width * .8,
                  child: CustomPaint(painter: MyPainter(animation4.value)),
                ),
                Column(
                  children: [
                    Expanded(
                      flex: 5,
                      child: Padding(
                        padding: EdgeInsets.only(top: size.height * .1),
                        child: Text(
                          'SignUp',
                          style: GoogleFonts.poppins(
                            color: Colors.white.withOpacity(.7),
                            fontSize: 30,
                            fontWeight: FontWeight.bold,
                            letterSpacing: 1,
                            wordSpacing: 4,
                          ),
                        ),
                      ),
                    ),
                    Expanded(
                      flex: 7,
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                        children: [
                          component1(Icons.account_circle_outlined, 'Enter your user name', false, false, _usernameController),
                          component1(Icons.email_outlined, 'Enter your email', false, true, _emailController),
                          component1(Icons.lock_outline, 'Enter your password', true, false, _passwordController),

                         
                          Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              component2(
                                _isLoading ? null : 'Sign Up',
                                2.5,
                                _registerUser,
                                isLoading: _isLoading,
                              ),
                              SizedBox(width: size.width / 20),
                        
                            ],
                          ),
                        ],
                      ),
                    ),
                    Expanded(
                      flex: 6,
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.end,
                        children: [
                          component2(
                            'You have an account? Login',
                            2,
                            () {
                              HapticFeedback.lightImpact();
                              Navigator.pushReplacement(
                                context,
                                MaterialPageRoute(builder: (_) => LoginScreen()),
                              );
                            },
                          ),
                          SizedBox(height: size.height * .05),
                        ],
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }


  Widget component1(
      IconData icon, String hintText, bool isPassword, bool isEmail, TextEditingController controller) {
    Size size = MediaQuery.of(context).size;
    return ClipRRect(
      borderRadius: BorderRadius.circular(15),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaY: 15, sigmaX: 15),
        child: Container(
          height: size.width / 8,
          width: size.width / 1.2,
          alignment: Alignment.center,
          padding: EdgeInsets.only(right: size.width / 30),
          decoration: BoxDecoration(
            color: Colors.white.withOpacity(.05),
            borderRadius: BorderRadius.circular(15),
          ),
          child: TextField(
            controller: controller,
            style: GoogleFonts.poppins(color: Colors.white.withOpacity(.8)),
            cursorColor: Colors.white,
            obscureText: isPassword,
            keyboardType: isEmail ? TextInputType.emailAddress : TextInputType.text,
            decoration: InputDecoration(
              prefixIcon: Icon(icon, color: Colors.white.withOpacity(.7)),
              border: InputBorder.none,
              hintText: hintText,
              hintStyle: GoogleFonts.poppins(fontSize: 14, color: Colors.white.withOpacity(.5)),
            ),
          ),
        ),
      ),
    );
  }

  // ✅ component2 معدّل ليدعم التحميل
  Widget component2(String? text, double width, VoidCallback onPressed, {bool isLoading = false}) {
    Size size = MediaQuery.of(context).size;
    return ClipRRect(
      borderRadius: BorderRadius.circular(15),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaY: 15, sigmaX: 15),
        child: InkWell(
          onTap: isLoading ? null : onPressed,
          highlightColor: Colors.transparent,
          splashColor: Colors.transparent,
          child: Container(
            height: size.width / 8,
            width: size.width / width,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(isLoading ? 0.12 : 0.05),
              borderRadius: BorderRadius.circular(15),
            ),
            child: isLoading
                ? SizedBox(
                    width: 20,
                    height: 20,
                    child: CircularProgressIndicator(
                      valueColor: AlwaysStoppedAnimation<Color>(Colors.white.withOpacity(0.85)),
                      strokeWidth: 2.2,
                    ),
                  )
                : Text(
                    text ?? '',
                    style: GoogleFonts.poppins(
                      color: Colors.white.withOpacity(.8),
                      fontWeight: FontWeight.w500,
                    ),
                  ),
          ),
        ),
      ),
    );
  }
}

class MyPainter extends CustomPainter {
  final double radius;
  MyPainter(this.radius);
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..shader = LinearGradient(
              colors: [Color.fromARGB(255, 54, 54, 195), Color.fromARGB(255, 65, 143, 207).withOpacity(0.50)],
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
      ).createShader(Rect.fromCircle(center: Offset(0, 0), radius: radius));
    canvas.drawCircle(Offset.zero, radius, paint);
  }
  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => true;
}

class MyBehavior extends ScrollBehavior {
  @override
  Widget buildOverscrollIndicator(BuildContext context, Widget child, ScrollableDetails details) {
    return child;
  }
}