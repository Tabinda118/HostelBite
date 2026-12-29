import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:hostel_bite/utils/app_colors.dart';
import 'package:hostel_bite/screens/chef/chef_dashboard_screen.dart';
import 'package:hostel_bite/screens/chef/add_edit_meal_screen.dart';
import 'package:hostel_bite/screens/chef/chef_profile_screen.dart';

import 'package:flutter_bloc/flutter_bloc.dart';
import '../../blocs/order_bloc/order_bloc.dart';
import '../../blocs/order_bloc/order_event.dart';
import '../../blocs/order_bloc/order_state.dart';
import '../../models/order_model.dart';

import 'package:firebase_auth/firebase_auth.dart';




class ChefOrdersScreen extends StatefulWidget {
  const ChefOrdersScreen({super.key});

  @override
  State<ChefOrdersScreen> createState() => _ChefOrdersScreenState();
}

class _ChefOrdersScreenState extends State<ChefOrdersScreen> {
  String _selectedFilter = 'All';


  @override
  void initState() {
    super.initState();
    context.read<OrderBloc>().add(LoadOrders());
  }


  final List<String> _filters = [
    'All',
    'Placed',
    'Accepted',
    'Preparing',
    'Ready',
    'Completed',
    'Delivered',
    'Cancelled',
  ];

  List<OrderModel> _getFilteredOrders(List<OrderModel> allOrders) {
    final currentUser = FirebaseAuth.instance.currentUser;

    final chefOrders = allOrders
        .where((order) => order.chefId == currentUser?.uid)
        .toList();

    if (_selectedFilter == 'All') {
      return chefOrders;
    }

    return chefOrders
        .where((order) => order.status == _selectedFilter)
        .toList();
  }

  Color _getStatusColor(String status) {
    switch (status) {
      case 'Pending':
        return AppColors.orange;
      case 'Accepted':
        return AppColors.green;
      case 'Preparing':
        return AppColors.white;
      case 'Ready':
        return AppColors.orange;
      case 'Completed':
        return AppColors.white;
      case 'Delivered':
        return Colors.green.shade700;
      case 'Cancelled':
        return AppColors.red;
      default:
        return AppColors.orange;
    }
  }

  Color _getStatusBgColor(String status) {
    switch (status) {
      case 'Pending':
        return AppColors.orange.withOpacity(0.12);
      case 'Accepted':
        return AppColors.green.withOpacity(0.12);
      case 'Preparing':
        return AppColors.orange;
      case 'Ready':
        return AppColors.peach;
      case 'Completed':
        return AppColors.green;
      case 'Delivered':
        return Colors.green.shade100;
      case 'Cancelled':
        return AppColors.red.withOpacity(0.10);
      default:
        return AppColors.orange.withOpacity(0.12);
    }
  }

