import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/user_model.dart';

class HomeScreen extends StatefulWidget {
  final UserModel user;
  const HomeScreen({super.key, required this.user});
  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  late UserModel _user;
  final List<Map<String, String>> _messages = [];
  final TextEditingController _messageController = TextEditingController();
  bool _isLoading = false;
  bool _waitingAnswer = false;
  String _correctAnswer = '';
  
  String _currentSubject = '';
  int _questionIndex = 0;

  final Map<String, List<Map<String, String>>> _quizzesBySubject = {
    'matemática': [
      {'q': '📐 MATEMÁTICA\nQuanto é 30% de 200?\n\nA) 30\nB) 40\nC) 50\nD) 60', 'a': 'D'},
      {'q': '📐 MATEMÁTICA\nRaiz quadrada de 144?\n\nA) 10\nB) 11\nC) 12\nD) 13', 'a': 'C'},
      {'q': '📐 MATEMÁTICA\n5 operários fazem muro em 8 dias. 10 operários fazem em quantos?\n\nA) 2\nB) 3\nC) 4\nD) 5', 'a': 'C'},
    ],
    'português': [
      {'q': '📖 PORTUGUÊS\n"Morri de rir" é qual figura?\n\nA) Metáfora\nB) Ironia\nC) Hipérbole\nD) Antítese', 'a': 'C'},
      {'q': '📖 PORTUGUÊS\n"O sol brilhava, mas seu coração estava na escuridão."\nQual figura?\n\nA) Metáfora\nB) Antítese\nC) Ironia\nD) Eufemismo', 'a': 'B'},
    ],
    'história': [
      {'q': '🏛️ HISTÓRIA\nQuem proclamou a República?\n\nA) D. Pedro II\nB) Getúlio Vargas\nC) Deodoro da Fonseca\nD) Tiradentes', 'a': 'C'},
      {'q': '🏛️ HISTÓRIA\nEra Vargas começou em que ano?\n\nA) 1920\nB) 1930\nC) 1940\nD) 1950', 'a': 'B'},
    ],
    'geografia': [
      {'q': '🌎 GEOGRAFIA\nQual o maior bioma do Brasil?\n\nA) Cerrado\nB) Amazônia\nC) Caatinga\nD) Pantanal', 'a': 'B'},
      {'q': '🌎 GEOGRAFIA\nCapital da Austrália?\n\nA) Sydney\nB) Melbourne\nC) Canberra\nD) Brisbane', 'a': 'C'},
    ],
    'biologia': [
      {'q': '🔬 BIOLOGIA\nQual organela produz energia?\n\nA) Núcleo\nB) Mitocôndria\nC) Ribossomo\nD) Lisossomo', 'a': 'B'},
      {'q': '🔬 BIOLOGIA\nProcesso das plantas fazerem alimento?\n\nA) Respiração\nB) Fotossíntese\nC) Digestão\nD) Fermentação', 'a': 'B'},
    ],
    'física': [
      {'q': ' FÍSICA\nUnidade de força no SI?\n\nA) Joule\nB) Watt\nC) Newton\nD) Pascal', 'a': 'C'},
      {'q': '⚡ FÍSICA\nVelocidade da luz aprox?\n\nA) 300 km/s\nB) 300.000 km/s\nC) 3.000 km/s\nD) 30.000 km/s', 'a': 'B'},
    ],
    'química': [
      {'q': '🧪 QUÍMICA\nSímbolo do Ouro?\n\nA) Or\nB) Go\nC) Au\nD) Ag', 'a': 'C'},
      {'q': '🧪 QUÍMICA\npH da água pura?\n\nA) 5\nB) 7\nC) 9\nD) 0', 'a': 'B'},
    ],
  };

  @override
  void initState() {
    super.initState();
    _user = widget.user;
    _messages.add({
      'role': 'assistant',
      'content': 'Olá ${_user.nickname}! 👋\n\nEscolha uma matéria:\n\n📐 Matemática\n📖 Português\n🏛️ História\n🌎 Geografia\n🔬 Biologia\n⚡ Física\n🧪 Química\n\nDigite o nome da matéria!'
    });
  }

  void _addXp(int amount) async {
    setState(() => _user.addXp(amount));
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt('xp', _user.xp);
    await prefs.setInt('level', _user.level);
  }

  void _nextQuestion() {
    final questions = _quizzesBySubject[_currentSubject] ?? [];
    if (questions.isEmpty) return;
    
    if (_questionIndex >= questions.length) _questionIndex = 0;
    
    final quiz = questions[_questionIndex];
    setState(() {
      _waitingAnswer = true;
      _correctAnswer = quiz['a']!;
      _messages.add({'role': 'assistant', 'content': quiz['q']! + '\n\n(Digite A, B, C ou D)'});
    });
  }

