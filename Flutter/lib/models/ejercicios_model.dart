

class Exercise {

  final String id;

  final String name;

  final String bodyPart;

  final String target;

  final String equipment;

  final String gifUrl;

  final List<String> secondaryMuscles;

  final List<String> instructions;

  Exercise({
    required this.id,
    required this.name,
    required this.bodyPart,
    required this.target,
    required this.equipment,
    required this.gifUrl,
    required this.secondaryMuscles,
    required this.instructions,
  });

  // =========================
  // FROM JSON
  // =========================

  factory Exercise.fromJson(
      Map<String, dynamic> json,
      ) {

    return Exercise(
      id: json['id'] ?? '',

      name: json['name'] ?? '',

      bodyPart: json['bodyPart'] ?? '',

      target: json['target'] ?? '',

      equipment: json['equipment'] ?? '',

      gifUrl: json['gifUrl'] ?? '',

      secondaryMuscles:
      json['secondaryMuscles'] != null
          ? List<String>.from(
        json['secondaryMuscles'],
      )
          : [],

      instructions:
      json['instructions'] != null
          ? List<String>.from(
        json['instructions'],
      )
          : [],
    );
  }

  // =========================
  // TO JSON
  // =========================

  Map<String, dynamic> toJson() {

    return {
      'id': id,
      'name': name,
      'bodyPart': bodyPart,
      'target': target,
      'equipment': equipment,
      'gifUrl': gifUrl,
      'secondaryMuscles': secondaryMuscles,
      'instructions': instructions,
    };
  }

  // =========================
  // COPY WITH
  // =========================

  Exercise copyWith({
    String? id,
    String? name,
    String? bodyPart,
    String? target,
    String? equipment,
    String? gifUrl,
    List<String>? secondaryMuscles,
    List<String>? instructions,
  }) {

    return Exercise(
      id: id ?? this.id,
      name: name ?? this.name,
      bodyPart: bodyPart ?? this.bodyPart,
      target: target ?? this.target,
      equipment: equipment ?? this.equipment,
      gifUrl: gifUrl ?? this.gifUrl,
      secondaryMuscles:
      secondaryMuscles ??
          this.secondaryMuscles,
      instructions:
      instructions ??
          this.instructions,
    );
  }

  // =========================
  // TOSTRING
  // =========================

  @override
  String toString() {

    return '''
Exercise(
  id: $id,
  name: $name,
  bodyPart: $bodyPart,
  target: $target,
  equipment: $equipment
)
''';
  }

  // =========================
  // EQUALS
  // =========================

  @override
  bool operator ==(Object other) {

    if (identical(this, other)) {
      return true;
    }

    return other is Exercise &&
        other.id == id;
  }

  @override
  int get hashCode => id.hashCode;
}