import 'dart:convert';
import 'package:dio/dio.dart';
import 'models.dart';

class PlanRepository {
  final Dio _dio;
  final List<PlanModel> _cachedPlans = [];

  PlanRepository(this._dio);

  List<PlanModel> get cachedPlans => List.unmodifiable(_cachedPlans);

  Future<List<PlanModel>> fetchPlans({bool forceRefresh = false}) async {
    if (_cachedPlans.isNotEmpty && !forceRefresh) {
      return _cachedPlans;
    }
    try {
      final response = await _dio.get(
        'plans',
        options: Options(responseType: ResponseType.plain),
      );
      List<PlanModel> fetched = [];
      
      if (response.data is String) {
        String rawBody = (response.data as String).trim();
        if (rawBody.isNotEmpty) {
          if (!rawBody.startsWith('[')) {
            rawBody = '[$rawBody]';
          }
          final decoded = json.decode(rawBody);
          if (decoded is List) {
            fetched = decoded.map((item) => PlanModel.fromJson(item)).toList();
          }
        }
      }

      if (fetched.isEmpty) {
        fetched = _getFallbackPlans();
      }
      _cachedPlans.clear();
      _cachedPlans.addAll(fetched);
      return _cachedPlans;
    } catch (e) {
      if (_cachedPlans.isEmpty) {
        _cachedPlans.addAll(_getFallbackPlans());
      }
      return _cachedPlans;
    }
  }

  Future<PlanModel> createPlan(PlanModel plan) async {
    try {
      await _dio.post('plans', data: plan.toJson());
    } catch (_) {}
    
    final newPlan = plan.id.isEmpty
        ? plan.copyWith(id: DateTime.now().millisecondsSinceEpoch.toString())
        : plan;
    
    _cachedPlans.insert(0, newPlan);
    return newPlan;
  }

  Future<PlanModel> updatePlan(PlanModel plan) async {
    try {
      await _dio.put('plans/${plan.id}', data: plan.toJson());
    } catch (_) {}

    final index = _cachedPlans.indexWhere((p) => p.id == plan.id);
    if (index != -1) {
      _cachedPlans[index] = plan;
    }
    return plan;
  }

  Future<void> deletePlan(String id) async {
    try {
      await _dio.delete('plans/$id');
    } catch (_) {}

    _cachedPlans.removeWhere((p) => p.id == id);
  }

  List<PlanModel> _getFallbackPlans() {
    return [
      const PlanModel(
        id: '1',
        name: 'Full Body Sculpt',
        description: 'A comprehensive full body strength and conditioning plan designed for overall fitness.',
        exercises: [
          ExerciseModel(id: 'f1', name: 'Push Up', muscleGroup: 'Chest', sets: 3, reps: 10),
          ExerciseModel(id: 'f2', name: 'Squat', muscleGroup: 'Legs', sets: 3, reps: 15),
        ],
      ),
      const PlanModel(
        id: '2',
        name: 'Upper Body Power',
        description: 'Targeted upper body workout focusing on chest, back, shoulders, and arms.',
        exercises: [
          ExerciseModel(id: 'u1', name: 'Bench Press', muscleGroup: 'Chest', sets: 4, reps: 8),
          ExerciseModel(id: 'u2', name: 'Pull Up', muscleGroup: 'Back', sets: 3, reps: 6),
        ],
      ),
    ];
  }
}
