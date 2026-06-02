import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:http/http.dart' as http;
import 'package:lost_links/pages/main.page.dart';
import 'package:lost_links/views/admin/admin.main.navigation.view.dart';
import 'package:lost_links/views/auth/signUp.views.dart';
import 'package:shared_preferences/shared_preferences.dart'; // <-- tambahkan ini

class LoginViews extends StatefulWidget {
  const LoginViews({super.key});

  @override
  State<LoginViews> createState() => _LoginViewsState();
}

class _LoginViewsState extends State<LoginViews> {
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();
  bool _isLoading = false;

  Future<void> _loginUser() async {
    final String email = _emailController.text.trim();
    final String password = _passwordController.text;

    if (email.isEmpty || password.isEmpty) {
      _showSnackBar("Email dan Password wajib diisi!", Colors.red);
      return;
    }

    setState(() => _isLoading = true);

    final Uri url = Uri.parse("http://localhost:3000/api/auth/login");

    try {
      final response = await http.post(
        url,
        headers: {
          "Content-Type": "application/json",
          "Accept": "application/json",
        },
        body: jsonEncode({"email": email, "password": password}),
      );

      final responseData = jsonDecode(response.body);
      print("ISI RESPONS BACKEND: ${response.body}");

      if (response.statusCode == 200) {
        _showSnackBar("Login Berhasil! Selamat Datang.", Colors.green);

        final userData = responseData['data'];
        final String role = userData != null && userData['role'] != null
            ? userData['role'].toString().toLowerCase().trim()
            : 'user';

        print("ROLE YANG TERDETEKSI: '$role'");

        // Ambil token dari respons (pastikan backend mengirim field 'token')
        String token = responseData['token'] ?? '';
        if (token.isEmpty) {
          _showSnackBar("Token tidak ditemukan, coba lagi.", Colors.red);
          return;
        }

        // Simpan token untuk user biasa maupun admin
        final prefs = await SharedPreferences.getInstance();
        await prefs.setString('auth_token', token);
        print("Token disimpan ke SharedPreferences: $token");

        if (!mounted) return;

        if (role == 'admin') {
          // Admin -> langsung kirim token lewat constructor
          Navigator.pushReplacement(
            context,
            MaterialPageRoute(
              builder: (context) => AdminMainNavigationView(token: token),
            ),
          );
        } else {
          // User biasa -> token sudah tersimpan, panggil MainPage
          Navigator.pushReplacement(
            context,
            MaterialPageRoute(builder: (context) => const MainPage()),
          );
        }
      } else {
        String errorMessage = responseData['message'] ?? "Email atau Password salah.";
        _showSnackBar(errorMessage, Colors.red);
      }
    } catch (e) {
      _showSnackBar("Gagal terhubung ke server: $e", Colors.red);
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  void _showSnackBar(String message, Color color) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: color,
        duration: const Duration(seconds: 2),
      ),
    );
  }

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey.shade100,
      body: Center(
        child: SingleChildScrollView(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const SizedBox(height: 60),
              Container(
                width: 80,
                height: 80,
                decoration: BoxDecoration(
                  color: const Color(0xFF448AFF),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: const Center(
                  child: Icon(Icons.search, color: Colors.white, size: 40),
                ),
              ),
              const SizedBox(height: 20),
              Text(
                "Welcome Back",
                style: GoogleFonts.poppins(
                  color: Colors.black,
                  fontSize: 20,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const Text("Sign in continue to LostLink"),
              Padding(
                padding: const EdgeInsets.only(left: 50, right: 50, top: 50),
                child: Container(
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: TextField(
                    controller: _emailController,
                    keyboardType: TextInputType.emailAddress,
                    decoration: const InputDecoration(
                      hintText: "Email Address",
                      prefixIcon: Icon(Icons.email_outlined, color: Colors.grey),
                      border: InputBorder.none,
                      enabledBorder: InputBorder.none,
                      focusedBorder: InputBorder.none,
                      contentPadding: EdgeInsets.symmetric(vertical: 18),
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 20),
              Padding(
                padding: const EdgeInsets.only(left: 50, right: 50),
                child: Container(
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: TextField(
                    controller: _passwordController,
                    obscureText: true,
                    decoration: const InputDecoration(
                      hintText: "Password",
                      prefixIcon: Icon(Icons.key_rounded, color: Colors.grey),
                      border: InputBorder.none,
                      enabledBorder: InputBorder.none,
                      focusedBorder: InputBorder.none,
                      contentPadding: EdgeInsets.symmetric(vertical: 18),
                    ),
                  ),
                ),
              ),
              Padding(
                padding: const EdgeInsets.only(left: 50, right: 50, top: 30),
                child: InkWell(
                  onTap: _isLoading ? null : _loginUser,
                  child: Container(
                    height: 50,
                    width: double.infinity,
                    decoration: BoxDecoration(
                      color: const Color(0xFF448AFF),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Center(
                      child: _isLoading
                          ? const SizedBox(
                              width: 20,
                              height: 20,
                              child: CircularProgressIndicator(
                                color: Colors.white,
                                strokeWidth: 2,
                              ),
                            )
                          : const Text(
                              "Login",
                              style: TextStyle(
                                color: Colors.white,
                                fontSize: 18,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 40),
              Padding(
                padding: const EdgeInsets.only(bottom: 50),
                child: Column(
                  children: [
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 40),
                      child: Divider(
                        color: Colors.grey.shade400,
                        thickness: 1,
                      ),
                    ),
                    const SizedBox(height: 10),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const Text("Don't have an account?"),
                        InkWell(
                          onTap: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(builder: (context) => const Signup()),
                            );
                          },
                          child: Text(
                            " Sign Up",
                            style: GoogleFonts.poppins(color: const Color(0XFF448AFF)),
                          ),
                        )
                      ],
                    )
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}