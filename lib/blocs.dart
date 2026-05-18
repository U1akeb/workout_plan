import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:equatable/equatable.dart';
import 'models.dart';
import 'repositories.dart';

abstract class PlanEvent extends Equatable {
  const PlanEvent();
  @override
  List<Object?> get props => [];
}

class LoadPlans extends PlanEvent {
  final bool forceRefresh;
  const LoadPlans({this.forceRefresh = false});
  @override
  List<Object?> get props => [forceRefresh];
}

class AddPlan extends PlanEvent {
  final PlanModel plan;
  const AddPlan(this.plan);
  @override
  List<Object?> get props => [plan];
}

class EditPlan extends PlanEvent {
  final PlanModel plan;
  const EditPlan(this.plan);
  @override
  List<Object?> get props => [plan];
}

class RemovePlan extends PlanEvent {
  final String id;
  const RemovePlan(this.id);
  @override
  List<Object?> get props => [id];
}

abstract class PlanState extends Equatable {
  const PlanState();
  @override
  List<Object?> get props => [];
}

class PlanInitial extends PlanState {}

class PlanLoading extends PlanState {}

class PlanLoaded extends PlanState {
  final List<PlanModel> plans;
  const PlanLoaded(this.plans);
  @override
  List<Object?> get props => [plans];
}

class PlanError extends PlanState {
  final String message;
  const PlanError(this.message);
  @override
  List<Object?> get props => [message];
}

class PlanBloc extends Bloc<PlanEvent, PlanState> {
  final PlanRepository _repository;

  PlanBloc(this._repository) : super(PlanInitial()) {
    on<LoadPlans>(_onLoadPlans);
    on<AddPlan>(_onAddPlan);
    on<EditPlan>(_onEditPlan);
    on<RemovePlan>(_onRemovePlan);
  }

  Future<void> _onLoadPlans(LoadPlans event, Emitter<PlanState> emit) async {
    emit(PlanLoading());
    try {
      final plans = await _repository.fetchPlans(
        forceRefresh: event.forceRefresh,
      );
      emit(PlanLoaded(List.from(plans)));
    } catch (e) {
      emit(PlanError(e.toString()));
    }
  }

  Future<void> _onAddPlan(AddPlan event, Emitter<PlanState> emit) async {
    final currentState = state;
    if (currentState is PlanLoaded) {
      emit(PlanLoading());
      try {
        await _repository.createPlan(event.plan);
        emit(PlanLoaded(List.from(_repository.cachedPlans)));
      } catch (e) {
        emit(PlanError(e.toString()));
      }
    }
  }

  Future<void> _onEditPlan(EditPlan event, Emitter<PlanState> emit) async {
    final currentState = state;
    if (currentState is PlanLoaded) {
      emit(PlanLoading());
      try {
        await _repository.updatePlan(event.plan);
        emit(PlanLoaded(List.from(_repository.cachedPlans)));
      } catch (e) {
        emit(PlanError(e.toString()));
      }
    }
  }

  Future<void> _onRemovePlan(RemovePlan event, Emitter<PlanState> emit) async {
    final currentState = state;
    if (currentState is PlanLoaded) {
      emit(PlanLoading());
      try {
        await _repository.deletePlan(event.id);
        emit(PlanLoaded(List.from(_repository.cachedPlans)));
      } catch (e) {
        emit(PlanError(e.toString()));
      }
    }
  }
}
