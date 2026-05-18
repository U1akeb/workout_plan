import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:dio/dio.dart';
import 'repositories.dart';
import 'blocs.dart';
import 'screens.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();

  final dio = Dio(
    BaseOptions(
      baseUrl: 'https://cab6c79ac438b63f37a5.free.beeceptor.com/',
      connectTimeout: const Duration(seconds: 10),
      receiveTimeout: const Duration(seconds: 10),
    ),
  );

  final planRepository = PlanRepository(dio);

  runApp(
    MyApp(planRepository: planRepository),
  );
}

class MyApp extends StatelessWidget {
  final PlanRepository planRepository;

  const MyApp({
    super.key,
    required this.planRepository,
  });

  @override
  Widget build(BuildContext context) {
    return RepositoryProvider<PlanRepository>.value(
      value: planRepository,
      child: BlocProvider<PlanBloc>(
        create: (context) => PlanBloc(planRepository)..add(const LoadPlans()),
        child: MaterialApp(
          title: 'Workout Planner',
          debugShowCheckedModeBanner: false,
          theme: ThemeData(
            useMaterial3: true,
            brightness: Brightness.dark,
            scaffoldBackgroundColor: const Color(0xFF0F172A),
          ),
          home: const PlanListScreen(),
        ),
      ),
    );
  }
}
