import 'package:ecodefense/screens/level_screen.dart';
import 'package:flutter/material.dart';
import 'cadastro_screen.dart';
import 'package:firebase_auth/firebase_auth.dart';

class LoginScreen extends StatefulWidget {
  final bool goToLevelAfterLogin; 
  
  const LoginScreen({
    super.key,
    this.goToLevelAfterLogin = false, 
  });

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

  final FirebaseAuth _auth = FirebaseAuth.instance;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1500),
    );
    _formOpacity = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _controller, curve: Curves.easeIn),
    );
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
      try {
        await _auth.signInWithEmailAndPassword(email: email, password: senha);
        _showSuccessSnackBar('Login realizado com sucesso!');
        await Future.delayed(const Duration(milliseconds: 800));
        if (mounted) {
          if (widget.goToLevelAfterLogin) {
            // Vai para LevelScreen
            Navigator.of(context).pushReplacement(
              MaterialPageRoute(builder: (context) => const LevelScreen()),
            );
          } else {
            // Apenas fecha o modal retornando true
            Navigator.of(context).pop(true);
          }
        }
      } on FirebaseAuthException catch (e) {
        String mensagemErro;
        if (e.code == 'user-not-found') {
          mensagemErro = 'Usuário não encontrado.';
        } else if (e.code == 'wrong-password') {
          mensagemErro = 'Senha incorreta.';
        } else if (e.code == 'invalid-email') {
          mensagemErro = 'Email inválido.';
        } else {
          mensagemErro = 'Erro ao fazer login. Tente novamente.';
        }
        _showErrorSnackBar(mensagemErro);
      } catch (e) {
        _showErrorSnackBar('Erro inesperado: $e');
      }
    }
  }

  void _onCadastroPressed() async {
    final userData = await _showCadastroModal();
    if (userData != null) {
      final email = userData['email']!;
      final senha = userData['senha']!;
      try {
        await _auth.createUserWithEmailAndPassword(email: email, password: senha);
        _showSuccessSnackBar('Cadastro realizado com sucesso!');
        await Future.delayed(const Duration(milliseconds: 800));
        if (mounted) {
          if (widget.goToLevelAfterLogin) {
            // Vai para LevelScreen
            Navigator.of(context).pushReplacement(
              MaterialPageRoute(builder: (context) => const LevelScreen()),
            );
          } else {
            // Apenas fecha o modal retornando true
            Navigator.of(context).pop(true);
          }
        }
      } on FirebaseAuthException catch (e) {
        String mensagemErro;
        if (e.code == 'email-already-in-use') {
          mensagemErro = 'Este email já está em uso.';
        } else if (e.code == 'invalid-email') {
          mensagemErro = 'Email inválido.';
        } else if (e.code == 'weak-password') {
          mensagemErro = 'A senha é muito fraca.';
        } else {
          mensagemErro = 'Erro ao cadastrar. Tente novamente.';
        }
        _showErrorSnackBar(mensagemErro);
      } catch (e) {
        _showErrorSnackBar('Erro inesperado: $e');
      }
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

  Future<void> _onForgotPasswordPressed() async {
    await showDialog(
      context: context,
      barrierDismissible: true,
      barrierColor: Colors.black38,
      builder: (BuildContext context) {
        return const EsqueceuSenhaModal();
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
        duration: const Duration(seconds: 2),
      ),
    );
  }

  void _showErrorSnackBar(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          message,
          style: const TextStyle(fontFamily: 'VT323', fontSize: 18),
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
            borderSide:
                const BorderSide(color: Color.fromARGB(255, 68, 145, 111), width: 2),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide:
                const BorderSide(color: Color.fromARGB(255, 129, 193, 97), width: 3),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;
    final isSmallScreen = size.height < 700;
    final double buttonWidth = size.width * 0.7 > 250 ? 250 : size.width * 0.7;
    final double buttonHeight = isSmallScreen ? 48 : 52;
    final double formPadding = isSmallScreen ? 20 : 24;

    return Scaffold(
      backgroundColor: const Color.fromARGB(255, 146, 204, 220),
      body: SafeArea(
        child: Stack(
          children: [
            Center(
              child: SingleChildScrollView(
                padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 20),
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
                      Text(
                        'Entrar',
                        style: TextStyle(
                          fontFamily: 'VT323',
                          fontSize: isSmallScreen ? 24 : 28,
                          color: const Color.fromARGB(255, 129, 193, 97),
                        ),
                      ),
                      SizedBox(height: isSmallScreen ? 20 : 24),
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
                      SizedBox(height: isSmallScreen ? 16 : 20),
                      TextButton(
                        onPressed: _onForgotPasswordPressed,
                        child: const Text(
                          'Esqueceu a senha?',
                          style: TextStyle(
                            fontFamily: 'VT323',
                            fontSize: 18,
                            color: Color.fromARGB(255, 68, 145, 111),
                            decoration: TextDecoration.underline,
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
            // Botão voltar
            Positioned(
              top: 8,
              left: 8,
              child: GestureDetector(
                onTap: () {
                  // Se for um dialog, apenas fecha sem reinicializar a StartScreen
                  // Se for uma rota completa, volta até a primeira rota (StartScreen)
                  Navigator.of(context).popUntil(
                    (route) => route.isFirst,
                  );
                },
                child: Container(
                  decoration: BoxDecoration(
                    color: const Color.fromARGB(255, 184, 129, 88),
                    shape: BoxShape.circle,
                    border: Border.all(
                      color: const Color.fromARGB(255, 137, 83, 41),
                      width: 2,
                    ),
                    boxShadow: const [
                      BoxShadow(
                        color: Colors.black26,
                        blurRadius: 6,
                        offset: Offset(2, 2),
                      ),
                    ],
                  ),
                  padding: const EdgeInsets.all(8),
                  child: const Icon(
                    Icons.arrow_back,
                    color: Colors.white,
                    size: 28,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class EsqueceuSenhaModal extends StatefulWidget {
  const EsqueceuSenhaModal({super.key});

  @override
  State<EsqueceuSenhaModal> createState() => _EsqueceuSenhaModalState();
}

class _EsqueceuSenhaModalState extends State<EsqueceuSenhaModal> {
  final _emailController = TextEditingController();
  bool _isLoading = false;
  final _auth = FirebaseAuth.instance;

  Future<void> _enviarReset() async {
    final email = _emailController.text.trim();
    if (email.isEmpty) {
      _showSnack('Digite um e-mail válido.', Colors.red);
      return;
    }
    setState(() => _isLoading = true);
    try {
      await _auth.sendPasswordResetEmail(email: email);
      _showSnack('E-mail de redefinição enviado!', Colors.green);
      await Future.delayed(const Duration(seconds: 1));
      Navigator.pop(context);
    } on FirebaseAuthException catch (e) {
      _showSnack(e.message ?? 'Erro ao enviar e-mail.', Colors.red);
    } finally {
      setState(() => _isLoading = false);
    }
  }

  void _showSnack(String msg, Color color) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          msg,
          style: const TextStyle(fontFamily: 'VT323', fontSize: 18),
        ),
        backgroundColor: color,
        behavior: SnackBarBehavior.floating,
        duration: const Duration(seconds: 2),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;

    return Dialog(
      backgroundColor: Colors.transparent,
      insetPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 40),
      child: Center(
        child: Container(
          width: size.width * 0.9,
          constraints: const BoxConstraints(maxWidth: 400),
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
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text(
                'Redefinir Senha',
                style: TextStyle(
                  fontFamily: 'VT323',
                  fontSize: 26,
                  color: Color.fromARGB(255, 129, 193, 97),
                ),
              ),
              const SizedBox(height: 20),
              TextField(
                controller: _emailController,
                keyboardType: TextInputType.emailAddress,
                style: const TextStyle(
                  fontFamily: 'VT323',
                  fontSize: 20,
                  color: Colors.black87,
                ),
                decoration: InputDecoration(
                  labelText: 'Email',
                  hintText: 'Digite seu email',
                  labelStyle: const TextStyle(
                    fontFamily: 'VT323',
                    color: Color.fromARGB(255, 68, 145, 111),
                  ),
                  hintStyle: const TextStyle(
                    fontFamily: 'VT323',
                    color: Colors.grey,
                    fontSize: 16,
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
                ),
              ),
              const SizedBox(height: 20),
              _isLoading
                  ? const CircularProgressIndicator(
                      color: Color.fromARGB(255, 68, 145, 111))
                  : SizedBox(
                      width: double.infinity,
                      height: 48,
                      child: ElevatedButton(
                        onPressed: _enviarReset,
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
                        ),
                        child: const Text(
                          'Enviar link',
                          style: TextStyle(
                            fontFamily: 'VT323',
                            fontSize: 22,
                            color: Colors.white,
                          ),
                        ),
                      ),
                    ),
              const SizedBox(height: 16),
              TextButton(
                onPressed: () => Navigator.pop(context),
                child: const Text(
                  'Cancelar',
                  style: TextStyle(
                    fontFamily: 'VT323',
                    fontSize: 18,
                    color: Colors.grey,
                    decoration: TextDecoration.underline,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}