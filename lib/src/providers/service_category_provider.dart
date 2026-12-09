import 'package:meta/meta.dart';
// Service Category Provider

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:baloch_vehicle_service/src/models/booking_model.dart';
import 'package:baloch_vehicle_service/src/repositories/service_category_repository.dart';

// Service Category State
@immutable
sealed class ServiceCategoryState {
  const ServiceCategoryState();
}

class ServiceCategoryInitial extends ServiceCategoryState {
  const ServiceCategoryInitial();
}

class ServiceCategoryLoading extends ServiceCategoryState {
  const ServiceCategoryLoading();
}

class ServiceCategoriesLoaded extends ServiceCategoryState {
  const ServiceCategoriesLoaded(this.categories);
  final List<ServiceCategory> categories;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is ServiceCategoriesLoaded &&
          runtimeType == other.runtimeType &&
          categories == other.categories;

  @override
  int get hashCode => categories.hashCode;
}

class ServiceCategoryError extends ServiceCategoryState {
  const ServiceCategoryError(this.message);
  final String message;
}

// Service Category Notifier
class ServiceCategoryNotifier extends StateNotifier<ServiceCategoryState> {
  ServiceCategoryNotifier(this._repository)
      : super(const ServiceCategoryInitial());
  final ServiceCategoryRepository _repository;

  Future<void> loadCategories() async {
    state = const ServiceCategoryLoading();
    var result = await _repository.getActiveCategories();
    if (result.isSuccess) {
      final categories = result.dataOrNull ?? const <ServiceCategory>[];
      if (categories.isEmpty) {
        await initializeDefaults();
      } else {
        state = ServiceCategoriesLoaded(categories);
      }
      return;
    }
    state = ServiceCategoryError(
      result.exceptionOrNull?.message ?? 'Could not load services',
    );
  }

  Future<void> initializeDefaults() async {
    var result = await _repository.initializeDefaultCategories();
    result.when(
      success: (_) => loadCategories(),
      failure: (exception) => state = ServiceCategoryError(exception.message),
    );
  }
}

// Providers
final serviceCategoryStateProvider =
    StateNotifierProvider<ServiceCategoryNotifier, ServiceCategoryState>((ref) {
  var repository = ref.watch(serviceCategoryRepositoryProvider);
  return ServiceCategoryNotifier(repository);
});

final serviceCategoriesProvider = Provider<List<ServiceCategory>>((ref) {
  var state = ref.watch(serviceCategoryStateProvider);
  return state is ServiceCategoriesLoaded ? state.categories : [];
});

final serviceCategoryLoadingProvider = Provider<bool>((ref) {
  var state = ref.watch(serviceCategoryStateProvider);
  return state is ServiceCategoryLoading;
});
