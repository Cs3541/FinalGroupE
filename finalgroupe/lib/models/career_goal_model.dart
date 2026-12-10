import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

enum CareerGoalTerm {
  shortTerm('short_term', 'Short-term'),
  longTerm('long_term', 'Long-term');

  const CareerGoalTerm(this.firestoreValue, this.label);

  final String firestoreValue;
  final String label;

  static CareerGoalTerm fromFirestoreValue(Object? value) {
    return switch (value) {
      'short_term' => CareerGoalTerm.shortTerm,
      'long_term' => CareerGoalTerm.longTerm,
      _ => throw const FormatException('Career goal has an invalid term.'),
    };
  }
}

class CareerGoal {
  const CareerGoal({
    required this.id,
    required this.title,
    required this.term,
    required this.isCompleted,
    required this.createdAt,
  });

  final String id;
  final String title;
  final CareerGoalTerm term;
  final bool isCompleted;
  final DateTime createdAt;

  factory CareerGoal.fromFirestore(
    QueryDocumentSnapshot<Map<String, dynamic>> document,
  ) {
    final data = document.data();
    final title = data['title'];
    final isCompleted = data['isCompleted'];
    final createdAt = data['createdAt'];

    if (title is! String || title.trim().isEmpty) {
      throw const FormatException('Career goal has an invalid title.');
    }
    if (isCompleted is! bool) {
      throw const FormatException('Career goal has an invalid completion state.');
    }
    if (createdAt is! Timestamp) {
      throw const FormatException('Career goal has an invalid creation date.');
    }

    return CareerGoal(
      id: document.id,
      title: title,
      term: CareerGoalTerm.fromFirestoreValue(data['term']),
      isCompleted: isCompleted,
      createdAt: createdAt.toDate(),
    );
  }
}

class CareerGoalModel {
  CareerGoalModel({
    FirebaseFirestore? firestore,
    FirebaseAuth? auth,
  }) : _firestore = firestore ?? FirebaseFirestore.instance,
       _auth = auth ?? FirebaseAuth.instance;

  final FirebaseFirestore _firestore;
  final FirebaseAuth _auth;

  CollectionReference<Map<String, dynamic>> get _userGoals {
    final userId = _auth.currentUser?.uid;
    if (userId == null) {
      throw StateError('A signed-in user is required to manage career goals.');
    }

    return _firestore
        .collection('users')
        .doc(userId)
        .collection('career_goals');
  }

  Stream<List<CareerGoal>> watchGoals() {
    return _userGoals
        .orderBy('createdAt')
        .snapshots()
        .map((snapshot) => snapshot.docs.map(CareerGoal.fromFirestore).toList());
  }

  Future<void> addGoal(String title, CareerGoalTerm term) {
    return _userGoals.add({
      'title': title,
      'term': term.firestoreValue,
      'isCompleted': false,
      'createdAt': Timestamp.now(),
    });
  }

  Future<void> setGoalCompleted(String goalId, bool isCompleted) {
    return _userGoals.doc(goalId).update({'isCompleted': isCompleted});
  }
}
