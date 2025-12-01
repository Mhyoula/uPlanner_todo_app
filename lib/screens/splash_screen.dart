import 'dart:async';

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:todo/screens/home_screen.dart';
import 'package:todo/screens/login_page.dart';
import 'package:todo/services/session.dart';
import 'package:todo/widgets/uplanner_logo.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  @override
  void initState() {
    super.initState();
    _boot();
  }

  Future<void> _boot() async {
    await Future.delayed(const Duration(milliseconds: 1200));
    final name = await Session.loadUser();
    final email = await Session.loadEmail();
    if (!mounted) return;
    if (name != null && email != null) {
      Get.offAll(() => HomeScreen(userName: name));
    } else {
      Get.offAll(() => const LoginPage());
    }
  }

  @override
  Widget build(BuildContext context) {
    const primary = Color(0xFF3B82F6);
    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            colors: [Color(0xFFEFF5FB), Color(0xFFDBEAFE)],
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
          ),
        ),
        child: Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: const [
              UPlannerLogo(size: 96, showText: true, showFrame: false),
              SizedBox(height: 18),
              CircularProgressIndicator(
                valueColor: AlwaysStoppedAnimation<Color>(primary),
                strokeWidth: 3,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
