
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:hostel_bite/blocs/order_bloc/order_bloc.dart';
import 'package:hostel_bite/blocs/order_bloc/order_state.dart';
import 'package:hostel_bite/utils/app_colors.dart';

import '../../models/order_model.dart';

class TrackOrderScreen extends StatelessWidget {
  final OrderModel order;

  const TrackOrderScreen({
    super.key,
    required this.order,
  });

  final List<String> steps = const [
    'Placed',
    'Accepted',
    'Preparing',
    'Ready',
    'Delivered',
  ];

  int getCurrentStep(String status) {
    switch (status) {
      case 'Placed':
      case 'Pending':
        return 0;
      case 'Accepted':
        return 1;
      case 'Preparing':
        return 2;
      case 'Ready':
        return 3;
      case 'Delivered':
      case 'Completed':
        return 4;
      default:
        return -1;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.cream,
      appBar: AppBar(
        backgroundColor: AppColors.cream,
        elevation: 0,
        title: Text(
          'Track Order',
          style: GoogleFonts.poppins(
            color: AppColors.brown,
            fontWeight: FontWeight.w600,
          ),
        ),
        iconTheme: const IconThemeData(
          color: AppColors.brown,
        ),
      ),
      body: BlocBuilder<OrderBloc, OrderState>(
        builder: (context, state) {
          OrderModel currentOrder = order;

          if (state is OrderLoaded) {
            for (final item in state.orders) {
              if (item.id == order.id) {
                currentOrder = item;
                break;
              }
            }
          }

          final status = currentOrder.status;
          final currentStep = getCurrentStep(status);
          final isCancelled = status == 'Cancelled';

          return SingleChildScrollView(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // ORDER DETAILS
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(18),
                  decoration: BoxDecoration(
                    color: AppColors.white,
                    borderRadius: BorderRadius.circular(18),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Order #${currentOrder.id}',
                        style: GoogleFonts.poppins(
                          fontSize: 15,
                          fontWeight: FontWeight.w600,
                          color: AppColors.brown,
                        ),
                      ),
                      const SizedBox(height: 10),
                      Text(
                        'Current Status: $status',
                        style: GoogleFonts.poppins(
                          fontSize: 14,
                          color: AppColors.orange,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const SizedBox(height: 5),
                      Text(
                        'Total: PKR ${currentOrder.totalAmount}',
                        style: GoogleFonts.poppins(
                          fontSize: 13,
                          color: AppColors.grey,
                        ),
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 25),

                // ORDER ITEMS
                Text(
                  'Order Items',
                  style: GoogleFonts.poppins(
                    fontSize: 17,
                    fontWeight: FontWeight.w600,
                    color: AppColors.brown,
                  ),
                ),

                const SizedBox(height: 12),

                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: AppColors.white,
                    borderRadius: BorderRadius.circular(18),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      ...currentOrder.items.map((item) {
                        return Padding(
                          padding: const EdgeInsets.only(bottom: 12),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                item['name']?.toString() ?? 'Meal',
                                style: GoogleFonts.poppins(
                                  fontWeight: FontWeight.w600,
                                  color: AppColors.brown,
                                ),
                              ),
                              Text(
                                'Chef: ${item['chef'] ?? 'Home Chef'}',
                                style: GoogleFonts.poppins(
                                  fontSize: 12,
                                  color: AppColors.grey,
                                ),
                              ),
                              Text(
                                'Quantity: ${item['qty'] ?? 1}  |  PKR ${item['price'] ?? 0}',
                                style: GoogleFonts.poppins(
                                  fontSize: 12,
                                  color: AppColors.orange,
                                ),
                              ),
                            ],
                          ),
                        );
                      }),
                    ],
                  ),
                ),

                const SizedBox(height: 25),

                // ORDER PROGRESS
                Text(
                  'Order Progress',
                  style: GoogleFonts.poppins(
                    fontSize: 17,
                    fontWeight: FontWeight.w600,
                    color: AppColors.brown,
                  ),
                ),

                const SizedBox(height: 20),

                if (isCancelled)
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(15),
                    decoration: BoxDecoration(
                      color: AppColors.red.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: const Text(
                      'This order has been cancelled.',
                      style: TextStyle(
                        color: AppColors.red,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  )
                else
                  ...List.generate(steps.length, (index) {
                    final isCompleted = currentStep >= index;
                    final isLast = index == steps.length - 1;

                    return Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Column(
                          children: [
                            Icon(
                              isCompleted
                                  ? Icons.check_circle
                                  : Icons.radio_button_unchecked,
                              color: isCompleted
                                  ? AppColors.green
                                  : AppColors.grey,
                              size: 27,
                            ),
                            if (!isLast)
                              Container(
                                width: 2,
                                height: 45,
                                color: isCompleted
                                    ? AppColors.green
                                    : AppColors.border,
                              ),
                          ],
                        ),
                        const SizedBox(width: 14),
                        Padding(
                          padding: const EdgeInsets.only(top: 3),
                          child: Text(
                            steps[index],
                            style: GoogleFonts.poppins(
                              fontSize: 14,
                              fontWeight: isCompleted
                                  ? FontWeight.w600
                                  : FontWeight.w400,
                              color: isCompleted
                                  ? AppColors.brown
                                  : AppColors.grey,
                            ),
                          ),
                        ),
                      ],
                    );
                  }),
              ],
            ),
          );
        },
      ),
    );
  }
}
