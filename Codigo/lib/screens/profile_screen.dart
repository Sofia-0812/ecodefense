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

  double _communityAverage = 0.5; // Começa em 50% por padrão
  bool _loadingAverage = true;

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

  // Métricas do quiz (vindas do Firestore)
  int _quizAnswered = 0;
  int _quizCorrect = 0;
  int _quizIncorrect = 0;
  bool _showMetrics = false;

  @override
  void initState() {
    super.initState();
    _nomeController = TextEditingController();
    _emailController = TextEditingController();
    _loadUserData();
    _calculateCommunityAverage();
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

    final doc = await _firestore.collection('users').doc(_currentUser!.uid).get();

    if (!doc.exists) {
      setState(() {
        _errorMessage = 'Dados do usuário não encontrados';
        _isLoading = false;
      });
      return;
    }

    final data = doc.data()!;
    _nomeController.text = data['name'] ?? '';

    if (data['quizMetrics'] != null) {
      final qm = Map<String, dynamic>.from(data['quizMetrics']);

      _quizAnswered  = qm['answered']  ?? 0;
      _quizCorrect   = qm['correct']   ?? 0;
      _quizIncorrect = qm['incorrect'] ?? 0;

      QuizMetrics.setFromFirebase(
        answered: _quizAnswered,
        correct: _quizCorrect,
        incorrect: _quizIncorrect,
      );
    } else {
      // fallback local (pouco provável, mas seguro)
      final local = QuizMetrics.getMetrics();

      _quizAnswered  = local['answered']!;
      _quizCorrect   = local['correct']!;
      _quizIncorrect = local['incorrect']!;
    }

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

      // Reautenticação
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
        ),
      ),
    );
  }

  Future<void> _calculateCommunityAverage() async {
    try {
      // Pega todos os usuários
      final snapshot = await _firestore.collection('users').get();
      
      double totalCorrect = 0;
      double totalAnswered = 0;

      for (var doc in snapshot.docs) {
        final data = doc.data();
        // Só conta se o usuário tiver jogado
        if (data['quizMetrics'] != null) {
          final qm = data['quizMetrics'];
          totalAnswered += (qm['answered'] ?? 0);
          totalCorrect += (qm['correct'] ?? 0);
        }
      }

      if (totalAnswered > 0) {
        setState(() {
          _communityAverage = totalCorrect / totalAnswered; // Ex: 0.65 (65%)
          _loadingAverage = false;
        });
      }
    } catch (e) {
      print("Erro ao calcular média: $e");
      setState(() => _loadingAverage = false);
    }
  }

  Widget _buildPerformanceBar() {
    // Sua porcentagem
    double myPercentage = 0.0;
    if (_quizAnswered > 0) {
      myPercentage = _quizCorrect / _quizAnswered;
    }

    // Cores
    final colorLow = Colors.redAccent;
    final colorMed = const Color.fromARGB(255, 200, 180, 50);
    final colorHigh = const Color.fromARGB(255, 129, 193, 97);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Expanded(
              child: Center(
                child: Text(
                  "Seu Desempenho vs. Comunidade",
                  style: TextStyle(
                    fontFamily: 'VT323',
                    fontSize: 18,
                    color: Colors.white,
                  ),
                ),
              ),
            ),
            if (_loadingAverage)
              const SizedBox(
                height: 18,
                width: 18,
                child: CircularProgressIndicator(strokeWidth: 2),
              ),
          ],
        ),
        const SizedBox(height: 12),
        LayoutBuilder(
          builder: (context, constraints) {
            final width = constraints.maxWidth;
            
            final myPos = (width * myPercentage).clamp(0.0, width - 16);
            
            final avgPos = (width * _communityAverage).clamp(0.0, width - 2);

            return Column(
              children: [
                SizedBox(
                  height: 45, 
                  child: Stack(
                    clipBehavior: Clip.none,
                    children: [
                      Positioned(
                        top: 15,
                        left: 0,
                        right: 0,
                        child: Container(
                          height: 12,
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(6),
                            gradient: LinearGradient(
                              colors: [colorLow, colorMed, colorHigh],
                              stops: const [0.2, 0.5, 0.9],
                            ),
                            border: Border.all(
                              color: const Color.fromARGB(255, 68, 145, 111),
                              width: 1.5,
                            ),
                          ),
                        ),
                      ),

                      Positioned(
                        left: avgPos - 10,
                        top: 18,
                        child: const Icon(
                          Icons.arrow_drop_up,
                          color: Colors.white,
                          size: 30,
                        ),
                      ),
                      Positioned(
                        left: avgPos - 10,
                        top: 40,
                        child: Text(
                          'MÉDIA(${(_communityAverage * 100).round()}%)',
                          style: TextStyle(
                            fontFamily: 'VT323',
                            fontSize: 15,
                            color: Colors.white,
                          ),
                        ),
                      ),

                      
                      Positioned(
                        left: myPos - 10,
                        top: 18,
                        child: const Icon(
                          Icons.arrow_drop_up,
                          color: Colors.white,
                          size: 30,
                        ),
                      ),
                      Positioned(
                        left: myPos - 10,
                        top: 40,
                        child: const Text(
                          'VOCÊ',
                          style: TextStyle(
                            fontFamily: 'VT323',
                            color: Colors.white,
                            fontSize: 15,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            );
          },
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final screenHeight = MediaQuery.of(context).size.height;
    final screenWidth = MediaQuery.of(context).size.width;
    final isSmallScreen = screenHeight < 700;

    return Dialog(
      backgroundColor: Colors.transparent,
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
                ),
                child: Column(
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
                            children: [
                              if (_errorMessage.isNotEmpty)
                                Text(
                                  _errorMessage,
                                  style: const TextStyle(color: Colors.red),
                                ),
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
                                    return 'Nome muito curto';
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
                                    return 'Digite seu email';
                                  }
                                  if (!RegExp(
                                    r'^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$',
                                  ).hasMatch(value)) {
                                    return 'Email inválido';
                                  }
                                  return null;
                                },
                              ),
                              _buildTextField(
                                controller: _senhaAtualController,
                                label: 'Senha Atual',
                                hint: 'Obrigatória se alterar email/senha',
                                prefixIcon: Icons.lock_outline,
                                obscureText: true,
                              ),
                              _buildTextField(
                                controller: _novaSenhaController,
                                label: 'Nova Senha (opcional)',
                                prefixIcon: Icons.lock,
                                obscureText: true,
                              ),
                              _buildTextField(
                                controller: _confirmarSenhaController,
                                label: 'Confirmar Nova Senha',
                                prefixIcon: Icons.lock_outline,
                                obscureText: true,
                                validator: (value) {
                                  if (_novaSenhaController.text.isNotEmpty &&
                                      value != _novaSenhaController.text) {
                                    return 'Senhas não coincidem';
                                  }
                                  return null;
                                },
                              ),
                              SizedBox(height: isSmallScreen ? 16 : 20),
                              // Botão de métricas
                              SizedBox(
                                width: double.infinity,
                                child: OutlinedButton(
                                  onPressed: () {
                                    setState(() {
                                      _showMetrics = !_showMetrics;
                                    });
                                  },
                                  style: OutlinedButton.styleFrom(
                                    side: const BorderSide(
                                      color: Color.fromARGB(255, 68, 145, 111),
                                      width: 2,
                                    ),
                                    backgroundColor: Colors.white,
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(12),
                                    ),
                                  ),
                                  child: Text(
                                    _showMetrics
                                        ? 'Fechar suas métricas'
                                        : 'Suas métricas',
                                    style: TextStyle(
                                      fontFamily: 'VT323',
                                      fontSize: isSmallScreen ? 18 : 20,
                                      color: const Color.fromARGB(
                                        255,
                                        68,
                                        145,
                                        111,
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                              if (_showMetrics)
                              Column( 
                                children: [
                                
                                  Padding(
                                    padding: const EdgeInsets.only(top: 12),
                                    child: Row(
                                      children: [
                                        Expanded(
                                          child: _metricCard(
                                            Icons.help_outline,
                                            'Perguntas',
                                            '$_quizAnswered',
                                            Colors.white,
                                            const Color.fromARGB(255, 68, 145, 111),
                                          ),
                                        ),
                                        Expanded(
                                          child: _metricCard(
                                            Icons.check,
                                            'Acertos',
                                            '$_quizCorrect',
                                            Colors.white,
                                            const Color.fromARGB(255, 129, 193, 97),
                                          ),
                                        ),
                                        Expanded(
                                          child: _metricCard(
                                            Icons.percent,
                                            'Acerto %',
                                            _quizAnswered > 0
                                                ? '${((_quizCorrect * 100) / _quizAnswered).round()}%'
                                                : '—',
                                            Colors.white,
                                            const Color.fromARGB(255, 68, 145, 111),
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                  const SizedBox(height: 20),
                                  _buildPerformanceBar(),
                                  const SizedBox(height: 20),
                                ],
                              ),
                              SizedBox(height: isSmallScreen ? 16 : 20),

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

  Widget _metricCard(
    IconData icon,
    String label,
    String value,
    Color textColor,
    Color bgColor,
  ) {
    final isSmallScreen = MediaQuery.of(context).size.height < 700;
    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 8),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(12),
          color: bgColor,
        ),
        child: Column(
          children: [
            Icon(icon, color: textColor, size: isSmallScreen ? 18 : 20),
            const SizedBox(height: 8),
            Text(
              label,
              style: TextStyle(
                fontFamily: 'VT323',
                fontSize: isSmallScreen ? 12 : 14,
                color: textColor,
              ),
            ),
            const SizedBox(height: 6),
            Text(
              value,
              style: TextStyle(
                fontFamily: 'VT323',
                fontSize: isSmallScreen ? 14 : 16,
                fontWeight: FontWeight.w700,
                color: textColor,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
