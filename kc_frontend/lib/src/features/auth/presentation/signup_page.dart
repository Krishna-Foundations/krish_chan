import 'package:flutter/material.dart';
import 'package:krish_chan/src/core/widgets/app_textfield.dart';
import 'package:krish_chan/src/core/services/api_service.dart';

class SignupPage extends StatefulWidget {
  const SignupPage({super.key});

  @override
  State<SignupPage> createState() => _SignupPageState();
}

class _SignupPageState extends State<SignupPage> {
  bool isLoading = false;
  final firstNameCtrl = TextEditingController();
  final lastNameCtrl = TextEditingController();
  final emailCtrl = TextEditingController();
  final phoneCtrl = TextEditingController();
  final passwordCtrl = TextEditingController();
  final dateCtrl = TextEditingController();

  String countryCode = "+91";

  @override
  void dispose() {
    firstNameCtrl.dispose();
    lastNameCtrl.dispose();
    emailCtrl.dispose();
    phoneCtrl.dispose();
    passwordCtrl.dispose();
    dateCtrl.dispose();
    super.dispose();
  }

  Future<void> pickDate() async {
    DateTime? picked = await showDatePicker(
      context: context,
      initialDate: DateTime(2000),
      firstDate: DateTime(1960),
      lastDate: DateTime.now(),
    );

    if (picked != null) {
      dateCtrl.text =
          "${picked.day.toString().padLeft(2, '0')}/${picked.month.toString().padLeft(2, '0')}/${picked.year}";
      setState(() {});
    }
  }

  Future<void> _handleRegister() async {
    if (!_validateInputs()) {
      return;
    }

    setState(() => isLoading = true);

    try {
      final response = await ApiService.register(
        firstName: firstNameCtrl.text.trim(),
        lastName: lastNameCtrl.text.trim(),
        email: emailCtrl.text.trim(),
        phone: '$countryCode${phoneCtrl.text.trim()}',
        password: passwordCtrl.text,
        dateOfBirth: dateCtrl.text,
      );

      if (!mounted) return;

      if (response['success'] == true) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Registration successful!'),
            backgroundColor: Colors.green,
          ),
        );

