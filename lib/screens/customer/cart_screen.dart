
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:hostel_bite/screens/customer/customer_home_screen.dart';
import 'package:hostel_bite/utils/app_colors.dart';

import 'package:flutter_bloc/flutter_bloc.dart';
import '../../blocs/order_bloc/order_bloc.dart';
import '../../blocs/order_bloc/order_event.dart';
import '../../models/order_model.dart';

import '../../blocs/order_bloc/order_state.dart';

import '../../blocs/cart_bloc/cart_bloc.dart';
import '../../blocs/cart_bloc/cart_event.dart';
import '../../blocs/cart_bloc/cart_state.dart';
import '../../models/menu_item_model.dart';

import '../../widgets/meal_image.dart';

import 'package:firebase_auth/firebase_auth.dart';

class CartScreen extends StatefulWidget {
  const CartScreen({super.key});

  @override
  State<CartScreen> createState() => _CartScreenState();
}

class _CartScreenState extends State<CartScreen> {


  int deliveryFee = 60;

  List<MenuItemModel> get cartItems {
    final state = context.read<CartBloc>().state;

    return state is CartUpdated ? state.items : [];
  }

  Map<String, int> get quantities {
    final state = context.read<CartBloc>().state;

    return state is CartUpdated ? state.quantities : {};
  }

  int get subtotal {
    final state = context.read<CartBloc>().state;

    if (state is! CartUpdated) return 0;

    return state.items.fold<int>(
      0,
          (sum, meal) {
        final price = state.selectedPrices[meal.id] ?? meal.price.round();
        final quantity = state.quantities[meal.id] ?? 0;

        return sum + (price * quantity);
      },
    );
  }

  int get totalPrice => subtotal + deliveryFee;

  int get totalItems {
    return quantities.values.fold(0, (sum, quantity) => sum + quantity);
  }

  void changeQuantity(int index, int change) {
    final meal = cartItems[index];

    if (change > 0) {
      context.read<CartBloc>().add(IncreaseQuantity(meal.id));
    } else {
      context.read<CartBloc>().add(DecreaseQuantity(meal.id));
    }
  }

