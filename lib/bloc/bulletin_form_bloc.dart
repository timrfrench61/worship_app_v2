import 'dart:developer';
import 'package:bloc/bloc.dart';
import 'package:equatable/equatable.dart';
import 'package:worship_app_v2/services/application.dart';
import '../models/bulletin_entry.dart';


class UpdateBulletinAllFields extends BulletinFormEvent {
  final BulletinEntry entry;
  const UpdateBulletinAllFields(this.entry);

  @override
  List<Object?> get props => [entry];
}

// Ensure BulletinEntry has the required methods
extension BulletinEntryExtensions on BulletinEntry {
  static BulletinEntry empty() {
    return BulletinEntry(
      id: '',
      title: '',
      date: DateTime.now(),
      callToWorship: '',
      praiseSong1: '',
      praiseSong2: '',
      praiseSong3: '',
      invocation: '',
      hymn1: '',
      scripture1: '',
      prayerOfConfession: '',
      assuranceOfPardon: '',
      hymn2: '',
      minuteForMission: '',
      scripture2: '',
      sermon: '',
      sermonPresenter: '',
      sermonAuthor: '',
      hymn3: '',
      prayerOfThePeople: '',
      theLordsPrayer: '',
      doxology: '',
      dedicationOfGifts: '',
      benediction: '',
      response: '',
      published: false,
      archived: false,
      communionService: false,
    );
  }

  BulletinEntry copyWith({
    String? id,
    String? title,
    DateTime? date,
    String? callToWorship,
    String? praiseSong1,
    String? praiseSong2,
    String? praiseSong3,
    String? invocation,
    String? hymn1,
    String? scripture1,
    String? prayerOfConfession,
    String? assuranceOfPardon,
    String? hymn2,
    String? minuteForMission,
    String? scripture2,
    String? sermon,
    String? sermonPresenter,
    String? sermonAuthor,
    String? hymn3,
    String? prayerOfThePeople,
    String? theLordsPrayer,
    String? doxology,
    String? dedicationOfGifts,
    String? benediction,
    String? response,
    bool? published,
    bool? archived,
    bool? communionService,
  }) {
    return BulletinEntry(
      id: id ?? this.id,
      title: title ?? this.title,
      date: date ?? this.date,
      callToWorship: callToWorship ?? this.callToWorship,
      praiseSong1: praiseSong1 ?? this.praiseSong1,
      praiseSong2: praiseSong2 ?? this.praiseSong2,
      praiseSong3: praiseSong3 ?? this.praiseSong3,
      invocation: invocation ?? this.invocation,
      hymn1: hymn1 ?? this.hymn1,
      scripture1: scripture1 ?? this.scripture1,
      prayerOfConfession: prayerOfConfession ?? this.prayerOfConfession,
      assuranceOfPardon: assuranceOfPardon ?? this.assuranceOfPardon,
      hymn2: hymn2 ?? this.hymn2,
      minuteForMission: minuteForMission ?? this.minuteForMission,
      scripture2: scripture2 ?? this.scripture2,
      sermon: sermon ?? this.sermon,
      sermonPresenter: sermonPresenter ?? this.sermonPresenter,
      sermonAuthor: sermonAuthor ?? this.sermonAuthor,
      hymn3: hymn3 ?? this.hymn3,
      prayerOfThePeople: prayerOfThePeople ?? this.prayerOfThePeople,
      theLordsPrayer: theLordsPrayer ?? this.theLordsPrayer,
      doxology: doxology ?? this.doxology,
      dedicationOfGifts: dedicationOfGifts ?? this.dedicationOfGifts,
      benediction: benediction ?? this.benediction,
      response: response ?? this.response,
      published: published ?? this.published,
      archived: archived ?? this.archived,
      communionService: communionService ?? this.communionService,
    );
  }
}

// Events
abstract class BulletinFormEvent extends Equatable {
  const BulletinFormEvent();

  @override
  List<Object?> get props => [];
}

class LoadBulletin extends BulletinFormEvent {
  final BulletinEntry? bulletin;

  const LoadBulletin(this.bulletin);

  @override
  List<Object?> get props => [bulletin];
}

class UpdateBulletinField extends BulletinFormEvent {
  final String field;
  final dynamic value;

  const UpdateBulletinField({required this.field, required this.value});

  @override
  List<Object?> get props => [field, value];
}

class SaveBulletin extends BulletinFormEvent {}
class DeleteBulletin extends BulletinFormEvent {}
class TogglePublishStatus extends BulletinFormEvent {}
class ToggleArchiveStatus extends BulletinFormEvent {}

// States
abstract class BulletinFormState extends Equatable {
  const BulletinFormState();

  @override
  List<Object?> get props => [];
}

class BulletinFormInitial extends BulletinFormState {}

class BulletinFormLoaded extends BulletinFormState {
  final BulletinEntry bulletin;
  final BulletinFormController formController;

  BulletinFormLoaded(this.bulletin)
      : formController = BulletinFormController() {
    formController.loadFromBulletin(bulletin);
  }