        // Navigate to home
        Navigator.pushNamedAndRemoveUntil(context, "/home", (route) => false);
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(response['message'] ?? 'Registration failed'),
            backgroundColor: Colors.red,
          ),
        );
      }
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error: $e'), backgroundColor: Colors.red),
      );
    } finally {
      if (mounted) {
        setState(() => isLoading = false);
      }
    }
  }

  bool _validateInputs() {
    if (firstNameCtrl.text.isEmpty) {
      _showError('Please enter your first name');
      return false;
    }
    if (lastNameCtrl.text.isEmpty) {
      _showError('Please enter your last name');
      return false;
    }
    if (emailCtrl.text.isEmpty) {
      _showError('Please enter your email');
      return false;
    }
    if (!RegExp(r'^[^@]+@[^@]+\.[^@]+').hasMatch(emailCtrl.text)) {
      _showError('Please enter a valid email');
      return false;
    }
    if (dateCtrl.text.isEmpty) {
      _showError('Please select your date of birth');
      return false;
    }
    if (phoneCtrl.text.isEmpty) {
      _showError('Please enter your phone number');
      return false;
    }
    if (passwordCtrl.text.isEmpty) {
      _showError('Please enter a password');
      return false;
    }
    if (passwordCtrl.text.length < 6) {
      _showError('Password must be at least 6 characters');
      return false;
    }
    return true;
  }

  void _showError(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message), backgroundColor: Colors.orange),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF7F9FC),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24.0),
          child: SingleChildScrollView(
            child: ConstrainedBox(
              constraints: BoxConstraints(
                minHeight:
                    MediaQuery.of(context).size.height -
                    MediaQuery.of(context).padding.vertical,
              ),
              child: IntrinsicHeight(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const SizedBox(height: 40),

                    // Title
                    const Text(
                      "Register",
                      style: TextStyle(
                        fontSize: 28,
                        fontWeight: FontWeight.w700,
                        color: Color(0xFF222222),
                      ),
                    ),

                    const SizedBox(height: 30),

                    // First Name
                    AppTextField(
                      hintText: "Lois",
                      controller: firstNameCtrl,
                      fillColor: Colors.white,
                    ),

                    const SizedBox(height: 16),

                    // Last Name
                    AppTextField(
                      hintText: "Becket",
                      controller: lastNameCtrl,
                      fillColor: Colors.white,
                    ),

                    const SizedBox(height: 16),

                    // Email
                    AppTextField(
                      hintText: "Loisbecket@gmail.com",
                      controller: emailCtrl,
                      keyboardType: TextInputType.emailAddress,
                      prefixIcon: const Icon(
                        Icons.email_outlined,
                        color: Colors.grey,
                      ),
                      fillColor: Colors.white,
                    ),

                    const SizedBox(height: 16),

                    // Date + Calendar icon
                    GestureDetector(
                      onTap: pickDate,
                      child: AbsorbPointer(
                        child: AppTextField(
                          hintText: "18/03/2024",
                          controller: dateCtrl,
                          fillColor: Colors.white,
                          prefixIcon: const Icon(
                            Icons.calendar_today,
                            color: Colors.grey,
                          ),
                        ),
                      ),
                    ),

                    const SizedBox(height: 16),

                    // Country Code + Phone Number Row
                    Row(
                      children: [
                        // Country Code Dropdown
                        Container(
                          width: 80,
                          padding: const EdgeInsets.symmetric(horizontal: 8),
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: DropdownButtonHideUnderline(
                            child: DropdownButton<String>(
                              value: countryCode,
                              items: const [
                                DropdownMenuItem(
                                  value: "+91",
                                  child: Text("+91"),
                                ),
                                DropdownMenuItem(
                                  value: "+1",
                                  child: Text("+1"),
                                ),
                                DropdownMenuItem(
                                  value: "+44",
                                  child: Text("+44"),
                                ),
                              ],
                              onChanged: (value) {
                                setState(() => countryCode = value!);
                              },
                            ),
                          ),
                        ),

                        const SizedBox(width: 12),

                        // Phone Number
                        Expanded(
                          child: AppTextField(
                            hintText: "987654321",
                            controller: phoneCtrl,
                            keyboardType: TextInputType.phone,
                            fillColor: Colors.white,
                          ),
                        ),
                      ],
                    ),

                    const SizedBox(height: 16),

                    // Password
                    AppTextField(
                      hintText: "********",
                      controller: passwordCtrl,
                      isPassword: true,
                      prefixIcon: const Icon(
                        Icons.lock_outline,
                        color: Colors.grey,
                      ),
                      fillColor: Colors.white,
                    ),

                    const SizedBox(height: 30),

                    // Register Button
                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton(
                        onPressed: isLoading ? null : _handleRegister,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFF2E6CE1),
                          padding: const EdgeInsets.symmetric(vertical: 16),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                        child: isLoading
                            ? const SizedBox(
                                height: 20,
                                width: 20,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                  valueColor: AlwaysStoppedAnimation<Color>(
                                    Colors.white,
                                  ),
                                ),
                              )
                            : const Text(
                                "Register",
                                style: TextStyle(
                                  fontSize: 18,
                                  color: Colors.white,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                      ),
                    ),

                    const Spacer(),

                    // Already have an account? (bottom)
                    Center(
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          const Text(
                            "Already have an account?",
                            style: TextStyle(color: Color(0xFF222222)),
                          ),
                          TextButton(
                            onPressed: () {
                              Navigator.pushNamed(context, "/login");
                            },
                            child: const Text(
                              "Log in",
                              style: TextStyle(
                                color: Colors.blue,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),

                    const SizedBox(height: 10),
                  ], // Column (IntrinsicHeight)
                ), // ConstrainedBox
              ),
            ),
          ),
        ),
      ),
    );
  }
}
