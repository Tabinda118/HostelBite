import '../../models/menu_item_model.dart';

abstract class MenuState {}
//MenuInitial — Abhi koi action perform nahi hua.
class MenuInitial extends MenuState {}

//MenuLoading — Meals load ho rahe hain.
class MenuLoading extends MenuState {}

//MenuLoaded — Meals successfully load ho gaye.
class MenuLoaded extends MenuState {
  final List<MenuItemModel> menuItems;

  MenuLoaded(this.menuItems);
}
//1. MenuError — Koi error aa gaya.
class MenuError extends MenuState {
  final String message;

  MenuError(this.message);
}