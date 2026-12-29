import '../../models/menu_item_model.dart';

abstract class CartEvent {}

class AddToCart extends CartEvent {
  final MenuItemModel meal;
  final String portion;
  final int selectedPrice;
  final String instructions;

  AddToCart({
    required this.meal,
    required this.portion,
    required this.selectedPrice,
    required this.instructions,
  });
}

class RemoveFromCart extends CartEvent {
  final String mealId;

  RemoveFromCart(this.mealId);
}

class IncreaseQuantity extends CartEvent {
  final String mealId;

  IncreaseQuantity(this.mealId);
}

class DecreaseQuantity extends CartEvent {
  final String mealId;

  DecreaseQuantity(this.mealId);
}

class ClearCart extends CartEvent {}