import 'dart:convert';
import 'package:crypto/crypto.dart';
import 'package:flutter/material.dart';
import '../services/auth_service.dart';
import '../services/database_service.dart';

class CreateAccountScreen extends StatefulWidget {
  const CreateAccountScreen({super.key});

  @override
  State<CreateAccountScreen> createState() => _CreateAccountScreenState();
}

class _CreateAccountScreenState extends State<CreateAccountScreen> {
  bool _isPasswordVisible = false;
  bool _isConfirmPasswordVisible = false;
  bool _isLoading = false;

  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final _confirmPasswordController = TextEditingController();

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    _confirmPasswordController.dispose();
    super.dispose();
  }

  // 🔹 Email validator
  String? _validateEmail(String? value) {
    if (value == null || value.isEmpty) {
      return 'Email is required';
    }
    final emailRegex = RegExp(r'^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$');
    if (!emailRegex.hasMatch(value)) {
      return 'Please enter a valid email';
    }
    return null;
  }

  // 🔹 Password validator
  String? _validatePassword(String? value) {
    if (value == null || value.isEmpty) {
      return 'Password is required';
    }
    if (value.length < 6) {
      return 'Password must be at least 6 characters';
    }
    return null;
  }

  // 🔹 Confirm password validator
  String? _validateConfirmPassword(String? value) {
    if (value == null || value.isEmpty) {
      return 'Please confirm your password';
    }
    if (value != _passwordController.text) {
      return 'Passwords do not match';
    }
    return null;
  }

  // 🔹 Function to generate a consistent unique ID from email
  String _generateUserId(String email) {
    const secret = "your_secret_salt_key"; // optional: keeps hash secure
    final bytes = utf8.encode(email.trim().toLowerCase() + secret);
    final digest = sha256.convert(bytes);
    return digest.toString().substring(0, 16); // use first 16 chars
  }

  @override
  Widget build(BuildContext context) {
    final inputDecoration = InputDecoration(
      labelText: 'Name',
      prefixIcon: const Icon(Icons.person_outline),
      border: const UnderlineInputBorder(),
      enabledBorder: const UnderlineInputBorder(
        borderSide: BorderSide(color: Colors.black26),
      ),
      focusedBorder: const UnderlineInputBorder(
        borderSide: BorderSide(color: Colors.black, width: 2),
      ),
      labelStyle: const TextStyle(color: Colors.black54),
      isDense: true,
      contentPadding: const EdgeInsets.symmetric(vertical: 4),
    );

    return Scaffold(
      body: Stack(
        children: [
          // Yellow background with inclined rectangles
          Container(
            color: const Color(0xFFFFEB3B),
            child: CustomPaint(
              painter: InclinedRectanglePainter(),
              child: Container(),
            ),
          ),

          // White curved overlay
          Positioned(
            left: 0,
            right: 0,
            bottom: 0,
            height: MediaQuery.of(context).size.height * 0.9,
            child: CustomPaint(
              painter: WhiteOverlayPainter(),
              child: Container(),
            ),
          ),

          // Content
          SafeArea(
            child: Column(
              children: [
                // Back button
                Padding(
                  padding: const EdgeInsets.all(8.0),
                  child: Align(
                    alignment: Alignment.topLeft,
                    child: IconButton(
                      icon: const Icon(Icons.arrow_back, color: Colors.black),
                      onPressed: () => Navigator.pop(context),
                    ),
                  ),
                ),

                // Title
                const Padding(
                  padding: EdgeInsets.only(left: 24.0, top: 20.0),
                  child: Align(
                    alignment: Alignment.centerLeft,
                    child: Text(
                      'Create\nAccount',
                      style: TextStyle(
                        fontSize: 32,
                        fontWeight: FontWeight.bold,
                        height: 1.2,
                      ),
                    ),
                  ),
                ),

                // Form
                Expanded(
                  child: SizedBox(
                    height: 10,
                    child: SingleChildScrollView(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 24.0, vertical: 12.0),
                      child: Form(
                        key: _formKey,
                        child: Column(
                          children: [
                            const SizedBox(height: 32),
                            TextFormField(
                              controller: _nameController,
                              textInputAction: TextInputAction.next,
                              decoration: inputDecoration.copyWith(
                                labelText: 'Name',
                                prefixIcon:
                                    const Icon(Icons.person_outline, size: 16),
                                contentPadding: const EdgeInsets.symmetric(
                                    vertical: 8, horizontal: 12),
                              ),
                              style: const TextStyle(fontSize: 14),
                              validator: (value) => value == null || value.isEmpty
                                  ? 'Name is required'
                                  : null,
                            ),
                            const SizedBox(height: 12),
                            TextFormField(
                              controller: _emailController,
                              textInputAction: TextInputAction.next,
                              keyboardType: TextInputType.emailAddress,
                              decoration: inputDecoration.copyWith(
                                labelText: 'Email',
                                prefixIcon:
                                    const Icon(Icons.email_outlined, size: 18),
                              ),
                              validator: _validateEmail,
                            ),
                            const SizedBox(height: 12),
                            TextFormField(
                              controller: _passwordController,
                              textInputAction: TextInputAction.next,
                              obscureText: !_isPasswordVisible,
                              decoration: inputDecoration.copyWith(
                                labelText: 'Password',
                                prefixIcon:
                                    const Icon(Icons.lock_outline, size: 18),
                                suffixIcon: IconButton(
                                  icon: Icon(
                                    _isPasswordVisible
                                        ? Icons.visibility
                                        : Icons.visibility_off,
                                    size: 18,
                                  ),
                                  onPressed: () {
                                    setState(() {
                                      _isPasswordVisible = !_isPasswordVisible;
                                    });
                                  },
                                ),
                              ),
                              validator: _validatePassword,
                            ),
                            const SizedBox(height: 12),
                            TextFormField(
                              controller: _confirmPasswordController,
                              textInputAction: TextInputAction.done,
                              obscureText: !_isConfirmPasswordVisible,
                              decoration: inputDecoration.copyWith(
                                labelText: 'Confirm Password',
                                prefixIcon:
                                    const Icon(Icons.lock_outline, size: 18),
                                suffixIcon: IconButton(
                                  icon: Icon(
                                    _isConfirmPasswordVisible
                                        ? Icons.visibility
                                        : Icons.visibility_off,
                                    size: 18,
                                  ),
                                  onPressed: () {
                                    setState(() {
                                      _isConfirmPasswordVisible =
                                          !_isConfirmPasswordVisible;
                                    });
                                  },
                                ),
                              ),
                              validator: _validateConfirmPassword,
                            ),
                            const SizedBox(height: 32),
                            SizedBox(
                              width: double.infinity,
                              height: 36,
                              child: ElevatedButton(
                                onPressed: _isLoading
                                    ? null
                                    : () async {
                                        if (_formKey.currentState!.validate()) {
                                          setState(() => _isLoading = true);
                                          try {
                                            // 🔹 Generate anonymous user ID from email
                                            final userId = _generateUserId(
                                                _emailController.text);

                                            debugPrint(
                                                '🔐 Generated Anonymous User ID: $userId');

                                            // 🔹 Sign up user with Supabase Auth
                                            final authService = AuthService();
                                            final user = await authService.signUp(
                                              email: _emailController.text.trim(),
                                              password: _passwordController.text,
                                              metadata: {
                                                'display_name': _nameController.text.trim(),
                                              },
                                            );

                                            if (user == null) {
                                              throw Exception('Failed to create user account');
                                            }

                                            debugPrint('✅ User created with ID: ${user.id}');

                                            // 🔹 Update profile with anonymous_user_id
                                            // Wait a moment for the trigger to create the profile
                                            await Future.delayed(const Duration(milliseconds: 500));

                                            final dbService = DatabaseService();
                                            await dbService.update(
                                              table: 'profiles',
                                              id: user.id,
                                              data: {
                                                'anonymous_user_id': userId,
                                                'display_name': _nameController.text.trim(),
                                              },
                                            );

                                            debugPrint('✅ Profile updated with anonymous_user_id: $userId');

                                            if (mounted) {
                                              ScaffoldMessenger.of(context)
                                                  .showSnackBar(
                                                const SnackBar(
                                                  content: Text(
                                                    'Account created successfully! Please check your email to verify.',
                                                  ),
                                                  backgroundColor: Colors.green,
                                                  duration: Duration(seconds: 4),
                                                ),
                                              );

                                              // Navigate back to login
                                              Navigator.pop(context);
                                            }
                                          } catch (e) {
                                            debugPrint('❌ Error creating account: $e');
                                            if (mounted) {
                                              ScaffoldMessenger.of(context)
                                                  .showSnackBar(
                                                SnackBar(
                                                  content: Text(
                                                    'Error creating account: ${e.toString()}',
                                                  ),
                                                  backgroundColor: Colors.red,
                                                  duration: const Duration(seconds: 5),
                                                ),
                                              );
                                            }
                                          } finally {
                                            if (mounted) {
                                              setState(() =>
                                                  _isLoading = false);
                                            }
                                          }
                                        }
                                      },
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: Colors.black,
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(8),
                                  ),
                                ),
                                child: _isLoading
                                    ? const SizedBox(
                                        height: 18,
                                        width: 18,
                                        child: CircularProgressIndicator(
                                            color: Colors.white),
                                      )
                                    : const Text(
                                        'Sign Up',
                                        style: TextStyle(
                                          fontSize: 14,
                                          fontWeight: FontWeight.bold,
                                        ),
                                      ),
                              ),
                            ),
                            const SizedBox(height: 8),
                            SizedBox(
                              width: double.infinity,
                              height: 40,
                              child: TextButton(
                                onPressed: () => Navigator.pop(context),
                                style: TextButton.styleFrom(
                                  side: const BorderSide(color: Colors.black),
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(8),
                                  ),
                                ),
                                child: const Text(
                                  'Already Have Account',
                                  style: TextStyle(
                                    color: Colors.black,
                                    fontSize: 14,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),

          // Loading overlay
          if (_isLoading)
            Container(
              color: Colors.black26,
              child: const Center(
                child: CircularProgressIndicator(
                  valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class WhiteOverlayPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = Colors.white
      ..style = PaintingStyle.fill;

    final path = Path();

    path.moveTo(0, size.height);
    path.lineTo(0, size.height * 0.3);
    path.cubicTo(size.width * 0.35, size.height * 0.1, size.width * 0.65,
        size.height * 0.4, size.width, size.height * 0.2);
    path.lineTo(size.width, size.height);
    path.close();

    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

class InclinedRectanglePainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..shader = const LinearGradient(
        colors: [
          Color.fromARGB(255, 255, 255, 255),
          Color.fromARGB(0, 255, 255, 0),
        ],
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
      ).createShader(Rect.fromLTWH(0, 0, 300, 50));

    List<Offset> positions = [
      Offset(size.width * 0.7, size.height * 0.1),
      Offset(size.width * 0.93, size.height * 0.15),
      Offset(size.width * 0.99, size.height * 0.001),
      Offset(size.width * 1.1, size.height * 0.1),
    ];

    List<Size> sizes = [
      Size(size.width * 0.9, size.height * 0.07),
      Size(size.width * 1, size.height * 0.08),
      Size(size.width * 1, size.height * 0.1),
      Size(size.width * 1.1, size.height * 0.03),
    ];

    for (int i = 0; i < positions.length; i++) {
      double rectWidth = sizes[i].width;
      double rectHeight = sizes[i].height;
      Offset pos = positions[i];

      canvas.save();
      canvas.translate(pos.dx, pos.dy);
      canvas.rotate(120 * 3.14159 / 180);
      canvas.drawRect(Rect.fromLTWH(0, 0, rectWidth, rectHeight), paint);
      canvas.restore();
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}