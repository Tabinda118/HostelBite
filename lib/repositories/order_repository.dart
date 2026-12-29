import '../database/database_helper.dart';
import '../models/order_model.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

class OrderRepository {
  final DatabaseHelper databaseHelper;
  final FirebaseFirestore firestore = FirebaseFirestore.instance;

  OrderRepository({required this.databaseHelper});

  // Add new order
  Future<int> addOrder(OrderModel order) async {
    return await databaseHelper.insertOrder(
      order.toMap(),
    );
  }

  // Add order to Firestore
  Future<void> addOrderToFirestore(OrderModel order) async {
    await firestore
        .collection('orders')
        .doc(order.id)
        .set(order.toFirestore());
  }



// Check karta hai ke Chef currently available hai ya nahi.
  Future<bool> isChefAvailable(String chefId) async {
    final chefDoc = await firestore
        .collection('public_chefs')
        .doc(chefId)
        .get();

    if (!chefDoc.exists) {
      return false;
    }

    return chefDoc.data()?['isAvailable'] == true;
  }



  // Get orders from Firestore
  Future<List<OrderModel>> getOrdersFromFirestore() async {
    final currentUser = FirebaseAuth.instance.currentUser;

    if (currentUser == null) {
      throw Exception('User is not logged in');
    }

    final userDoc = await firestore
        .collection('users')
        .doc(currentUser.uid)
        .get();

    final role = userDoc.data()?['role'];


    QuerySnapshot<Map<String, dynamic>> snapshot;

    if (role == 'chef') {
      snapshot = await firestore
          .collection('orders')
          .where('chefId', isEqualTo: currentUser.uid)
          .get();
    } else {
      snapshot = await firestore
          .collection('orders')
          .where('customerId', isEqualTo: currentUser.uid)
          .get();
    }

    return snapshot.docs.map((doc) {
      return OrderModel.fromFirestore(
        doc.data(),
        doc.id,
      );
    }).toList();
  }

  // Real-time orders from Firestore
  Stream<List<OrderModel>> streamOrdersFromFirestore() async* {
    final currentUser = FirebaseAuth.instance.currentUser;

    if (currentUser == null) {
      throw Exception('User is not logged in');
    }

    final userDoc = await firestore
        .collection('users')
        .doc(currentUser.uid)
        .get();

    final role = userDoc.data()?['role'];

    Query<Map<String, dynamic>> query;

    if (role == 'chef') {
      query = firestore
          .collection('orders')
          .where('chefId', isEqualTo: currentUser.uid);
    } else {
      query = firestore
          .collection('orders')
          .where('customerId', isEqualTo: currentUser.uid);
    }

    yield* query.snapshots().asyncMap((snapshot) async {
      final firestoreOrders = snapshot.docs.map((doc) {
        return OrderModel.fromFirestore(doc.data(), doc.id);
      }).toList();

      final draftOrders = role == 'chef'
          ? <OrderModel>[]
          : await getDraftOrders();

      return [
        ...firestoreOrders,
        ...draftOrders.where(
              (draft) => !firestoreOrders.any(
                (order) => order.id == draft.id,
          ),
        ),
      ];
    });
  }


  // Update order status in Firestore

  Future<void> updateOrderStatusInFirestore(
      String id,
      String status,
      ) async {
    final firestore = FirebaseFirestore.instance;

    final orderRef = firestore.collection('orders').doc(id);
    final orderSnapshot = await orderRef.get();

    if (!orderSnapshot.exists) {
      throw Exception('Order not found');
    }

    final orderData = orderSnapshot.data()!;
    final customerId = orderData['customerId'];

    await orderRef.update({
      'status': status,
      'updatedAt': Timestamp.now(),
    });

    await firestore
        .collection('users')
        .doc(customerId)
        .collection('notifications')
        .add({
      'title': 'Order Update',
      'message': 'Your order status is now $status.',
      'orderId': id,
      'status': status,
      'isRead': false,
      'createdAt': FieldValue.serverTimestamp(),
    });
  }



  // Get all orders
  Future<List<OrderModel>> getOrders() async {
    final data = await databaseHelper.getOrders();

    return data.map((item) => OrderModel.fromMap(item)).toList();
  }

  //// SQLite se tamam locally saved orders fetch karta hai.
  Future<List<OrderModel>> getDraftOrders() async {
    final currentUser = FirebaseAuth.instance.currentUser;

    if (currentUser == null) {
      return [];
    }

    final data = await databaseHelper.getOrders();

    final orders = data
        .map((item) => OrderModel.fromMap(item))
        .toList();

    return orders.where((order) {
      return order.status == 'Draft' &&
          order.customerId == currentUser.uid;
    }).toList();
  }

  // Draft order ko Firestore mein upload karta hai.

  Future<void> syncDraftOrder(OrderModel order) async {
    // Pehle check karo ke Chef available hai ya nahi.
    final isAvailable = await isChefAvailable(order.chefId);

    // Chef unavailable ho to Draft SQLite mein hi rahega.
    if (!isAvailable) {
      return;
    }

    // Chef available hai: Draft ko Placed karo.
    final placedOrder = order.copyWith(status: 'Placed');

    await addOrderToFirestore(placedOrder);

    // Successful upload ke baad SQLite status update karo.
    await databaseHelper.updateOrderStatus(order.id, 'Placed');
  }


  // SQLite ke tamam Draft orders ko Firestore mein sync karta hai.
  Future<void> syncDraftOrders() async {
    // Local database se Draft orders fetch karta hai.
    final draftOrders = await getDraftOrders();

    // Har Draft order ko individually sync karta hai.
    for (final order in draftOrders) {
      try {
        await syncDraftOrder(order);
      } catch (e) {
        // Ek order fail ho toh baqi orders ki syncing continue rahe.
        continue;
      }
    }
  }




  // Update order status
  Future<int> updateOrderStatus(String id, String status) async {
    return await databaseHelper.updateOrderStatus(id, status);
  }
}