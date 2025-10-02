import 'package:flutter/material.dart';
import 'start_screen.dart';
import 'cadastro_screen.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  _LoginScreenState createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late final Animation<double> _scaleAnim;
  late final Animation<double> _moveUpAnim;
  late final Animation<double> _formOpacity;

  final _formKey = GlobalKey<FormState>();
  final _emailController = TextEditingController();
  final _senhaController = TextEditingController();

  @override
  void initState() {
    super.initState();

    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 4000),
    );

    // Diminui o tamanho do título
    _scaleAnim = Tween<double>(begin: 1.8, end: 1.2).animate(
      CurvedAnimation(
        parent: _controller,
        curve: const Interval(0.0, 0.4, curve: Curves.easeOutBack),
      ),
    );

    // Move o título para cima
    _moveUpAnim = Tween<double>(begin: -140, end: -240.0).animate(
      CurvedAnimation(
        parent: _controller,
        curve: const Interval(0.4, 0.7, curve: Curves.easeOut),
      ),
    );

    // Opacidade do formulário
    _formOpacity = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(
        parent: _controller,
        curve: const Interval(0.6, 1.0, curve: Curves.easeIn),
      ),
    );

    // Inicia a animação automaticamente
    _controller.forward();
  }

  @override
  void dispose() {
    _controller.dispose();
    _emailController.dispose();
    _senhaController.dispose();
    super.dispose();
  }

  // Dentro da classe _LoginScreenState no arquivo login_screen.dart

  void _onLoginPressed() async {
    if (_formKey.currentState!.validate()) {
      // TODO: Implementar autenticação real no Firebase aqui.
      debugPrint('Email: ${_emailController.text}');
      debugPrint('Senha: ${_senhaController.text}');

      // SIMULAÇÃO: Criamos um mapa com os dados do usuário logado.
      // No app real, você buscaria o nome do usuário no banco de dados após o login.
      final userData = {
        'nome': 'Usuário Teste', // Nome de exemplo
        'email': _emailController.text,
        'senha': _senhaController.text,
      };

      debugPrint('Login realizado com sucesso!');

      // ALTERAÇÃO IMPORTANTE: Agora, em vez de navegar, o modal se fecha
      // e retorna os dados do usuário para a tela que o chamou (a StartScreen).
      Navigator.of(context).pop(userData);
    }
  }

  void _onCadastroPressed() async {
    // Abre o modal de cadastro
    final userData = await _showCadastroModal();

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

  Widget _buildTextField({
    required TextEditingController controller,
    required String label,
    required String hint,
    bool obscureText = false,
    TextInputType keyboardType = TextInputType.text,
    required String? Function(String?) validator,
    IconData? prefixIcon,
  }) {
    return Container(
      margin: const EdgeInsets.only(bottom: 20),
      child: TextFormField(
        controller: controller,
        obscureText: obscureText,
        keyboardType: keyboardType,
        validator: validator,
        style: const TextStyle(
          fontFamily: 'VT323',
          fontSize: 20,
          color: Colors.black87,
        ),
        decoration: InputDecoration(
          labelText: label,
          hintText: hint,
          prefixIcon: prefixIcon != null
              ? Icon(prefixIcon, color: const Color.fromARGB(255, 68, 145, 111))
              : null,
          labelStyle: const TextStyle(
            fontFamily: 'VT323',
            fontSize: 18,
            color: Color.fromARGB(255, 68, 145, 111),
          ),
          hintStyle: const TextStyle(
            fontFamily: 'VT323',
            fontSize: 16,
            color: Colors.grey,
          ),
          filled: true,
          fillColor: Colors.white,
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: const BorderSide(
              color: Color.fromARGB(255, 68, 145, 111),
              width: 2,
            ),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: const BorderSide(
              color: Color.fromARGB(255, 129, 193, 97),
              width: 3,
            ),
          ),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: const BorderSide(
              color: Color.fromARGB(255, 68, 145, 111),
              width: 2,
            ),
          ),
          errorBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: const BorderSide(color: Colors.red, width: 2),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    const double buttonWidth = 250;
    const double buttonHeight = 52;

    return Scaffold(
      backgroundColor: const Color.fromARGB(255, 146, 204, 220),
      body: SafeArea(
        child: SingleChildScrollView(
          child: SizedBox(
            height:
                MediaQuery.of(context).size.height -
                MediaQuery.of(context).padding.top -
                MediaQuery.of(context).padding.bottom,
            child: Stack(
              children: [
                // Título animado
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

                // Formulário de login
                Align(
                  alignment: const Alignment(0, 0.4),
                  child: FadeTransition(
                    opacity: _formOpacity,
                    child: Container(
                      width: MediaQuery.of(context).size.width * 0.85,
                      constraints: const BoxConstraints(maxWidth: 350),
                      padding: const EdgeInsets.all(24),
                      decoration: BoxDecoration(
                        color: Colors.white.withOpacity(0.95),
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(
                          color: const Color.fromARGB(255, 68, 145, 111),
                          width: 3,
                        ),
                        boxShadow: const [
                          BoxShadow(
                            offset: Offset(0, 8),
                            blurRadius: 20,
                            color: Colors.black26,
                          ),
                        ],
                      ),
                      child: Form(
                        key: _formKey,
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            // Título do formulário
                            const Text(
                              'Entrar',
                              style: TextStyle(
                                fontFamily: 'VT323',
                                fontSize: 32,
                                color: Color.fromARGB(255, 68, 145, 111),
                                shadows: [
                                  Shadow(
                                    offset: Offset(0, 2),
                                    blurRadius: 4,
                                    color: Colors.black26,
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(height: 24),

                            // Campo Email
                            _buildTextField(
                              controller: _emailController,
                              label: 'Email',
                              hint: 'Digite seu email',
                              keyboardType: TextInputType.emailAddress,
                              prefixIcon: Icons.email,
                              validator: (value) {
                                if (value == null || value.isEmpty) {
                                  return 'Por favor, digite seu email';
                                }
                                if (!RegExp(
                                  r'^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$',
                                ).hasMatch(value)) {
                                  return 'Por favor, digite um email válido';
                                }
                                return null;
                              },
                            ),

                            // Campo Senha
                            _buildTextField(
                              controller: _senhaController,
                              label: 'Senha',
                              hint: 'Digite sua senha',
                              obscureText: true,
                              prefixIcon: Icons.lock,
                              validator: (value) {
                                if (value == null || value.isEmpty) {
                                  return 'Por favor, digite sua senha';
                                }
                                if (value.length < 6) {
                                  return 'Senha deve ter pelo menos 6 caracteres';
                                }
                                return null;
                              },
                            ),

                            const SizedBox(height: 8),

                            // Botão Entrar
                            SizedBox(
                              width: buttonWidth,
                              height: buttonHeight,
                              child: ElevatedButton(
                                onPressed: _onLoginPressed,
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
                                  'Entrar',
                                  style: TextStyle(
                                    fontFamily: 'VT323',
                                    fontSize: 28,
                                    color: Colors.white,
                                  ),
                                ),
                              ),
                            ),

                            const SizedBox(height: 16),

                            // Divisor
                            const Row(
                              children: [
                                Expanded(child: Divider(color: Colors.grey)),
                                Padding(
                                  padding: EdgeInsets.symmetric(horizontal: 16),
                                  child: Text(
                                    'ou',
                                    style: TextStyle(
                                      fontFamily: 'VT323',
                                      fontSize: 18,
                                      color: Colors.grey,
                                    ),
                                  ),
                                ),
                                Expanded(child: Divider(color: Colors.grey)),
                              ],
                            ),

                            const SizedBox(height: 16),

                            // Botão Cadastrar
                            SizedBox(
                              width: buttonWidth,
                              height: buttonHeight,
                              child: ElevatedButton(
                                onPressed: _onCadastroPressed,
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
                                  'Criar Conta',
                                  style: TextStyle(
                                    fontFamily: 'VT323',
                                    fontSize: 28,
                                    color: Colors.white,
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
