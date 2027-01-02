//Yeh model customer ke meal order ka record rakhega.
// -
import 'dart:convert';

import 'package:cloud_firestore/cloud_firestore.dart';

class OrderModel {
  final String id;
  final String customerId;
  final String chefId;
  final List<Map<String,dynamic>> items;
  final double totalAmount;
  final String status;
  final String deliveryType;
  final String notes;
  final DateTime createdAt;
  final DateTime updatedAt;
  final String deliveryAddress;

  OrderModel({
   required this.id,
   required this.customerId,
   required this.chefId,
   required this.items,
   required this.totalAmount,
   this.status='Draft',
   required this.deliveryType,
   this.notes='',
   required this.createdAt,
    required this.updatedAt,
    this.deliveryAddress = '',
});

  //
  OrderModel copyWith({
    String? status,
    String? deliveryAddress,
  }) {
    return OrderModel(
      id: id,
      customerId: customerId,
      chefId: chefId,
      items: items,
      totalAmount: totalAmount,
      status: status ?? this.status,
      deliveryType: deliveryType,
      notes: notes,
      createdAt: createdAt,
      updatedAt: updatedAt,
      deliveryAddress: deliveryAddress ?? this.deliveryAddress,
    );
  }


  //sqlite method
  Map<String,dynamic> toMap(){
    return{
      'id':id,
      'customerId': customerId,
      'chefId':chefId,
      'items': jsonEncode(items),
      'subtotal': totalAmount,
      'status': status,
      'deliveryMethod': deliveryType,
      'notes':notes,
      'createdAt': createdAt.toIso8601String(),
      'updatedAt': updatedAt.toIso8601String(),
      'deliveryAddress': deliveryAddress,
    };
  }
//yeh method firestore ka hai
  //- SQLite mein items JSON String banti hai; Firestore mein direct List save hogi.
  //- SQLite mein dates String hoti hain; Firestore mein Timestamp save hoga.
  //- id yahan include nahi ki, kyun ke hum Firestore document ID ko order ID rakhenge.
  Map<String, dynamic> toFirestore() {
    return {
      'customerId': customerId,
      'chefId': chefId,
      'items': items,
      'subtotal': totalAmount,
      'status': status,
      'deliveryMethod': deliveryType,
      'notes': notes,
      'createdAt': Timestamp.fromDate(createdAt),
      'updatedAt': Timestamp.fromDate(updatedAt),
      'deliveryAddress': deliveryAddress,
    };
  }

//sqlite method
  factory OrderModel.fromMap(Map<String, dynamic>map){
    return OrderModel(
        id: map['id']??'',
        customerId: map['customerId']??'',
        chefId: map['chefId']??'',
      items: List<Map<String, dynamic>>.from(
        jsonDecode(map['items'] ?? '[]'),
      ),
      totalAmount: (map['subtotal'] ?? 0).toDouble(),

      status: map['status'] ?? 'Draft',
      deliveryType: map['deliveryMethod'] ?? 'Pickup',
        notes: map['notes']??'',
        createdAt: DateTime.tryParse(map['createdAt']??'')?? DateTime.now(),
      updatedAt: DateTime.tryParse(map['updatedAt'] ?? '') ?? DateTime.now(),
      deliveryAddress: map['deliveryAddress'] ?? '',

    );
  }


  //Yeh firestore ka method hai
  //- documentId Firestore document ki ID hai.
  //- items direct List ki form mein read hogi.
  //Timestamp.toDate() Firestore timestamp ko Dart DateTime mein convert karega.

  factory OrderModel.fromFirestore(
      Map<String, dynamic> map,
      String documentId,
      ) {
    return OrderModel(
      id: documentId,
      customerId: map['customerId'] ?? '',
      chefId: map['chefId'] ?? '',
      items: List<Map<String, dynamic>>.from(map['items'] ?? []),
      totalAmount: (map['subtotal'] ?? 0).toDouble(),
      status: map['status'] ?? 'Draft',
      deliveryType: map['deliveryMethod'] ?? 'Pickup',
      notes: map['notes'] ?? '',
      createdAt: (map['createdAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
      updatedAt: (map['updatedAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
      deliveryAddress: map['deliveryAddress'] ?? '',

    );
  }

}