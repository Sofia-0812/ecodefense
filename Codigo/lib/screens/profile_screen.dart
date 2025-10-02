import 'package:flutter/material.dart';


class PerfilScreen extends StatefulWidget {
  const PerfilScreen({super.key});

  @override
  State<PerfilScreen> createState() => _PerfilScreenState();
}

class _PerfilScreenState extends State<PerfilScreen> {
  final _formKey = GlobalKey<FormState>();

  // --- ALTERAÇÃO: Adicionados controladores para nome e email ---
  late final TextEditingController _nomeController;
  late final TextEditingController _emailController;
  final _novaSenhaController = TextEditingController();
  final _confirmarSenhaController = TextEditingController();

  // --- NOVO: Método initState para inicializar os dados ---
  @override
  void initState() {
    super.initState();
    // Dados de exemplo do usuário. Numa app real, viriam do login.
    const String nomeInicial = 'Usuário Teste';
    const String emailInicial = 'usuario@gmail.com';

    // Inicializa os controladores com os dados do usuário
    _nomeController = TextEditingController(text: nomeInicial);
    _emailController = TextEditingController(text: emailInicial);
  }

  @override
  void dispose() {
    // --- ALTERAÇÃO: Fazer dispose dos novos controladores ---
    _nomeController.dispose();
    _emailController.dispose();
    _novaSenhaController.dispose();
    _confirmarSenhaController.dispose();
    super.dispose();
  }

  // --- ALTERAÇÃO: Função renomeada e com lógica atualizada ---
  void _onSaveChangesPressed() {
    // Verifica se o formulário é válido (nome, email e senhas, se preenchidas)
    if (_formKey.currentState!.validate()) {
      // Lógica para salvar os dados
      final novoNome = _nomeController.text;
      final novoEmail = _emailController.text;
      
      debugPrint('Salvando alterações...');
      debugPrint('Novo Nome: $novoNome');
      debugPrint('Novo Email: $novoEmail');

      // --- ALTERAÇÃO: Lógica para senha opcional ---
      // Só tenta alterar a senha se o campo "Nova Senha" não estiver vazio.
      if (_novaSenhaController.text.isNotEmpty) {
        final novaSenha = _novaSenhaController.text;
        debugPrint('Nova Senha: $novaSenha');
        // TODO: Adicionar aqui a lógica para salvar a nova senha no banco de dados.
      }
      
      // TODO: Adicionar aqui a lógica para salvar o novo nome e email.

      _showSuccessSnackBar('Alterações salvas com sucesso!');

      Future.delayed(const Duration(seconds: 2), () {
        if (mounted && Navigator.canPop(context)) {
          Navigator.of(context).pop();
        }
      });
    }
  }

  // --- Os métodos de SnackBar e _buildTextField permanecem os mesmos ---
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
        prefixIcon: prefixIcon != null
            ? Icon(prefixIcon, color: const Color.fromARGB(255, 68, 145, 111))
            : null,
        labelStyle: const TextStyle(
          fontFamily: 'VT323',
          fontSize: 18,
          color: Color.fromARGB(255, 68, 145, 111),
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

  // O método _buildInfoField não é mais necessário, pode ser removido.

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black.withOpacity(0.5),
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20.0),
          child: Container(
            constraints: const BoxConstraints(maxWidth: 400),
            decoration: BoxDecoration(
              color: const Color.fromARGB(255, 190, 227, 237),
              borderRadius: BorderRadius.circular(15),
              border: Border.all(
                color: const Color.fromARGB(255, 68, 145, 111),
                width: 3,
              ),
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                  decoration: const BoxDecoration(
                    color: Color.fromARGB(255, 129, 193, 97),
                    borderRadius: BorderRadius.only(
                      topLeft: Radius.circular(12),
                      topRight: Radius.circular(12),
                    ),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text(
                        'Perfil',
                        style: TextStyle(
                            fontFamily: 'VT323',
                            fontSize: 28,
                            color: Colors.white),
                      ),
                      IconButton(
                        icon: const Icon(Icons.close, color: Colors.white),
                        onPressed: () {
                          if (Navigator.canPop(context)) {
                            Navigator.of(context).pop();
                          }
                        },
                      ),
                    ],
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.all(24.0),
                  child: Form(
                    key: _formKey,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        // --- ALTERAÇÃO: Campo Nome agora é editável ---
                        _buildTextField(
                          controller: _nomeController,
                          label: 'Nome Completo',
                          prefixIcon: Icons.person,
                          validator: (value) {
                            if (value == null || value.trim().isEmpty) {
                              return 'Por favor, digite seu nome';
                            }
                            return null;
                          },
                        ),
                        const SizedBox(height: 16),

                        // --- ALTERAÇÃO: Campo Email agora é editável ---
                        _buildTextField(
                          controller: _emailController,
                          label: 'Email',
                          prefixIcon: Icons.email,
                          keyboardType: TextInputType.emailAddress,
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

                        // --- ALTERAÇÃO: Validação de senha ajustada ---
                        _buildTextField(
                          controller: _novaSenhaController,
                          label: 'Nova Senha (opcional)',
                          obscureText: true,
                          prefixIcon: Icons.lock_open,
                          validator: (value) {
                            // Só valida o tamanho se algo for digitado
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
                          validator: (value) {
                            // Só valida a confirmação se a "Nova Senha" foi preenchida
                            if (_novaSenhaController.text.isNotEmpty) {
                              if (value != _novaSenhaController.text) {
                                return 'As senhas não coincidem';
                              }
                            }
                            return null;
                          },
                        ),
                        const SizedBox(height: 24),

                        // --- ALTERAÇÃO: Botão atualizado ---
                        ElevatedButton(
                          onPressed: _onSaveChangesPressed,
                          style: ElevatedButton.styleFrom(
                            backgroundColor:
                                const Color.fromARGB(255, 129, 193, 97),
                            padding: const EdgeInsets.symmetric(vertical: 14),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                              side: const BorderSide(
                                color: Color.fromARGB(255, 68, 145, 111),
                                width: 3,
                              ),
                            ),
                          ),
                          child: const Text(
                            'Salvar Alterações', // Texto do botão alterado
                            style: TextStyle(
                              fontFamily: 'VT323',
                              fontSize: 26,
                              color: Colors.white,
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