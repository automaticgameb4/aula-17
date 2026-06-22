import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/user_model.dart';
import 'home_screen.dart';

class RegisterScreen extends StatefulWidget {
  const RegisterScreen({super.key});

  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _nicknameController = TextEditingController();
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _phoneController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();
  final TextEditingController _confirmPasswordController = TextEditingController();
  bool _isLoading = false;
  bool _obscurePassword = true;
  bool _acceptTerms = false;

  Future<void> _register() async {
    if (_nameController.text.isEmpty ||
        _nicknameController.text.isEmpty ||
        _emailController.text.isEmpty ||
        _phoneController.text.isEmpty ||
        _passwordController.text.isEmpty) {
      _showSnackBar('Preencha todos os campos!');
      return;
    }

    if (_passwordController.text != _confirmPasswordController.text) {
      _showSnackBar('As senhas não coincidem!');
      return;
    }

    if (_passwordController.text.length < 4) {
      _showSnackBar('A senha deve ter pelo menos 4 caracteres!');
      return;
    }

    if (!_acceptTerms) {
      _showSnackBar('Você precisa aceitar os termos de uso!');
      return;
    }

    setState(() {
      _isLoading = true;
    });

    await Future.delayed(const Duration(seconds: 1));

    final user = UserModel(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      name: _nameController.text,
      nickname: _nicknameController.text,
      email: _emailController.text,
      phone: _phoneController.text,
      xp: 0,
      level: 1,
    );

    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt('xp', user.xp);
    await prefs.setInt('level', user.level);
    await prefs.setInt('interactions', user.totalInteractions);
    await prefs.setString('user_name', user.name);
    await prefs.setString('user_nickname', user.nickname);
    await prefs.setString('user_email', user.email);
    await prefs.setString('user_phone', user.phone);

    _showSnackBar('Conta criada com sucesso!');

    if (!mounted) return;
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(builder: (context) => HomeScreen(user: user)),
    );

