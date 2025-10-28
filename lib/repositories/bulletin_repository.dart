import 'dart:developer';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:worship_app_v2/models/bulletin_entry.dart';
import 'package:worship_app_v2/services/app_settings.dart';
import 'package:worship_app_v2/services/application.dart';
import 'package:worship_app_v2/services/auth_service.dart';

class BulletinRepository {
  final FirebaseFirestore firestore;
  final AuthService authService;
  final AppSettings appSettings;

  BulletinRepository({FirebaseFirestore? firestore, AuthService? authService, AppSettings? appSettings})
      : firestore = firestore ?? Application.instance.firestore!,
        authService = authService ?? Application.instance.authService,
        appSettings = appSettings ?? Application.instance.appSettings;

  Future<void> saveBulletin(BulletinEntry bulletin) async {
    // Ensure user is authenticated
    final user = authService.currentUser;
    if (user == null) {
      throw Exception('User not authenticated');
    }
    final id = bulletin.id.isEmpty
        ? DateTime.now().millisecondsSinceEpoch.toString()
        : bulletin.id;
    await firestore.collection('bulletin_entries').doc(id).set(bulletin.toMap());

    log('Bulletin saved to Firestore: $bulletin');
  }
}


abstract class BulletinEvent extends Equatable {
  const BulletinEvent();

  @override
  List<Object> get props => [];
}

class LoadTodaysBulletin extends BulletinEvent {}

class LoadNotifications extends BulletinEvent {}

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


abstract class BulletinState extends Equatable {
  const BulletinState();

  @override
  List<Object?> get props => [];
}

class BulletinInitial extends BulletinState {}

class BulletinLoading extends BulletinState {}

class BulletinLoaded extends BulletinState {
  final BulletinEntry? todaysBulletin;
  final String currentNotification;

  const BulletinLoaded({
    this.todaysBulletin,
    this.currentNotification = '',
  });

  @override
  List<Object?> get props => [todaysBulletin, currentNotification];
}

class BulletinError extends BulletinState {
  final String message;

  const BulletinError(this.message);

  @override
  List<Object> get props => [message];
}