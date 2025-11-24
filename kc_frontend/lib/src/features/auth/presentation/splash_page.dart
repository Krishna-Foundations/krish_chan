import 'package:flutter/material.dart';

class SplashPage extends StatelessWidget {
  const SplashPage({super.key});

  @override
  Widget build(BuildContext context) {
    Future.delayed(const Duration(seconds: 2), () {
      Navigator.pushReplacementNamed(context, "/login");
    });

   return Scaffold(
      body: SizedBox.expand(
        child: Image.asset(
          "assets/images/splash.png",
        ),
      ),
    );
  }
}
