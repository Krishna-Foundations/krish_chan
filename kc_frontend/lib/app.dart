import 'package:flutter/material.dart';
import 'src/config/routes/app_router.dart';
import 'src/config/theme/app_theme.dart';

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Krish Chan Watch App',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light,
      darkTheme: AppTheme.dark,
      onGenerateRoute: AppRouter.generateRoute,
      initialRoute: "/splash",
    );
  }
}
