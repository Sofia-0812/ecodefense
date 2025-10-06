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
      }

      _showSuccessSnackBar('Alterações salvas com sucesso!');

     // Fecha a tela após mostrar o SnackBar
      Future.delayed(const Duration(milliseconds: 500), () {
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
              ? Icon(prefixIcon, 
                  color: const Color.fromARGB(255, 68, 145, 111),
                  size: isSmallScreen ? 20 : 24)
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
            borderSide: const BorderSide(
              color: Colors.red,
              width: 2,
            ),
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
      color: Colors.black54, // Fundo escurecido opaco
      child: Center(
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
              // Header com botão fechar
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

              // Formulário com scroll dentro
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
                            if (!RegExp(r'^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$')
                                .hasMatch(value)) {
                              return 'Por favor, digite um email válido';
                            }
                            return null;
                          },
                        ),
                        
                        _buildTextField(
                          controller: _novaSenhaController,
                          label: 'Nova Senha (opcional)',
                          hint: 'Mínimo de 6 caracteres',
                          prefixIcon: Icons.lock,
                          obscureText: true,
                          validator: (value) {
                            if (value != null && value.isNotEmpty && value.length < 6) {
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
                            if (_novaSenhaController.text.isNotEmpty) {
                              if (value != _novaSenhaController.text) {
                                return 'As senhas não coincidem';
                              }
                            }
                            return null;
                          },
                        ),
                        
                        SizedBox(height: isSmallScreen ? 16 : 20),
                        
                        // Botão salvar
                        SizedBox(
                          width: double.infinity,
                          height: isSmallScreen ? 45 : 50,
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