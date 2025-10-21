import 'package:cloud_firestore/cloud_firestore.dart';

class BulletinEntry {
  final String id;
  final String title;
  final DateTime date;
  final String callToWorship;
  final String praiseSong1;
  final String praiseSong2;
  final String praiseSong3;
  final String invocation;
  final String hymn1;
  final String scripture1;
  final String prayerOfConfession;
  final String assuranceOfPardon;
  final String hymn2;
  final String minuteForMission;
  final String scripture2;
  final String sermon;
  final String sermonPresenter;
  final String sermonAuthor;
  final String hymn3;
  final String prayerOfThePeople;
  final String theLordsPrayer;
  final String doxology;
  final String dedicationOfGifts;
  final String benediction;
  final String response;
  final bool published;
  final bool archived;
  final bool communionService;

  BulletinEntry({
    required this.id,
    required this.title,
    required this.date,
    required this.callToWorship,
    required this.praiseSong1,
    required this.praiseSong2,
    required this.praiseSong3,
    required this.invocation,
    required this.hymn1,
    required this.scripture1,
    required this.prayerOfConfession,
    required this.assuranceOfPardon,
    required this.hymn2,
    required this.minuteForMission,
    required this.scripture2,
    required this.sermon,
    required this.sermonPresenter,
    required this.sermonAuthor,
    required this.hymn3,
    required this.prayerOfThePeople,
    required this.theLordsPrayer,
    required this.doxology,
    required this.dedicationOfGifts,
    required this.benediction,
    required this.response,
    this.published = false,
    this.archived = false,
    this.communionService = false,
  });

  factory BulletinEntry.empty() {
    return BulletinEntry(
      id: '',
      title: '',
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
      date: DateTime.now(),
      communionService: false,
      published: false,
      archived: false,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'date': date.toIso8601String(),
      'title': title,
      'callToWorship': callToWorship,
      'praiseSong1': praiseSong1,
      'praiseSong2': praiseSong2,
      'praiseSong3': praiseSong3,
      'invocation': invocation,
      'hymn1': hymn1,
      'scripture1': scripture1,
      'prayerOfConfession': prayerOfConfession,
      'assuranceOfPardon': assuranceOfPardon,
      'hymn2': hymn2,
      'minuteForMission': minuteForMission,
      'scripture2': scripture2,
      'sermon': sermon,
      'sermonPresenter': sermonPresenter,
      'sermonAuthor': sermonAuthor,
      'hymn3': hymn3,
      'prayerOfThePeople': prayerOfThePeople,
      'theLordsPrayer': theLordsPrayer,
      'doxology': doxology,
      'dedicationOfGifts': dedicationOfGifts,
      'benediction': benediction,
      'response': response,
      'communionService': communionService,
      'published': published,
      'archived': archived,
    };
  }

  factory BulletinEntry.fromMap(Map<String, dynamic> map) {
    return BulletinEntry(
      id: map['id'],
      title: map['title'],
      date: DateTime.parse(map['date']),
      callToWorship: map['callToWorship'],
      praiseSong1: map['praiseSong1'],
      praiseSong2: map['praiseSong2'],
      praiseSong3: map['praiseSong3'],
      invocation: map['invocation'],
      hymn1: map['hymn1'],
      scripture1: map['scripture1'],
      prayerOfConfession: map['prayerOfConfession'],
      assuranceOfPardon: map['assuranceOfPardon'],
      hymn2: map['hymn2'],
      minuteForMission: map['minuteForMission'],
      scripture2: map['scripture2'],
      sermon: map['sermon'],
      sermonPresenter: map['sermonPresenter'],
      sermonAuthor: map['sermonAuthor'],
      hymn3: map['hymn3'],
      prayerOfThePeople: map['prayerOfThePeople'],
      theLordsPrayer: map['theLordsPrayer'],
      doxology: map['doxology'],
      dedicationOfGifts: map['dedicationOfGifts'],
      benediction: map['benediction'],
      response: map['response'],
      communionService: map['communionService'] ?? false,
      published: map['published'] ?? false,
      archived: map['archived'] ?? false,
    );
  }

  factory BulletinEntry.fromFirestore(Map<String, dynamic> data, String docId) {
    return BulletinEntry(
      id: docId,
      title: data['title'] ?? '',
      date: data['date'] is Timestamp 
          ? (data['date'] as Timestamp).toDate()
          : data['date'] is String 
              ? DateTime.parse(data['date'])
              : DateTime.now(),
      callToWorship: data['callToWorship'] ?? '',
      praiseSong1: data['praiseSong1'] ?? '',
      praiseSong2: data['praiseSong2'] ?? '',
      praiseSong3: data['praiseSong3'] ?? '',
      invocation: data['invocation'] ?? '',
      hymn1: data['hymn1'] ?? '',
      scripture1: data['scripture1'] ?? '',
      prayerOfConfession: data['prayerOfConfession'] ?? '',
      assuranceOfPardon: data['assuranceOfPardon'] ?? '',
      hymn2: data['hymn2'] ?? '',
      minuteForMission: data['minuteForMission'] ?? '',
      scripture2: data['scripture2'] ?? '',
      sermon: data['sermon'] ?? '',
      sermonPresenter: data['sermonPresenter'] ?? '',
      sermonAuthor: data['sermonAuthor'] ?? '',
      hymn3: data['hymn3'] ?? '',
      prayerOfThePeople: data['prayerOfThePeople'] ?? '',
      theLordsPrayer: data['theLordsPrayer'] ?? '',
      doxology: data['doxology'] ?? '',
      dedicationOfGifts: data['dedicationOfGifts'] ?? '',
      benediction: data['benediction'] ?? '',
      response: data['response'] ?? '',
      communionService: data['communionService'] ?? false,
      published: data['published'] ?? false,
      archived: data['archived'] ?? false,
    );
  }
}
