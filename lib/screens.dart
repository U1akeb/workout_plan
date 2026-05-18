import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'models.dart';
import 'blocs.dart';

class AppColors {
  static const Color background = Color(0xFF0F172A);
  static const Color surface = Color(0xFF1E293B);
  static const Color cardBg = Color(0xFF334155);
  static const Color primary = Color(0xFF6366F1);
  static const Color secondary = Color(0xFF10B981);
  static const Color textPrimary = Colors.white;
  static const Color textSecondary = Color(0xFF94A3B8);
  static const Color error = Color(0xFFEF4444);
}

class PlanListScreen extends StatelessWidget {
  const PlanListScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.surface,
        elevation: 0,
        centerTitle: true,
        title: const Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.fitness_center_rounded, color: AppColors.primary, size: 24),
            SizedBox(width: 10),
            Text(
              'My Workout Plans',
              style: TextStyle(
                fontWeight: FontWeight.bold,
                fontSize: 20,
                color: AppColors.textPrimary,
              ),
            ),
          ],
        ),
      ),
      body: BlocBuilder<PlanBloc, PlanState>(
        builder: (context, state) {
          if (state is PlanInitial || state is PlanLoading) {
            return const Center(
              child: CircularProgressIndicator(color: AppColors.primary),
            );
          } else if (state is PlanLoaded) {
            final plans = state.plans;
            if (plans.isEmpty) {
              return Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(
                      Icons.assignment_rounded,
                      size: 64,
                      color: AppColors.textSecondary.withValues(alpha: 0.3),
                    ),
                    const SizedBox(height: 16),
                    const Text(
                      'No workout plans created yet',
                      style: TextStyle(
                        color: AppColors.textSecondary,
                        fontSize: 16,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                    const SizedBox(height: 16),
                    ElevatedButton.icon(
                      style: ElevatedButton.styleFrom(backgroundColor: AppColors.primary),
                      onPressed: () => showPlanForm(context),
                      icon: const Icon(Icons.add, color: AppColors.textPrimary),
                      label: const Text('Create Custom Plan', style: TextStyle(color: AppColors.textPrimary)),
                    ),
                  ],
                ),
              );
            }

            return RefreshIndicator(
              color: AppColors.primary,
              onRefresh: () async {
                context.read<PlanBloc>().add(const LoadPlans(forceRefresh: true));
              },
              child: ListView.builder(
                padding: const EdgeInsets.fromLTRB(16, 16, 16, 80),
                itemCount: plans.length,
                itemBuilder: (context, index) {
                  final plan = plans[index];
                  return _buildPlanCard(context, plan);
                },
              ),
            );
          } else if (state is PlanError) {
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(24.0),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Icon(Icons.error_outline_rounded, color: AppColors.error, size: 48),
                    const SizedBox(height: 12),
                    Text(
                      state.message,
                      textAlign: TextAlign.center,
                      style: const TextStyle(color: AppColors.textSecondary, fontSize: 14),
                    ),
                    const SizedBox(height: 16),
                    ElevatedButton(
                      style: ElevatedButton.styleFrom(backgroundColor: AppColors.primary),
                      onPressed: () {
                        context.read<PlanBloc>().add(const LoadPlans(forceRefresh: true));
                      },
                      child: const Text('Retry', style: TextStyle(color: AppColors.textPrimary)),
                    ),
                  ],
                ),
              ),
            );
          }
          return const SizedBox();
        },
      ),
      floatingActionButton: FloatingActionButton(
        backgroundColor: AppColors.primary,
        shape: const CircleBorder(),
        onPressed: () => showPlanForm(context),
        tooltip: 'Add Workout Plan',
        child: const Icon(
          Icons.add,
          size: 28,
          color: Colors.white,
        ),
      ),
    );
  }

  Widget _buildPlanCard(BuildContext context, PlanModel plan) {
    return Card(
      margin: const EdgeInsets.only(bottom: 16),
      color: AppColors.cardBg,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: const BorderSide(color: Colors.white10),
      ),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: () {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) => PlanDetailScreen(plan: plan),
            ),
          );
        },
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Expanded(
                    child: Text(
                      plan.name,
                      style: const TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        color: AppColors.textPrimary,
                      ),
                    ),
                  ),
                  Row(
                    children: [
                      IconButton(
                        icon: const Icon(Icons.edit_rounded, color: AppColors.primary, size: 20),
                        onPressed: () => showPlanForm(context, plan: plan),
                        tooltip: 'Edit Plan',
                      ),
                      IconButton(
                        icon: const Icon(Icons.delete_rounded, color: AppColors.error, size: 20),
                        onPressed: () => _confirmDelete(context, plan),
                        tooltip: 'Delete Plan',
                      ),
                    ],
                  )
                ],
              ),
              const SizedBox(height: 8),
              Text(
                plan.description.isNotEmpty ? plan.description : 'No description provided.',
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  color: AppColors.textSecondary,
                  fontSize: 14,
                ),
              ),
              const SizedBox(height: 16),
              const Divider(color: Colors.white10),
              const SizedBox(height: 8),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Row(
                    children: [
                      const Icon(Icons.fitness_center_rounded, size: 16, color: AppColors.secondary),
                      const SizedBox(width: 6),
                      Text(
                        '${plan.exercises.length} Exercises',
                        style: const TextStyle(
                          color: AppColors.secondary,
                          fontWeight: FontWeight.bold,
                          fontSize: 13,
                        ),
                      ),
                    ],
                  ),
                  const Row(
                    children: [
                      Text(
                        'View Plan',
                        style: TextStyle(
                          color: AppColors.primary,
                          fontSize: 13,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      SizedBox(width: 4),
                      Icon(Icons.arrow_forward_ios_rounded, size: 12, color: AppColors.primary),
                    ],
                  )
                ],
              )
            ],
          ),
        ),
      ),
    );
  }

  void _confirmDelete(BuildContext context, PlanModel plan) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: AppColors.surface,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: const Text('Delete Plan?', style: TextStyle(color: AppColors.textPrimary)),
        content: Text('Are you sure you want to delete "${plan.name}"?', style: const TextStyle(color: AppColors.textSecondary)),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Cancel', style: TextStyle(color: AppColors.textSecondary)),
          ),
          TextButton(
            onPressed: () {
              context.read<PlanBloc>().add(RemovePlan(plan.id));
              Navigator.pop(ctx);
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text('${plan.name} deleted'),
                  backgroundColor: AppColors.error,
                ),
              );
            },
            child: const Text('Delete', style: TextStyle(color: AppColors.error)),
          ),
        ],
      ),
    );
  }
}

