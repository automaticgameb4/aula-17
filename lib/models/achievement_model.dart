class Achievement {
  final String id;
  final String title;
  final String description;
  final String icon;
  final int requiredXp;
  final bool isUnlocked;

  Achievement({
    required this.id,
    required this.title,
    required this.description,
    required this.icon,
    this.requiredXp = 0,
    this.isUnlocked = false,
  });

  static List<Achievement> getAchievements() {
    return [
      Achievement(
        id: 'first_steps',
        title: 'Primeiros Passos',
        description: 'Responda 10 questões',
        icon: '🌟',
      ),
      Achievement(
        id: 'perfect_score',
        title: 'Perfeição',
        description: 'Acertar 10 questões seguidas',
        icon: '🏆',
      ),
      Achievement(
        id: 'scholar',
        title: 'Estudioso',
        description: 'Estude 7 dias seguidos',
        icon: '📚',
      ),
      Achievement(
        id: 'matemaster',
        title: 'Mestre da Matemática',
        description: 'Acertar 50 questões de matemática',
        icon: '🧮',
      ),
      Achievement(
        id: 'redaction_pro',
        title: 'Redator Pro',
        description: 'Fazer 5 redações corrigidas pela IA',
        icon: '✍️',
      ),
      Achievement(
        id: 'level_5',
        title: 'Nível 5',
        description: 'Alcançar o nível 5',
        icon: '⭐',
      ),
      Achievement(
        id: 'level_10',
        title: 'Nível 10',
        description: 'Alcançar o nível 10',
        icon: '⭐⭐',
      ),
      Achievement(
        id: 'level_20',
        title: 'Nível 20',
        description: 'Alcançar o nível 20 - Mestre ENEM',
        icon: '👑',
      ),
    ];
  }
}