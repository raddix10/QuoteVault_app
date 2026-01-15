import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class SignUpScreen extends StatefulWidget {
  const SignUpScreen({super.key});

  @override
  State<SignUpScreen> createState() => _SignUpScreenState();
}

class _SignUpScreenState extends State<SignUpScreen> {
  final _nameController = TextEditingController();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();

  bool isLoading = false;
  bool isPasswordVisible = false;

  Future<void> _signUp() async {
    final email = _emailController.text.trim();
    final password = _passwordController.text.trim();

    if (email.isEmpty || password.isEmpty) {
      _showSnack("Email & password required");
      return;
    }

    setState(() => isLoading = true);

    try {
      await Supabase.instance.client.auth.signUp(
        email: email,
        password: password,
        data: {
          'full_name': _nameController.text.trim(),
        },
      );

      _showSnack("Signup successful! Verify your email.");
      Navigator.pop(context); // back to login
    } on AuthException catch (e) {
      print("Error==>${e.message}");
      _showSnack(e.message);
    } catch (_) {
      _showSnack("Something went wrong");
    } finally {
      setState(() => isLoading = false);
    }
  }

  void _showSnack(String msg) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(msg)),
    );
  }

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF0B1220),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SizedBox(height: 12),

              /// Top Bar
              Row(
                children: [
                  IconButton(
                    onPressed: () => Navigator.pop(context),
                    icon: const Icon(Icons.arrow_back_ios,
                        color: Colors.white70),
                  ),
                  const Spacer(),
                  const Text(
                    "SIGN UP",
                    style: TextStyle(
                      letterSpacing: 2,
                      color: Colors.white54,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const Spacer(flex: 2),
                ],
              ),

              const SizedBox(height: 40),

              /// App Icon
              Center(
                child: Container(
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    color: const Color(0xFF122C5F),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: const Text(
                    "❝❞",
                    style: TextStyle(
                      fontSize: 28,
                      color: Color(0xFF3B82F6),
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ),

              const SizedBox(height: 32),

              /// Title
              const Center(
                child: Text(
                  "Begin Your Journey",
                  style: TextStyle(
                    fontSize: 32,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                ),
              ),

              const SizedBox(height: 12),

              const Center(
                child: Text(
                  "Create an account to save your\nfavorite daily inspirations.",
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 16,
                    color: Colors.white60,
                  ),
                ),
              ),

              const SizedBox(height: 40),

              /// Full Name
              _label("Full Name"),
              const SizedBox(height: 8),
              _inputField(
                controller: _nameController,
                hint: "How should we call you?",
                prefix: Icons.person_outline,
              ),

              const SizedBox(height: 20),

              /// Email
              _label("Email Address"),
              const SizedBox(height: 8),
              _inputField(
                controller: _emailController,
                hint: "your@email.com",
                prefix: Icons.email_outlined,
              ),

              const SizedBox(height: 20),

              /// Password
              _label("Password"),
              const SizedBox(height: 8),
              _inputField(
                controller: _passwordController,
                hint: "Create a strong password",
                prefix: Icons.lock_outline,
                suffix: isPasswordVisible
                    ? Icons.visibility_off
                    : Icons.visibility,
                isPassword: !isPasswordVisible,
                onSuffixTap: () {
                  setState(() => isPasswordVisible = !isPasswordVisible);
                },
              ),

              const SizedBox(height: 32),

              /// Sign Up Button
              SizedBox(
                width: double.infinity,
                height: 56,
                child: ElevatedButton(
                  onPressed: isLoading ? null : _signUp,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF2563EB),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                  ),
                  child: isLoading
                      ? const CircularProgressIndicator(color: Colors.white)
                      : const Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(
                        "Sign Up",
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      SizedBox(width: 8),
                      Icon(Icons.arrow_forward, color: Colors.white),
                    ],
                  ),
                ),
              ),

              const SizedBox(height: 24),

              /// Already Member
              Center(
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Text(
                      "Already a member? ",
                      style: TextStyle(color: Colors.white60),
                    ),
                    GestureDetector(
                      onTap: () => Navigator.pop(context),
                      child: const Text(
                        "Sign In",
                        style: TextStyle(
                          color: Color(0xFF3B82F6),
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 16),

              /// Terms
              const Center(
                child: Text(
                  "By signing up, you agree to our Terms of Service\nand Privacy Policy.",
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 12,
                    color: Colors.white38,
                  ),
                ),
              ),

              const SizedBox(height: 24),
            ],
          ),
        ),
      ),
    );
  }

  /// Label
  static Widget _label(String text) {
    return Text(
      text,
      style: const TextStyle(
        color: Colors.white70,
        fontSize: 14,
        fontWeight: FontWeight.w500,
      ),
    );
  }

  /// Input Field
  static Widget _inputField({
    required TextEditingController controller,
    required String hint,
    required IconData prefix,
    IconData? suffix,
    bool isPassword = false,
    VoidCallback? onSuffixTap,
  }) {
    return TextField(
      controller: controller,
      obscureText: isPassword,
      style: const TextStyle(color: Colors.white),
      decoration: InputDecoration(
        hintText: hint,
        hintStyle: const TextStyle(color: Colors.white38),
        filled: true,
        fillColor: const Color(0xFF111827),
        prefixIcon: Icon(prefix, color: Colors.white54),
        suffixIcon: suffix != null
            ? GestureDetector(
          onTap: onSuffixTap,
          child: Icon(suffix, color: Colors.white54),
        )
            : null,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: BorderSide.none,
        ),
      ),
    );
  }
}
