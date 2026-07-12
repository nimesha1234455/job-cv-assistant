import 'package:flutter/material.dart';
import 'package:flutter/gestures.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'home_screen.dart';
import 'signup_screen.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  bool _obscurePassword = true;
  bool _isLoading = false;

  static const Color primaryColor = Color(0xFF534AB7);

  Future<void> _signInWithGoogle() async {
    setState(() => _isLoading = true);
    try {
      final GoogleSignInAccount? googleUser = await GoogleSignIn().signIn();
      if (googleUser == null) { setState(() => _isLoading = false); return; }
      final GoogleSignInAuthentication googleAuth = await googleUser.authentication;
      final AuthCredential credential = GoogleAuthProvider.credential(accessToken: googleAuth.accessToken, idToken: googleAuth.idToken);
      await FirebaseAuth.instance.signInWithCredential(credential);
      if (mounted) Navigator.pushReplacement(context, MaterialPageRoute(builder: (context) => const HomeScreen()));
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text("Google Sign-in අසාර්ථක විය: $e"), backgroundColor: Colors.red));
      }
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  Future<void> _loginWithEmail() async {
    setState(() => _isLoading = true);
    try {
      await FirebaseAuth.instance.signInWithEmailAndPassword(email: _emailController.text.trim(), password: _passwordController.text.trim());
      if (mounted) Navigator.pushReplacement(context, MaterialPageRoute(builder: (context) => const HomeScreen()));
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text("Login අසාර්ථකයි: $e"), backgroundColor: Colors.red));
      }
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      // මුළු පිටුවටම අදාළ වන පරිදි Gradient එක ලබා දීම
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [primaryColor, Color(0xFFF5F3FF)], // තද දම් පැහැයේ සිට ලා දම් පැහැයට
          ),
        ),
        child: Center(
          child: SingleChildScrollView(
            child: Column(
              children: [
                const SizedBox(height: 60),
                Container(
                    padding: const EdgeInsets.all(20),
                    decoration: BoxDecoration(color: Colors.white.withOpacity(0.2), borderRadius: BorderRadius.circular(25)),
                    child: const Icon(Icons.work_outline, size: 50, color: Colors.white)
                ),
                const SizedBox(height: 20),
                const Text('Job & CV Assistant', style: TextStyle(fontSize: 26, fontWeight: FontWeight.bold, color: Colors.white)),
                const SizedBox(height: 30),

                Container(
                  margin: const EdgeInsets.symmetric(horizontal: 20),
                  padding: const EdgeInsets.all(24),
                  decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(40), boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.1), blurRadius: 20, offset: const Offset(0, 10))]),
                  child: Column(
                    children: [
                      const Text("Welcome back", style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold)),
                      const SizedBox(height: 30),
                      TextField(controller: _emailController, decoration: InputDecoration(hintText: "Email address", prefixIcon: const Icon(Icons.email_outlined), border: OutlineInputBorder(borderRadius: BorderRadius.circular(15)))),
                      const SizedBox(height: 20),
                      TextField(controller: _passwordController, obscureText: _obscurePassword, decoration: InputDecoration(hintText: "Password", prefixIcon: const Icon(Icons.lock_outline), suffixIcon: IconButton(icon: Icon(_obscurePassword ? Icons.visibility : Icons.visibility_off), onPressed: () => setState(() => _obscurePassword = !_obscurePassword)), border: OutlineInputBorder(borderRadius: BorderRadius.circular(15)))),
                      const SizedBox(height: 20),
                      SizedBox(width: double.infinity, height: 55, child: ElevatedButton(style: ElevatedButton.styleFrom(backgroundColor: primaryColor, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15))), onPressed: _isLoading ? null : _loginWithEmail, child: _isLoading ? const CircularProgressIndicator(color: Colors.white) : const Text("Login →", style: TextStyle(color: Colors.white, fontSize: 18)))),
                      const SizedBox(height: 20),
                      OutlinedButton.icon(style: OutlinedButton.styleFrom(minimumSize: const Size(double.infinity, 50), shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15))), onPressed: _isLoading ? null : _signInWithGoogle, icon: const Icon(Icons.g_mobiledata, size: 30, color: Colors.red), label: const Text("Sign in with Google", style: TextStyle(color: Colors.black87))),
                      const SizedBox(height: 20),
                      RichText(text: TextSpan(style: const TextStyle(color: Colors.grey), children: [const TextSpan(text: "Don't have an account? "), TextSpan(text: "Sign up", style: const TextStyle(color: primaryColor, fontWeight: FontWeight.bold), recognizer: TapGestureRecognizer()..onTap = () => Navigator.push(context, MaterialPageRoute(builder: (context) => const SignUpScreen())))])),
                    ],
                  ),
                ),
                const SizedBox(height: 40),
                const Row(mainAxisAlignment: MainAxisAlignment.spaceEvenly, children: [
                  _FeatureIcon(icon: Icons.shield_outlined, label: "Secure"),
                  _FeatureIcon(icon: Icons.flash_on, label: "Smart"),
                  _FeatureIcon(icon: Icons.verified_outlined, label: "Reliable"),
                ]),
                const SizedBox(height: 20),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _FeatureIcon extends StatelessWidget {
  final IconData icon;
  final String label;
  const _FeatureIcon({required this.icon, required this.label});
  @override
  Widget build(BuildContext context) {
    return Column(children: [Icon(icon, color: Colors.white), const SizedBox(height: 5), Text(label, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 12, color: Colors.white))]);
  }
}