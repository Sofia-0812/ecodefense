import 'package:ecodefense/screens/login_screen.dart';
import 'package:ecodefense/screens/level_screen.dart';
import 'package:ecodefense/screens/profile_screen.dart';
import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';

class StartScreen extends StatefulWidget {
  const StartScreen({super.key});

  @override
  _StartScreenState createState() => _StartScreenState();
}

class _StartScreenState extends State<StartScreen>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late final Animation<double> _scaleAnim;
  late final Animation<double> _moveUpAnim;
  late final Animation<double> _buttonsOpacity;

  @override
  void initState() {
    super.initState();

    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 6000),
    );

    _scaleAnim = Tween<double>(begin: 1.5, end: 1.0).animate(
      CurvedAnimation(
        parent: _controller,
        curve: const Interval(0.0, 0.5, curve: Curves.easeOutBack),
      ),
    );

    _moveUpAnim = Tween<double>(begin: 0.0, end: -90.0).animate(
      CurvedAnimation(
        parent: _controller,
        curve: const Interval(0.5, 0.85, curve: Curves.easeOut),
      ),
    );

    _buttonsOpacity = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(
        parent: _controller,
        curve: const Interval(0.75, 1.0, curve: Curves.easeIn),
      ),
    );

    _controller.forward();

    // Se já estiver logado, vai direto para LevelScreen
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final user = FirebaseAuth.instance.currentUser;
      if (user != null) {
        Navigator.of(
          context,
        ).push(MaterialPageRoute(builder: (_) => const LevelScreen()));
      }
    });
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _onPlayPressed() async {
    final user = FirebaseAuth.instance.currentUser;

    // Vai para LevelScreen independente de estar logado ou não
    Navigator.of(context).push(
      MaterialPageRoute(builder: (_) => const LevelScreen()),
    );

    // Se não estiver logado, mostra o alerta
    if (user == null) {
      await Future.delayed(const Duration(milliseconds: 300));
      if (!mounted) return;
      _showLoginAlert();
    }
  }

  void _showLoginAlert() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text(
          'Atenção',
          style: TextStyle(
            fontFamily: 'VT323',
            fontSize: 32,
          ),
        ),
        content: const Text(
          'Você não está logado. Entre com sua conta para salvar seus dados de forma permanente e poder acessar em outro dispositivo.',
          style: TextStyle(
            fontFamily: 'VT323',
            fontSize: 20,
          ),
        ),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.of(context).pop();
            },
            child: const Text(
              'Depois',
              style: TextStyle(
                fontFamily: 'VT323',
                fontSize: 24,
              ),
            ),
          ),
          ElevatedButton(
            onPressed: () async {
              Navigator.of(context).pop();
              final result = await _showLoginModal();
              if (result == true && mounted) {
                // Login bem-sucedido, pode mostrar uma mensagem se quiser
              }
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color.fromARGB(255, 129, 193, 97),
            ),
            child: const Text(
              'Fazer Login',
              style: TextStyle(
                fontFamily: 'VT323',
                fontSize: 24,
                color: Colors.white,
              ),
            ),
          ),
        ],
      ),
    );
  }

  void _onProfilePressed() async {
    final user = FirebaseAuth.instance.currentUser;

    if (user != null) {
      // Se já estiver logado, vai direto para o perfil
      Navigator.of(context).push(
        MaterialPageRoute(builder: (_) => const PerfilScreen()),
      );
      return;
    }

    // Se não estiver logado, abre o modal de login
    final result = await _showLoginModal();
    if (result == true) {
      if (!mounted) return;
      Navigator.of(context).push(
        MaterialPageRoute(builder: (_) => const PerfilScreen()),
      );
    }
  }

  Future<bool?> _showLoginModal() {
    return showDialog<bool>(
      context: context,
      barrierDismissible: false,
      barrierColor: Colors.black54,
      builder: (_) => const LoginScreen(),
    );
  }

  @override
  Widget build(BuildContext context) {
    const double buttonWidth = 220;
    const double buttonHeight = 52;
    const double spacing = 18;

    return Scaffold(
      backgroundColor: const Color.fromARGB(255, 146, 204, 220),
      body: SafeArea(
        child: Stack(
          children: [
            Center(
              child: AnimatedBuilder(
                animation: _controller,
                builder: (context, child) {
                  return Transform.translate(
                    offset: Offset(0, _moveUpAnim.value),
                    child: Transform.scale(
                      scale: _scaleAnim.value,
                      child: child,
                    ),
                  );
                },
                child: const Text(
                  'EcoDefense',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontFamily: 'VT323',
                    fontSize: 80,
                    color: Colors.white,
                    shadows: [
                      Shadow(
                        offset: Offset(0, 4),
                        blurRadius: 10,
                        color: Colors.black45,
                      ),
                    ],
                  ),
                ),
              ),
            ),
            Align(
              alignment: const Alignment(0, 0.35),
              child: FadeTransition(
                opacity: _buttonsOpacity,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    // Botão Jogar
                    SizedBox(
                      width: buttonWidth,
                      height: buttonHeight,
                      child: ElevatedButton(
                        onPressed: _onPlayPressed,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color.fromARGB(
                            255,
                            129,
                            193,
                            97,
                          ),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                            side: const BorderSide(
                              color: Color.fromARGB(255, 68, 145, 111),
                              width: 3,
                            ),
                          ),
                        ),
                        child: const Text(
                          'Jogar',
                          style: TextStyle(
                            fontFamily: 'VT323',
                            fontSize: 30,
                            color: Colors.white,
                          ),
                        ),
                      ),
                    ),
                    SizedBox(height: spacing),

                    // Botão Perfil
                    SizedBox(
                      width: buttonWidth,
                      height: buttonHeight,
                      child: ElevatedButton(
                        onPressed: _onProfilePressed,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color.fromARGB(
                            255,
                            184,
                            129,
                            88,
                          ),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                            side: const BorderSide(
                              color: Color.fromARGB(255, 137, 83, 41),
                              width: 3,
                            ),
                          ),
                        ),
                        child: const Text(
                          'Perfil',
                          style: TextStyle(
                            fontFamily: 'VT323',
                            fontSize: 30,
                            color: Colors.white,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}