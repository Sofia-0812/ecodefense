import 'package:flutter/material.dart';

class PerfilUsuarioPage extends StatefulWidget {
  final String nome;
  final String email;
  final String senha;

  const PerfilUsuarioPage({
    super.key,
    required this.nome,
    required this.email,
    required this.senha,
  });

  @override
  State<PerfilUsuarioPage> createState() => _PerfilUsuarioPageState();
}

class _PerfilUsuarioPageState extends State<PerfilUsuarioPage> {
  final _formKey = GlobalKey<FormState>();

  late String _nomeAtual, _emailAtual, _senhaAtual;

  late TextEditingController _nomeController;
  late TextEditingController _emailController;
  final _novaSenhaController = TextEditingController();
  final _confirmarNovaSenhaController = TextEditingController();

  bool _isEditing = false;
  bool _isSenhaVisivel = false;

  @override
  void initState() {
    super.initState();
    _nomeAtual = widget.nome;
    _emailAtual = widget.email;
    _senhaAtual = widget.senha;

    _nomeController = TextEditingController(text: _nomeAtual);
    _emailController = TextEditingController(text: _emailAtual);
  }

  @override
  void dispose() {
    _nomeController.dispose();
    _emailController.dispose();
    _novaSenhaController.dispose();
    _confirmarNovaSenhaController.dispose();
    super.dispose();
  }

  // NOVO: Função para encapsular os dados e retornar à tela anterior.
  void _retornarDadosAtualizados() {
    final dadosAtualizados = {
      'nome': _nomeAtual,
      'email': _emailAtual,
      'senha': _senhaAtual,
    };
    Navigator.of(context).pop(dadosAtualizados);
  }

