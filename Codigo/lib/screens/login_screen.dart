import 'package:ecodefense/screens/level_screen.dart';
import 'package:flutter/material.dart';
import 'cadastro_screen.dart';
import 'package:shared_preferences/shared_preferences.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  _LoginScreenState createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late final Animation<double> _formOpacity;

  final _formKey = GlobalKey<FormState>();
  final _emailController = TextEditingController();
  final _senhaController = TextEditingController();

  // Credenciais fake para teste
  static const String _fakeEmail = 'admin@admin.com';
  static const String _fakeSenha = '123456';

  @override
  void initState() {
    super.initState();

    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1500),
    );

    // Opacidade do formulário
    _formOpacity = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(
        parent: _controller,
        curve: Curves.easeIn,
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

  void _onLoginPressed() async {
    if (_formKey.currentState!.validate()) {
      final email = _emailController.text.trim();
      final senha = _senhaController.text;

      // Validação com credenciais fake
      if (email == _fakeEmail && senha == _fakeSenha) {
        debugPrint('Login realizado com sucesso!');
        _showSuccessSnackBar('Login realizado com sucesso!');
        _marcarLogin();

        // Aguarda um pouco para o usuário ver a mensagem
        await Future.delayed(const Duration(milliseconds: 500));

        // Navega para StartScreen
        if (mounted) {
          Navigator.of(context).pushReplacement(
            MaterialPageRoute(builder: (context) => const LevelScreen()),
          );
        }
      } else {
        // Credenciais inválidas
        _showErrorSnackBar('Email ou senha incorretos!');
      }
    }
  }

  Future<void> _marcarLogin() async{
    SharedPreferences prefs = await SharedPreferences.getInstance();
    prefs.setBool("logado", true);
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
          style: const TextStyle(
            fontFamily: 'VT323',
            fontSize: 18,
          ),
        ),
        backgroundColor: const Color.fromARGB(255, 129, 193, 97),
        behavior: SnackBarBehavior.floating,
        duration: const Duration(seconds: 2),
      ),
    );
  }

  void _showErrorSnackBar(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          message,
          style: const TextStyle(
            fontFamily: 'VT323',
            fontSize: 18,
          ),
        ),
        backgroundColor: Colors.red.shade700,
        behavior: SnackBarBehavior.floating,
        duration: const Duration(seconds: 3),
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
      margin: const EdgeInsets.only(bottom: 16),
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
          contentPadding:
              const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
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
            borderSide: const BorderSide(
              color: Colors.red,
              width: 2,
            ),
          ),
          errorStyle: const TextStyle(
            fontFamily: 'VT323',
            fontSize: 14,
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;
    final isSmallScreen = size.height < 700;

    // Ajusta dimensões baseado no tamanho da tela
    final double buttonWidth =
        size.width * 0.7 > 250 ? 250 : size.width * 0.7;
    final double buttonHeight = isSmallScreen ? 48 : 52;
    final double formPadding = isSmallScreen ? 20 : 24;

    return Scaffold(
      backgroundColor: const Color.fromARGB(255, 146, 204, 220),
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding:
                const EdgeInsets.symmetric(horizontal: 20, vertical: 20),
            child: FadeTransition(
              opacity: _formOpacity,
              child: Container(
                width: size.width * 0.9,
                constraints: const BoxConstraints(maxWidth: 400),
                padding: EdgeInsets.all(formPadding),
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
                      // Logo ou título do formulário

                      // Subtítulo
                      Text(
                        'Entrar',
                        style: TextStyle(
                          fontFamily: 'VT323',
                          fontSize: isSmallScreen ? 24 : 28,
                          color: const Color.fromARGB(255, 129, 193, 97),
                        ),
                      ),
                      SizedBox(height: isSmallScreen ? 20 : 24),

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
                          if (!RegExp(r'^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$')
                              .hasMatch(value)) {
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

                      SizedBox(height: isSmallScreen ? 8 : 12),

                      // Botão Entrar
                      SizedBox(
                        width: buttonWidth,
                        height: buttonHeight,
                        child: ElevatedButton(
                          onPressed: _onLoginPressed,
                          style: ElevatedButton.styleFrom(
                            backgroundColor:
                                const Color.fromARGB(255, 129, 193, 97),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                              side: const BorderSide(
                                color: Color.fromARGB(255, 68, 145, 111),
                                width: 3,
                              ),
                            ),
                            elevation: 4,
                          ),
                          child: Text(
                            'Entrar',
                            style: TextStyle(
                              fontFamily: 'VT323',
                              fontSize: isSmallScreen ? 24 : 28,
                              color: Colors.white,
                            ),
                          ),
                        ),
                      ),

                      SizedBox(height: isSmallScreen ? 12 : 16),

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

                      SizedBox(height: isSmallScreen ? 12 : 16),

                      // Botão Cadastrar
                      SizedBox(
                        width: buttonWidth,
                        height: buttonHeight,
                        child: ElevatedButton(
                          onPressed: _onCadastroPressed,
                          style: ElevatedButton.styleFrom(
                            backgroundColor:
                                const Color.fromARGB(255, 184, 129, 88),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                              side: const BorderSide(
                                color: Color.fromARGB(255, 137, 83, 41),
                                width: 3,
                              ),
                            ),
                            elevation: 4,
                          ),
                          child: Text(
                            'Criar Conta',
                            style: TextStyle(
                              fontFamily: 'VT323',
                              fontSize: isSmallScreen ? 24 : 28,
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
        ),
      ),
    );
  }
}
