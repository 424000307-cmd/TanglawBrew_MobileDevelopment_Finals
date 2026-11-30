import 'package:flutter/material.dart';

import 'pos_state.dart';
import 'screens/menu_screen.dart';

void main() => runApp(const TanglawBrewApp());

class TanglawBrewApp extends StatefulWidget {
  const TanglawBrewApp({super.key});

  @override
  State<TanglawBrewApp> createState() => _TanglawBrewAppState();
}

class _TanglawBrewAppState extends State<TanglawBrewApp> {
  // One PosState for the whole app lifetime.
  final PosState _state = PosState();

  @override
  void dispose() {
    _state.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    // PosScope wraps MaterialApp so every screen can reach the shared state.
    return PosScope(
      state: _state,
      child: MaterialApp(
        title: 'Tanglaw Brew',
        debugShowCheckedModeBanner: false,
        theme: ThemeData(
          useMaterial3: true,
          // Dark coffee brown on cream = clean, high-contrast look.
          colorScheme: ColorScheme.fromSeed(
            seedColor: const Color(0xFF4E342E),
            brightness: Brightness.light,
          ),
          scaffoldBackgroundColor: const Color(0xFFFFF8F0),
          appBarTheme: const AppBarTheme(
            backgroundColor: Color(0xFF3E2723),
            foregroundColor: Colors.white,
            centerTitle: false,
          ),
        ),
        home: const MenuScreen(),
      ),
    );
  }
}
