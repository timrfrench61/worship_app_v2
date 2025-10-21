import 'package:equatable/equatable.dart';

abstract class BulletinEvent extends Equatable {
  const BulletinEvent();

  @override
  List<Object> get props => [];
}

class LoadTodaysBulletin extends BulletinEvent {}

class LoadNotifications extends BulletinEvent {}