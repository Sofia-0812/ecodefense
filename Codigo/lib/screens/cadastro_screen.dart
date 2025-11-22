import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class CadastroModal extends StatefulWidget {
  const CadastroModal({super.key});

  @override
  _CadastroModalState createState() => _CadastroModalState();
}

class _CadastroModalState extends State<CadastroModal>
    with SingleTickerProviderStateMixin {
  final _formKey = GlobalKey<FormState>();
  final _nomeController = TextEditingController();
  final _emailController = TextEditingController();
  final _senhaController = TextEditingController();
  final _confirmarSenhaController = TextEditingController();

  late AnimationController _animationController;
  late Animation<double> _scaleAnimation;
  late Animation<double> _opacityAnimation;

  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  @override
  void initState() {
    super.initState();
    _animationController = AnimationController(
      duration: const Duration(milliseconds: 300),
      vsync: this,
    );

    _scaleAnimation = Tween<double>(begin: 0.8, end: 1.0).animate(
      CurvedAnimation(parent: _animationController, curve: Curves.easeOutBack),
    );

    _opacityAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _animationController, curve: Curves.easeOut),
    );

    _animationController.forward();
  }

  @override
  void dispose() {
    _animationController.dispose();
    _nomeController.dispose();
    _emailController.dispose();
    _senhaController.dispose();
    _confirmarSenhaController.dispose();
    super.dispose();
  }

  void _onFechar() {
    _animationController.reverse().then((_) {
      Navigator.of(context).pop();
    });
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
    final isSmallScreen = MediaQuery.of(context).size.height < 700;

    return Container(
      margin: EdgeInsets.only(bottom: isSmallScreen ? 12 : 16),
      child: TextFormField(
        controller: controller,
        obscureText: obscureText,
        keyboardType: keyboardType,
        validator: validator,
        style: TextStyle(
          fontFamily: 'VT323',
          fontSize: isSmallScreen ? 18 : 20,
          color: Colors.black87,
        ),
        decoration: InputDecoration(
          labelText: label,
          hintText: hint,
          prefixIcon: prefixIcon != null
              ? Icon(
                  prefixIcon,
                  color: const Color.fromARGB(255, 68, 145, 111),
                  size: isSmallScreen ? 20 : 24,
                )
              : null,
          labelStyle: TextStyle(
            fontFamily: 'VT323',
            fontSize: isSmallScreen ? 16 : 18,
            color: const Color.fromARGB(255, 68, 145, 111),
          ),
          hintStyle: TextStyle(
            fontFamily: 'VT323',
            fontSize: isSmallScreen ? 14 : 16,
            color: Colors.grey,
          ),
          filled: true,
          fillColor: Colors.white,
          contentPadding: EdgeInsets.symmetric(
            horizontal: 12,
            vertical: isSmallScreen ? 12 : 16,
          ),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(8),
            borderSide: const BorderSide(
              color: Color.fromARGB(255, 68, 145, 111),
              width: 2,
            ),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(8),
            borderSide: const BorderSide(
              color: Color.fromARGB(255, 129, 193, 97),
              width: 2,
            ),
          ),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(8),
            borderSide: const BorderSide(
              color: Color.fromARGB(255, 68, 145, 111),
              width: 2,
            ),
          ),
          errorBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(8),
            borderSide: const BorderSide(color: Colors.red, width: 2),
          ),
        ),
      ),
    );
  }

  Future<void> _onCadastrar() async {
    if (!_formKey.currentState!.validate()) return;

    if (_senhaController.text != _confirmarSenhaController.text) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('As senhas não coincidem!'),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }

    final nome = _nomeController.text.trim();
    final email = _emailController.text.trim();
    final senha = _senhaController.text.trim();

    try {
      // Criar usuário no Firebase Auth
      UserCredential userCredential = await _auth
          .createUserWithEmailAndPassword(email: email, password: senha);

      User? user = userCredential.user;
      if (user == null) throw 'Erro ao criar usuário';

      // Criar documento no Firestore com dados do jogador
      await _firestore.collection('users').doc(user.uid).set({
        'name': nome,
        'email': email,
        'createdAt': FieldValue.serverTimestamp(),
        'lastLevelReached': 1,
        'quizMetrics': {
          'answered': 0,
          'correct': 0,
          'incorrect': 0,
          'updatedAt': FieldValue.serverTimestamp(),
        },
      });

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Conta criada com sucesso!'),
          backgroundColor: Colors.green,
        ),
      );

      Navigator.of(context).pop();
    } on FirebaseAuthException catch (e) {
      String mensagem = '';
      if (e.code == 'email-already-in-use') {
        mensagem = 'Este email já está em uso';
      } else if (e.code == 'weak-password') {
        mensagem = 'Senha muito fraca';
      } else {
        mensagem = e.message ?? 'Erro ao criar conta';
      }

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(mensagem), backgroundColor: Colors.red),
      );
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Erro ao criar conta: $e'),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final screenHeight = MediaQuery.of(context).size.height;
    final screenWidth = MediaQuery.of(context).size.width;
    final isSmallScreen = screenHeight < 700;

    return Material(
      color: Colors.black54,
      child: AnimatedBuilder(
        animation: _animationController,
        builder: (context, child) {
          return Opacity(
            opacity: _opacityAnimation.value,
            child: Center(
              child: Transform.scale(
                scale: _scaleAnimation.value,
                child: Container(
                  width: screenWidth * 0.9,
                  height: screenHeight * (isSmallScreen ? 0.92 : 0.85),
                  constraints: BoxConstraints(
                    maxWidth: 420,
                    maxHeight: screenHeight * 0.92,
                  ),
                  decoration: BoxDecoration(
                    color: const Color.fromARGB(255, 146, 204, 220),
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(
                      color: const Color.fromARGB(255, 68, 145, 111),
                      width: 4,
                    ),
                    boxShadow: const [
                      BoxShadow(
                        offset: Offset(0, 8),
                        blurRadius: 20,
                        color: Colors.black38,
                      ),
                    ],
                  ),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      // Header
                      Container(
                        padding: EdgeInsets.all(isSmallScreen ? 12 : 16),
                        decoration: const BoxDecoration(
                          color: Color.fromARGB(255, 129, 193, 97),
                          borderRadius: BorderRadius.only(
                            topLeft: Radius.circular(16),
                            topRight: Radius.circular(16),
                          ),
                        ),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              'Criar Nova Conta',
                              style: TextStyle(
                                fontFamily: 'VT323',
                                fontSize: isSmallScreen ? 24 : 28,
                                color: Colors.white,
                                shadows: const [
                                  Shadow(
                                    offset: Offset(0, 2),
                                    blurRadius: 4,
                                    color: Colors.black45,
                                  ),
                                ],
                              ),
                            ),
                            GestureDetector(
                              onTap: _onFechar,
                              child: Container(
                                width: 32,
                                height: 32,
                                decoration: BoxDecoration(
                                  color: const Color.fromARGB(
                                    255,
                                    184,
                                    129,
                                    88,
                                  ),
                                  borderRadius: BorderRadius.circular(16),
                                  border: Border.all(
                                    color: const Color.fromARGB(
                                      255,
                                      137,
                                      83,
                                      41,
                                    ),
                                    width: 2,
                                  ),
                                ),
                                child: const Icon(
                                  Icons.close,
                                  color: Colors.white,
                                  size: 20,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),

                      // Formulário
                      Flexible(
                        child: SingleChildScrollView(
                          padding: EdgeInsets.all(isSmallScreen ? 16 : 20),
                          child: Form(
                            key: _formKey,
                            child: Column(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                _buildTextField(
                                  controller: _nomeController,
                                  label: 'Nome Completo',
                                  hint: 'Digite seu nome completo',
                                  prefixIcon: Icons.person,
                                  validator: (value) {
                                    if (value == null || value.isEmpty) {
                                      return 'Por favor, digite seu nome';
                                    }
                                    if (value.length < 2) {
                                      return 'Nome deve ter pelo menos 2 caracteres';
                                    }
                                    return null;
                                  },
                                ),
                                _buildTextField(
                                  controller: _emailController,
                                  label: 'Email',
                                  hint: 'Digite seu email',
                                  prefixIcon: Icons.email,
                                  keyboardType: TextInputType.emailAddress,
                                  validator: (value) {
                                    if (value == null || value.isEmpty) {
                                      return 'Por favor, digite seu email';
                                    }
                                    if (!RegExp(
                                      r'^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$',
                                    ).hasMatch(value)) {
                                      return 'Digite um email válido';
                                    }
                                    return null;
                                  },
                                ),
                                _buildTextField(
                                  controller: _senhaController,
                                  label: 'Senha',
                                  hint: 'Digite sua senha',
                                  prefixIcon: Icons.lock,
                                  obscureText: true,
                                  validator: (value) {
                                    if (value == null || value.isEmpty) {
                                      return 'Digite sua senha';
                                    }
                                    if (value.length < 6) {
                                      return 'Senha deve ter pelo menos 6 caracteres';
                                    }
                                    return null;
                                  },
                                ),
                                _buildTextField(
                                  controller: _confirmarSenhaController,
                                  label: 'Confirmar Senha',
                                  hint: 'Digite sua senha novamente',
                                  prefixIcon: Icons.lock_outline,
                                  obscureText: true,
                                  validator: (value) {
                                    if (value == null || value.isEmpty) {
                                      return 'Por favor, confirme sua senha';
                                    }
                                    return null;
                                  },
                                ),
                                SizedBox(height: isSmallScreen ? 16 : 20),
                                SizedBox(
                                  width: double.infinity,
                                  height: isSmallScreen ? 45 : 50,
                                  child: ElevatedButton(
                                    onPressed: _onCadastrar,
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
                                          color: Color.fromARGB(
                                            255,
                                            68,
                                            145,
                                            111,
                                          ),
                                          width: 3,
                                        ),
                                      ),
                                    ),
                                    child: Text(
                                      'Criar Conta',
                                      style: TextStyle(
                                        fontFamily: 'VT323',
                                        fontSize: isSmallScreen ? 22 : 24,
                                        color: Colors.white,
                                      ),
                                    ),
                                  ),
                                ),
                                SizedBox(height: isSmallScreen ? 8 : 12),
                                Text(
                                  'Ao criar uma conta, você concorda com nossos\ntermos de serviço e política de privacidade.',
                                  textAlign: TextAlign.center,
                                  style: TextStyle(
                                    fontFamily: 'VT323',
                                    fontSize: isSmallScreen ? 12 : 14,
                                    color: Colors.black54,
                                  ),
                                ),
                              ],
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
        },
      ),
    );
  }
}