  void _salvarAlteracoes() {
    if (_formKey.currentState!.validate()) {
      if (_novaSenhaController.text.isNotEmpty &&
          _novaSenhaController.text != _confirmarNovaSenhaController.text) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text(
              'As novas senhas não coincidem!',
              style: TextStyle(fontFamily: 'VT323', fontSize: 18),
            ),
            backgroundColor: Colors.red,
          ),
        );
        return;
      }

      setState(() {
        _nomeAtual = _nomeController.text;
        _emailAtual = _emailController.text;
        if (_novaSenhaController.text.isNotEmpty) {
          _senhaAtual = _novaSenhaController.text;
        }
        _isEditing = false;
      });

      _novaSenhaController.clear();
      _confirmarNovaSenhaController.clear();

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Dados atualizados com sucesso!',
            style: TextStyle(fontFamily: 'VT323', fontSize: 18),
          ),
          backgroundColor: Color.fromARGB(255, 68, 145, 111),
        ),
      );
    }
  }

  Widget _buildTextField({
    required TextEditingController controller,
    required String label,
    required IconData icon,
    required String? Function(String?) validator,
    bool obscureText = false,
    TextInputType keyboardType = TextInputType.text,
  }) {
    // (Este widget não precisou de alterações)
    return Padding(
      padding: const EdgeInsets.only(bottom: 16.0),

      child: TextFormField(
        controller: controller,

        validator: validator,

        obscureText: obscureText,

        keyboardType: keyboardType,

        style: const TextStyle(
          fontFamily: 'VT323',
          fontSize: 20,
          color: Colors.black87,
        ),

        decoration: InputDecoration(
          labelText: label,

          prefixIcon: Icon(
            icon,
            color: const Color.fromARGB(255, 68, 145, 111),
          ),

          labelStyle: const TextStyle(
            fontFamily: 'VT323',
            fontSize: 18,
            color: Color.fromARGB(255, 68, 145, 111),
          ),

          filled: true,

          fillColor: Colors.white,

          border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),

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
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color.fromARGB(255, 146, 204, 220),
      appBar: AppBar(
        backgroundColor: const Color.fromARGB(255, 129, 193, 97),
        elevation: 10,
        shadowColor: Colors.black54,
        title: Text(
          _isEditing ? 'Editar Perfil' : _nomeAtual,
          style: const TextStyle(
            fontFamily: 'VT323',
            fontSize: 28,
            color: Colors.white,
          ),
        ),
        // ALTERADO: Botão de voltar explícito para retornar os dados
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.white),
          onPressed: _retornarDadosAtualizados,
        ),
      ),
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16.0),
          child: Container(
            width: MediaQuery.of(context).size.width * 0.9,
            constraints: const BoxConstraints(maxWidth: 420),
            padding: const EdgeInsets.all(24),
            decoration: BoxDecoration(
              color: Colors.white,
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
            child: _isEditing ? _buildEditView() : _buildDisplayView(),
          ),
        ),
      ),
    );
  }

  Widget _buildDisplayView() {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        _buildInfoRow(icon: Icons.email, label: 'Email', value: _emailAtual),
        const SizedBox(height: 16),
        // ALTERADO: Passamos a senha real para o widget, em vez de um texto fixo.
        _buildInfoRow(
          icon: Icons.lock,
          label: 'Senha',
          value: _senhaAtual,
          isPassword: true,
        ),
        const SizedBox(height: 30),
        SizedBox(
          width: double.infinity,
          height: 50,
          child: ElevatedButton(
            onPressed: () => setState(() => _isEditing = true),
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color.fromARGB(255, 129, 193, 97),
            ),
            child: const Text(
              'Alterar Dados',
              style: TextStyle(
                fontFamily: 'VT323',
                fontSize: 24,
                color: Colors.white,
              ),
            ),
          ),
        ),
        const SizedBox(height: 16),
        // ALTERADO: O botão "Sair" agora também retorna os dados atualizados.
        SizedBox(
          width: double.infinity,
          height: 50,
          child: ElevatedButton(
            onPressed: _retornarDadosAtualizados,
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color.fromARGB(255, 184, 129, 88),
            ),
            child: const Text(
              'Sair',
              style: TextStyle(
                fontFamily: 'VT323',
                fontSize: 24,
                color: Colors.white,
              ),
            ),
          ),
        ),
      ],
    );
  }

  // Widget para o MODO DE EDIÇÃO

  Widget _buildEditView() {
    return Form(
      key: _formKey,

      child: Column(
        mainAxisSize: MainAxisSize.min,

        children: [
          _buildTextField(
            controller: _nomeController,

            label: 'Nome Completo',

            icon: Icons.person,

            validator: (value) {
              if (value == null || value.isEmpty)
                return 'O nome não pode ser vazio.';

              return null;
            },
          ),

          _buildTextField(
            controller: _emailController,

            label: 'Email',

            icon: Icons.email,

            keyboardType: TextInputType.emailAddress,

            validator: (value) {
              if (value == null ||
                  !RegExp(
                    r'^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$',
                  ).hasMatch(value)) {
                return 'Digite um email válido.';
              }

              return null;
            },
          ),

          const Divider(height: 20, thickness: 1),

          // Campo para nova senha (opcional)
          _buildTextField(
            controller: _novaSenhaController,

            label: 'Nova Senha (opcional)',

            icon: Icons.lock_outline,

            obscureText: true,

            validator: (value) {
              if (value != null && value.isNotEmpty && value.length < 6) {
                return 'A senha deve ter no mínimo 6 caracteres.';
              }

              return null;
            },
          ),

          _buildTextField(
            controller: _confirmarNovaSenhaController,

            label: 'Confirmar Nova Senha',

            icon: Icons.lock,

            obscureText: true,

            validator: (value) {
              if (_novaSenhaController.text.isNotEmpty &&
                  value != _novaSenhaController.text) {
                return 'As senhas não coincidem.';
              }

              return null;
            },
          ),

          const SizedBox(height: 20),

          Row(
            children: [
              Expanded(
                child: ElevatedButton(
                  onPressed: () => setState(() => _isEditing = false),
                  style: ElevatedButton.styleFrom(backgroundColor: Colors.grey),
                  child: const Text(
                    'Cancelar',
                    style: TextStyle(
                      fontFamily: 'VT323',
                      fontSize: 18,
                      color: Colors.white,
                    ),
                  ),
                ),
              ),

              const SizedBox(width: 10),

              Expanded(
                child: ElevatedButton(
                  onPressed: _salvarAlteracoes,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color.fromARGB(255, 129, 193, 97),
                  ),
                  child: const Text(
                    'Salvar',
                    style: TextStyle(
                      fontFamily: 'VT323',
                      fontSize: 18,
                      color: Colors.white,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildInfoRow({
    required IconData icon,
    required String label,
    required String value,
    bool isPassword = false,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: const TextStyle(
            fontFamily: 'VT323',
            fontSize: 18,
            color: Color.fromARGB(255, 68, 145, 111),
          ),
        ),
        const SizedBox(height: 4),
        Row(
          children: [
            Icon(icon, color: Colors.grey[600], size: 20),
            const SizedBox(width: 12),
            // CORREÇÃO: Lógica para mostrar a senha ou os pontinhos.
            Expanded(
              child: Text(
                isPassword
                    ? (_isSenhaVisivel ? value : '•' * value.length)
                    : value,
                style: const TextStyle(
                  fontFamily: 'VT323',
                  fontSize: 22,
                  color: Colors.black87,
                ),
              ),
            ),
            if (isPassword)
              IconButton(
                icon: Icon(
                  _isSenhaVisivel ? Icons.visibility_off : Icons.visibility,
                  color: Colors.grey[600],
                ),
                onPressed: () =>
                    setState(() => _isSenhaVisivel = !_isSenhaVisivel),
              ),
          ],
        ),
        const Divider(height: 10),
      ],
    );
  }
}