  void removeItem(int index) {
    final meal = cartItems[index];

    context.read<CartBloc>().add(RemoveFromCart(meal.id));

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Item removed from cart')),
    );
  }

  Widget buildCartItem(int index) {
    final meal = cartItems[index];
    final quantity = quantities[meal.id] ?? 1;
    final state = context.read<CartBloc>().state as CartUpdated;

    final portion = state.portions[meal.id] ?? 'Full';
    final selectedPrice = state.selectedPrices[meal.id] ?? meal.price.round();
    final instructions = state.instructions[meal.id] ?? '';

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        children: [
          Row(
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(14),
                child: MealImage(
                  imagePath: meal.imageUrl,
                  width: 72,
                  height: 72,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      meal.name,
                      style: GoogleFonts.poppins(
                        fontWeight: FontWeight.w600,
                        color: AppColors.brown,
                      ),
                    ),
                    Text(
                      meal.chefName,
                      style: GoogleFonts.poppins(
                        fontSize: 12,
                        color: AppColors.grey,
                      ),
                    ),

                    Text(
                      '$portion Portion',
                      style: GoogleFonts.poppins(
                        fontSize: 12,
                        color: AppColors.grey,
                      ),
                    ),

                    if (instructions.isNotEmpty)
                      Text(
                        'Note: $instructions',
                        style: GoogleFonts.poppins(
                          fontSize: 11,
                          color: AppColors.grey,
                        ),
                      ),


                    Text(
                      'PKR ${(selectedPrice * quantity).toStringAsFixed(0)}',
                      style: GoogleFonts.poppins(
                        fontWeight: FontWeight.w600,
                        color: AppColors.brown,
                      ),
                    ),
                  ],
                ),
              ),
              IconButton(
                onPressed: () => removeItem(index),
                icon: const Icon(
                  Icons.delete_outline,
                  color: AppColors.red,
                ),
              ),
            ],
          ),
          const Divider(),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                children: [
                  IconButton(
                    onPressed: () => changeQuantity(index, -1),
                    icon: const Icon(Icons.remove_circle_outline),
                  ),
                  Text(
                    '$quantity',
                    style: GoogleFonts.poppins(
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  IconButton(
                    onPressed: () => changeQuantity(index, 1),
                    icon: const Icon(
                      Icons.add_circle,
                      color: AppColors.orange,
                    ),
                  ),
                ],
              ),
              Text(
                'PKR ${(meal.price * quantity).toStringAsFixed(0)}',
                style: GoogleFonts.poppins(
                  fontWeight: FontWeight.w600,
                  color: AppColors.brown,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget buildEmptyCart() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Icon(
            Icons.shopping_cart_outlined,
            size: 75,
            color: AppColors.orange,
          ),

          const SizedBox(height: 16),

          Text(
            'Your cart is empty',
            style: GoogleFonts.poppins(
              fontSize: 18,
              fontWeight: FontWeight.w600,
              color: AppColors.brown,
            ),
          ),

          const SizedBox(height: 8),

          Text(
            'Add some delicious meals to get started.',
            textAlign: TextAlign.center,
            style: GoogleFonts.poppins(
              fontSize: 12,
              color: AppColors.grey,
            ),
          ),
        ],
      ),
    );
  }


  Widget _buildDeliveryAddress() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              'Delivery Address',
              style: GoogleFonts.poppins(
                fontSize: 16,
                fontWeight: FontWeight.w600,
                color: AppColors.brown,
              ),
            ),
            GestureDetector(
              onTap: () {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Address change (demo)')),
                );
              },
              child: Text(
                'Change →',
                style: GoogleFonts.poppins(
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  color: AppColors.orange,
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: AppColors.white,
            borderRadius: BorderRadius.circular(20),
            boxShadow: [
              BoxShadow(
                color: AppColors.orange.withOpacity(0.08),
                blurRadius: 20,
                offset: const Offset(0, 6),
              ),
            ],
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 40,
                height: 40,
                decoration: const BoxDecoration(
                  color: AppColors.peach,
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  Icons.location_on,
                  color: AppColors.orange,
                  size: 18,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Text(
                          'Home',
                          style: GoogleFonts.poppins(
                            fontSize: 14,
                            fontWeight: FontWeight.w600,
                            color: AppColors.brown,
                          ),
                        ),
                        const SizedBox(width: 6),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 2,
                          ),
                          decoration: BoxDecoration(
                            color: AppColors.green.withOpacity(0.12),
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: Text(
                            'Default',
                            style: GoogleFonts.poppins(
                              fontSize: 9,
                              fontWeight: FontWeight.w600,
                              color: AppColors.green,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'House 42, Street 5, Model Town',
                      style: GoogleFonts.poppins(
                        fontSize: 12,
                        color: AppColors.grey,
                      ),
                    ),
                    Text(
                      'Lahore · +92 300 1234567',
                      style: GoogleFonts.poppins(
                        fontSize: 12,
                        color: AppColors.grey,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildPaymentMethod() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Payment Method',
          style: GoogleFonts.poppins(
            fontSize: 16,
            fontWeight: FontWeight.w600,
            color: AppColors.brown,
          ),
        ),
        const SizedBox(height: 12),
        Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: AppColors.white,
            borderRadius: BorderRadius.circular(20),
            boxShadow: [
              BoxShadow(
                color: AppColors.orange.withOpacity(0.08),
                blurRadius: 20,
                offset: const Offset(0, 6),
              ),
            ],
          ),
          child: Row(
            children: [
              Container(
                width: 40,
                height: 40,
                decoration: const BoxDecoration(
                  color: AppColors.peach,
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  Icons.payments_outlined,
                  color: AppColors.orange,
                  size: 18,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Cash on Delivery',
                      style: GoogleFonts.poppins(
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                        color: AppColors.brown,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'Pay when your food arrives',
                      style: GoogleFonts.poppins(
                        fontSize: 11,
                        color: AppColors.grey,
                      ),
                    ),
                  ],
                ),
              ),
              Container(
                width: 20,
                height: 20,
                decoration: const BoxDecoration(
                  color: AppColors.orange,
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  Icons.check,
                  color: AppColors.white,
                  size: 12,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }


  void _placeOrder() {
    if (cartItems.isEmpty) return;

    final currentUser = FirebaseAuth.instance.currentUser;

    if (currentUser == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please login to place an order.'),
        ),
      );
      return;
    }

    final now = DateTime.now();

    final cartState = context.read<CartBloc>().state;

    if (cartState is! CartUpdated) return;

    final order = OrderModel(
      id: 'HB${now.millisecondsSinceEpoch}',
      customerId: currentUser.uid,
      chefId: cartItems.first.chefId,
      items: cartItems.map((meal) {
        return {
          'name': meal.name,
          'image': meal.imageUrl,
          'chef': meal.chefName,
          'qty': cartState.quantities[meal.id] ?? 1,
          'portion': cartState.portions[meal.id] ?? 'Full',
          'price': cartState.selectedPrices[meal.id] ?? meal.price.round(),
          'instructions': cartState.instructions[meal.id] ?? '',
        };
      }).toList(),
      totalAmount: totalPrice.toDouble(),
      status: 'Placed',
      deliveryType: 'Delivery',
      notes: '',
      createdAt: now,
      updatedAt: now,
    );

    context.read<OrderBloc>().add(AddOrder(order));
  }


  Widget _buildStickyBar() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.white,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.08),
            blurRadius: 10,
            offset: const Offset(0, -3),
          ),
        ],
      ),
      child: SafeArea(
        child: Row(
          children: [
            Expanded(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Total Amount',
                    style: GoogleFonts.poppins(
                      fontSize: 13,
                      color: AppColors.grey,
                    ),
                  ),
                  Text(
                    'Rs. $totalPrice',
                    style: GoogleFonts.poppins(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                      color: AppColors.brown,
                    ),
                  ),
                ],
              ),
            ),
            ElevatedButton(
              onPressed: _placeOrder,
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.orange,
                foregroundColor: AppColors.white,
                padding: const EdgeInsets.symmetric(
                  horizontal: 28,
                  vertical: 14,
                ),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              child: Text(
                'Place Order',
                style: GoogleFonts.poppins(
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }


  Widget buildOrderSummary() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Subtotal ($totalItems items)',
                style: GoogleFonts.poppins(
                  color: AppColors.grey,
                  fontSize: 13,
                ),
              ),
              Text('PKR $subtotal'),
            ],
          ),

          const SizedBox(height: 10),

          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Delivery Fee',
                style: GoogleFonts.poppins(
                  color: AppColors.grey,
                  fontSize: 13,
                ),
              ),
              Text('PKR $deliveryFee'),
            ],
          ),

          const Divider(height: 24),

          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Total',
                style: GoogleFonts.poppins(
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                  color: AppColors.brown,
                ),
              ),
              Text(
                'PKR $totalPrice',
                style: GoogleFonts.poppins(
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                  color: AppColors.orange,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return BlocListener<OrderBloc, OrderState>(
      listener: (context, state) {
        if (state is OrderAdded) {
          final order = state.order;

          context.read<CartBloc>().add(ClearCart());

          showDialog(
            context: context,
            barrierDismissible: false,
            builder: (context) => AlertDialog(
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(20),
              ),
              content: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(
                    Icons.check_circle,
                    color: AppColors.green,
                    size: 65,
                  ),
                  const SizedBox(height: 16),
                  Text(
                    'Order Placed Successfully!',
                    textAlign: TextAlign.center,
                    style: GoogleFonts.poppins(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: AppColors.brown,
                    ),
                  ),
                  const SizedBox(height: 10),
                  Text(
                    'Your order has been placed successfully.',
                    textAlign: TextAlign.center,
                    style: GoogleFonts.poppins(
                      fontSize: 12,
                      color: AppColors.grey,
                    ),
                  ),
                  const SizedBox(height: 16),
                  Text('Order ID: #${order.id}'),
                  const SizedBox(height: 6),
                  Text(
                    'Total: PKR ${order.totalAmount}',
                    style: GoogleFonts.poppins(
                      fontWeight: FontWeight.w600,
                      color: AppColors.orange,
                    ),
                  ),
                ],
              ),
              actions: [
                Center(
                  child: ElevatedButton(
                    onPressed: () {
                      Navigator.pop(context); // Success dialog close
                      Navigator.pushAndRemoveUntil(
                        context,
                        MaterialPageRoute(
                          builder: (context) => const CustomerHomeScreen(),
                        ),
                            (route) => false,
                      );
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.orange,
                      foregroundColor: AppColors.white,
                    ),
                    child: const Text('Continue Shopping'),
                  ),
                ),
              ],
            ),
          );
        }

        if (state is OrderSavedOffline) {
          context.read<CartBloc>().add(ClearCart());

          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Order saved as offline draft.'),
            ),
          );
        }

        if (state is OrderError) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('Failed to save order: ${state.message}'),
            ),
          );
        }
      },
      child: Scaffold(
        backgroundColor: AppColors.cream,

        body: BlocBuilder<CartBloc, CartState>(
          builder: (context, cartState) {
            final cartItems = cartState is CartUpdated
                ? cartState.items
                : <MenuItemModel>[];

            final totalItems = cartState is CartUpdated
                ? cartState.quantities.values.fold(
              0,
                  (sum, quantity) => sum + quantity,
            )
                : 0;

            return SafeArea(
              child: Padding(
                padding: const EdgeInsets.all(20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          'My Cart ($totalItems items)',
                          style: GoogleFonts.poppins(
                            fontSize: 22,
                            fontWeight: FontWeight.bold,
                            color: AppColors.brown,
                          ),
                        ),
                        IconButton(
                          onPressed: cartItems.isEmpty
                              ? null
                              : () {
                            showDialog(
                              context: context,
                              builder: (context) => AlertDialog(
                                title: const Text('Clear Cart?'),
                                content: const Text(
                                  'Are you sure you want to remove all items?',
                                ),
                                actions: [
                                  TextButton(
                                    onPressed: () =>
                                        Navigator.pop(context),
                                    child: const Text('Cancel'),
                                  ),
                                  TextButton(
                                    onPressed: () {
                                      context.read<CartBloc>().add(
                                        ClearCart(),
                                      );
                                      Navigator.pop(context);
                                    },
                                    child: const Text('Delete'),
                                  ),
                                ],
                              ),
                            );
                          },
                          icon: const Icon(
                            Icons.delete_outline,
                            color: Colors.red,
                          ),
                        ),
                      ],
                    ),

                    const SizedBox(height: 20),

                    Expanded(
                      child: cartItems.isEmpty
                          ? buildEmptyCart()
                          : ListView(
                        children: [
                          ...List.generate(
                            cartItems.length,
                                (index) => buildCartItem(index),
                          ),
                          const SizedBox(height: 24),
                          _buildDeliveryAddress(),
                          const SizedBox(height: 24),
                          _buildPaymentMethod(),
                          const SizedBox(height: 24),
                          const SizedBox(height: 10),
                          Text(
                            'Order Summary',
                            style: GoogleFonts.poppins(
                              fontSize: 16,
                              fontWeight: FontWeight.w600,
                              color: AppColors.brown,
                            ),
                          ),
                          const SizedBox(height: 12),
                          buildOrderSummary(),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            );
          },
        ),

        bottomNavigationBar: BlocBuilder<CartBloc, CartState>(
          builder: (context, state) {
            if (state is CartUpdated && state.items.isNotEmpty) {
              return _buildStickyBar();
            }

            return const SizedBox.shrink();
          },
        ),
      ),
    );
  }
}
