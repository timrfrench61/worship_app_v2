import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:equatable/equatable.dart';
import 'package:worship_app_v2/services/application.dart';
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
  late final VoidCallback _listener;

  BulletinListBloc() : super(BulletinListInitial()) {
    on<LoadBulletins>(_onLoadBulletins);

    // Listen to AppState changes and emit new state when bulletinEntries changes
    _listener = () {
      add(LoadBulletins());
    };
    Application.appState.addListener(_listener);
  }

  Future<void> _onLoadBulletins(
    LoadBulletins event,
    Emitter<BulletinListState> emit,
  ) async {
    emit(BulletinListLoading());
    try {
      final bulletins = Application.appState.bulletinEntries;
      emit(BulletinListLoaded(bulletins));
    } catch (error) {
      emit(BulletinListError(error.toString()));
    }
  }

  @override
  Future<void> close() {
    Application.appState.removeListener(_listener);
    return super.close();
  }
}