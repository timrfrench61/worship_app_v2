import 'package:equatable/equatable.dart';
import '../../models/bulletin_entry.dart';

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