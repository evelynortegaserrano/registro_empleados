import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';

import 'registro_page.dart';

void main() {
  runApp(const RegistroEmpleadosApp());
}

class RegistroEmpleadosApp extends StatelessWidget {
  const RegistroEmpleadosApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Registro de Empleados',
      debugShowCheckedModeBanner: false,
      // Calendario (showDatePicker) en español.
      locale: const Locale('es'),
      supportedLocales: const [Locale('es'), Locale('en')],
      localizationsDelegates: const [
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      theme: ThemeData(
        useMaterial3: true,
        colorSchemeSeed: const Color(0xFF00796B),
      ),
      home: const RegistroPage(),
    );
  }
}