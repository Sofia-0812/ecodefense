import 'package:flutter/material.dart';
import 'cadastro_screen.dart'; // Mantemos para o LoginScreen usar
import 'login_screen.dart';
import 'perfil_screen.dart'; // Importamos a página de perfil

class StartScreen extends StatefulWidget {
  const StartScreen({super.key});

  @override
  _StartScreenState createState() => _StartScreenState();
}

class _StartScreenState extends State<StartScreen>
    with SingleTickerProviderStateMixin {
  // --- ANIMAÇÕES (sem alterações) ---
  late final AnimationController _controller;
  late final Animation<double> _scaleAnim;
  late final Animation<double> _moveUpAnim;
  late final Animation<double> _buttonsOpacity;

  // NOVO: Variável para armazenar os dados do usuário logado.
  // Inicia como nulo, indicando que ninguém está logado.
  Map<String, String>? _currentUser;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 2000),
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
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  // --- LÓGICA DE NAVEGAÇÃO ATUALIZADA ---

  // Função central para lidar com a autenticação
  Future<void> _handleAuthentication() async {
    // Abre o modal de login e espera por um resultado.
    final userData = await showDialog<Map<String, String>>(
      context: context,
      barrierDismissible: false,
      barrierColor: Colors.transparent,
      builder: (context) => const LoginScreen(),
    );

    // Se o modal retornou dados (login ou cadastro bem-sucedido)...
    if (userData != null) {
      // Usamos setState para atualizar o estado e guardar os dados do usuário.
      setState(() {
        _currentUser = userData;
      });
      _showSuccessSnackBar('Bem-vindo(a), ${_currentUser!['nome']}!');
    }
  }

  void _onPlayPressed() async {
    // Se não há usuário logado, inicia o fluxo de autenticação.
    if (_currentUser == null) {
      await _handleAuthentication();
      // Se após a autenticação, o usuário foi definido, podemos continuar.
      if (_currentUser != null) {
        debugPrint('Usuário autenticado! Navegando para o jogo...');
        // TODO: Navegar para a tela do jogo.
      }
    } else {
      // Se já há um usuário logado, vai direto para o jogo.
      debugPrint('Usuário já está logado! Navegando para o jogo...');
      // TODO: Navegar para a tela do jogo.
    }
  }

  void _onProfilePressed() async {
    // Se não há usuário logado, inicia o fluxo de autenticação.
    if (_currentUser == null) {
      await _handleAuthentication();
      // Se após a autenticação, o usuário foi definido, podemos abrir o perfil.
      if (_currentUser != null) {
        _navigateToProfile();
      }
    } else {
      // Se já há um usuário logado, vai direto para o perfil.
      _navigateToProfile();
    }
  }

  // Função auxiliar para navegar para o perfil
  void _navigateToProfile() async {
    // ALTERADO: Função agora é async
    if (_currentUser == null) return;

    // ALTERADO: "await" espera a tela de perfil fechar e nos dá o resultado.
    final dadosAtualizados = await Navigator.of(context)
        .push<Map<String, String>>(
          MaterialPageRoute(
            builder: (context) => PerfilUsuarioPage(
              nome: _currentUser!['nome']!,
              email: _currentUser!['email']!,
              senha: _currentUser!['senha']!,
            ),
          ),
        );

    // NOVO: Se recebemos dados de volta, atualizamos o estado da StartScreen.
    if (dadosAtualizados != null) {
      setState(() {
        _currentUser = dadosAtualizados;
      });
      /*ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Perfil atualizado!',
            style: TextStyle(fontFamily: 'VT323', fontSize: 18),
          ),
          backgroundColor: Color.fromARGB(255, 129, 193, 97),
        ),
      );*/
    }
  }

  // Função para mostrar mensagens de sucesso
  void _showSuccessSnackBar(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          message,
          style: const TextStyle(fontFamily: 'VT33', fontSize: 18),
        ),
        backgroundColor: const Color.fromARGB(255, 129, 193, 97),
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    const double buttonWidth = 220;
    const double buttonHeight = 52;

    // O Widget build continua praticamente o mesmo, apenas os `onPressed` foram alterados.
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
                    const SizedBox(height: 18),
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
