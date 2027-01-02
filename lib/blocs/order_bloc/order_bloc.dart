import 'package:flutter_bloc/flutter_bloc.dart';

import '../../repositories/order_repository.dart';
import 'order_event.dart';
import 'order_state.dart';

import 'dart:async';
import '../../models/order_model.dart';
import 'package:connectivity_plus/connectivity_plus.dart';
import '../../services/notification_service.dart';
import 'package:flutter/foundation.dart';

class OrderBloc extends Bloc<OrderEvent, OrderState> {
  final OrderRepository orderRepository;

  // Internet connectivity changes ko listen karne ke liye.
  StreamSubscription<List<ConnectivityResult>>? connectivitySubscription;
  StreamSubscription<List<OrderModel>>? ordersSubscription;



  OrderBloc({required this.orderRepository}) : super(OrderInitial()) {

    // App start hone par internet check karta hai.
    Connectivity().checkConnectivity().then((results) async {
      if (results.any((result) => result != ConnectivityResult.none)) {
        try {
          await orderRepository.syncDraftOrders();
        } catch (e) {
          // Connectivity dobara change hone par sync retry ho sakta hai.
        }
      }
    });

    // Internet connection changes ko listen karta hai.
    connectivitySubscription =
        Connectivity().onConnectivityChanged.listen((results) async {
          // Check karta hai ke internet available hai ya nahi.
          if (results.any((result) => result != ConnectivityResult.none)) {
            try {
              // Internet available hone par Draft orders sync karta hai.
              await orderRepository.syncDraftOrders();
            } catch (e) {
              // Sync fail hone par error handle karta hai.
            }
          }
        });

    // Load orders
    on<LoadOrders>((event, emit) async {
      emit(OrderLoading());

      await ordersSubscription?.cancel();

      try {
        ordersSubscription = orderRepository
            .streamOrdersFromFirestore()
            .listen(
              (orders) {
            add(OrdersUpdated(orders));
          },
          onError: (error) {
            add(OrdersUpdateFailed(error.toString()));
          },
        );
      } catch (e) {
        emit(OrderError(e.toString()));
      }
    });

    on<OrdersUpdated>((event, emit) {
      emit(OrderLoaded(event.orders));
    });

    on<OrdersUpdateFailed>((event, emit) {
      emit(OrderError(event.message));
    });


    on<AddOrder>((event, emit) async {
      try {
        final results = await Connectivity().checkConnectivity();

        // Internet available hai to Chef ki availability check karo.
        if (results.any((result) => result != ConnectivityResult.none)) {
          final isAvailable = await orderRepository.isChefAvailable(
            event.order.chefId,
          );

          if (!isAvailable) {
            emit(OrderError(
              'This chef is currently unavailable. Please try another chef.',
            ));
            return;
          }

          // Chef available hai: normal online order.
          await orderRepository.addOrderToFirestore(event.order);

          // Order successfully save hone ke baad Chef ko notification bhejo.
          try {
            await NotificationService().sendNotification(
              userId: event.order.chefId,
              title: 'New Order Received',
              message: 'You received a new order #${event.order.id}.',
              type: 'new_order',
              orderId: event.order.id,
            );
          } catch (e) {
            debugPrint('NOTIFICATION ERROR: $e');
          }
          emit(OrderAdded(event.order));
          return;
        }

        // Internet nahi hai: existing offline Draft behavior.
        final draftOrder = event.order.copyWith(status: 'Draft');

        await orderRepository.addOrder(draftOrder);

        emit(OrderSavedOffline(draftOrder));
      } catch (e) {
        emit(OrderError(e.toString()));
      }
    });




// Update order status
    on<UpdateOrderStatus>((event, emit) async {
      try {
        await orderRepository.updateOrderStatusInFirestore(
          event.id,
          event.status,
        );

      } catch (e) {
        emit(OrderError(e.toString()));
      }
    });



  }

  // Connectivity listener ko properly close karta hai.
  @override
  Future<void> close() async {
    await connectivitySubscription?.cancel();
    await ordersSubscription?.cancel();
    await super.close();
  }
}