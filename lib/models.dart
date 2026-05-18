import 'package:equatable/equatable.dart';

class ExerciseModel extends Equatable {
  final String id;
  final String name;
  final String muscleGroup;
  final int sets;
  final int reps;

  const ExerciseModel({
    required this.id,
    required this.name,
    required this.muscleGroup,
    this.sets = 3,
    this.reps = 10,
  });

  ExerciseModel copyWith({
    String? id,
    String? name,
    String? muscleGroup,
    int? sets,
    int? reps,
  }) {
    return ExerciseModel(
      id: id ?? this.id,
      name: name ?? this.name,
      muscleGroup: muscleGroup ?? this.muscleGroup,
      sets: sets ?? this.sets,
      reps: reps ?? this.reps,
    );
  }

  factory ExerciseModel.fromJson(Map<String, dynamic> json) {
    return ExerciseModel(
      id: (json['id'] ?? '').toString(),
      name: json['name'] ?? '',
      muscleGroup: json['muscle_group'] ?? json['muscleGroup'] ?? 'General',
      sets: json['sets'] ?? 3,
      reps: json['reps'] ?? 10,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'muscle_group': muscleGroup,
      'sets': sets,
      'reps': reps,
    };
  }

  @override
  List<Object?> get props => [id, name, muscleGroup, sets, reps];
}

class PlanModel extends Equatable {
  final String id;
  final String name;
  final String description;
  final List<ExerciseModel> exercises;

  const PlanModel({
    required this.id,
    required this.name,
    this.description = '',
    required this.exercises,
  });

  PlanModel copyWith({
    String? id,
    String? name,
    String? description,
    List<ExerciseModel>? exercises,
  }) {
    return PlanModel(
      id: id ?? this.id,
      name: name ?? this.name,
      description: description ?? this.description,
      exercises: exercises ?? this.exercises,
    );
  }

  factory PlanModel.fromJson(Map<String, dynamic> json) {
    var rawExercises = json['exercises'] as List? ?? [];
    List<ExerciseModel> exerciseList = rawExercises.asMap().entries.map((entry) {
      final idx = entry.key;
      final e = entry.value;
      if (e is Map<String, dynamic>) {
        return ExerciseModel.fromJson(e);
      }
      return ExerciseModel(
        id: 'temp_${e.toString().hashCode}_$idx',
        name: e.toString(),
        muscleGroup: 'General',
      );
    }).toList();

    return PlanModel(
      id: (json['id'] ?? '').toString(),
      name: json['name'] ?? '',
      description: json['description'] ?? '',
      exercises: exerciseList,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'description': description,
      'exercises': exercises.map((e) => e.toJson()).toList(),
    };
  }

  @override
  List<Object?> get props => [id, name, description, exercises];
}

const List<ExerciseModel> defaultExerciseOptions = [
  ExerciseModel(id: '1', name: 'Push Up', muscleGroup: 'Chest'),
  ExerciseModel(id: '2', name: 'Pull Up', muscleGroup: 'Back'),
  ExerciseModel(id: '3', name: 'Squat', muscleGroup: 'Legs'),
  ExerciseModel(id: '4', name: 'Bench Press', muscleGroup: 'Chest'),
  ExerciseModel(id: '5', name: 'Deadlift', muscleGroup: 'Back'),
  ExerciseModel(id: '6', name: 'Plank', muscleGroup: 'Core'),
  ExerciseModel(id: '7', name: 'Bicep Curl', muscleGroup: 'Arms'),
];