  @override
  List<Object?> get props => [bulletin, formController];
}

class BulletinFormSaving extends BulletinFormState {}
class BulletinFormSaved extends BulletinFormState {}
class BulletinFormError extends BulletinFormState {
  final String message;

  const BulletinFormError(this.message);

  @override
  List<Object?> get props => [message];
}

// Bloc
class BulletinFormBloc extends Bloc<BulletinFormEvent, BulletinFormState> {

  void _onUpdateBulletinAllFields(UpdateBulletinAllFields event, Emitter<BulletinFormState> emit) {
    emit(BulletinFormLoaded(event.entry));
  }

  BulletinFormBloc({BulletinEntry? initialBulletin}) : super(BulletinFormInitial()) {
    on<LoadBulletin>(_onLoadBulletin);
    on<UpdateBulletinField>(_onUpdateBulletinField);
    on<UpdateBulletinAllFields>(_onUpdateBulletinAllFields);
    on<SaveBulletin>(_onSaveBulletin);
    on<DeleteBulletin>(_onDeleteBulletin);
    on<TogglePublishStatus>(_onTogglePublishStatus);
    on<ToggleArchiveStatus>(_onToggleArchiveStatus);
    // Immediately load initial bulletin if provided, else empty
    add(LoadBulletin(initialBulletin ?? BulletinEntryExtensions.empty()));
  }


  void _onLoadBulletin(LoadBulletin event, Emitter<BulletinFormState> emit) {
    // Only load from AppState if this is an initial load or explicit reload
    if (event.bulletin == null) {
      // If no bulletin provided, keep current state (do not overwrite unsaved changes)
      if (state is BulletinFormLoaded) {
        emit(state);
        return;
      } else {
        emit(BulletinFormLoaded(BulletinEntryExtensions.empty()));
        return;
      }
    }
    final id = event.bulletin?.id ?? '';
    BulletinEntry loaded;
    if (id.isNotEmpty) {
      loaded = Application.appState.bulletinEntries.firstWhere(
        (b) => b.id == id,
        orElse: () => event.bulletin ?? BulletinEntryExtensions.empty(),
      );
    } else {
      loaded = event.bulletin ?? BulletinEntryExtensions.empty();
    }
    emit(BulletinFormLoaded(loaded));
    log('[BulletinFormBloc] BulletinFormLoaded state emitted with bulletin: $loaded');
  }

  Future<void> _onUpdateBulletinField(
    UpdateBulletinField event, Emitter<BulletinFormState> emit) async {
    final currentBulletin = state is BulletinFormLoaded
        ? (state as BulletinFormLoaded).bulletin
        : BulletinEntryExtensions.empty();

    BulletinEntry updatedBulletin;
    switch (event.field) {
      case 'praiseSong1':
        updatedBulletin = currentBulletin.copyWith(praiseSong1: event.value as String? ?? '');
        break;
      case 'praiseSong2':
        updatedBulletin = currentBulletin.copyWith(praiseSong2: event.value as String? ?? '');
        break;
      case 'praiseSong3':
        updatedBulletin = currentBulletin.copyWith(praiseSong3: event.value as String? ?? '');
        break;
      case 'date':
        updatedBulletin = currentBulletin.copyWith(date: event.value as DateTime? ?? DateTime.now());
        break;
      default:
        updatedBulletin = _updateBulletinField(currentBulletin, event.field, event.value);
    }

    log('[BulletinFormBloc] UpdateBulletinField: ${event.field} changed to: ${event.value}');
    emit(BulletinFormLoaded(updatedBulletin));
    log('[BulletinFormBloc] State after update: praiseSong1=${updatedBulletin.praiseSong1}, praiseSong2=${updatedBulletin.praiseSong2}, praiseSong3=${updatedBulletin.praiseSong3}');
  }

