import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:equatable/equatable.dart';
import '../models/bulletin_entry.dart';
import '../services/bulletin_pdf_service.dart';

// Define Events
abstract class BulletinPdfEvent extends Equatable {
  @override
  List<Object> get props => [];
}

class GeneratePdf extends BulletinPdfEvent {
  final BulletinEntry bulletin;

  GeneratePdf(this.bulletin);

  @override
  List<Object> get props => [bulletin];
}

class PreloadChordProSongs extends BulletinPdfEvent {
  final List<String> titles;

  PreloadChordProSongs(this.titles);

  @override
  List<Object> get props => [titles];
}

// Define States
abstract class BulletinTabbedState extends Equatable {
  @override
  List<Object> get props => [];
}

class BulletinTabbedInitial extends BulletinTabbedState {}

class BulletinPdfGenerating extends BulletinTabbedState {}

class BulletinPdfGenerated extends BulletinTabbedState {}

class BulletinPdfError extends BulletinTabbedState {
  final String error;

  BulletinPdfError(this.error);

  @override
  List<Object> get props => [error];
}

class ChordProSongsPreloaded extends BulletinTabbedState {}

// Define BLoC
class BulletinPdfBloc extends Bloc<BulletinPdfEvent, BulletinTabbedState> {
  BulletinPdfBloc() : super(BulletinTabbedInitial()) {
    on<GeneratePdf>(_onGeneratePdf);
    on<PreloadChordProSongs>(_onPreloadChordProSongs);
  }

  Future<void> _onGeneratePdf(GeneratePdf event, Emitter<BulletinTabbedState> emit) async {
    emit(BulletinPdfGenerating());
    try {
      await BulletinPdfService.printBulletin(event.bulletin);
      emit(BulletinPdfGenerated());
    } catch (e) {
      emit(BulletinPdfError(e.toString()));
    }
  }

  Future<void> _onPreloadChordProSongs(PreloadChordProSongs event, Emitter<BulletinTabbedState> emit) async {
    try {
      await Future.delayed(Duration(seconds: 1));
      emit(ChordProSongsPreloaded());
    } catch (e) {
      emit(BulletinPdfError(e.toString()));
    }
  }
}