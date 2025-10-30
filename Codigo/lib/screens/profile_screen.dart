import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:ecodefense/screens/start_screen.dart';
import 'package:ecodefense/game/components/quiz_metrics.dart';

class PerfilScreen extends StatefulWidget {
  const PerfilScreen({super.key});

  @override
  State<PerfilScreen> createState() => _PerfilScreenState();
}

class _PerfilScreenState extends State<PerfilScreen> {
  final _formKey = GlobalKey<FormState>();

  late final TextEditingController _nomeController;
  late final TextEditingController _emailController;
  final _senhaAtualController = TextEditingController();
  final _novaSenhaController = TextEditingController();
  final _confirmarSenhaController = TextEditingController();

  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  bool _isLoading = true;
  String _errorMessage = '';
  User? _currentUser;
  // Quiz metrics (local)
  int _quizAnswered = 0;
  int _quizCorrect = 0;
  // int _quizIncorrect = 0; // not used for the compact view (we show percentage instead)
  bool _showMetrics = false;

  @override
  void initState() {
    super.initState();
    _nomeController = TextEditingController();
    _emailController = TextEditingController();
    _loadUserData();
    _loadQuizMetrics();
  }

  @override
  void dispose() {
    _nomeController.dispose();
    _emailController.dispose();
    _senhaAtualController.dispose();
    _novaSenhaController.dispose();
    _confirmarSenhaController.dispose();
    super.dispose();
  }

  Future<void> _loadUserData() async {
    try {
      setState(() {
        _isLoading = true;
        _errorMessage = '';
      });

      _currentUser = _auth.currentUser;
      if (_currentUser == null) {
        setState(() {
          _errorMessage = 'Usuário não autenticado';
          _isLoading = false;
        });
        return;
      }

      _emailController.text = _currentUser!.email ?? '';

      final doc = await _firestore
          .collection('users')
          .doc(_currentUser!.uid)
          .get();
      if (!doc.exists) {
        setState(() {
          _errorMessage = 'Dados do usuário não encontrados';
          _isLoading = false;
        });
        return;
      }

      final data = doc.data()!;
      _nomeController.text = data['name'] ?? '';

      setState(() {
        _isLoading = false;
      });
    } catch (e) {
      setState(() {
        _errorMessage = 'Erro ao carregar dados: $e';
        _isLoading = false;
      });
    }
  }

  Future<void> _loadQuizMetrics() async {
    try {
      final m = QuizMetrics.getMetrics();
      if (!mounted) return;
      setState(() {
        _quizAnswered = m['answered'] ?? 0;
        _quizCorrect = m['correct'] ?? 0;
      });
    } catch (e) {
      debugPrint('Erro carregando métricas do quiz: $e');
    }
  }

