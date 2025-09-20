import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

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

    // Diminui o tamanho do título
    _scaleAnim = Tween<double>(begin: 1.5, end: 1.0).animate(
      CurvedAnimation(parent: _controller, curve: const Interval(0.0, 0.5, curve: Curves.easeOutBack)),
    );

    // Move o título para cima
    _moveUpAnim = Tween<double>(begin: 0.0, end: -90.0).animate(
      CurvedAnimation(parent: _controller, curve: const Interval(0.5, 0.85, curve: Curves.easeOut)),
    );

    // Opacidade dos botões (aparecem depois do movimento)
    _buttonsOpacity = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _controller, curve: const Interval(0.75, 1.0, curve: Curves.easeIn)),
    );

    // inicia a animação automaticamente
    _controller.forward();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _onPlayPressed() {
    // TODO: navegar para o jogo
    debugPrint('Jogar pressed');
  }

  void _onProfilePressed() {
    // TODO: navegar para perfil
    debugPrint('Perfil pressed');
  }

  @override
  Widget build(BuildContext context) {

    // largura fixa dos botões
    const double buttonWidth = 220;
    const double buttonHeight = 52;
    // espaço entre título e botões
    const double spacing = 18;

     return Scaffold(
      backgroundColor: Colors.black,
      body: SafeArea(
        child: Stack(
          children: [
            // 1) título — colocado no Center puro para iniciar exatamente no meio da tela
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
                    fontSize: 64,
                    color: Color(0xFF7CFC6B),
                    letterSpacing: 1.5,
                  ),
                ),
              ),
            ),

            // 2) botões — alinhados abaixo do centro
            Align(
              // ajuste este valor para mover os botões mais pra cima/baixo.
              // y = 0.0 é centro, 1.0 é bottom. 0.35 fica abaixo do centro.
              alignment: const Alignment(0, 0.35),
              child: FadeTransition(
                opacity: _buttonsOpacity,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    SizedBox(
                      width: buttonWidth,
                      height: buttonHeight,
                      child: ElevatedButton(
                        onPressed: _onPlayPressed,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.green[700],
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                        ),
                        child: const Text(
                          'Jogar',
                          style: TextStyle(
                            fontFamily: 'VT323',
                            fontSize: 20,
                            color: Colors.white,
                          ),
                        ),
                      ),
                    ),
                    SizedBox(height: spacing),
                    SizedBox(
                      width: buttonWidth,
                      height: buttonHeight,
                      child: OutlinedButton(
                        onPressed: _onProfilePressed,
                        style: OutlinedButton.styleFrom(
                          side: BorderSide(color: Colors.green.shade300),
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                        ),
                        child: Text(
                          'Perfil',
                          style: TextStyle(
                            fontFamily: 'VT323',
                            fontSize: 18,
                            color: Colors.green.shade200,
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