import 'dart:convert';
import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import 'package:flutter_staggered_animations/flutter_staggered_animations.dart';
import 'desborad.dart';
import 'app_theme.dart';

class Signin extends StatefulWidget {
  const Signin({super.key});

  @override
  State<Signin> createState() => _SignupState();
}

class _SignupState extends State<Signin> {
  final _formKey = GlobalKey<FormState>();
  TextEditingController email = TextEditingController();
  TextEditingController pass = TextEditingController();
  bool _obscureText = true;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        children: [
          // Background Liquid Gradient
          Container(
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [Color(0xFFE0EAFC), Color(0xFFCFDEF3)],
              ),
            ),
          ),
          // Decorative Bubbles
          Positioned(top: -50, right: -50, child: _buildBubble(200, AppTheme.primaryColor.withOpacity(0.1))),
          Positioned(bottom: 100, left: -30, child: _buildBubble(150, AppTheme.secondaryColor.withOpacity(0.1))),
          
          SafeArea(
            child: Center(
              child: SingleChildScrollView(
                padding: const EdgeInsets.symmetric(horizontal: 24.0),
                child: AnimationLimiter(
                  child: Form(
                    key: _formKey,
                    child: Column(
                      children: AnimationConfiguration.toStaggeredList(
                        duration: const Duration(milliseconds: 600),
                        childAnimationBuilder: (widget) => SlideAnimation(
                          verticalOffset: 50.0,
                          child: FadeInAnimation(child: widget),
                        ),
                        children: [
                          const SizedBox(height: 20),
                          // Glass Logo Container
                          LiquidGlassCard(
                            borderRadius: 30,
                            blur: 10,
                            opacity: 0.2,
                            padding: const EdgeInsets.all(20),
                            child: const Icon(
                              Icons.shopping_bag_rounded,
                              size: 60,
                              color: AppTheme.primaryColor,
                            ),
                          ),
                          const SizedBox(height: 32),
                          Text(
                            "Welcome Back",
                            style: Theme.of(context).textTheme.displayLarge?.copyWith(
                              fontSize: 30,
                              color: AppTheme.primaryColor,
                            ),
                          ),
                          const SizedBox(height: 8),
                          Text(
                            "Sign in to your premium shop manager",
                            style: Theme.of(context).textTheme.bodyMedium,
                          ),
                          const SizedBox(height: 48),
                          
                          // Glass Input Fields
                          LiquidGlassCard(
                            blur: 20,
                            opacity: 0.4,
                            padding: const EdgeInsets.all(24),
                            child: Column(
                              children: [
                                TextFormField(
                                  controller: email,
                                  keyboardType: TextInputType.emailAddress,
                                  style: const TextStyle(fontWeight: FontWeight.w600),
                                  decoration: const InputDecoration(
                                    hintText: "Email Address",
                                    prefixIcon: Icon(Icons.email_outlined, color: AppTheme.primaryColor),
                                  ),
                                  validator: (value) {
                                    if (value == null || value.isEmpty) return 'Please enter your email';
                                    return null;
                                  },
                                ),
                                const SizedBox(height: 20),
                                TextFormField(
                                  controller: pass,
                                  obscureText: _obscureText,
                                  style: const TextStyle(fontWeight: FontWeight.w600),
                                  decoration: InputDecoration(
                                    hintText: "Password",
                                    prefixIcon: const Icon(Icons.lock_outline, color: AppTheme.primaryColor),
                                    suffixIcon: IconButton(
                                      icon: Icon(
                                        _obscureText ? Icons.visibility_off : Icons.visibility,
                                        color: AppTheme.subTextColor,
                                      ),
                                      onPressed: () => setState(() => _obscureText = !_obscureText),
                                    ),
                                  ),
                                ),
                                const SizedBox(height: 32),
                                ElevatedButton(
                                  onPressed: () {
                                    if (_formKey.currentState!.validate()) {
                                      signindata(email.text, pass.text);
                                    }
                                  },
                                  style: ElevatedButton.styleFrom(
                                    shadowColor: AppTheme.primaryColor.withOpacity(0.3),
                                    elevation: 10,
                                  ),
                                  child: const Text("Sign In"),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(height: 40),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildBubble(double size, Color color) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(color: color, shape: BoxShape.circle),
    );
  }

  void signindata(String e, String p) async {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
        child: const Center(child: CircularProgressIndicator()),
      ),
    );

    var url = "https://shivaay.us.cc/Project2/admin_login.php";
    var url2 = Uri.parse(url);
    try {
      var resp = await http.post(url2, body: {"email": e, "password": p});

      if (!mounted) return;
      Navigator.pop(context); // Dismiss loading

      var data = json.decode(resp.body);
      if (data == 0) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: const Text("Invalid credentials"),
            backgroundColor: AppTheme.accentColor,
            behavior: SnackBarBehavior.floating,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
          ),
        );
      } else {
        SharedPreferences prefs = await SharedPreferences.getInstance();
        await prefs.setBool('isLoggedIn', true);
        await prefs.setString('userEmail', e);
        await prefs.setString('userName', e.split('@')[0].toUpperCase());

        if (!mounted) return;
        Navigator.pushReplacement(
          context,
          PageRouteBuilder(
            pageBuilder: (context, animation, secondaryAnimation) => const Desborad(),
            transitionsBuilder: (context, animation, secondaryAnimation, child) {
              return FadeTransition(opacity: animation, child: child);
            },
          ),
        );
      }
    } catch (err) {
      if (!mounted) return;
      Navigator.pop(context);
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("Connection error")));
    }
  }
}
