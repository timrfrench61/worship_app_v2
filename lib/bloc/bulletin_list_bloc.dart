import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:equatable/equatable.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'dart:developer';
import '/models/bulletin_entry.dart';

// Define Events
abstract class BulletinListEvent extends Equatable {
  @override
  List<Object> get props => [];
}

class LoadBulletins extends BulletinListEvent {}

// Define States
abstract class BulletinListState extends Equatable {
  @override
  List<Object> get props => [];
}

class BulletinListInitial extends BulletinListState {}

class BulletinListLoading extends BulletinListState {}

class BulletinListLoaded extends BulletinListState {
  final List<BulletinEntry> bulletins;

  BulletinListLoaded(this.bulletins);

  @override
  List<Object> get props => [bulletins];
}

class BulletinListError extends BulletinListState {
  final String error;

  BulletinListError(this.error);

  @override
  List<Object> get props => [error];
}

// Define BLoC
class BulletinListBloc extends Bloc<BulletinListEvent, BulletinListState> {
  BulletinListBloc() : super(BulletinListInitial()) {
    on<LoadBulletins>(_onLoadBulletins);
  }

  Future<void> _onLoadBulletins(
    LoadBulletins event,
    Emitter<BulletinListState> emit,
  ) async {
    emit(BulletinListLoading());

    try {
      // Fetch bulletin entries from Firestore
      final snapshot = await FirebaseFirestore.instance.collection('bulletin_entries').get();
      final bulletins = snapshot.docs.map((doc) {
        return BulletinEntry.fromMap(doc.data());
      }).toList();

      emit(BulletinListLoaded(bulletins));
    } catch (error) {
      emit(BulletinListError(error.toString()));
    }
  }
}