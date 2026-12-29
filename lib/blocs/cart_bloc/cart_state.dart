import '../../models/menu_item_model.dart';

abstract class CartState {}

class CartInitial extends CartState {}

class CartUpdated extends CartState {
  final List<MenuItemModel> items;
  final Map<String, int> quantities;
  final Map<String, String> portions;
  final Map<String, int> selectedPrices;
  final Map<String, String> instructions;

  CartUpdated({
    required this.items,
    required this.quantities,
    required this.portions,
    required this.selectedPrices,
    required this.instructions,
  });
}