  void _sendMessage(String userMessage) async {
    if (userMessage.trim().isEmpty) return;
    
    if (_waitingAnswer) {
      setState(() => _messages.add({'role': 'user', 'content': userMessage}));
      _checkAnswer(userMessage.toUpperCase().trim());
      return;
    }

    setState(() {
      _messages.add({'role': 'user', 'content': userMessage});
      _isLoading = true;
    });

    await Future.delayed(const Duration(milliseconds: 400));
    _handleCommand(userMessage.toLowerCase().trim());
    
    setState(() => _isLoading = false);
    _messageController.clear();
  }

  void _handleCommand(String cmd) {
    if (_quizzesBySubject.containsKey(cmd)) {
      _currentSubject = cmd;
      _questionIndex = 0;
      _nextQuestion();
    } else if (cmd == 'loja' || cmd == 'avatar') {
      _messages.add({'role': 'assistant', 'content': '🖼️ LOJA\nSeu XP: ${_user.xp}\n• Cool (50 XP)\n• Herói (100 XP)\nDigite "comprar [nome]"'});
    } else {
      _messages.add({'role': 'assistant', 'content': 'Matérias: Matemática, Português, História, Geografia, Biologia, Física, Química.\nDigite o nome para começar!'});
    }
  }

  void _checkAnswer(String userAnswer) {
    bool correct = userAnswer == _correctAnswer;
    
    if (correct) {
      _addXp(20);
      _questionIndex++;
      _messages.add({'role': 'assistant', 'content': '✅ CORRETO! +20 XP\nNível: ${_user.level} | XP: ${_user.xp}\n\nPróxima pergunta...'});
      Future.delayed(const Duration(milliseconds: 800), _nextQuestion);
    } else {
      _messages.add({'role': 'assistant', 'content': '❌ ERRADO!\nResposta correta: $_correctAnswer\n\nDigite outra matéria ou tente de novo.'});
      _waitingAnswer = false;
    }
    
    setState(() => _messageController.clear());
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('ENEM Prep AI'),
        backgroundColor: const Color(0xFF6C63FF),
        actions: [
          IconButton(icon: const Icon(Icons.shopping_bag), onPressed: () => _sendMessage('loja')),
        ],
      ),
      body: Container(
        color: const Color(0xFF1A1A2E),
        child: Column(
          children: [
            Container(
              padding: const EdgeInsets.all(12),
              color: const Color(0xFF2A2A3E),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text('Nível ${_user.level}', style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
                  Text('${_user.xp} XP', style: const TextStyle(color: Colors.amber, fontWeight: FontWeight.bold)),
                ],
              ),
            ),
            Expanded(
              child: ListView.builder(
                padding: const EdgeInsets.all(16),
                itemCount: _messages.length,
                itemBuilder: (context, index) {
                  final msg = _messages[index];
                  final isUser = msg['role'] == 'user';
                  return Align(
                    alignment: isUser ? Alignment.centerRight : Alignment.centerLeft,
                    child: Container(
                      margin: const EdgeInsets.symmetric(vertical: 5),
                      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                      decoration: BoxDecoration(
                        color: isUser ? const Color(0xFF6C63FF) : const Color(0xFF2A2A3E),
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Text(msg['content']!, style: const TextStyle(color: Colors.white)),
                    ),
                  );
                },
              ),
            ),
            if (_isLoading) const Padding(padding: EdgeInsets.all(8), child: CircularProgressIndicator()),
            Padding(
              padding: const EdgeInsets.all(16),
              child: Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: _messageController,
                      style: const TextStyle(color: Colors.white),
                      decoration: InputDecoration(
                        hintText: _waitingAnswer ? 'Digite A, B, C ou D...' : 'Digite a matéria...',
                        hintStyle: const TextStyle(color: Colors.white54),
                        filled: true,
                        fillColor: const Color(0xFF2A2A3E),
                        border: OutlineInputBorder(borderRadius: BorderRadius.circular(30), borderSide: BorderSide.none),
                      ),
                      onSubmitted: (_) => _sendMessage(_messageController.text),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Container(
                    decoration: BoxDecoration(color: const Color(0xFF6C63FF), borderRadius: BorderRadius.circular(30)),
                    child: IconButton(
                      icon: const Icon(Icons.send, color: Colors.white),
                      onPressed: () => _sendMessage(_messageController.text),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}