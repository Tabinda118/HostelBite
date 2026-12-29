import '../../models/order_model.dart';

abstract class OrderEvent {}
//LoadOrders — Orders load karna.
class LoadOrders extends OrderEvent {}

//AddOrder — Naya order save karna.
class AddOrder extends OrderEvent {
  final OrderModel order;

  AddOrder(this.order);
}

//UpdateOrderStatus — Order ka status update karna.
class UpdateOrderStatus extends OrderEvent {
  final String id;
  final String status;

  UpdateOrderStatus(this.id, this.status);
}

// Real-time orders update
class OrdersUpdated extends OrderEvent {
  final List<OrderModel> orders;

  OrdersUpdated(this.orders);
}

// Real-time orders error
class OrdersUpdateFailed extends OrderEvent {
  final String message;

  OrdersUpdateFailed(this.message);
}