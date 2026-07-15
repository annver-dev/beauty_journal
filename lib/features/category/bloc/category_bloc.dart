import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:focus/data/models/category_model.dart';
import 'package:focus/domain/repositories/category_db.dart';

part 'category_event.dart';
part 'category_state.dart';

class CategoryBloc extends Bloc<CategoryEvent, CategoryState> {
  final CategoryDatasource _datasource;

  CategoryBloc(this._datasource) : super(const CategoryState()) {
    on<CategoriesRequested>(_onCategoriesRequested);
    on<CategoryAdded>(_onCategoryAdded);
    on<CategoryUpdated>(_onCategoryUpdated);
    on<CategoryDeleted>(_onCategoryDeleted);
  }

  Future<void> _onCategoriesRequested(
    CategoriesRequested event,
    Emitter<CategoryState> emit,
  ) async {
    emit(state.copyWith(status: CategoryStatus.loading));
    try {
      final categories = await _datasource.getCategories();
      emit(state.copyWith(
        status: CategoryStatus.success,
        categories: categories,
      ));
    } catch (e) {
      emit(state.copyWith(
        status: CategoryStatus.failure,
        error: e.toString(),
      ));
    }
  }

  Future<void> _onCategoryAdded(
    CategoryAdded event,
    Emitter<CategoryState> emit,
  ) async {
    try {
      await _datasource.insertCategory(event.name);
      add(const CategoriesRequested());
    } catch (e) {
      emit(state.copyWith(status: CategoryStatus.failure, error: e.toString()));
    }
  }

  Future<void> _onCategoryUpdated(
    CategoryUpdated event,
    Emitter<CategoryState> emit,
  ) async {
    try {
      await _datasource.updateCategory(event.id, event.name);
      add(const CategoriesRequested());
    } catch (e) {
      emit(state.copyWith(status: CategoryStatus.failure, error: e.toString()));
    }
  }

  Future<void> _onCategoryDeleted(
    CategoryDeleted event,
    Emitter<CategoryState> emit,
  ) async {
    try {
      await _datasource.deleteCategory(event.id);
      add(const CategoriesRequested());
    } catch (e) {
      emit(state.copyWith(status: CategoryStatus.failure, error: e.toString()));
    }
  }
}
