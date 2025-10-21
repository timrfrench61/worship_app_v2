import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:worship_app_v2/models/bulletin_entry.dart';
import 'bulletin_event.dart';
import 'bulletin_state.dart';

class BulletinBloc extends Bloc<BulletinEvent, BulletinState> {
  final FirebaseFirestore _firestore;

  BulletinBloc({FirebaseFirestore? firestore})
      : _firestore = firestore ?? FirebaseFirestore.instance,
        super(BulletinInitial()) {
    on<LoadTodaysBulletin>(_onLoadTodaysBulletin);
    on<LoadNotifications>(_onLoadNotifications);
  }

  Future<void> _onLoadTodaysBulletin(
    LoadTodaysBulletin event,
    Emitter<BulletinState> emit,
  ) async {
    emit(BulletinLoading());

    try {
      final today = DateTime.now();
      final startOfDay = DateTime(today.year, today.month, today.day);
      final endOfDay = startOfDay.add(const Duration(days: 1));

      final querySnapshot = await _firestore
          .collection('bulletins')
          .where('date', isGreaterThanOrEqualTo: Timestamp.fromDate(startOfDay))
          .where('date', isLessThan: Timestamp.fromDate(endOfDay))
          .where('isPublished', isEqualTo: true)
          .limit(1)
          .get();

      BulletinEntry? todaysBulletin;
      if (querySnapshot.docs.isNotEmpty) {
        final doc = querySnapshot.docs.first;
        todaysBulletin = BulletinEntry.fromFirestore(doc.data(), doc.id);
      }

      // Also load current notification
      String currentNotification = '';
      try {
        final notificationDoc = await _firestore
            .collection('settings')
            .doc('current_notification')
            .get();
        if (notificationDoc.exists) {
          currentNotification = notificationDoc.data()?['message'] ?? '';
        }
      } catch (e) {
        // Ignore notification errors
      }

      emit(BulletinLoaded(
        todaysBulletin: todaysBulletin,
        currentNotification: currentNotification,
      ));
    } catch (e) {
      emit(BulletinError('Failed to load bulletin: ${e.toString()}'));
    }
  }

  Future<void> _onLoadNotifications(
    LoadNotifications event,
    Emitter<BulletinState> emit,
  ) async {
    try {
      final currentState = state;
      if (currentState is BulletinLoaded) {
        final notificationDoc = await _firestore
            .collection('settings')
            .doc('current_notification')
            .get();
        
        String currentNotification = '';
        if (notificationDoc.exists) {
          currentNotification = notificationDoc.data()?['message'] ?? '';
        }

        emit(BulletinLoaded(
          todaysBulletin: currentState.todaysBulletin,
          currentNotification: currentNotification,
        ));
      }
    } catch (e) {
      // Don't emit error for notification loading failures
    }
  }
}