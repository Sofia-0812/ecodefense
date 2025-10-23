class EnemyData{

  final int id;
  final String name;
  final String comment;
  final int attack;
  final int health;
  final double attackSpeed;
  final double moveSpeed;
  final List<int> weakAgainst;

  EnemyData({
    required this.id,
    required this.name,
    required this.comment,
    required this.attack,
    required this.health,
    required this.attackSpeed,
    required this.moveSpeed,
    required this.weakAgainst,
  });

  factory EnemyData.fromJson(Map<String, dynamic> json) => EnemyData(
    id: json['id'],
    name: json['name'],
    comment: json['comment'],
    attack: json['attack'],
    health: json['health'],
    attackSpeed: (json['attackSpeed'] as num).toDouble(),
    moveSpeed: (json['moveSpeed'] as num).toDouble(),
    weakAgainst: List<int>.from(json['weakAgainst']),
  );
  
}
