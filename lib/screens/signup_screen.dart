import 'package:flutter/material.dart';
import 'package:flutter/gestures.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'home_screen.dart';

class SignUpScreen extends StatefulWidget {
  const SignUpScreen({super.key});

  @override
  State<SignUpScreen> createState() => _SignUpScreenState();
}

class _SignUpScreenState extends State<SignUpScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final _confirmPasswordController = TextEditingController();

  bool _obscurePassword = true;
  bool _obscureConfirmPassword = true;
  bool _isLoading = false;

  static const Color primaryColor = Color(0xFF534AB7);

  // Email/Password Sign-up ක්‍රියාකාරිත්වය
  Future<void> _signUpWithEmail() async {
    // Validation checks
    if (_nameController.text.trim().isEmpty ||
        _emailController.text.trim().isEmpty ||
        _passwordController.text.isEmpty ||
        _confirmPasswordController.text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("කරුණාකර සියලුම ක්ෂේත්‍ර පුරවන්න."), backgroundColor: Colors.red),
      );
      return;
    }

    if (_passwordController.text != _confirmPasswordController.text) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Password දෙක සමාන නැත."), backgroundColor: Colors.red),
      );
      return;
    }

    if (_passwordController.text.length < 6) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Password අවම වශයෙන් අකුරු 6ක් තිබිය යුතුය."), backgroundColor: Colors.red),
      );
      return;
    }

    setState(() => _isLoading = true);

    try {
      final userCredential = await FirebaseAuth.instance.createUserWithEmailAndPassword(
        email: _emailController.text.trim(),
        password: _passwordController.text.trim(),
      );

      // User name එක update කිරීම
      await userCredential.user?.updateDisplayName(_nameController.text.trim());

      if (mounted) {
        Navigator.pushReplacement(context, MaterialPageRoute(builder: (context) => const HomeScreen()));
      }
    } on FirebaseAuthException catch (e) {
      String message = "Sign up අසාර්ථක විය.";
      if (e.code == 'email-already-in-use') {
        message = "මේ email එක දැනටමත් register වී ඇත.";
      } else if (e.code == 'invalid-email') {
        message = "වැරදි email format එකකි.";
      } else if (e.code == 'weak-password') {
        message = "Password එක ඉතා දුර්වලය.";
      }
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(message), backgroundColor: Colors.red),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text("දෝෂයක්: $e"), backgroundColor: Colors.red),
        );
      }
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  // Google Sign-up ක්‍රියාකාරිත්වය
  Future<void> _signUpWithGoogle() async {
    setState(() => _isLoading = true);
    try {
      final GoogleSignInAccount? googleUser = await GoogleSignIn().signIn();
      if (googleUser == null) {
        setState(() => _isLoading = false);
        return;
      }

      final GoogleSignInAuthentication googleAuth = await googleUser.authentication;
      final AuthCredential credential = GoogleAuthProvider.credential(
        accessToken: googleAuth.accessToken,
        idToken: googleAuth.idToken,
      );

      await FirebaseAuth.instance.signInWithCredential(credential);
      if (mounted) {
        Navigator.pushReplacement(context, MaterialPageRoute(builder: (context) => const HomeScreen()));
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text("Google Sign-up අසාර්ථක විය: $e"), backgroundColor: Colors.red));
      }
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SingleChildScrollView(
        child: Column(
          children: [
            // මෙතැනට Gradient එක එකතු කරන ලදී
            Container(
              height: 220,
              width: double.infinity,
              decoration: const BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [primaryColor, Color(0xFF7F77DD)],
                ),
              ),
              child: const Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.person_add_alt_1, size: 60, color: Colors.white),
                  SizedBox(height: 10),
                  Text('Create your account', style: TextStyle(color: Colors.white, fontSize: 24, fontWeight: FontWeight.bold)),
                  Text('Start your career journey today', style: TextStyle(color: Colors.white70)),
                ],
              ),
            ),
            Transform.translate(
              offset: const Offset(0, -20),
              child: Container(
                padding: const EdgeInsets.all(24),
                decoration: const BoxDecoration(color: Colors.white, borderRadius: BorderRadius.only(topLeft: Radius.circular(30), topRight: Radius.circular(30))),
                child: Form(
                  key: _formKey,
                  child: Column(
                    children: [
                      _buildTextField(_nameController, "Full name", Icons.person_outline),
                      const SizedBox(height: 15),
                      _buildTextField(_emailController, "Email", Icons.email_outlined),
                      const SizedBox(height: 15),
                      _buildPasswordField(_passwordController, "Password", _obscurePassword, () => setState(() => _obscurePassword = !_obscurePassword)),
                      const SizedBox(height: 15),
                      _buildPasswordField(_confirmPasswordController, "Confirm password", _obscureConfirmPassword, () => setState(() => _obscureConfirmPassword = !_obscureConfirmPassword)),
                      const SizedBox(height: 30),

                      SizedBox(
                        width: double.infinity, height: 55,
                        child: ElevatedButton(
                          style: ElevatedButton.styleFrom(backgroundColor: primaryColor, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15))),
                          onPressed: _isLoading ? null : _signUpWithEmail,
                          child: _isLoading
                              ? const SizedBox(width: 22, height: 22, child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white))
                              : const Text("Create account", style: TextStyle(color: Colors.white, fontSize: 18)),
                        ),
                      ),
                      const SizedBox(height: 20),
                      OutlinedButton.icon(
                        style: OutlinedButton.styleFrom(minimumSize: const Size(double.infinity, 50), shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15))),
                        onPressed: _isLoading ? null : _signUpWithGoogle, // Google function එක මෙහි ඇත
                        icon: _isLoading ? const SizedBox(width: 20, height: 20, child: CircularProgressIndicator(strokeWidth: 2)) : const Icon(Icons.g_mobiledata, size: 30, color: Colors.black),
                        label: const Text("Sign up with Google", style: TextStyle(color: Colors.black)),
                      ),
                      const SizedBox(height: 20),
                      RichText(text: TextSpan(style: const TextStyle(color: Colors.grey), children: [const TextSpan(text: "Already have an account? "), TextSpan(text: "Login", style: const TextStyle(color: primaryColor, fontWeight: FontWeight.bold), recognizer: TapGestureRecognizer()..onTap = () => Navigator.pop(context))])),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTextField(TextEditingController controller, String hint, IconData icon) => TextFormField(controller: controller, decoration: InputDecoration(hintText: hint, prefixIcon: Icon(icon, color: primaryColor), border: OutlineInputBorder(borderRadius: BorderRadius.circular(15))));

  Widget _buildPasswordField(TextEditingController controller, String hint, bool obscure, VoidCallback toggle) => TextFormField(controller: controller, obscureText: obscure, decoration: InputDecoration(hintText: hint, prefixIcon: const Icon(Icons.lock_outline, color: primaryColor), suffixIcon: IconButton(icon: Icon(obscure ? Icons.visibility : Icons.visibility_off), onPressed: toggle), border: OutlineInputBorder(borderRadius: BorderRadius.circular(15))));
}