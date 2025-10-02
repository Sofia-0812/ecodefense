import 'package:flutter/material.dart';

class PerfilScreen extends StatefulWidget {
  const PerfilScreen({super.key});

  @override
  State<PerfilScreen> createState() => _PerfilScreenState();
}

class _PerfilScreenState extends State<PerfilScreen> {
  final _formKey = GlobalKey<FormState>();

  late final TextEditingController _nomeController;
  late final TextEditingController _emailController;
  final _novaSenhaController = TextEditingController();
  final _confirmarSenhaController = TextEditingController();

  @override
  void initState() {
    super.initState();
    // Dados iniciais para demonstração
    const String nomeInicial = 'Usuário Teste';
    const String emailInicial = 'usuario@gmail.com';

    _nomeController = TextEditingController(text: nomeInicial);
    _emailController = TextEditingController(text: emailInicial);
  }

  @override
  void dispose() {
    _nomeController.dispose();
    _emailController.dispose();
    _novaSenhaController.dispose();
    _confirmarSenhaController.dispose();
    super.dispose();
  }

  void _onSaveChangesPressed() {
    if (_formKey.currentState!.validate()) {
      final novoNome = _nomeController.text;
      final novoEmail = _emailController.text;

      debugPrint('Salvando alterações...');
      debugPrint('Novo Nome: $novoNome');
      debugPrint('Novo Email: $novoEmail');

      if (_novaSenhaController.text.isNotEmpty) {
        final novaSenha = _novaSenhaController.text;
        debugPrint('Nova Senha: $novaSenha');
        // TODO: salvar nova senha no banco
      }

      // TODO: salvar nome e email no banco

      _showSuccessSnackBar('Alterações salvas com sucesso!');

      Future.delayed(const Duration(seconds: 2), () {
        if (mounted && Navigator.canPop(context)) {
          Navigator.of(context).pop();
        }
      });
    }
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

  Widget _buildTextField({
    required TextEditingController controller,
    required String label,
    String? hint, // Adicionado para consistência com LoginScreen
    bool obscureText = false,
    String? Function(String?)? validator,
    IconData? prefixIcon,
    TextInputType keyboardType = TextInputType.text,
  }) {
    return TextFormField(
      controller: controller,
      obscureText: obscureText,
      validator: validator,
      keyboardType: keyboardType,
      style: const TextStyle(
        fontFamily: 'VT323',
        fontSize: 20,
        color: Colors.black87,
      ),
      decoration: InputDecoration(
        labelText: label,
        hintText: hint, // Usando o novo parâmetro
        prefixIcon: prefixIcon != null
            ? Icon(prefixIcon, color: const Color.fromARGB(255, 68, 145, 111))
            : null,
        labelStyle: const TextStyle(
          fontFamily: 'VT323',
          fontSize: 18,
          color: Color.fromARGB(255, 68, 145, 111),
        ),
        hintStyle: const TextStyle( // Estilo do hint consistente
          fontFamily: 'VT323', 
          fontSize: 16, 
          color: Colors.grey
        ),
        filled: true,
        fillColor: Colors.white,
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 16,
          vertical: 14,
        ),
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
        errorStyle: const TextStyle(fontFamily: 'VT323', fontSize: 14),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;
    final isSmallScreen = size.height < 700;
    final double formPadding = isSmallScreen ? 20 : 24;
    final double buttonWidth = size.width * 0.7 > 250 ? 250 : size.width * 0.7; 
    final double buttonHeight = isSmallScreen ? 48 : 52;

    return Scaffold(
      backgroundColor: const Color.fromARGB(255, 146, 204, 220),
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20.0),
          child: Container(
            width: size.width * 0.9,
            constraints: const BoxConstraints(maxWidth: 400),
            decoration: BoxDecoration(
              color: Colors.white, 
              borderRadius: BorderRadius.circular(15),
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
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                  decoration: const BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.only(
                      topLeft: Radius.circular(12),
                      topRight: Radius.circular(12),
                    ),
                  ),
                  child: Row(
                    children: [
                      const SizedBox(width: 48), // espaço para balancear
                      Expanded(
                        child: Center(
                          child: Text(
                            'Perfil',
                            style: TextStyle(
                              fontFamily: 'VT323',
                              fontSize: isSmallScreen ? 24 : 28,
                              color: const Color.fromARGB(255, 129, 193, 97),
                            ),
                          ),
                        ),
                      ),                       
                      SizedBox(
                        width: 36.0,
                        height: 36.0, 
                        child: Container(
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: const Color.fromARGB(100, 231, 100, 100), 
                            border: Border.all(
                              color: const Color.fromARGB(255, 231, 10, 10), 
                              width: 1, 
                            ),
                          ),
                          child: IconButton(
                            iconSize: 20, 
                            icon: const Icon(
                              Icons.close,
                              color: Color.fromARGB(255, 231, 10, 10), 
                            ),
                            onPressed: () {
                              if (Navigator.canPop(context)) {
                                Navigator.of(context).pop();
                              }
                            },
                            padding: EdgeInsets.zero,
                          ),
                        ),
                      )
                ],
              ),
            ),
                Padding(
                  padding: EdgeInsets.all(formPadding), 
                  child: Form(
                    key: _formKey,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        _buildTextField(
                          controller: _nomeController,
                          label: 'Nome Completo',
                          prefixIcon: Icons.person,
                          hint: 'Seu nome completo',
                          validator: (value) {
                            if (value == null || value.trim().isEmpty) {
                              return 'Por favor, digite seu nome';
                            }
                            return null;
                          },
                        ),
                        const SizedBox(height: 16),
                        _buildTextField(
                          controller: _emailController,
                          label: 'Email',
                          prefixIcon: Icons.email,
                          keyboardType: TextInputType.emailAddress,
                          hint: 'Seu email de login',
                          validator: (value) {
                            if (value == null || value.trim().isEmpty) {
                              return 'Por favor, digite seu email';
                            }
                            if (!RegExp(r'^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$')
                                .hasMatch(value)) {
                              return 'Por favor, digite um email válido';
                            }
                            return null;
                          },
                        ),
                        const SizedBox(height: 24),
                        _buildTextField(
                          controller: _novaSenhaController,
                          label: 'Nova Senha (opcional)',
                          obscureText: true,
                          prefixIcon: Icons.lock_open,
                          hint: 'Mínimo de 6 caracteres',
                          validator: (value) {
                            if (value != null && value.isNotEmpty && value.length < 6) {
                              return 'A senha deve ter pelo menos 6 caracteres';
                            }
                            return null;
                          },
                        ),
                        const SizedBox(height: 16),
                        _buildTextField(
                          controller: _confirmarSenhaController,
                          label: 'Confirmar Nova Senha',
                          obscureText: true,
                          prefixIcon: Icons.lock,
                          hint: 'Repita a nova senha',
                          validator: (value) {
                            if (_novaSenhaController.text.isNotEmpty) {
                              if (value != _novaSenhaController.text) {
                                return 'As senhas não coincidem';
                              }
                            }
                            return null;
                          },
                        ),
                        const SizedBox(height: 24),

                       SizedBox(
                        width: buttonWidth, 
                        height: buttonHeight,
                        child: ElevatedButton(
                          onPressed: _onSaveChangesPressed,
                          style: ElevatedButton.styleFrom(
                            backgroundColor: const Color.fromARGB(255, 129, 193, 97),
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
                            'Salvar Alterações',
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
              ],
            ),
          ),
        ),
      ),
    );
  }
}