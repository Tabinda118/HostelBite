import '../../models/order_model.dart';

abstract class OrderState {}

//OrderInitial — Starting state.
class OrderInitial extends OrderState {}

//OrderLoading — Orders load ho rahe hain.
class OrderLoading extends OrderState {}

//OrderLoaded — Orders successfully load ho gaye.
class OrderLoaded extends OrderState {
  final List<OrderModel> orders;

  OrderLoaded(this.orders);
}

class OrderAdded extends OrderState {
  final OrderModel order;

  OrderAdded(this.order);
}


//
class OrderSavedOffline extends OrderState {
  final OrderModel order;

  OrderSavedOffline(this.order);
}

//- OrderError — Koi error aa gaya.done

class OrderError extends OrderState {
  final String message;

  OrderError(this.message);
}