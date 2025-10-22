class HeroData{

  final int id;
  final String name;
  final String comment;
  final int attack;
  final int health;
  final double attackSpeed;
  final int price;

  HeroData({
    required this.id,
    required this.name,
    required this.comment,
    required this.attack,
    required this.health,
    required this.attackSpeed,
    required this.price,
  });

  factory HeroData.fromJson(Map<String, dynamic> json) => HeroData(
    id: json['id'],
    name: json['name'],
    comment: json['comment'],
    attack: json['attack'],
    health: json['health'],
    attackSpeed: (json['attackSpeed'] as num).toDouble(),
    price: json['price'],
  );
  
}
