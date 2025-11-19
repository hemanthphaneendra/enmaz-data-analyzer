import 'package:data_analyzer/screens/home_screen.dart';
import 'package:data_analyzer/widgets/labeled_text_input.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../theme/app_color.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final LoginController _loginController = Get.put(LoginController());

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColor.backgroundColor,
      body: SafeArea(
        child: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Title and Back button
              Padding(
                padding: const EdgeInsets.only(top: 20, right: 20, left: 20),
                child: Row(
                  children: [
                    OutlinedButton(
                      onPressed: () {
                        Navigator.pop(context);
                      },
                      style: ButtonStyle(
                        backgroundColor: WidgetStateColor.resolveWith(
                          (states) => AppColor.buttonColor,
                        ),
                        foregroundColor: WidgetStateColor.resolveWith(
                          (states) => Colors.white,
                        ),
                        padding: WidgetStateProperty.all<EdgeInsets>(
                          const EdgeInsets.symmetric(
                            horizontal: 20,
                            vertical: 10,
                          ),
                        ),
                        shape: WidgetStateProperty.all<RoundedRectangleBorder>(
                          RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(5),
                          ),
                        ),
                        side: WidgetStateProperty.all<BorderSide>(
                          const BorderSide(color: AppColor.buttonColor),
                        ),
                      ),
                      child: const Text('Back', style: TextStyle(fontSize: 17)),
                    ),
                    const Spacer(),
                    const Text(
                      'Login',
                      style: TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.w600,
                        color: AppColor.primaryColor,
                      ),
                    ),
                    const Spacer(),
                    const SizedBox(),
                  ],
                ),
              ),
              const SizedBox(height: 20),
              const Divider(),
              const SizedBox(height: 50),
              const Align(
                alignment: Alignment.center,
                child: Text(
                  'Welcome back!!',
                  style: TextStyle(
                    fontSize: 20,
                    color: AppColor.secondaryTextColor,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
              const SizedBox(height: 2),
              const Align(
                alignment: Alignment.center,
                child: Text(
                  ' Please login to your account.',
                  style: TextStyle(
                    fontSize: 18,
                    color: AppColor.secondaryTextColor,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
              const SizedBox(height: 70),
              // Email TextField
              const Padding(
                padding: EdgeInsets.only(left: 35),
                child: Text(
                  'Email Id',
                  style: TextStyle(
                    fontSize: 16,
                    color: AppColor.secondaryTextColor,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
              const SizedBox(height: 10),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 35),
                child: LabeledTextInput(
                  label: 'Email',
                  controller: _loginController.emailController,
                  hintText: 'Enter your email id',
                  keyboardType: TextInputType.emailAddress,
                ),
              ),
              const SizedBox(height: 20),
              // Password TextField
              const Padding(
                padding: EdgeInsets.only(left: 35),
                child: Text(
                  'Password',
                  style: TextStyle(
                    fontSize: 16,
                    color: AppColor.secondaryTextColor,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
              const SizedBox(height: 10),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 35),
                child: LabeledTextInput(
                  label: 'Password',
                  controller: _loginController.passwordController,
                  hintText: 'Enter your password',
                  keyboardType: TextInputType.visiblePassword,
                  obscureText: true,
                ),
              ),
              const SizedBox(height: 30),
              // Login Button
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 35),
                alignment: Alignment.centerRight,
                child: OutlinedButton(
                  onPressed: () {
                    Get.off(() => const HomeScreen());
                  },
                  style: ButtonStyle(
                    backgroundColor: WidgetStateColor.resolveWith(
                      (states) => AppColor.buttonColor,
                    ),
                    foregroundColor: WidgetStateColor.resolveWith(
                      (states) => Colors.white,
                    ),
                    padding: WidgetStateProperty.all<EdgeInsets>(
                      const EdgeInsets.symmetric(horizontal: 25, vertical: 10),
                    ),
                    shape: WidgetStateProperty.all<RoundedRectangleBorder>(
                      RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(5),
                      ),
                    ),
                    side: WidgetStateProperty.all<BorderSide>(
                      const BorderSide(color: AppColor.buttonColor),
                    ),
                  ),
                  child: const Text('Login', style: TextStyle(fontSize: 17)),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class LoginController extends GetxController {
  final TextEditingController emailController = TextEditingController(text: "");
  final TextEditingController passwordController = TextEditingController(
    text: "",
  );
}
