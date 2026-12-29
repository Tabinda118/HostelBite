import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:hostel_bite/utils/app_colors.dart';


import 'package:flutter_bloc/flutter_bloc.dart';
import '../../blocs/order_bloc/order_bloc.dart';
import '../../blocs/order_bloc/order_event.dart';
import '../../blocs/order_bloc/order_state.dart';
import '../../models/order_model.dart';

import 'package:hostel_bite/screens/customer/customer_home_screen.dart';
import 'package:hostel_bite/screens/profile/profile_settings_screen.dart';

import 'package:firebase_auth/firebase_auth.dart';

import '../../widgets/meal_image.dart';
import 'track_order_screen.dart';


class MyOrdersScreen extends StatefulWidget {
  const MyOrdersScreen({super.key});

  @override
  State<MyOrdersScreen> createState() => _MyOrdersScreenState();
}

class _MyOrdersScreenState extends State<MyOrdersScreen> {
  int _selectedTab = 0;



  @override
  void initState() {
    super.initState();

    context.read<OrderBloc>().add(LoadOrders());
  }




  Widget _detailRow(String title, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 5),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 90,
            child: Text(
              title,
              style: GoogleFonts.poppins(
                fontSize: 11,
                color: AppColors.grey,
              ),
            ),
          ),
          Expanded(
            child: Text(
              value,
              style: GoogleFonts.poppins(
                fontSize: 11,
                fontWeight: FontWeight.w500,
                color: AppColors.brown,
              ),
            ),
          ),
        ],
      ),
    );
  }




  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.cream,
      body: SafeArea(
        bottom: false,
        child: BlocBuilder<OrderBloc, OrderState>(
          builder: (context, state) {
            if (state is OrderLoading) {
              return const Center(
                child: CircularProgressIndicator(),
              );
            }
            if (state is OrderError) {
              return Center(
                child: Text(state.message),
              );
            }

            if (state is OrderLoaded) {
              final currentUser = FirebaseAuth.instance.currentUser;
              debugPrint('TOTAL LOADED ORDERS: ${state.orders.length}');

              for (final order in state.orders) {
                debugPrint(
                  'ORDER: ${order.id} | CUSTOMER: ${order.customerId} | '
                      'STATUS: ${order.status} | ITEMS: ${order.items}',
                );
              }

              debugPrint('CURRENT USER UID: ${currentUser?.uid}');

              final customerOrders = state.orders
                  .where((order) => order.customerId == currentUser?.uid)
                  .toList();

              const activeStatuses = [
                'Draft',
                'Placed',
                'Pending',
                'Accepted',
                'Preparing',
                'Ready',
                'Out for Delivery',
              ];

              final orders = customerOrders.where((order) {
                final isActive = activeStatuses.contains(order.status);

                return _selectedTab == 0 ? isActive : !isActive;
              }).toList();

              orders.sort(
                    (a, b) => b.createdAt.compareTo(a.createdAt),
              );


            return SingleChildScrollView(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _buildHeader(),
                  const SizedBox(height: 16),
                  _buildTabs(),
                  const SizedBox(height: 16),
                  if (orders.isEmpty)
                    _buildEmptyState()
                  else
                    ...orders.map((order) => _buildOrderCard(order)),
                ],
              ),
            );
            }

            return const SizedBox();
          },
        ),
      ),
      bottomNavigationBar: _buildBottomNav(),
    );
  }



  Widget _buildHeader() {
    return Row(
      children: [
        GestureDetector(
          onTap: () {
            Navigator.pop(context);
          },
          child: Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: AppColors.white,
              shape: BoxShape.circle,
              boxShadow: [
                BoxShadow(
                  color: AppColors.orange.withOpacity(0.1),
                  blurRadius: 20,
                  offset: const Offset(0, 6),
                ),
              ],
            ),
            child: const Icon(
              Icons.arrow_back,
              color: AppColors.orange,
              size: 20,
            ),
          ),
        ),
        const SizedBox(width: 12),
        Text(
          'My Orders',
          style: GoogleFonts.poppins(
            fontSize: 20,
            fontWeight: FontWeight.w600,
            color: AppColors.brown,
          ),
        ),
      ],
    );
  }
  Widget _buildTabs() {
    return Container(
      decoration: const BoxDecoration(
        border: Border(
          bottom: BorderSide(
            color: AppColors.border,
            width: 1,
          ),
        ),
      ),
      child: Row(
        children: [
          _buildTab('Current', 0),
          const SizedBox(width: 24),
          _buildTab('History', 1),
        ],
      ),
    );
  }

  Widget _buildTab(String label, int index) {
    final isActive = _selectedTab == index;

    return GestureDetector(
      onTap: () {
        setState(() {
          _selectedTab = index;
        });
      },
      child: Container(
        padding: const EdgeInsets.only(
          bottom: 10,
          top: 4,
        ),
        decoration: BoxDecoration(
          border: Border(
            bottom: BorderSide(
              color: isActive
                  ? AppColors.orange
                  : Colors.transparent,
              width: 2,
            ),
          ),
        ),
        child: Text(
          label,
          style: GoogleFonts.poppins(
            fontSize: 13,
            fontWeight: isActive
                ? FontWeight.w600
                : FontWeight.w500,
            color: isActive
                ? AppColors.orange
                : AppColors.grey,
          ),
        ),
      ),
    );
  }


  Widget _buildOrderCard(OrderModel order){

    final firstItem = order.items.isNotEmpty
        ? order.items.first
        : <String, dynamic>{};

    final mealImage = (firstItem['image'] ?? '').toString();

    final isCurrent = _selectedTab == 0;

    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Order ID and status
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                order.id,
                style: GoogleFonts.poppins(
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  color: AppColors.brown,
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 5,
                ),
                decoration: BoxDecoration(
                  color: _getStatusBgColor(order.status),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(
                  order.status,
                  style: GoogleFonts.poppins(
                    fontSize: 10,
                    fontWeight: FontWeight.w600,
                    color: _getStatusColor(order.status),
                  ),
                ),
              ),
            ],
          ),

          const SizedBox(height: 14),

          // Food image and details
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 65,
                height: 65,
                decoration: BoxDecoration(
                  color: AppColors.peach,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(12),
                  child: MealImage(
                    imagePath: mealImage,
                    width: 65,
                    height: 65,
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    ...order.items.map((item) {
                      final quantity = (item['qty'] ?? 1) as num;
                      final price = (item['price'] ?? 0) as num;

                      return Padding(
                        padding: const EdgeInsets.only(bottom: 8),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              item['name'] ?? 'Meal',
                              style: GoogleFonts.poppins(
                                fontSize: 13,
                                fontWeight: FontWeight.w600,
                                color: AppColors.brown,
                              ),
                            ),
                            Text(
                              '${item['portion'] ?? 'Full'} • Qty: ${quantity.toInt()} • PKR ${(price * quantity).toStringAsFixed(0)}',
                              style: GoogleFonts.poppins(
                                fontSize: 10,
                                color: AppColors.grey,
                              ),
                            ),
                            if ((item['instructions'] ?? '').toString().isNotEmpty)
                              Text(
                                'Note: ${item['instructions']}',
                                style: GoogleFonts.poppins(
                                  fontSize: 10,
                                  color: AppColors.grey,
                                ),
                              ),
                          ],
                        ),
                      );
                    }),
                    Text(
                      order.createdAt.toLocal().toString().split('.')[0],
                      style: GoogleFonts.poppins(
                        fontSize: 10,
                        color: AppColors.grey,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),

          const SizedBox(height: 14),
          const Divider(color: AppColors.border),
          const SizedBox(height: 10),

          // Total and action buttons
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Total Amount',
                    style: GoogleFonts.poppins(
                      fontSize: 10,
                      color: AppColors.grey,
                    ),
                  ),
                  Text(
                    'Rs. ${order.totalAmount}',
                    style: GoogleFonts.poppins(
                      fontSize: 14,
                      fontWeight: FontWeight.w700,
                      color: AppColors.brown,
                    ),
                  ),
                ],
              ),
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  if (isCurrent)
                    ElevatedButton(
                      onPressed: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => TrackOrderScreen(order: order),
                          ),
                        );
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.orange,
                        foregroundColor: AppColors.white,
                        padding: const EdgeInsets.symmetric(horizontal: 10),
                      ),
                      child: const Text('Track Order'),
                    )
                  else
                    OutlinedButton(
                      onPressed: () {
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(
                            content: Text('Reorder feature coming soon!'),
                          ),
                        );
                      },
                      style: OutlinedButton.styleFrom(
                        backgroundColor: AppColors.white,
                        foregroundColor: AppColors.orange,
                        side: BorderSide(
                          color: AppColors.orange.withOpacity(0.6),
                          width: 1,
                        ),
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 8,
                        ),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(8),
                        ),
                      ),
                      child: const Text('Reorder'),
                    ),
                  const SizedBox(width: 4),
                  TextButton(
                    onPressed: () {
                      showDialog(
                        context: context,
                        builder: (context) {
                          final firstItem = order.items.isNotEmpty
                              ? order.items.first
                              : <String, dynamic>{};


                          return AlertDialog(
                            backgroundColor: AppColors.white,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(24),
                            ),
                            insetPadding: const EdgeInsets.symmetric(horizontal: 20),
                            titlePadding: const EdgeInsets.fromLTRB(20, 20, 20, 8),
                            contentPadding: const EdgeInsets.fromLTRB(20, 8, 20, 12),

                            title: Row(
                              children: [
                                Container(
                                  padding: const EdgeInsets.all(10),
                                  decoration: BoxDecoration(
                                    color: AppColors.peach,
                                    borderRadius: BorderRadius.circular(12),
                                  ),
                                  child: const Icon(
                                    Icons.receipt_long,
                                    color: AppColors.orange,
                                  ),
                                ),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: Text(
                                    'Order Details',
                                    style: GoogleFonts.poppins(
                                      fontSize: 18,
                                      fontWeight: FontWeight.w600,
                                      color: AppColors.brown,
                                    ),
                                  ),
                                ),
                              ],
                            ),

                            content: SizedBox(
                              width: double.maxFinite,
                              child: SingleChildScrollView(
                                child: Column(
                                  mainAxisSize: MainAxisSize.min,
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Container(
                                      width: double.infinity,
                                      padding: const EdgeInsets.all(12),
                                      decoration: BoxDecoration(
                                        color: AppColors.peach.withOpacity(0.5),
                                        borderRadius: BorderRadius.circular(12),
                                      ),
                                      child: Column(
                                        crossAxisAlignment: CrossAxisAlignment.start,
                                        children: [
                                          Text(
                                            'ORDER ID',
                                            style: GoogleFonts.poppins(
                                              fontSize: 10,
                                              fontWeight: FontWeight.w600,
                                              color: AppColors.grey,
                                            ),
                                          ),
                                          const SizedBox(height: 4),
                                          Text(
                                            order.id,
                                            style: GoogleFonts.poppins(
                                              fontSize: 12,
                                              fontWeight: FontWeight.w600,
                                              color: AppColors.brown,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),

                                    const SizedBox(height: 18),

                                    Text(
                                      'Ordered Meals',
                                      style: GoogleFonts.poppins(
                                        fontSize: 15,
                                        fontWeight: FontWeight.w600,
                                        color: AppColors.brown,
                                      ),
                                    ),

                                    const SizedBox(height: 10),

                                    ...order.items.map((item) {
                                      final quantity = (item['qty'] ?? 1) as num;
                                      final price = (item['price'] ?? 0) as num;

                                      return Container(
                                        width: double.infinity,
                                        margin: const EdgeInsets.only(bottom: 10),
                                        padding: const EdgeInsets.all(12),
                                        decoration: BoxDecoration(
                                          color: Colors.white,
                                          border: Border.all(
                                            color: AppColors.peach,
                                          ),
                                          borderRadius: BorderRadius.circular(14),
                                        ),
                                        child: Column(
                                          crossAxisAlignment: CrossAxisAlignment.start,
                                          children: [
                                            Text(
                                              item['name'] ?? 'Meal',
                                              style: GoogleFonts.poppins(
                                                fontSize: 14,
                                                fontWeight: FontWeight.w600,
                                                color: AppColors.brown,
                                              ),
                                            ),
                                            const SizedBox(height: 8),
                                            _detailRow(
                                              'Chef',
                                              (item['chef'] ?? 'Chef').toString(),
                                            ),
                                            _detailRow(
                                              'Portion',
                                              (item['portion'] ?? 'Full').toString(),
                                            ),
                                            _detailRow(
                                              'Quantity',
                                              quantity.toInt().toString(),
                                            ),
                                            _detailRow(
                                              'Price',
                                              'PKR ${(price * quantity).toStringAsFixed(0)}',
                                            ),
                                            if ((item['instructions'] ?? '')
                                                .toString()
                                                .isNotEmpty)
                                              _detailRow(
                                                'Instructions',
                                                item['instructions'].toString(),
                                              ),
                                          ],
                                        ),
                                      );
                                    }),

                                    const SizedBox(height: 8),

                                    Container(
                                      width: double.infinity,
                                      padding: const EdgeInsets.all(14),
                                      decoration: BoxDecoration(
                                        color: AppColors.peach.withOpacity(0.5),
                                        borderRadius: BorderRadius.circular(14),
                                      ),
                                      child: Column(
                                        children: [
                                          Row(
                                            children: [
                                              Text(
                                                'Order Status',
                                                style: GoogleFonts.poppins(
                                                  fontSize: 13,
                                                  color: AppColors.brown,
                                                ),
                                              ),
                                              const Spacer(),
                                              Text(
                                                order.status,
                                                style: GoogleFonts.poppins(
                                                  fontSize: 12,
                                                  fontWeight: FontWeight.w600,
                                                  color: AppColors.orange,
                                                ),
                                              ),
                                            ],
                                          ),
                                          const Divider(height: 20),
                                          Row(
                                            children: [
                                              Text(
                                                'Total Amount',
                                                style: GoogleFonts.poppins(
                                                  fontSize: 14,
                                                  fontWeight: FontWeight.w600,
                                                  color: AppColors.brown,
                                                ),
                                              ),
                                              const Spacer(),
                                              Text(
                                                'PKR ${order.totalAmount}',
                                                style: GoogleFonts.poppins(
                                                  fontSize: 16,
                                                  fontWeight: FontWeight.w700,
                                                  color: AppColors.orange,
                                                ),
                                              ),
                                            ],
                                          ),
                                        ],
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),

                            actionsPadding: const EdgeInsets.fromLTRB(20, 0, 20, 16),
                            actions: [
                              SizedBox(
                                width: double.infinity,
                                child: ElevatedButton(
                                  onPressed: () => Navigator.pop(context),
                                  style: ElevatedButton.styleFrom(
                                    backgroundColor: AppColors.orange,
                                    foregroundColor: Colors.white,
                                    elevation: 0,
                                    padding: const EdgeInsets.symmetric(vertical: 12),
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(12),
                                    ),
                                  ),
                                  child: Text(
                                    'Close',
                                    style: GoogleFonts.poppins(
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                ),
                              ),
                            ],
                          );

                        },
                      );
                    },
                    style: TextButton.styleFrom(
                      backgroundColor: AppColors.white,
                      foregroundColor: AppColors.orange,
                      side: BorderSide(
                        color: AppColors.orange.withOpacity(0.6),
                        width: 1,
                      ),
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 8,
                      ),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(8),
                      ),
                    ),
                    child: const Text('View Details'),
                  ),
                ],
              ),
            ],
          ),
        ],
      ),
    );
  }

  Color _getStatusColor(String status) {
    switch (status) {
      case 'Pending':
        return AppColors.gold;
      case 'Placed':
        return AppColors.orange;
      case 'Accepted':
        return AppColors.green;
      case 'Preparing':
        return AppColors.white;
      case 'Ready':
        return Colors.white;
      case 'Completed':
        return AppColors.white;
      case 'Out for Delivery':
        return AppColors.orange;
      case 'Delivered':
        return AppColors.white;
      case 'Cancelled':
        return AppColors.red;
      default:
        return AppColors.grey;
    }
  }

  Color _getStatusBgColor(String status) {
    switch (status) {
      case 'Pending':
        return AppColors.gold.withOpacity(0.15);
      case 'Placed':
        return AppColors.peach;
      case 'Accepted':
        return AppColors.green.withOpacity(0.15);
      case 'Preparing':
        return AppColors.orange;
      case 'Ready':
        return Colors.green.shade700;

      case 'Completed':
        return Colors.green.shade700;
      case 'Out for Delivery':
        return AppColors.peach;
      case 'Delivered':
        return AppColors.green;
      case 'Cancelled':
        return AppColors.red.withOpacity(0.1);
      default:
        return AppColors.grey.withOpacity(0.1);
    }
  }

  Widget _buildEmptyState() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 50),
        child: Column(
          children: [
            Icon(
              Icons.receipt_long_outlined,
              size: 65,
              color: AppColors.orange.withOpacity(0.5),
            ),
            const SizedBox(height: 16),
            Text(
              _selectedTab == 0
                  ? 'No Current Orders'
                  : 'No Order History',
              style: GoogleFonts.poppins(
                fontSize: 16,
                fontWeight: FontWeight.w600,
                color: AppColors.brown,
              ),
            ),
            const SizedBox(height: 6),
            Text(
              _selectedTab == 0
                  ? 'Your active orders will appear here.'
                  : 'Your completed orders will appear here.',
              textAlign: TextAlign.center,
              style: GoogleFonts.poppins(
                fontSize: 12,
                color: AppColors.grey,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildBottomNav() {
    return Container(
      margin: EdgeInsets.fromLTRB(
        16, 0, 16, 16 + MediaQuery.of(context).padding.bottom,
      ),
      padding: const EdgeInsets.symmetric(vertical: 12),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: AppColors.brown.withOpacity(0.05),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceAround,
        children: [
          _buildNavItem(Icons.home_outlined, 'Home', false),
          _buildNavItem(Icons.favorite_border, 'Favorites', false),
          _buildNavItem(Icons.receipt_long, 'Orders', true),
          _buildNavItem(Icons.person_outline, 'Profile', false),
        ],
      ),
    );
  }

  Widget _buildNavItem(IconData icon, String label, bool isActive) {
    return GestureDetector(
      onTap: () {
        if (label == 'Home') {
          Navigator.pushAndRemoveUntil(
            context,
            MaterialPageRoute(
              builder: (_) => const CustomerHomeScreen(),
            ),
                (route) => false,
          );
        } else if (label == 'Favorites') {
          Navigator.pushAndRemoveUntil(
            context,
            MaterialPageRoute(
              builder: (_) => const CustomerHomeScreen(),
            ),
                (route) => false,
          );
        } else if (label == 'Profile') {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (_) => ProfileSettingsScreen(
                onFavoritesTap: () {
                  Navigator.pop(context);
                },
              ),
            ),
          );
        }
      },
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            icon,
            color: isActive ? AppColors.orange : AppColors.grey,
            size: 22,
          ),
          const SizedBox(height: 4),
          Text(
            label,
            style: GoogleFonts.poppins(
              fontSize: 10,
              fontWeight: isActive ? FontWeight.w600 : FontWeight.w400,
              color: isActive ? AppColors.orange : AppColors.grey,
            ),
          ),
        ],
      ),
    );
  }
}