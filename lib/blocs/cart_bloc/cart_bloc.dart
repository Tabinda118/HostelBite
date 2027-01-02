import 'package:flutter_bloc/flutter_bloc.dart';
import '../../models/menu_item_model.dart';

import 'cart_event.dart';
import 'cart_state.dart';

class CartBloc extends Bloc<CartEvent, CartState> {
  CartBloc() : super(CartInitial()) {
    final Map<String, dynamic> cart = {};

    on<AddToCart>((event, emit) {
      final mealId = event.meal.id;

      if (cart.isNotEmpty && !cart.containsKey(mealId)) {
        final firstMeal = cart.values.first['meal'] as MenuItemModel;

        if (firstMeal.chefId != event.meal.chefId) {
          return;
        }
      }

      if (cart.containsKey(mealId)) {
        cart[mealId]['quantity']++;
      } else {
        cart[mealId] = {
          'meal': event.meal,
          'quantity': event.quantity,
          'portion': event.portion,
          'selectedPrice': event.selectedPrice,
          'instructions': event.instructions,
        };
      }

      _emitCart(emit, cart);
    });

    on<RemoveFromCart>((event, emit) {
      cart.remove(event.mealId);
      _emitCart(emit, cart);
    });

    on<IncreaseQuantity>((event, emit) {
      if (cart.containsKey(event.mealId)) {
        cart[event.mealId]['quantity']++;
        _emitCart(emit, cart);
      }
    });

    on<DecreaseQuantity>((event, emit) {
      if (cart.containsKey(event.mealId)) {
        if (cart[event.mealId]['quantity'] > 1) {
          cart[event.mealId]['quantity']--;
        } else {
          cart.remove(event.mealId);
        }

        _emitCart(emit, cart);
      }
    });

    on<ClearCart>((event, emit) {
      cart.clear();
      _emitCart(emit, cart);
    });
  }

  void _emitCart(
      Emitter<CartState> emit,
      Map<String, dynamic> cart,
      ) {
    final List<MenuItemModel> items = [];
    final Map<String, int> quantities = {};
    final Map<String, String> portions = {};
    final Map<String, int> selectedPrices = {};
    final Map<String, String> instructions = {};

    cart.forEach((id, item) {
      items.add(item['meal'] as MenuItemModel);
      quantities[id] = item['quantity'] as int;
      portions[id] = item['portion'] as String;
      selectedPrices[id] = item['selectedPrice'] as int;
      instructions[id] = item['instructions'] as String;
    });

    emit(CartUpdated(
      items: items,
      quantities: quantities,
      portions: portions,
      selectedPrices: selectedPrices,
      instructions: instructions,
    ));
  }
}