  Future<void> _onSaveChangesPressed() async {
    if (!_formKey.currentState!.validate()) return;

    final user = _auth.currentUser;
    if (user == null) return;

    final novoNome = _nomeController.text.trim();
    final novoEmail = _emailController.text.trim();
    final senhaAtual = _senhaAtualController.text.trim();
    final novaSenha = _novaSenhaController.text.trim();

    try {
      setState(() => _isLoading = true);

      // Reautenticação se alterar email ou senha
      if (novoEmail != user.email || novaSenha.isNotEmpty) {
        if (senhaAtual.isEmpty) {
          _showSnackBar(
            'Senha atual é necessária para alterar email/senha',
            isError: true,
          );
          setState(() => _isLoading = false);
          return;
        }

        final credential = EmailAuthProvider.credential(
          email: user.email!,
          password: senhaAtual,
        );
        await user.reauthenticateWithCredential(credential);
      }

      if (novaSenha.isNotEmpty) await user.updatePassword(novaSenha);

      await _firestore.collection('users').doc(user.uid).set({
        'name': novoNome,
        'email': novoEmail,
        'updatedAt': FieldValue.serverTimestamp(),
      }, SetOptions(merge: true));

      _senhaAtualController.clear();
      _novaSenhaController.clear();
      _confirmarSenhaController.clear();

      _showSnackBar('Alterações salvas com sucesso!');

      await _loadUserData();
    } on FirebaseAuthException catch (e) {
      String msg;
      switch (e.code) {
        case 'wrong-password':
          msg = 'Senha atual incorreta';
          break;
        case 'weak-password':
          msg = 'Nova senha muito fraca';
          break;
        case 'requires-recent-login':
          msg = 'Faça login novamente para alterar email/senha';
          break;
        case 'email-already-in-use':
          msg = 'Este email já está em uso';
          break;
        default:
          msg = e.message ?? 'Erro ao salvar alterações';
      }
      _showSnackBar(msg, isError: true);
    } catch (e) {
      _showSnackBar('Erro: $e', isError: true);
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  void _showSnackBar(String message, {bool isError = false}) {
    final screenHeight = MediaQuery.of(context).size.height;
    final isSmallScreen = screenHeight < 700;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          message,
          style: TextStyle(
            fontFamily: 'VT323',
            fontSize: isSmallScreen ? 16 : 18,
          ),
        ),
        backgroundColor: isError
            ? Colors.red
            : const Color.fromARGB(255, 129, 193, 97),
        behavior: SnackBarBehavior.floating,
        duration: const Duration(seconds: 2),
      ),
    );
  }

  Widget _buildTextField({
    required TextEditingController controller,
    required String label,
    String? hint,
    bool obscureText = false,
    String? Function(String?)? validator,
    IconData? prefixIcon,
    TextInputType keyboardType = TextInputType.text,
  }) {
    final isSmallScreen = MediaQuery.of(context).size.height < 700;
    return Container(
      margin: EdgeInsets.only(bottom: isSmallScreen ? 12 : 16),
      child: TextFormField(
        controller: controller,
        obscureText: obscureText,
        validator: validator,
        keyboardType: keyboardType,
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

  @override
  Widget build(BuildContext context) {
    final screenHeight = MediaQuery.of(context).size.height;
    final screenWidth = MediaQuery.of(context).size.width;
    final isSmallScreen = screenHeight < 700;

    return Material(
      color: Colors.black54,
      child: Center(
        child: _isLoading
            ? const CircularProgressIndicator()
            : Container(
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
                            'Perfil',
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
                            onTap: () {
                              if (Navigator.canPop(context)) {
                                Navigator.of(context).pop();
                              }
                            },
                            child: Container(
                              width: 32,
                              height: 32,
                              decoration: BoxDecoration(
                                color: const Color.fromARGB(255, 184, 129, 88),
                                borderRadius: BorderRadius.circular(16),
                                border: Border.all(
                                  color: const Color.fromARGB(255, 137, 83, 41),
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
                    Flexible(
                      child: SingleChildScrollView(
                        padding: EdgeInsets.all(isSmallScreen ? 16 : 20),
                        child: Form(
                          key: _formKey,
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              if (_errorMessage.isNotEmpty)
                                Container(
                                  width: double.infinity,
                                  margin: const EdgeInsets.only(bottom: 12),
                                  padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 12),
                                  decoration: BoxDecoration(
                                    color: Colors.red.shade100,
                                    borderRadius: BorderRadius.circular(8),
                                  ),
                                  child: Text(
                                    _errorMessage,
                                    style: const TextStyle(color: Colors.red),
                                  ),
                                ),
                              // metrics removed from here — replaced by a toggle button below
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
                                    return 'Por favor, digite um email válido';
                                  }
                                  return null;
                                },
                              ),
                              _buildTextField(
                                controller: _senhaAtualController,
                                label: 'Senha Atual',
                                hint: 'Obrigatória para alterar email/senha',
                                prefixIcon: Icons.lock_outline,
                                obscureText: true,
                              ),
                              _buildTextField(
                                controller: _novaSenhaController,
                                label: 'Nova Senha (opcional)',
                                hint: 'Mínimo de 6 caracteres',
                                prefixIcon: Icons.lock,
                                obscureText: true,
                                validator: (value) {
                                  if (value != null &&
                                      value.isNotEmpty &&
                                      value.length < 6) {
                                    return 'Senha deve ter pelo menos 6 caracteres';
                                  }
                                  return null;
                                },
                              ),
                              _buildTextField(
                                controller: _confirmarSenhaController,
                                label: 'Confirmar Nova Senha',
                                hint: 'Digite sua senha novamente',
                                prefixIcon: Icons.lock_outline,
                                obscureText: true,
                                validator: (value) {
                                  if (_novaSenhaController.text.isNotEmpty &&
                                      value != _novaSenhaController.text) {
                                    return 'As senhas não coincidem';
                                  }
                                  return null;
                                },
                              ),
                              SizedBox(height: isSmallScreen ? 16 : 20),

                              // Botão para abrir as métricas
                              SizedBox(
                                width: double.infinity,
                                child: OutlinedButton(
                                  onPressed: () {
                                    setState(() {
                                      _showMetrics = !_showMetrics;
                                    });
                                    if (_showMetrics) _loadQuizMetrics();
                                  },
                                  style: OutlinedButton.styleFrom(
                                    backgroundColor: Colors.white,
                                    side: const BorderSide(color: Color.fromARGB(255, 68, 145, 111), width: 2),
                                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                                    padding: const EdgeInsets.symmetric(vertical: 14),
                                  ),
                                  child: Text(
                                    _showMetrics ? 'Fechar suas métricas' : 'Suas métricas',
                                    style: TextStyle(
                                      fontFamily: 'VT323',
                                      fontSize: isSmallScreen ? 18 : 20,
                                      color: const Color.fromARGB(255, 68, 145, 111),
                                    ),
                                  ),
                                ),
                              ),
                              SizedBox(height: isSmallScreen ? 12 : 16),

                              if (_showMetrics)
                                Padding(
                                  padding: EdgeInsets.only(top: 12, bottom: isSmallScreen ? 12 : 16),
                                  child: Row(
                                    children: [
                                      Expanded(
                                        child: Card(
                                          elevation: 2,
                                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                                          child: Padding(
                                            padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 12),
                                            child: Column(
                                              mainAxisSize: MainAxisSize.min,
                                              children: [
                                                Icon(Icons.help_outline, color: const Color.fromARGB(255, 68, 145, 111), size: isSmallScreen ? 18 : 20),
                                                const SizedBox(height: 8),
                                                Text('Perguntas', style: TextStyle(fontFamily: 'VT323', fontSize: isSmallScreen ? 12 : 14, color: const Color.fromARGB(255, 68, 145, 111))),
                                                const SizedBox(height: 6),
                                                Text('$_quizAnswered', style: TextStyle(fontFamily: 'VT323', fontSize: isSmallScreen ? 14 : 16, fontWeight: FontWeight.w700)),
                                              ],
                                            ),
                                          ),
                                        ),
                                      ),
                                      SizedBox(width: isSmallScreen ? 8 : 12),
                                      Expanded(
                                        child: Card(
                                          elevation: 2,
                                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                                          child: Container(
                                            padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 12),
                                            decoration: BoxDecoration(borderRadius: BorderRadius.circular(12), color: const Color.fromARGB(255, 129, 193, 97)),
                                            child: Column(
                                              mainAxisSize: MainAxisSize.min,
                                              children: [
                                                Icon(Icons.check, color: Colors.white, size: isSmallScreen ? 18 : 20),
                                                const SizedBox(height: 8),
                                                Text('Acertos', style: TextStyle(fontFamily: 'VT323', fontSize: isSmallScreen ? 12 : 14, color: Colors.white)),
                                                const SizedBox(height: 6),
                                                Text('$_quizCorrect', style: TextStyle(fontFamily: 'VT323', fontSize: isSmallScreen ? 14 : 16, fontWeight: FontWeight.w700, color: Colors.white)),
                                              ],
                                            ),
                                          ),
                                        ),
                                      ),
                                      SizedBox(width: isSmallScreen ? 8 : 12),
                                      Expanded(
                                        child: Card(
                                          elevation: 2,
                                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                                          child: Container(
                                            padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 12),
                                            decoration: BoxDecoration(borderRadius: BorderRadius.circular(12), color: const Color.fromARGB(255, 68, 145, 111)),
                                            child: Column(
                                              mainAxisSize: MainAxisSize.min,
                                              children: [
                                                Icon(Icons.percent, color: Colors.white, size: isSmallScreen ? 18 : 20),
                                                const SizedBox(height: 8),
                                                Text('Acerto %', style: TextStyle(fontFamily: 'VT323', fontSize: isSmallScreen ? 12 : 14, color: Colors.white)),
                                                const SizedBox(height: 6),
                                                Text(
                                                  _quizAnswered > 0 ? '${((_quizCorrect * 100) / _quizAnswered).round()}%' : '—',
                                                  style: TextStyle(fontFamily: 'VT323', fontSize: isSmallScreen ? 14 : 16, fontWeight: FontWeight.w700, color: Colors.white),
                                                ),
                                              ],
                                            ),
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              
                              // Botão Salvar Alterações
                              SizedBox(
                                width: double.infinity,
                                height: isSmallScreen ? 45 : 50,
                                child: ElevatedButton(
                                  onPressed: _onSaveChangesPressed,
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
                                    'Salvar Alterações',
                                    style: TextStyle(
                                      fontFamily: 'VT323',
                                      fontSize: isSmallScreen ? 22 : 24,
                                      color: Colors.white,
                                    ),
                                  ),
                                ),
                              ),
                              
                              SizedBox(height: isSmallScreen ? 12 : 16),
                              
                              // Botão Sair
                              SizedBox(
                                width: double.infinity,
                                height: isSmallScreen ? 45 : 50,
                                child: ElevatedButton(
                                  onPressed: () async {
                                    await FirebaseAuth.instance.signOut();
                                    if (!mounted) return;
                                    Navigator.of(context).pushAndRemoveUntil(
                                      MaterialPageRoute(
                                        builder: (_) => const StartScreen(),
                                      ),
                                      (route) => false,
                                    );
                                  },
                                  style: ElevatedButton.styleFrom(
                                    backgroundColor: const Color.fromARGB(
                                      255,
                                      200,
                                      50,
                                      50,
                                    ),
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(12),
                                      side: const BorderSide(
                                        color: Color.fromARGB(255, 150, 20, 20),
                                        width: 3,
                                      ),
                                    ),
                                  ),
                                  child: Text(
                                    'Sair',
                                    style: TextStyle(
                                      fontFamily: 'VT323',
                                      fontSize: isSmallScreen ? 22 : 24,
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
                  ],
                ),
              ),
      ),
    );
  }
}