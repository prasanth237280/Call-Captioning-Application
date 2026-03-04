import 'package:flutter/material.dart';
import '../widgets/nagish_header.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import 'login_page.dart';

class SignupPage extends StatefulWidget {
  @override
  _SignupPageState createState() => _SignupPageState();
}

class _SignupPageState extends State<SignupPage> {
  final TextEditingController nameController = TextEditingController();
  final TextEditingController phoneController = TextEditingController();
  final TextEditingController emailController = TextEditingController();
  final TextEditingController otpController = TextEditingController();
  final TextEditingController passwordController = TextEditingController();
  final TextEditingController confirmPasswordController = TextEditingController();

  final ValueNotifier<Color> nameFieldColor = ValueNotifier<Color>(Colors.white);
  final ValueNotifier<Color> phoneFieldColor = ValueNotifier<Color>(Colors.white);
  final ValueNotifier<Color> emailFieldColor = ValueNotifier<Color>(Colors.white);
  final ValueNotifier<Color> otpFieldColor = ValueNotifier<Color>(Colors.white);
  final ValueNotifier<Color> passwordFieldColor = ValueNotifier<Color>(Colors.white);
  final ValueNotifier<Color> confirmPasswordFieldColor = ValueNotifier<Color>(Colors.white);

  bool _passwordVisible = false;
  bool _confirmPasswordVisible = false;

