import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/transaction.dart';

class FirestoreService {
  final FirebaseFirestore _db = FirebaseFirestore.instance;

  Stream<List<TransactionModel>> getTransactions() {
    return _db.collection('transactions').snapshots().map((snapshot) {
      return snapshot.docs
          .map((doc) => TransactionModel.fromFirestore(doc))
          .toList();
    });
  }

  Future<void> addTransaction(TransactionModel transaction) {
    return _db.collection('transactions').add(transaction.toMap());
  }

  Future<void> deleteTransaction(String id) {
    return _db.collection('transactions').doc(id).delete();
  }
}