  void _updateStatus(String orderId, String newStatus) {
    if (newStatus == 'Cancelled') {
      showDialog(
        context: context,
        builder: (_) =>
            AlertDialog(
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(20)),
              title: Text(
                'Reject Order?',
                style: GoogleFonts.poppins(
                    fontWeight: FontWeight.w600, color: AppColors.brown),
              ),
              content: Text(
                'Are you sure you want to reject this order?',
                style: GoogleFonts.poppins(fontSize: 13, color: AppColors.grey),
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(context),
                  child: Text('Cancel',
                      style: GoogleFonts.poppins(color: AppColors.grey)),
                ),
                TextButton(
                  onPressed: () {
                    Navigator.pop(context);
                    _applyStatus(orderId, newStatus);
                  },
                  child: Text(
                    'Reject',
                    style: GoogleFonts.poppins(
                        color: AppColors.red, fontWeight: FontWeight.w600),
                  ),
                ),
              ],
            ),
      );
      return;
    }
    _applyStatus(orderId, newStatus);
  }

  void _applyStatus(String orderId, String newStatus) {
    context.read<OrderBloc>().add(
      UpdateOrderStatus(orderId, newStatus),
    );

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Order status updated to $newStatus'),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.cream,
      body: SafeArea(
        child: BlocBuilder<OrderBloc, OrderState>(
          builder: (context, state) {
            if (state is OrderLoading) {
              return const Center(
                child: CircularProgressIndicator(),
              );
            }

            if (state is OrderError) {
              return Center(child: Text(state.message));
            }

            if (state is OrderLoaded) {
              final orders = _getFilteredOrders(state.orders);

              return SingleChildScrollView(
                padding: const EdgeInsets.all(20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _buildHeader(),
                    const SizedBox(height: 16),
                    _buildFilters(),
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
          onTap: () => Navigator.pop(context),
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
                Icons.arrow_back, color: AppColors.orange, size: 20),
          ),
        ),
        const SizedBox(width: 12),
        Text(
          'Orders',
          style: GoogleFonts.poppins(
            fontSize: 20,
            fontWeight: FontWeight.w600,
            color: AppColors.brown,
          ),
        ),
      ],
    );
  }

  Widget _buildFilters() {
    return SizedBox(
      height: 36,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        itemCount: _filters.length,
        separatorBuilder: (_, __) => const SizedBox(width: 8),
        itemBuilder: (context, index) {
          final filter = _filters[index];
          final isActive = _selectedFilter == filter;
          return GestureDetector(
            onTap: () {
              setState(() {
                _selectedFilter = filter;
              });
            },
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
              decoration: BoxDecoration(
                color: isActive ? AppColors.orange : AppColors.white,
                borderRadius: BorderRadius.circular(20),
                border: Border.all(
                  color: isActive ? AppColors.orange : AppColors.border,
                  width: 1,
                ),
              ),
              child: Text(
                filter,
                style: GoogleFonts.poppins(
                  fontSize: 11,
                  fontWeight: FontWeight.w500,
                  color: isActive ? AppColors.white : AppColors.brown,
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildOrderCard(OrderModel order) {
    final statusColor = _getStatusColor(order.status);
    final statusBg = _getStatusBgColor(order.status);
    final isPending =
        order.status == 'Pending' || order.status == 'Placed';

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(20),
        border: isPending
            ? Border.all(color: AppColors.orange, width: 1.5)
            : null,
        boxShadow: [
          BoxShadow(
            color: AppColors.orange.withOpacity(0.08),
            blurRadius: 20,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Order ${order.id}',
                style: GoogleFonts.poppins(
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                  color: AppColors.brown,
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(
                    horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: statusBg,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Text(
                  order.status,
                  style: GoogleFonts.poppins(
                    fontSize: 10,
                    fontWeight: FontWeight.w600,
                    color: statusColor,
                  ),
                ),
              ),
            ],
          ),
          const Padding(
            padding: EdgeInsets.symmetric(vertical: 10),
            child: Divider(color: AppColors.border, height: 1),
          ),

          Row(
            children: [
              const Icon(
                Icons.person_outline,
                color: AppColors.orange,
                size: 12,
              ),
              const SizedBox(width: 4),
              Text(
                'Customer ID: ${order.customerId}',
                style: GoogleFonts.poppins(
                  fontSize: 11,
                  color: AppColors.grey,
                ),
              ),
            ],
          ),
          const Padding(
            padding: EdgeInsets.symmetric(vertical: 10),
            child: Divider(color: AppColors.border, height: 1),
          ),
          ...order.items.map<Widget>((item) {
            return Padding(
              padding: const EdgeInsets.only(bottom: 4),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    '${item['name'] ?? 'Meal'} (${item['portion'] ?? 'Full'}) ×${item['qty'] ?? 1}',
                    style: GoogleFonts.poppins(
                        fontSize: 11, color: AppColors.grey),
                  ),
                  Text(
                    'PKR ${((item['price'] ?? 0) as num) * ((item['qty'] ?? 1) as num)}',
                    style: GoogleFonts.poppins(
                        fontSize: 11, color: AppColors.grey),
                  ),
                ],
              ),
            );
          }).toList(),
          ...order.items.map<Widget>((item) {
            final instructions = (item['instructions'] ?? '').toString();

            if (instructions.isEmpty) {
              return const SizedBox.shrink();
            }

            return Container(
              width: double.infinity,
              margin: const EdgeInsets.only(top: 6),
              padding: const EdgeInsets.symmetric(
                horizontal: 10,
                vertical: 8,
              ),
              decoration: BoxDecoration(
                color: AppColors.peach,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Text(
                '📝 ${item['name']}: $instructions',
                style: GoogleFonts.poppins(
                  fontSize: 11,
                  fontStyle: FontStyle.italic,
                  color: AppColors.brown,
                ),
              ),
            );
          }),
          const Padding(
            padding: EdgeInsets.symmetric(vertical: 10),
            child: Divider(color: AppColors.border, height: 1),
          ),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Total',
                style: GoogleFonts.poppins(
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                  color: AppColors.brown,
                ),
              ),
              Text(
                'PKR ${order.totalAmount}',
                style: GoogleFonts.poppins(
                  fontSize: 15,
                  fontWeight: FontWeight.bold,
                  color: AppColors.orange,
                ),
              ),
            ],
          ),
          const SizedBox(height: 4),
          Align(
            alignment: Alignment.centerRight,
            child: Text(
              order.createdAt.toLocal().toString().split('.')[0],
              style: GoogleFonts.poppins(
                fontSize: 10,
                color: AppColors.grey,
              ),
            ),
          ),
          const SizedBox(height: 12),
          _buildActionButtons(order),
        ],
      ),
    );
  }

  Widget _buildActionButtons(OrderModel order) {
    final status = order.status;

    if (status == 'Pending' || status == 'Placed') {
      return Row(
        children: [
          Expanded(
            child: SizedBox(
              height: 36,
              child: OutlinedButton(
                onPressed: () => _updateStatus(order.id, 'Cancelled'),
                style: OutlinedButton.styleFrom(
                  foregroundColor: AppColors.red,
                  side: const BorderSide(color: AppColors.red, width: 1.5),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14),
                  ),
                ),
                child: Text(
                  'Reject',
                  style: GoogleFonts.poppins(
                      fontSize: 12, fontWeight: FontWeight.w600),
                ),
              ),
            ),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: SizedBox(
              height: 36,
              child: ElevatedButton(
                onPressed: () => _updateStatus(order.id, 'Accepted'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.orange,
                  foregroundColor: AppColors.white,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14),
                  ),
                  elevation: 0,
                ),
                child: Text(
                  'Accept Order',
                  style: GoogleFonts.poppins(
                      fontSize: 12, fontWeight: FontWeight.w600),
                ),
              ),
            ),
          ),
        ],
      );
    }

    if (status == 'Accepted') {
      return SizedBox(
        width: double.infinity,
        height: 36,
        child: ElevatedButton(
          onPressed: () => _updateStatus(order.id, 'Preparing'),
          style: ElevatedButton.styleFrom(
            backgroundColor: AppColors.orange,
            foregroundColor: AppColors.white,
            shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(14)),
            elevation: 0,
          ),
          child: Text(
            'Start Preparing →',
            style: GoogleFonts.poppins(
                fontSize: 12, fontWeight: FontWeight.w600),
          ),
        ),
      );
    }

    if (status == 'Preparing') {
      return SizedBox(
        width: double.infinity,
        height: 36,
        child: ElevatedButton(
          onPressed: () => _updateStatus(order.id, 'Ready'),
          style: ElevatedButton.styleFrom(
            backgroundColor: AppColors.orange,
            foregroundColor: AppColors.white,
            shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(14)),
            elevation: 0,
          ),
          child: Text(
            'Mark as Ready →',
            style: GoogleFonts.poppins(
                fontSize: 12, fontWeight: FontWeight.w600),
          ),
        ),
      );
    }

    if (status == 'Ready') {
      return SizedBox(
        width: double.infinity,
        height: 36,
        child: ElevatedButton(
          onPressed: () => _updateStatus(order.id, 'Delivered'),
          style: ElevatedButton.styleFrom(
            backgroundColor: AppColors.orange,
            foregroundColor: AppColors.white,
            shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(14)),
            elevation: 0,
          ),
          child: Text(
            'Mark as Delivered →',
            style: GoogleFonts.poppins(
                fontSize: 12, fontWeight: FontWeight.w600),
          ),
        ),
      );
    }

    return const SizedBox.shrink();
  }

  Widget _buildEmptyState() {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 80),
      child: Column(
        children: [
          Container(
            width: 140,
            height: 140,
            decoration: const BoxDecoration(
              color: AppColors.peach,
              shape: BoxShape.circle,
            ),
            child: const Icon(
                Icons.receipt_long, color: AppColors.orange, size: 60),
          ),
          const SizedBox(height: 24),
          Text(
            'No orders here',
            style: GoogleFonts.poppins(
              fontSize: 20,
              fontWeight: FontWeight.w600,
              color: AppColors.brown,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'New orders will appear here when customers order.',
            textAlign: TextAlign.center,
            style: GoogleFonts.poppins(
                fontSize: 13, color: AppColors.grey, height: 1.5),
          ),
        ],
      ),
    );
  }

  Widget _buildBottomNav() {
    return Container(
      margin: EdgeInsets.fromLTRB(
        16,
        0,
        16,
        16 + MediaQuery.of(context).padding.bottom,
      ),
      height: 68,
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(24),
        boxShadow: [
          BoxShadow(
            color: AppColors.orange.withOpacity(0.15),
            blurRadius: 24,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceAround,
        children: [
          _buildNavItem(Icons.home, 'Dashboard', false, () {
            Navigator.pushReplacement(context, MaterialPageRoute(
              builder: (_) => const ChefDashboardScreen(),
            ));
          }),
          _buildNavItem(Icons.receipt_long, 'Orders', true, () {}),
          _buildNavItem(Icons.add, 'Add Meal', false, () {
            Navigator.push(context, MaterialPageRoute(
              builder: (_) => const AddEditMealScreen(),
            ));
          }),
          _buildNavItem(Icons.person_outline, 'Profile', false, () {
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (_) => const ChefProfileScreen(),
              ),
            );
          }),
        ],
      ),
    );
  }

  Widget _buildNavItem(IconData icon, String label, bool isActive,
      VoidCallback onTap) {
    return GestureDetector(
      onTap: onTap,
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            width: 40,
            height: 26,
            decoration: BoxDecoration(
              color: isActive ? AppColors.peach : Colors.transparent,
              borderRadius: BorderRadius.circular(20),
            ),
            child: Icon(
              icon,
              size: 22,
              color: isActive ? AppColors.orange : AppColors.grey,
            ),
          ),
          const SizedBox(height: 2),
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