  void registerUser(BuildContext context) {
    // TODO: Implement registration logic
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('Registration logic not implemented.')),
    );
  }

  @override
  Widget build(BuildContext context) {
    final mediaQuery = MediaQuery.of(context);
    final isPortrait = mediaQuery.orientation == Orientation.portrait;
    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: LayoutBuilder(
          builder: (context, constraints) {
            return SingleChildScrollView(
              padding: EdgeInsets.only(
                left: 16,
                right: 16,
                top: 8,
                bottom: mediaQuery.viewInsets.bottom + 16,
              ),
              child: ConstrainedBox(
                constraints: BoxConstraints(
                  minHeight: constraints.maxHeight - mediaQuery.padding.top - mediaQuery.padding.bottom,
                ),
                child: IntrinsicHeight(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.start,
                          children: [
                            IconButton(
                              icon: const Icon(Icons.arrow_back),
                              onPressed: () => Navigator.pop(context),
                            ),
                            Expanded(child: Container()),
                          ],
                        ),
                        NagishHeader(context: context, showProfileIcon: false),
                        SizedBox(height: 12),
                        Text(
                          'Sign up to get started',
                          style: TextStyle(
                            fontSize: 18,
                            color: Colors.red[400],
                            fontWeight: FontWeight.w600,
                          ),
                          textAlign: TextAlign.center,
                        ),
                        SizedBox(height: 20),
                        ValueListenableBuilder<Color>(
                          valueListenable: nameFieldColor,
                          builder: (context, color, child) {
                            return TextField(
                              controller: nameController,
                              onChanged: (val) {
                                final trimmed = val.trim();
                                final valid = RegExp(r'^[a-zA-Z0-9_]{3,12}$').hasMatch(trimmed);
                                nameFieldColor.value = valid ? Colors.green.shade200 : Colors.red.shade200;
                              },
                              decoration: InputDecoration(
                                prefixIcon: const Icon(Icons.person_outline),
                                labelText: 'Full Name',
                                border: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(8),
                                  borderSide: BorderSide(color: color, width: 2),
                                ),
                                fillColor: color,
                                filled: true,
                              ),
                            );
                          },
                        ),
                        SizedBox(height: 12),
                        ValueListenableBuilder<Color>(
                          valueListenable: phoneFieldColor,
                          builder: (context, color, child) {
                            return TextField(
                              controller: phoneController,
                              onChanged: (val) {
                                final trimmed = val.trim();
                                final phoneValid = RegExp(r'^(\+91|0)?[6-9][0-9]{9}	1').hasMatch(trimmed);
                                phoneFieldColor.value = phoneValid ? Colors.green.shade200 : Colors.red.shade200;
                              },
                              decoration: InputDecoration(
                                prefixIcon: const Icon(Icons.phone_outlined),
                                labelText: 'Phone Number',
                                border: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(8),
                                  borderSide: BorderSide(color: color, width: 2),
                                ),
                                fillColor: color,
                                filled: true,
                              ),
                            );
                          },
                        ),
                        SizedBox(height: 12),
                        Row(
                          children: [
                            Expanded(
                              child: ValueListenableBuilder<Color>(
                                valueListenable: emailFieldColor,
                                builder: (context, color, child) {
                                  return TextField(
                                    controller: emailController,
                                    onChanged: (val) {
                                      final trimmed = val.trim();
                                      final emailValid = RegExp(r'^[\w\.-]+@[\w\.-]+\.[a-zA-Z]{2,}	1').hasMatch(trimmed);
                                      emailFieldColor.value = emailValid ? Colors.green.shade200 : Colors.red.shade200;
                                    },
                                    decoration: InputDecoration(
                                      prefixIcon: const Icon(Icons.email_outlined),
                                      labelText: 'Email',
                                      border: OutlineInputBorder(
                                        borderRadius: BorderRadius.circular(8),
                                        borderSide: BorderSide(color: color, width: 2),
                                      ),
                                      fillColor: color,
                                      filled: true,
                                    ),
                                  );
                                },
                              ),
                            ),
                            const SizedBox(width: 8),
                            TextButton(
                              onPressed: () async {
                                final email = emailController.text.trim();
                                if (email.isEmpty) {
                                  emailFieldColor.value = Colors.red.shade200;
                                  ScaffoldMessenger.of(context).showSnackBar(
                                    const SnackBar(content: Text('Please enter your email first.')),
                                  );
                                  return;
                                }
                                final url = Uri.parse('http://10.246.115.249:8000/send-otp');
                                try {
                                  final response = await http.post(
                                    url,
                                    headers: {'Content-Type': 'application/json'},
                                    body: jsonEncode({'email': email}),
                                  );
                                  final data = jsonDecode(response.body);
                                  ScaffoldMessenger.of(context).showSnackBar(
                                    SnackBar(content: Text(data['msg'] ?? 'No response')),
                                  );
                                } catch (e) {
                                  ScaffoldMessenger.of(context).showSnackBar(
                                    SnackBar(content: Text('Failed to send OTP: $e')),
                                  );
                                }
                              },
                              child: const Text('Send OTP'),
                            ),
                          ],
                        ),
                        SizedBox(height: 12),
                        Row(
                          children: [
                            Expanded(
                              child: ValueListenableBuilder<Color>(
                                valueListenable: otpFieldColor,
                                builder: (context, color, child) {
                                  return TextField(
                                    controller: otpController,
                                    decoration: InputDecoration(
                                      prefixIcon: const Icon(Icons.verified_outlined),
                                      labelText: 'Enter OTP',
                                      border: OutlineInputBorder(
                                        borderRadius: BorderRadius.circular(8),
                                        borderSide: BorderSide(color: color, width: 2),
                                      ),
                                      fillColor: color,
                                      filled: true,
                                    ),
                                  );
                                },
                              ),
                            ),
                            const SizedBox(width: 8),
                            TextButton(
                              onPressed: () async {
                                final email = emailController.text.trim();
                                final otp = otpController.text.trim();
                                if (email.isEmpty || otp.isEmpty) {
                                  ScaffoldMessenger.of(context).showSnackBar(
                                    const SnackBar(content: Text('Please enter both email and OTP.')),
                                  );
                                  return;
                                }
                                final url = Uri.parse('http://10.246.115.249:8000/verify-otp');
                                try {
                                  final response = await http.post(
                                    url,
                                    headers: {'Content-Type': 'application/json'},
                                    body: jsonEncode({'email': email, 'otp': otp}),
                                  );
                                  if (response.statusCode == 200) {
                                    otpFieldColor.value = Colors.green.shade200;
                                  } else {
                                    otpFieldColor.value = Colors.red.shade200;
                                  }
                                  final data = jsonDecode(response.body);
                                  ScaffoldMessenger.of(context).showSnackBar(
                                    SnackBar(content: Text(data['msg'] ?? response.body)),
                                  );
                                } catch (e) {
                                  otpFieldColor.value = Colors.red.shade200;
                                  ScaffoldMessenger.of(context).showSnackBar(
                                    SnackBar(content: Text('Failed to verify OTP: $e')),
                                  );
                                }
                              },
                              child: const Text('Verify'),
                            ),
                          ],
                        ),
                        SizedBox(height: 12),
                        ValueListenableBuilder<Color>(
                          valueListenable: passwordFieldColor,
                          builder: (context, color, child) {
                            return TextField(
                              controller: passwordController,
                              obscureText: !_passwordVisible,
                              onChanged: (val) {
                                final valid = val.trim().length >= 8 && val.trim().length <= 12;
                                passwordFieldColor.value = valid ? Colors.green.shade200 : Colors.red.shade200;
                                if (confirmPasswordController.text.isNotEmpty) {
                                  confirmPasswordFieldColor.value =
                                    (confirmPasswordController.text == val.trim()) ? Colors.green.shade200 : Colors.red.shade200;
                                }
                              },
                              decoration: InputDecoration(
                                prefixIcon: const Icon(Icons.lock_outline),
                                labelText: 'Set Password',
                                border: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(8),
                                  borderSide: BorderSide(color: color, width: 2),
                                ),
                                suffixIcon: IconButton(
                                  icon: Icon(_passwordVisible ? Icons.visibility : Icons.visibility_off),
                                  onPressed: () {
                                    setState(() {
                                      _passwordVisible = !_passwordVisible;
                                    });
                                  },
                                ),
                                fillColor: color,
                                filled: true,
                              ),
                            );
                          },
                        ),
                        SizedBox(height: 12),
                        ValueListenableBuilder<Color>(
                          valueListenable: confirmPasswordFieldColor,
                          builder: (context, color, child) {
                            return TextField(
                              controller: confirmPasswordController,
                              obscureText: !_confirmPasswordVisible,
                              onChanged: (val) {
                                final valid = val.trim().isNotEmpty && val.trim() == passwordController.text.trim();
                                confirmPasswordFieldColor.value = valid ? Colors.green.shade200 : Colors.red.shade200;
                              },
                              decoration: InputDecoration(
                                prefixIcon: const Icon(Icons.lock_outline),
                                labelText: 'Confirm Password',
                                border: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(8),
                                  borderSide: BorderSide(color: color, width: 2),
                                ),
                                suffixIcon: IconButton(
                                  icon: Icon(_confirmPasswordVisible ? Icons.visibility : Icons.visibility_off),
                                  onPressed: () {
                                    setState(() {
                                      _confirmPasswordVisible = !_confirmPasswordVisible;
                                    });
                                  },
                                ),
                                fillColor: color,
                                filled: true,
                              ),
                            );
                          },
                        ),
                        SizedBox(height: 20),
                        SizedBox(
                          width: double.infinity,
                          child: ElevatedButton(
                            onPressed: () {
                              registerUser(context);
                            },
                            style: ElevatedButton.styleFrom(
                              backgroundColor: Colors.grey[900],
                              padding: const EdgeInsets.symmetric(vertical: 14),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(32),
                              ),
                            ),
                            child: const Text(
                              'Sign Up',
                              style: TextStyle(fontSize: 18),
                            ),
                          ),
                        ),
                        SizedBox(height: 12),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            const Text('Already have an account? '),
                            GestureDetector(
                              onTap: () {
                                Navigator.pop(context);
                              },
                              child: const Text(
                                'Login',
                                style: TextStyle(
                                  color: Colors.blue,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ),
                          ],
                        ),
                        SizedBox(height: 16),
                        Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 8.0),
                          child: Text(
                            'This is a secure communication system. Unauthorized access is prohibited.',
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              fontSize: 12,
                              color: Colors.grey[600],
                            ),
                          ),
                        ),
                        SizedBox(height: 8),
                      ],
                    ),
                  ),
                ),
              );
            },
          ),
        ),
      );
  }
}
