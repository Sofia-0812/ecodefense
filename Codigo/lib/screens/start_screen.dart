import 'package:flutter/material.dart';
import 'cadastro_screen.dart';
import 'login_screen.dart';
import 'profile_screen.dart';
import '../routes/routes.dart';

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
      CurvedAnimation(
        parent: _controller,
        curve: const Interval(0.0, 0.5, curve: Curves.easeOutBack),
      ),
    );

    // Move o título para cima
    _moveUpAnim = Tween<double>(begin: 0.0, end: -90.0).animate(
      CurvedAnimation(
        parent: _controller,
        curve: const Interval(0.5, 0.85, curve: Curves.easeOut),
      ),
    );

    // Opacidade dos botões (aparecem depois do movimento)
    _buttonsOpacity = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(
        parent: _controller,
        curve: const Interval(0.75, 1.0, curve: Curves.easeIn),
      ),
    );

    // inicia a animação automaticamente
    _controller.forward();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  //Botão para verificar se o usuário tem login
  void _onPlayPressed() async {
    // Abre o modal de cadastro
    final userData = await _showLoginModal();

    if (userData != null) {
      debugPrint('Usuário cadastrado: $userData');
      // TODO: Salvar dados no Firebase
      // Após cadastro bem-sucedido, pode fazer login automático ou mostrar mensagem
      _showSuccessSnackBar('Cadastro realizado com sucesso!');
    }
  }

  Future<Map<String, String>?> _showCadastroModal() async {
    return await showDialog<Map<String, String>>(
      context: context,
      barrierDismissible: false,
      barrierColor: Colors.transparent,
      builder: (BuildContext context) {
        return const CadastroModal();
      },
    );
  }

  void _showSuccessSnackBar(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          message,
          style: const TextStyle(fontFamily: 'VT323', fontSize: 18),
        ),
        backgroundColor: const Color.fromARGB(255, 129, 193, 97),
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  // Este método deve estar dentro da sua classe State, onde o 'context' está disponível.

  void _onProfilePressed() {
    debugPrint('Botão de Perfil pressionado. Navegando para a tela...');

    // Usamos o Navigator para "empurrar" uma nova rota (tela) para a pilha de navegação.
    Navigator.of(context).push(
      // PageRouteBuilder nos dá controlo total sobre a animação e aparência da transição.
      PageRouteBuilder(
        // Definimos `opaque` como `false` para que a tela anterior continue visível por trás.
        // Isto é o que permite o nosso efeito de fundo semi-transparente funcionar.
        opaque: false,

        // Esta função é responsável por construir o widget da nossa nova tela.
        pageBuilder: (BuildContext context, _, __) {
          return const PerfilScreen();
        },

        // Opcional: Adicionamos uma animação de "fade" para a transição ficar mais suave.
        transitionsBuilder: (context, animation, secondaryAnimation, child) {
          // Usamos um FadeTransition que controla a opacidade do widget filho (a nossa tela)
          // com base no progresso da animação.
          return FadeTransition(opacity: animation, child: child);
        },
      ),
    );
  }

  Future<Map<String, String>?> _showLoginModal() async {
    return await showDialog<Map<String, String>>(
      context: context,
      barrierDismissible: false, // Impede fechar clicando fora
      barrierColor: Colors.transparent, // Remove o overlay padrão
      builder: (BuildContext context) {
        return const LoginScreen();
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    // largura fixa dos botões
    const double buttonWidth = 220;
    const double buttonHeight = 52;
    // espaço entre título e botões
    const double spacing = 18;

    return Scaffold(
      backgroundColor: const Color.fromARGB(255, 146, 204, 220),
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

            // 2) botões — alinhados abaixo do centro
            Align(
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