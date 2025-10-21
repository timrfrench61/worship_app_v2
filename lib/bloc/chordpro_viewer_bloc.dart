import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:equatable/equatable.dart';
import 'package:worship_app_v2/models/praise_song.dart';
import 'package:worship_app_v2/repositories/praise_song_repository.dart';
import '../models/chordpro_song.dart';
import 'package:flutter/services.dart';

// Define Events
abstract class ChordProViewerEvent extends Equatable {
  @override
  List<Object> get props => [];
}

class LoadSong extends ChordProViewerEvent {
  final String? id;
  final String? assetPath;

  LoadSong({this.id, this.assetPath});

  @override
  List<Object> get props => [id ?? '', assetPath ?? ''];
}

class ShareSong extends ChordProViewerEvent {}

class AddToSetlist extends ChordProViewerEvent {}

// Define States
abstract class ChordProViewerState extends Equatable {
  @override
  List<Object> get props => [];
}

class ChordProViewerInitial extends ChordProViewerState {}

class ChordProViewerLoading extends ChordProViewerState {}

class ChordProViewerLoaded extends ChordProViewerState {
  final ChordproSong song;

  ChordProViewerLoaded(this.song);

  @override
  List<Object> get props => [song];
}

class ChordProViewerError extends ChordProViewerState {
  final String error;

  ChordProViewerError(this.error);

  @override
  List<Object> get props => [error];
}

// Define BLoC
class ChordProViewerBloc extends Bloc<ChordProViewerEvent, ChordProViewerState> {
  ChordProViewerBloc() : super(ChordProViewerInitial()) {
    on<LoadSong>(_onLoadSong);
    on<ShareSong>(_onShareSong);
    on<AddToSetlist>(_onAddToSetlist);
  }

  Future<void> _onLoadSong(
    LoadSong event,
    Emitter<ChordProViewerState> emit,
  ) async {
    emit(ChordProViewerLoading());
    try {
      // Try to find the PraiseSong by id or assetPath
      final repo = PraiseSongRepository();
      PraiseSong? praiseSong;
      if (event.id != null) {
        praiseSong = repo.findSongById(event.id!);
      }
      // Fallback to assetPath lookup if id not found
      if (praiseSong == null && event.assetPath != null && event.assetPath!.isNotEmpty) {
        final matches = repo.getAllSongs().where((s) => s.assetPath == event.assetPath);
        praiseSong = matches.isNotEmpty ? matches.first : null;
      }
      if (praiseSong != null) {
        ChordproSong chordproSong;
        if (praiseSong.assetPath.isNotEmpty) {
          try {
            // Load the actual chordpro file from assets
            // ignore: import_of_legacy_library_into_null_safe
            final chordProText = await rootBundle.loadString(praiseSong.assetPath);
            chordproSong = ChordproSong.fromChordPro(
              chordProText,
              id: praiseSong.id,
              assetPath: praiseSong.assetPath,
            );
          } catch (e) {
            // Fallback to metadata-only if file not found
            chordproSong = ChordproSong.fromPraiseSong(praiseSong);
          }
        } else {
          chordproSong = ChordproSong.fromPraiseSong(praiseSong);
        }
        emit(ChordProViewerLoaded(chordproSong));
      } else {
        emit(ChordProViewerError('Song not found'));
      }
    } catch (e) {
      emit(ChordProViewerError(e.toString()));
    }
  }

  void _onShareSong(
    ShareSong event,
    Emitter<ChordProViewerState> emit,
  ) {
    // Handle sharing logic here
  }

  void _onAddToSetlist(
    AddToSetlist event,
    Emitter<ChordProViewerState> emit,
  ) {
    // Handle adding to setlist logic here
  }
}