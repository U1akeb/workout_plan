import 'package:flutter_test/flutter_test.dart';
import 'package:dio/dio.dart';
import 'package:workout_plan/models.dart';
import 'package:workout_plan/repositories.dart';
import 'package:workout_plan/main.dart';
import 'package:workout_plan/screens.dart';

class FakeDio extends Fake implements Dio {}

class FakePlanRepository extends PlanRepository {
  FakePlanRepository() : super(FakeDio());

  @override
  Future<List<PlanModel>> fetchPlans({bool forceRefresh = false}) async {
    return const [];
  }
}

void main() {
  testWidgets('App smoke test - verifies plan list screen bootstrap', (WidgetTester tester) async {
    final planRepository = FakePlanRepository();

    await tester.pumpWidget(
      MyApp(planRepository: planRepository),
    );

    // Let the first frame render
    await tester.pump();

    expect(find.byType(PlanListScreen), findsOneWidget);
  });
}
