class UserModel {
  final String id;
  final String name;
  final String nickname;
  final String email;
  final String phone;
  int xp;
  int level;
  int totalInteractions;

  UserModel({
    required this.id,
    required this.name,
    required this.nickname,
    required this.email,
    required this.phone,
    this.xp = 0,
    this.level = 1,
    this.totalInteractions = 0,
  });

  int get nextLevelXp => level * 100;

  void addXp(int amount) {
    xp += amount;
    while (xp >= nextLevelXp) {
      xp -= nextLevelXp;
      level++;
    }
  }
}