void showPlanForm(BuildContext context, {PlanModel? plan}) {
  final isEdit = plan != null;
  final formKey = GlobalKey<FormState>();

  String name = plan?.name ?? '';
  String description = plan?.description ?? '';
  
  final List<ExerciseModel> planExercises = plan != null ? List.from(plan.exercises) : [];

  ExerciseModel? selectedExerciseOption;
  final setsController = TextEditingController(text: '3');
  final repsController = TextEditingController(text: '10');

  showModalBottomSheet(
    context: context,
    isScrollControlled: true,
    backgroundColor: AppColors.surface,
    constraints: const BoxConstraints(maxWidth: 560),
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
    ),
    builder: (ctx) {
      return BlocProvider.value(
        value: BlocProvider.of<PlanBloc>(context),
        child: StatefulBuilder(
          builder: (modalContext, setModalState) {
            return GestureDetector(
              onTap: () => FocusScope.of(modalContext).unfocus(),
              child: Container(
                height: MediaQuery.of(modalContext).size.height * 0.85,
                padding: EdgeInsets.only(
                  top: 20,
                  left: 20,
                  right: 20,
                  bottom: MediaQuery.of(modalContext).viewInsets.bottom + 20,
                ),
                child: Form(
                  key: formKey,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            isEdit ? 'Edit Workout Plan' : 'Create Workout Plan',
                            style: const TextStyle(
                              fontSize: 20,
                              fontWeight: FontWeight.bold,
                              color: AppColors.textPrimary,
                            ),
                          ),
                          IconButton(
                            icon: const Icon(Icons.close, color: AppColors.textSecondary),
                            onPressed: () => Navigator.pop(modalContext),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      
                      TextFormField(
                        initialValue: name,
                        style: const TextStyle(color: AppColors.textPrimary),
                        decoration: const InputDecoration(
                          labelText: 'Plan Name',
                          labelStyle: TextStyle(color: AppColors.primary),
                          filled: true,
                          fillColor: AppColors.background,
                          enabledBorder: OutlineInputBorder(borderSide: BorderSide(color: Colors.white10)),
                          focusedBorder: OutlineInputBorder(borderSide: BorderSide(color: AppColors.primary)),
                        ),
                        validator: (val) {
                          if (val == null || val.trim().isEmpty) return 'Please enter a plan name';
                          return null;
                        },
                        onSaved: (val) => name = val!.trim(),
                      ),
                      const SizedBox(height: 12),
                      
                      TextFormField(
                        initialValue: description,
                        style: const TextStyle(color: AppColors.textPrimary),
                        maxLines: 2,
                        decoration: const InputDecoration(
                          labelText: 'Description',
                          labelStyle: TextStyle(color: AppColors.primary),
                          filled: true,
                          fillColor: AppColors.background,
                          enabledBorder: OutlineInputBorder(borderSide: BorderSide(color: Colors.white10)),
                          focusedBorder: OutlineInputBorder(borderSide: BorderSide(color: AppColors.primary)),
                        ),
                        onSaved: (val) => description = val?.trim() ?? '',
                      ),
                      const SizedBox(height: 16),
                      
                      const Text(
                        'Exercises in this Plan:',
                        style: TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.bold,
                          color: AppColors.textPrimary,
                        ),
                      ),
                      const SizedBox(height: 4),

                      Expanded(
                        child: planExercises.isEmpty
                            ? Container(
                                alignment: Alignment.center,
                                decoration: BoxDecoration(
                                  border: Border.all(color: Colors.white10),
                                  borderRadius: BorderRadius.circular(12),
                                  color: Colors.white.withValues(alpha: 0.02),
                                ),
                                padding: const EdgeInsets.all(16),
                                child: const Text(
                                  'No exercises added yet.\nChoose from the options below!',
                                  textAlign: TextAlign.center,
                                  style: TextStyle(color: AppColors.textSecondary, fontSize: 13),
                                ),
                              )
                            : ListView.builder(
                                itemCount: planExercises.length,
                                itemBuilder: (itemCtx, index) {
                                  final ex = planExercises[index];
                                  return Card(
                                    margin: const EdgeInsets.only(bottom: 8),
                                    color: const Color(0xFF1F1F24),
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(8),
                                      side: const BorderSide(color: Colors.white10),
                                    ),
                                    child: ListTile(
                                      title: Text(ex.name, style: const TextStyle(fontWeight: FontWeight.bold, color: AppColors.textPrimary)),
                                      subtitle: Text('${ex.muscleGroup} • ${ex.sets} sets × ${ex.reps} reps', style: const TextStyle(color: AppColors.textSecondary)),
                                      trailing: IconButton(
                                        icon: const Icon(Icons.delete_outline_rounded, color: AppColors.error),
                                        onPressed: () {
                                          setModalState(() {
                                            planExercises.removeAt(index);
                                          });
                                        },
                                      ),
                                    ),
                                  );
                                },
                              ),
                      ),

                      const SizedBox(height: 12),
                      const Divider(color: Colors.white10),
                      const SizedBox(height: 4),

                      const Text(
                        'Add Exercise:',
                        style: TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.bold,
                          color: AppColors.primary,
                        ),
                      ),
                      const SizedBox(height: 6),

                      Column(
                        children: [
                          DropdownButtonFormField<ExerciseModel>(
                            key: ValueKey(selectedExerciseOption),
                            dropdownColor: AppColors.surface,
                            hint: const Text('Choose Exercise', style: TextStyle(color: AppColors.textSecondary)),
                            isExpanded: true,
                            initialValue: selectedExerciseOption,
                            decoration: const InputDecoration(
                              contentPadding: EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                              filled: true,
                              fillColor: AppColors.background,
                              enabledBorder: OutlineInputBorder(borderSide: BorderSide(color: Colors.white10)),
                            ),
                            items: defaultExerciseOptions.map((ex) {
                              return DropdownMenuItem<ExerciseModel>(
                                value: ex,
                                child: Text('${ex.name} (${ex.muscleGroup})', style: const TextStyle(color: AppColors.textPrimary)),
                              );
                            }).toList(),
                            onChanged: (ex) {
                              setModalState(() {
                                selectedExerciseOption = ex;
                              });
                            },
                          ),
                          const SizedBox(height: 8),
                          Row(
                            children: [
                              Expanded(
                                child: TextFormField(
                                  controller: setsController,
                                  keyboardType: TextInputType.number,
                                  style: const TextStyle(color: AppColors.textPrimary),
                                  decoration: const InputDecoration(
                                    labelText: 'Sets',
                                    labelStyle: TextStyle(color: AppColors.secondary),
                                    contentPadding: EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                                    filled: true,
                                    fillColor: AppColors.background,
                                    enabledBorder: OutlineInputBorder(borderSide: BorderSide(color: Colors.white10)),
                                  ),
                                ),
                              ),
                              const SizedBox(width: 8),
                              Expanded(
                                child: TextFormField(
                                  controller: repsController,
                                  keyboardType: TextInputType.number,
                                  style: const TextStyle(color: AppColors.textPrimary),
                                  decoration: const InputDecoration(
                                    labelText: 'Reps',
                                    labelStyle: TextStyle(color: AppColors.secondary),
                                    contentPadding: EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                                    filled: true,
                                    fillColor: AppColors.background,
                                    enabledBorder: OutlineInputBorder(borderSide: BorderSide(color: Colors.white10)),
                                  ),
                                ),
                              ),
                              const SizedBox(width: 8),
                              ElevatedButton(
                                style: ElevatedButton.styleFrom(
                                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                                  backgroundColor: AppColors.secondary,
                                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                                ),
                                onPressed: () {
                                  if (selectedExerciseOption == null) {
                                    ScaffoldMessenger.of(modalContext).showSnackBar(
                                      const SnackBar(
                                        content: Text('Please select an exercise first!'),
                                        backgroundColor: AppColors.error,
                                      ),
                                    );
                                    return;
                                  }
                                  
                                  final setsVal = int.tryParse(setsController.text) ?? 3;
                                  final repsVal = int.tryParse(repsController.text) ?? 10;

                                  setModalState(() {
                                    planExercises.add(
                                      selectedExerciseOption!.copyWith(
                                        id: 'custom_${DateTime.now().millisecondsSinceEpoch}',
                                        sets: setsVal,
                                        reps: repsVal,
                                      ),
                                    );
                                    selectedExerciseOption = null;
                                    setsController.text = '3';
                                    repsController.text = '10';
                                  });
                                },
                                child: const Text('Add', style: TextStyle(color: AppColors.textPrimary, fontWeight: FontWeight.bold)),
                              ),
                            ],
                          ),
                        ],
                      ),
                      
                      const SizedBox(height: 16),
                      
                      ElevatedButton(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppColors.primary,
                          padding: const EdgeInsets.symmetric(vertical: 14),
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                        ),
                        onPressed: () {
                          if (formKey.currentState!.validate()) {
                            if (planExercises.isEmpty) {
                              ScaffoldMessenger.of(modalContext).showSnackBar(
                                  const SnackBar(
                                    content: Text('Please add at least one exercise to the plan!'),
                                    backgroundColor: AppColors.error,
                                  ),
                              );
                              return;
                            }
                            
                            formKey.currentState!.save();
                            
                            final finalPlan = PlanModel(
                              id: isEdit ? plan.id : '',
                              name: name,
                              description: description,
                              exercises: planExercises,
                            );

                            if (isEdit) {
                              modalContext.read<PlanBloc>().add(EditPlan(finalPlan));
                            } else {
                              modalContext.read<PlanBloc>().add(AddPlan(finalPlan));
                            }

                            Navigator.pop(modalContext);
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(
                                content: Text(isEdit ? 'Plan updated!' : 'Plan created!'),
                                backgroundColor: AppColors.secondary,
                              ),
                            );
                          }
                        },
                        child: Text(isEdit ? 'Save Plan' : 'Create Plan', style: const TextStyle(color: AppColors.textPrimary, fontSize: 16, fontWeight: FontWeight.bold)),
                      ),
                    ],
                  ),
                ),
              ),
            );
          },
        ),
      );
    },
  );
}