    setState(() {
      _isLoading = false;
    });
  }

  void _showSnackBar(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: message.contains('sucesso') ? Colors.green : Colors.red,
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.white),
          onPressed: () => Navigator.pop(context),
        ),
        title: const Text(
          'Criar Conta',
          style: TextStyle(color: Colors.white),
        ),
        backgroundColor: Colors.transparent,
        elevation: 0,
      ),
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [Color(0xFF1A1A2E), Color(0xFF16213E)],
          ),
        ),
        child: SafeArea(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Icon(Icons.person_add, size: 60, color: Color(0xFF6C63FF)),
                const SizedBox(height: 16),
                const Text(
                  'Vamos começar!',
                  style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: Colors.white),
                ),
                const SizedBox(height: 8),
                const Text(
                  'Preencha os dados abaixo para criar sua conta',
                  style: TextStyle(color: Colors.white70),
                ),
                const SizedBox(height: 32),
                
                // Nome completo
                const Text('Nome completo', style: TextStyle(color: Colors.white70, fontSize: 14)),
                const SizedBox(height: 8),
                TextField(
                  controller: _nameController,
                  style: const TextStyle(color: Colors.white),
                  decoration: const InputDecoration(
                    hintText: 'João Silva',
                    hintStyle: TextStyle(color: Colors.white38),
                    prefixIcon: Icon(Icons.person_outline, color: Color(0xFF6C63FF)),
                  ),
                ),
                const SizedBox(height: 16),
                
                // Nickname
                const Text('Nickname', style: TextStyle(color: Colors.white70, fontSize: 14)),
                const SizedBox(height: 8),
                TextField(
                  controller: _nicknameController,
                  style: const TextStyle(color: Colors.white),
                  decoration: const InputDecoration(
                    hintText: 'joaosilva',
                    hintStyle: TextStyle(color: Colors.white38),
                    prefixIcon: Icon(Icons.tag, color: Color(0xFF6C63FF)),
                  ),
                ),
                const SizedBox(height: 16),
                
                // Email
                const Text('Email', style: TextStyle(color: Colors.white70, fontSize: 14)),
                const SizedBox(height: 8),
                TextField(
                  controller: _emailController,
                  style: const TextStyle(color: Colors.white),
                  keyboardType: TextInputType.emailAddress,
                  decoration: const InputDecoration(
                    hintText: 'joao@email.com',
                    hintStyle: TextStyle(color: Colors.white38),
                    prefixIcon: Icon(Icons.email_outlined, color: Color(0xFF6C63FF)),
                  ),
                ),
                const SizedBox(height: 16),
                
                // Telefone
                const Text('Telefone', style: TextStyle(color: Colors.white70, fontSize: 14)),
                const SizedBox(height: 8),
                TextField(
                  controller: _phoneController,
                  style: const TextStyle(color: Colors.white),
                  keyboardType: TextInputType.phone,
                  decoration: const InputDecoration(
                    hintText: '(11) 99999-9999',
                    hintStyle: TextStyle(color: Colors.white38),
                    prefixIcon: Icon(Icons.phone_outlined, color: Color(0xFF6C63FF)),
                  ),
                ),
                const SizedBox(height: 16),
                
                // Senha
                const Text('Senha', style: TextStyle(color: Colors.white70, fontSize: 14)),
                const SizedBox(height: 8),
                TextField(
                  controller: _passwordController,
                  obscureText: _obscurePassword,
                  style: const TextStyle(color: Colors.white),
                  decoration: InputDecoration(
                    hintText: 'mínimo 4 caracteres',
                    hintStyle: const TextStyle(color: Colors.white38),
                    prefixIcon: const Icon(Icons.lock_outline, color: Color(0xFF6C63FF)),
                    suffixIcon: IconButton(
                      icon: Icon(
                        _obscurePassword ? Icons.visibility_off : Icons.visibility,
                        color: Colors.white70,
                      ),
                      onPressed: () {
                        setState(() {
                          _obscurePassword = !_obscurePassword;
                        });
                      },
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                
                // Confirmar senha
                const Text('Confirmar senha', style: TextStyle(color: Colors.white70, fontSize: 14)),
                const SizedBox(height: 8),
                TextField(
                  controller: _confirmPasswordController,
                  obscureText: true,
                  style: const TextStyle(color: Colors.white),
                  decoration: const InputDecoration(
                    hintText: 'digite a senha novamente',
                    hintStyle: TextStyle(color: Colors.white38),
                    prefixIcon: Icon(Icons.lock_outline, color: Color(0xFF6C63FF)),
                  ),
                ),
                const SizedBox(height: 24),
                
                // Termos
                Row(
                  children: [
                    Checkbox(
                      value: _acceptTerms,
                      onChanged: (value) {
                        setState(() {
                          _acceptTerms = value ?? false;
                        });
                      },
                      activeColor: const Color(0xFF6C63FF),
                      checkColor: Colors.white,
                    ),
                    Expanded(
                      child: RichText(
                        text: TextSpan(
                          children: [
                            const TextSpan(
                              text: 'Eu concordo com os ',
                              style: TextStyle(color: Colors.white70),
                            ),
                            TextSpan(
                              text: 'Termos de Uso',
                              style: const TextStyle(color: Color(0xFF6C63FF)),
                            ),
                            const TextSpan(
                              text: ' e ',
                              style: TextStyle(color: Colors.white70),
                            ),
                            TextSpan(
                              text: 'Política de Privacidade',
                              style: const TextStyle(color: Color(0xFF6C63FF)),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 24),
                
                // Botão Registrar
                ElevatedButton(
                  onPressed: _isLoading ? null : _register,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF6C63FF),
                    minimumSize: const Size(double.infinity, 50),
                  ),
                  child: _isLoading
                      ? const SizedBox(
                          height: 20,
                          width: 20,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            valueColor: AlwaysStoppedAnimation(Colors.white),
                          ),
                        )
                      : const Text('CRIAR CONTA', style: TextStyle(fontWeight: FontWeight.bold)),
                ),
                const SizedBox(height: 16),
                
                // Link para login
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Text('Já tem uma conta? ', style: TextStyle(color: Colors.white70)),
                    TextButton(
                      onPressed: () {
                        Navigator.pop(context);
                      },
                      style: TextButton.styleFrom(
                        foregroundColor: const Color(0xFF6C63FF),
                      ),
                      child: const Text('Fazer login'),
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