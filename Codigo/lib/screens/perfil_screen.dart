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

  // --- MUDANÇAS AQUI ---
  // NOVO: Variável de estado para guardar a senha atual que pode ser modificada.
  late String _senhaAtual;
  // NOVO: Controller para o campo de texto da senha atual.
  late TextEditingController _senhaAtualController;

  final _novaSenhaController = TextEditingController();
  final _confirmarNovaSenhaController = TextEditingController();

  bool _isSenhaVisivel = false;
  bool _isAlterandoSenha = false;

  // NOVO: Adicionamos o método initState para configurar o estado inicial.
  @override
  void initState() {
    super.initState();
    // Inicializamos a variável de estado com o valor que veio do widget.
    _senhaAtual = widget.senha;
    // Inicializamos o controller com o texto da senha atual.
    _senhaAtualController = TextEditingController(text: _senhaAtual);
  }

  @override
  void dispose() {
    // ALTERADO: Adicionamos o novo controller para ser limpo.
    _senhaAtualController.dispose();
    _novaSenhaController.dispose();
    _confirmarNovaSenhaController.dispose();
    super.dispose();
  }

  void _salvarNovaSenha() {
    if (_formKey.currentState!.validate()) {
      if (_novaSenhaController.text != _confirmarNovaSenhaController.text) {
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

      debugPrint('Nova senha salva com sucesso: ${_novaSenhaController.text}');
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Senha alterada com sucesso!',
            style: TextStyle(fontFamily: 'VT323', fontSize: 18),
          ),
          backgroundColor: Color.fromARGB(255, 68, 145, 111),
        ),
      );

      // --- MUDANÇAS AQUI ---
      // ALTERADO: Atualizamos o estado com a nova senha.
      setState(() {
        // 1. Atualiza nossa variável de estado.
        _senhaAtual = _novaSenhaController.text;
        // 2. Atualiza o texto que o controller está exibindo.
        _senhaAtualController.text = _senhaAtual;
        // 3. Esconde o formulário de alteração.
        _isAlterandoSenha = false;
        // 4. Limpa os campos de nova senha para a próxima vez.
        _novaSenhaController.clear();
        _confirmarNovaSenhaController.clear();
      });
    }
  }

  Widget _buildTextField({
    required TextEditingController controller,
    required String label,
    required String? Function(String?) validator,
  }) {
    // (Este widget auxiliar não precisou de alterações)
    return TextFormField(
      controller: controller,
      obscureText: true,
      validator: validator,
      style: const TextStyle(
        fontFamily: 'VT323',
        fontSize: 20,
        color: Colors.black87,
      ),
      decoration: InputDecoration(
        labelText: label,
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
        title: const Text(
          'Meu Perfil',
          style: TextStyle(
            fontFamily: 'VT323',
            fontSize: 28,
            color: Colors.white,
          ),
        ),
      ),
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16.0),
          child: Container(
            // ... (o resto da decoração do container não muda)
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
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                // ... (Avatar, Nome e Email não mudam)
                const CircleAvatar(
                  radius: 50,
                  backgroundColor: Color.fromARGB(255, 68, 145, 111),
                  child: Icon(Icons.person, size: 60, color: Colors.white),
                ),
                const SizedBox(height: 20),
                Text(
                  widget.nome,
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    fontFamily: 'VT323',
                    fontSize: 32,
                    color: Colors.black87,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  widget.email,
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    fontFamily: 'VT323',
                    fontSize: 20,
                    color: Colors.black54,
                  ),
                ),
                const SizedBox(height: 20),

                // --- MUDANÇAS AQUI ---
                // ALTERADO: Trocamos initialValue por controller.
                TextFormField(
                  controller:
                      _senhaAtualController, // Agora usamos o controller
                  readOnly: true,
                  obscureText: !_isSenhaVisivel,
                  style: const TextStyle(
                    fontFamily: 'VT323',
                    fontSize: 20,
                    color: Colors.black87,
                  ),
                  decoration: InputDecoration(
                    labelText: 'Senha Atual',
                    prefixIcon: const Icon(
                      Icons.lock_outline,
                      color: Color.fromARGB(255, 68, 145, 111),
                    ),
                    suffixIcon: IconButton(
                      icon: Icon(
                        _isSenhaVisivel
                            ? Icons.visibility_off
                            : Icons.visibility,
                        color: const Color.fromARGB(255, 68, 145, 111),
                      ),
                      onPressed: () {
                        setState(() {
                          _isSenhaVisivel = !_isSenhaVisivel;
                        });
                      },
                    ),
                    labelStyle: const TextStyle(
                      fontFamily: 'VT323',
                      fontSize: 18,
                      color: Color.fromARGB(255, 68, 145, 111),
                    ),
                    filled: true,
                    fillColor: Colors.grey[200],
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(8),
                    ),
                  ),
                ),
                const SizedBox(height: 30),

                // O resto do código para a seção de alteração e botões permanece o mesmo...
                if (_isAlterandoSenha)
                  Form(
                    key: _formKey,
                    child: Column(
                      children: [
                        _buildTextField(
                          controller: _novaSenhaController,
                          label: 'Nova Senha',
                          validator: (value) {
                            if (value == null || value.isEmpty)
                              return 'Digite a nova senha';
                            if (value.length < 6)
                              return 'Mínimo de 6 caracteres';
                            return null;
                          },
                        ),
                        const SizedBox(height: 16),
                        _buildTextField(
                          controller: _confirmarNovaSenhaController,
                          label: 'Confirmar Nova Senha',
                          validator: (value) {
                            if (value == null || value.isEmpty)
                              return 'Confirme a nova senha';
                            return null;
                          },
                        ),
                        const SizedBox(height: 20),
                        Row(
                          children: [
                            Expanded(
                              child: ElevatedButton(
                                onPressed: () =>
                                    setState(() => _isAlterandoSenha = false),
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: Colors.grey,
                                ),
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
                                onPressed: _salvarNovaSenha,
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: const Color.fromARGB(
                                    255,
                                    129,
                                    193,
                                    97,
                                  ),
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
                        const SizedBox(height: 20),
                      ],
                    ),
                  ),

                if (!_isAlterandoSenha)
                  Column(
                    children: [
                      SizedBox(
                        width: double.infinity,
                        height: 50,
                        child: ElevatedButton(
                          onPressed: () {
                            setState(() {
                              _isAlterandoSenha = true;
                            });
                          },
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
                            'Alterar Senha',
                            style: TextStyle(
                              fontFamily: 'VT323',
                              fontSize: 24,
                              color: Colors.white,
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(height: 16),
                      SizedBox(
                        width: double.infinity,
                        height: 50,
                        child: ElevatedButton(
                          onPressed: () {
                            if (Navigator.canPop(context))
                              Navigator.of(context).pop();
                          },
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
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
/*
void main() {
  // A função runApp inicia o aplicativo com o Widget fornecido
  runApp(const TestePerfilApp());
}

class TestePerfilApp extends StatelessWidget {
  const TestePerfilApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      // Título do aplicativo (visível na multitarefa do celular)
      title: 'Teste de Perfil',

      // Remove a faixa de "Debug" no canto da tela
      debugShowCheckedModeBanner: false,

      // Define o tema do aplicativo. É importante definir a fonte aqui
      // para que ela seja aplicada corretamente na sua página.
      theme: ThemeData(
        fontFamily: 'VT323', // Garante que a fonte VT323 esteja disponível
        primarySwatch: Colors.green, // Cor primária geral
      ),

      // Define a tela inicial do nosso app de teste
      home: const PerfilUsuarioPage(
        // Aqui nós fornecemos os dados fictícios (mock data)
        // que a sua página precisa para ser construída.
        nome: 'Usuário de Teste',
        email: 'teste@email.com',
        senha: 'senha123',
      ),
    );
  }
}*/