  BulletinEntry _updateBulletinField(BulletinEntry bulletin, String field, dynamic value) {
    final map = {
      'id': bulletin.id,
      'title': bulletin.title,
      'date': bulletin.date,
      'callToWorship': bulletin.callToWorship,
      'praiseSong1': bulletin.praiseSong1,
      'praiseSong2': bulletin.praiseSong2,
      'praiseSong3': bulletin.praiseSong3,
      'invocation': bulletin.invocation,
      'hymn1': bulletin.hymn1,
      'scripture1': bulletin.scripture1,
      'prayerOfConfession': bulletin.prayerOfConfession,
      'assuranceOfPardon': bulletin.assuranceOfPardon,
      'hymn2': bulletin.hymn2,
      'minuteForMission': bulletin.minuteForMission,
      'scripture2': bulletin.scripture2,
      'sermon': bulletin.sermon,
      'sermonPresenter': bulletin.sermonPresenter,
      'sermonAuthor': bulletin.sermonAuthor,
      'hymn3': bulletin.hymn3,
      'prayerOfThePeople': bulletin.prayerOfThePeople,
      'theLordsPrayer': bulletin.theLordsPrayer,
      'doxology': bulletin.doxology,
      'dedicationOfGifts': bulletin.dedicationOfGifts,
      'benediction': bulletin.benediction,
      'response': bulletin.response,
      'published': bulletin.published,
      'archived': bulletin.archived,
      'communionService': bulletin.communionService,
    };
    map[field] = value;
    return BulletinEntry(
      id: map['id'] as String? ?? '',
      title: map['title'] as String? ?? '',
      date: map['date'] is DateTime ? map['date'] as DateTime : DateTime.now(),
      callToWorship: map['callToWorship'] as String? ?? '',
      praiseSong1: map['praiseSong1'] as String? ?? '',
      praiseSong2: map['praiseSong2'] as String? ?? '',
      praiseSong3: map['praiseSong3'] as String? ?? '',
      invocation: map['invocation'] as String? ?? '',
      hymn1: map['hymn1'] as String? ?? '',
      scripture1: map['scripture1'] as String? ?? '',
      prayerOfConfession: map['prayerOfConfession'] as String? ?? '',
      assuranceOfPardon: map['assuranceOfPardon'] as String? ?? '',
      hymn2: map['hymn2'] as String? ?? '',
      minuteForMission: map['minuteForMission'] as String? ?? '',
      scripture2: map['scripture2'] as String? ?? '',
      sermon: map['sermon'] as String? ?? '',
      sermonPresenter: map['sermonPresenter'] as String? ?? '',
      sermonAuthor: map['sermonAuthor'] as String? ?? '',
      hymn3: map['hymn3'] as String? ?? '',
      prayerOfThePeople: map['prayerOfThePeople'] as String? ?? '',
      theLordsPrayer: map['theLordsPrayer'] as String? ?? '',
      doxology: map['doxology'] as String? ?? '',
      dedicationOfGifts: map['dedicationOfGifts'] as String? ?? '',
      benediction: map['benediction'] as String? ?? '',
      response: map['response'] as String? ?? '',
      published: map['published'] is bool ? map['published'] as bool : false,
      archived: map['archived'] is bool ? map['archived'] as bool : false,
      communionService: map['communionService'] is bool ? map['communionService'] as bool : false,
    );
  }

  void _onSaveBulletin(SaveBulletin event, Emitter<BulletinFormState> emit) async {
    var bulletin = state is BulletinFormLoaded
        ? (state as BulletinFormLoaded).bulletin
        : BulletinEntryExtensions.empty();
    emit(BulletinFormSaving());
    try {
      if (bulletin.id.isEmpty) {
        bulletin = bulletin.copyWith(id: DateTime.now().millisecondsSinceEpoch.toString());
        await Application.appState.addBulletinEntry(bulletin);
      } else {
        await Application.appState.updateBulletinEntry(bulletin);
      }
      // Always reload from AppState after save
      final reloaded = Application.appState.bulletinEntries.firstWhere(
        (b) => b.id == bulletin.id,
        orElse: () => bulletin,
      );
      emit(BulletinFormLoaded(reloaded));
    } catch (e, stack) {
      log('Failed to save bulletin: error=$e stack=$stack');
      emit(BulletinFormError('Failed to save bulletin.'));
      emit(BulletinFormLoaded(bulletin)); // Always recover to loaded state
    }
  }

  Future<void> _onDeleteBulletin(DeleteBulletin event, Emitter<BulletinFormState> emit) async {
    if (state is BulletinFormLoaded) {
      final bulletin = (state as BulletinFormLoaded).bulletin;
      if (bulletin.id.isNotEmpty) {
        await Application.appState.deleteBulletinEntry(bulletin.id);
      }
    }
    emit(BulletinFormLoaded(BulletinEntryExtensions.empty()));
  }

  void _onTogglePublishStatus(
      TogglePublishStatus event, Emitter<BulletinFormState> emit) async {
    final currentBulletin = state is BulletinFormLoaded
        ? (state as BulletinFormLoaded).bulletin
        : BulletinEntryExtensions.empty();
    final updatedBulletin = currentBulletin.copyWith(
      published: !currentBulletin.published,
    );
    emit(BulletinFormLoaded(updatedBulletin));
    // Persist the change
    await Application.appState.updateBulletinPublishedStatus(
      updatedBulletin.id,
      updatedBulletin.published,
    );
  }

  void _onToggleArchiveStatus(
      ToggleArchiveStatus event, Emitter<BulletinFormState> emit) {
    final currentBulletin = state is BulletinFormLoaded
        ? (state as BulletinFormLoaded).bulletin
        : BulletinEntryExtensions.empty();
    final updatedBulletin = currentBulletin.copyWith(
      archived: !currentBulletin.archived,
    );
    emit(BulletinFormLoaded(updatedBulletin));
  }
}

class BulletinFormController {
  // Define your controller methods and properties here
  void loadFromBulletin(BulletinEntry bulletin) {
    // Initialize the controller with data from the BulletinEntry
  }
}