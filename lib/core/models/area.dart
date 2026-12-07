/// 몸 부위 (발목, 무릎 등).
class Area {
  const Area({required this.id, required this.name});

  factory Area.fromJson(Map<String, dynamic> json) =>
      Area(id: json['id'] as String, name: json['name'] as String);

  final String id;
  final String name;
}

/// 부위별 컨디션. 서버 쿼리의 stiff / pain에 대응한다.
enum Condition {
  ok('괜찮아요', '평소와 같아요'),
  stiff('뻐근해요', '뻣뻣하거나 피곤하고, 움직이면 풀려요'),
  pain('아파요', '움직일 때 아프거나 붓거나 불안정해요');

  const Condition(this.label, this.hint);

  final String label;
  final String hint;
}
