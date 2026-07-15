part of 'category_bloc.dart';

abstract class CategoryEvent {
  const CategoryEvent();
}

class CategoriesRequested extends CategoryEvent {
  const CategoriesRequested();
}

class CategoryAdded extends CategoryEvent {
  final String name;
  const CategoryAdded(this.name);
}

class CategoryUpdated extends CategoryEvent {
  final int id;
  final String name;
  const CategoryUpdated(this.id, this.name);
}

class CategoryDeleted extends CategoryEvent {
  final int id;
  const CategoryDeleted(this.id);
}