class PlanDetailScreen extends StatelessWidget {
  final PlanModel plan;

  const PlanDetailScreen({super.key, required this.plan});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.surface,
        title: Text(plan.name, style: const TextStyle(color: AppColors.textPrimary)),
        iconTheme: const IconThemeData(color: AppColors.textPrimary),
      ),
      body: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              width: double.infinity,
              color: AppColors.surface,
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    plan.name,
                    style: const TextStyle(
                      fontSize: 26,
                      fontWeight: FontWeight.w800,
                      color: AppColors.textPrimary,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    plan.description.isNotEmpty ? plan.description : 'No description provided.',
                    style: const TextStyle(
                      fontSize: 15,
                      color: AppColors.textSecondary,
                      height: 1.4,
                    ),
                  ),
                  const SizedBox(height: 16),
                  Row(
                    children: [
                      _buildHeaderTag(
                        icon: Icons.fitness_center_rounded,
                        label: '${plan.exercises.length} Exercises',
                        color: AppColors.primary,
                      ),
                      const SizedBox(width: 12),
                      _buildHeaderTag(
                        icon: Icons.repeat_rounded,
                        label: '${plan.exercises.fold(0, (sum, ex) => sum + ex.sets)} Sets',
                        color: AppColors.secondary,
                      ),
                    ],
                  ),
                ],
              ),
            ),
            
            const Padding(
              padding: EdgeInsets.fromLTRB(20, 24, 20, 10),
              child: Text(
                'Exercise Routine',
                style: TextStyle(
                  color: AppColors.textSecondary,
                  fontWeight: FontWeight.bold,
                  fontSize: 14,
                  letterSpacing: 0.5,
                ),
              ),
            ),

            ListView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 4),
              itemCount: plan.exercises.length,
              itemBuilder: (context, index) {
                final exercise = plan.exercises[index];
                return Container(
                  margin: const EdgeInsets.only(bottom: 12),
                  decoration: BoxDecoration(
                    color: AppColors.cardBg,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: Colors.white10),
                  ),
                  child: ListTile(
                    contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                    leading: CircleAvatar(
                      backgroundColor: AppColors.primary.withValues(alpha: 0.1),
                      child: Text(
                        '${index + 1}',
                        style: const TextStyle(
                          color: AppColors.primary,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                    title: Text(
                      exercise.name,
                      style: const TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 16,
                        color: AppColors.textPrimary,
                      ),
                    ),
                    subtitle: Padding(
                      padding: const EdgeInsets.only(top: 4),
                      child: Row(
                        children: [
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                            decoration: BoxDecoration(
                              color: AppColors.surface,
                              borderRadius: BorderRadius.circular(4),
                            ),
                            child: Text(
                              exercise.muscleGroup,
                              style: const TextStyle(
                                color: AppColors.secondary,
                                fontSize: 11,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                          const SizedBox(width: 8),
                          Text(
                            '${exercise.sets} sets × ${exercise.reps} reps',
                            style: const TextStyle(
                              color: AppColors.textSecondary,
                              fontSize: 13,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                );
              },
            ),
            const SizedBox(height: 40),
          ],
        ),
      ),
    );
  }

  Widget _buildHeaderTag({required IconData icon, required String label, required Color color}) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: color.withValues(alpha: 0.2)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 14, color: color),
          const SizedBox(width: 6),
          Text(
            label,
            style: TextStyle(
              color: color,
              fontSize: 12,
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }
}
