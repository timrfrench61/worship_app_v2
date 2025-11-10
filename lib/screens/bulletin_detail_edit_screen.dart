import 'dart:developer';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';
import 'package:worship_app_v2/bloc/bulletin_form_bloc.dart';
import 'package:worship_app_v2/models/bulletin_entry.dart';
import 'package:worship_app_v2/widgets/bulletin_edit/church_contact_edit_widget.dart';
import 'package:worship_app_v2/widgets/bulletin_edit/tabs/hearing_edit_widget.dart';
import 'package:worship_app_v2/widgets/bulletin_edit/tabs/opening_edit_widget.dart';
import 'package:worship_app_v2/widgets/bulletin_edit/tabs/responding_edit_widget.dart';
import 'package:worship_app_v2/widgets/app_scaffold.dart';


/// Named route screen for showing bulletin details.
/// Expects the bulletin object to be passed via `RouteSettings.arguments`.
class BulletinDetailEditScreen extends StatelessWidget {
  const BulletinDetailEditScreen({Key? key, this.isPdf = false}) : super(key: key);
  final bool isPdf;  

  @override
  Widget build(BuildContext context) {
       return BulletinDetailEditView();
  }
}

class BulletinDetailEditView extends StatefulWidget {
  const BulletinDetailEditView({super.key});
  @override
  State<BulletinDetailEditView> createState() => _BulletinDetailEditViewState();
}


class _BulletinDetailEditViewState extends State<BulletinDetailEditView>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;
  final _formKey = GlobalKey<FormState>();
  late BulletinEntry _bulletin;
  bool _isEditing = false;

  // Form controllers (praise song controllers removed)
  late TextEditingController _titleController;
  late TextEditingController _callToWorshipController;
  late TextEditingController _invocationController;
  late TextEditingController _hymn1Controller;
  late TextEditingController _scripture1Controller;
  late TextEditingController _prayerOfConfessionController;
  late TextEditingController _assuranceOfPardonController;
  late TextEditingController _hymn2Controller;
  late TextEditingController _minuteForMissionController;
  late TextEditingController _scripture2Controller;
  late TextEditingController _sermonController;
  late TextEditingController _sermonPresenterController;
  late TextEditingController _sermonAuthorController;
  late TextEditingController _hymn3Controller;
  late TextEditingController _prayerOfThePeopleController;
  late TextEditingController _theLordsPrayerController;
  late TextEditingController _doxologyController;
  late TextEditingController _dedicationOfGiftsController;
  late TextEditingController _benedictionController;
  late TextEditingController _responseController;
  bool _communionService = false;

  DateTime _selectedDate = DateTime.now();
  String? _callToWorshipValue;
  String? _lastSyncedBulletinId;

  final List<String> _tabTitles = [
    '*',
    'Hearing God\'s Word',
    'Responding to God\'s Call',
    'Church Information',
  ];


  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: _tabTitles.length, vsync: this);
    _initializeControllers();
  }


  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final Object? routeArgs = ModalRoute.of(context)?.settings.arguments;
    log('[BulletinDetailEditScreen] ModalRoute arguments: $routeArgs');

    final bloc = context.read<BulletinFormBloc>();
    if (routeArgs is BulletinEntry) {
      _bulletin = routeArgs;
      _isEditing = true;
      log('[BulletinDetailEditScreen] Dispatching LoadBulletin event with BulletinEntry: $_bulletin');
      bloc.add(LoadBulletin(_bulletin));
      _populateForm();
    } else {
      _bulletin = BulletinEntry.empty(); // Provide a default empty BulletinEntry
      _isEditing = false;
      log('No valid bulletin found in ModalRoute arguments.');
      bloc.add(LoadBulletin(_bulletin));
      _populateForm();
    }
  }

  void _initializeControllers() {
  _titleController = TextEditingController();
  _callToWorshipController = TextEditingController();
  _invocationController = TextEditingController();
  _hymn1Controller = TextEditingController();
  _scripture1Controller = TextEditingController();
  _prayerOfConfessionController = TextEditingController();
  _assuranceOfPardonController = TextEditingController();
  _hymn2Controller = TextEditingController();
  _minuteForMissionController = TextEditingController();
  _scripture2Controller = TextEditingController();
  _sermonController = TextEditingController();
  _sermonPresenterController = TextEditingController();
  _sermonAuthorController = TextEditingController();
  _hymn3Controller = TextEditingController();
  _prayerOfThePeopleController = TextEditingController();
  _theLordsPrayerController = TextEditingController();
  _doxologyController = TextEditingController();
  _dedicationOfGiftsController = TextEditingController();
  _benedictionController = TextEditingController();
  _responseController = TextEditingController();
  }

  void _populateForm() {
  _titleController.text = _bulletin.title;
  _callToWorshipController.text = _bulletin.callToWorship;
  _invocationController.text = _bulletin.invocation;
  _hymn1Controller.text = _bulletin.hymn1;
  _scripture1Controller.text = _bulletin.scripture1;
  _prayerOfConfessionController.text = _bulletin.prayerOfConfession;
  _assuranceOfPardonController.text = _bulletin.assuranceOfPardon;
  _hymn2Controller.text = _bulletin.hymn2;
  _minuteForMissionController.text = _bulletin.minuteForMission;
  _scripture2Controller.text = _bulletin.scripture2;
  _sermonController.text = _bulletin.sermon;
  _sermonPresenterController.text = _bulletin.sermonPresenter;
  _sermonAuthorController.text = _bulletin.sermonAuthor;
  _hymn3Controller.text = _bulletin.hymn3;
  _prayerOfThePeopleController.text = _bulletin.prayerOfThePeople;
  _theLordsPrayerController.text = _bulletin.theLordsPrayer;
  _doxologyController.text = _bulletin.doxology;
  _dedicationOfGiftsController.text = _bulletin.dedicationOfGifts;
  _benedictionController.text = _bulletin.benediction;
  _responseController.text = _bulletin.response;
  _selectedDate = _bulletin.date;
  _communionService = _bulletin.communionService;
  _callToWorshipValue = _bulletin.callToWorship; // Ensure initial value is set
  }

  @override
  void dispose() {
  _tabController.dispose();
  _titleController.dispose();
  _callToWorshipController.dispose();
  _invocationController.dispose();
  _hymn1Controller.dispose();
  _scripture1Controller.dispose();
  _prayerOfConfessionController.dispose();
  _assuranceOfPardonController.dispose();
  _hymn2Controller.dispose();
  _minuteForMissionController.dispose();
  _scripture2Controller.dispose();
  _sermonController.dispose();
  _sermonPresenterController.dispose();
  _sermonAuthorController.dispose();
  _hymn3Controller.dispose();
  _prayerOfThePeopleController.dispose();
  _theLordsPrayerController.dispose();
  _doxologyController.dispose();
  _dedicationOfGiftsController.dispose();
  _benedictionController.dispose();
  _responseController.dispose();
  super.dispose();
  }


  @override
  Widget build(BuildContext context) {
    return AppScaffold(
      appBar: AppBar(
        title: BlocBuilder<BulletinFormBloc, BulletinFormState>(
          builder: (context, state) {
            if (state is BulletinFormLoaded) {
              return Text(state.bulletin.title.isEmpty
                  ? 'New Bulletin'
                  : 'Edit Bulletin');
            }
            return const Text('Bulletin');
          },
        ),
        actions: [
          if (_isEditing)
            IconButton(
              icon: Icon(
                (_bulletin.published)
                    ? Icons.visibility_off
                    : Icons.publish,
              ),
              onPressed: _togglePublishStatus,
              tooltip: (_bulletin.published)
                  ? 'Unpublish Bulletin'
                  : 'Publish Bulletin',
            ),
          if (_isEditing)
            IconButton(
              icon: Icon(
                (_bulletin.archived)
                    ? Icons.unarchive
                    : Icons.archive,
              ),
              onPressed: _toggleArchiveStatus,
              tooltip: (_bulletin.archived)
                  ? 'Unarchive Bulletin'
                  : 'Archive Bulletin',
            ),
          if (_isEditing)
            IconButton(
              icon: const Icon(Icons.delete),
              onPressed: _deleteBulletin,
              tooltip: 'Delete Bulletin',
            ),
          IconButton(
            icon: const Icon(Icons.save),
            onPressed: _onSaveBulletin,
            tooltip: 'Save Bulletin',
          ),
        ],
      ),
      body: BlocBuilder<BulletinFormBloc, BulletinFormState>(
        builder: (context, state) {
          if (state is BulletinFormLoaded) {
            // Always sync controllers and local state from Bloc state
            _assuranceOfPardonController.text = state.bulletin.assuranceOfPardon;
            _benedictionController.text = state.bulletin.benediction;
            _callToWorshipController.text = state.bulletin.callToWorship;
            if (_callToWorshipValue != state.bulletin.callToWorship) {
              _callToWorshipValue = state.bulletin.callToWorship;
            }
            _communionService = state.bulletin.communionService;
            _dedicationOfGiftsController.text = state.bulletin.dedicationOfGifts;
            _doxologyController.text = state.bulletin.doxology;
            _hymn1Controller.text = state.bulletin.hymn1;
            _hymn2Controller.text = state.bulletin.hymn2;
            _hymn3Controller.text = state.bulletin.hymn3;
            _invocationController.text = state.bulletin.invocation;
            _lastSyncedBulletinId = state.bulletin.id;
            _minuteForMissionController.text = state.bulletin.minuteForMission;
            _prayerOfConfessionController.text = state.bulletin.prayerOfConfession;
            _prayerOfThePeopleController.text = state.bulletin.prayerOfThePeople;
            _responseController.text = state.bulletin.response;
            _selectedDate = state.bulletin.date;
            _sermonAuthorController.text = state.bulletin.sermonAuthor;
            _sermonController.text = state.bulletin.sermon;
            _sermonPresenterController.text = state.bulletin.sermonPresenter;
            _scripture1Controller.text = state.bulletin.scripture1;
            _scripture2Controller.text = state.bulletin.scripture2;
            if (_titleController.text != state.bulletin.title) {
              _titleController.text = state.bulletin.title;
            }
            _theLordsPrayerController.text = state.bulletin.theLordsPrayer;


            
            return Form(
              key: _formKey,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const SizedBox(height: 12),
                  Container(
                    padding: const EdgeInsets.all(16.0),
                    decoration: BoxDecoration(
                      color: Colors.grey[50],
                      border: Border(bottom: BorderSide(color: Colors.grey[300]!)),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Service Information',
                          style: Theme.of(context).textTheme.titleLarge?.copyWith(
                            fontWeight: FontWeight.bold,
                            color: Theme.of(context).primaryColor,
                          ),
                        ),
                        const SizedBox(height: 16),
                        Row(
                          children: [
                            Expanded(child: _buildDateSelector()),
                            const SizedBox(width: 16),
                            Expanded(
                              child: _buildTextField(
                                'Service Title',
                                _titleController,
                                required: true,
                              ),
                            ),
                            const SizedBox(height: 12),
                            _buildCommunionSwitch(),
                          ],
                        ),
                      ],
                    ),
                  ),
                  Container(
                    decoration: BoxDecoration(
                      color: Colors.white,
                      border: Border(bottom: BorderSide(color: Colors.grey[300]!)),
                    ),
                    child: TabBar(
                      controller: _tabController,
                      isScrollable: true,
                      labelColor: Theme.of(context).primaryColor,
                      unselectedLabelColor: Colors.grey[600],
                      indicatorColor: Theme.of(context).primaryColor,
                      tabs: _tabTitles
                          .map((title) => Tab(text: title, height: 48))
                          .toList(),
                    ),
                  ),
                  Expanded(
                    child: TabBarView(
                      controller: _tabController,
                      children: [
                        _buildOpeningEditWidget(state),

                        HearingEditWidget(
                          hymn2Controller: _hymn2Controller,
                          minuteForMissionController: _minuteForMissionController,
                          scripture2Controller: _scripture2Controller,
                          sermonController: _sermonController,
                          sermonPresenterController: _sermonPresenterController,
                          sermonAuthorController: _sermonAuthorController,
                          hymn3Controller: _hymn3Controller,
                        ),
                        RespondingEditWidget(
                          prayerOfThePeopleController: _prayerOfThePeopleController,
                          theLordsPrayerController: _theLordsPrayerController,
                          doxologyController: _doxologyController,
                          dedicationOfGiftsController: _dedicationOfGiftsController,
                          benedictionController: _benedictionController,
                          responseController: _responseController,
                          showCommunion: _communionService,
                        ),
                        ChurchContactEditWidget(),
                      ],
                    ),
                  ),
                ],
              ),
            );
          } else if (state is BulletinFormSaving) {
            return const Center(child: CircularProgressIndicator());
          } else if (state is BulletinFormError) {
            return Center(child: Text(state.message));
          }
          return const Center(child: Text('Loading...'));
        },
      ),
      currentIndex: 1,
    );
  }

  void _onSaveBulletin() {
    final bloc = context.read<BulletinFormBloc>();
    // Build a BulletinEntry from all controllers and current Bloc state
    final currentState = bloc.state;
    BulletinEntry? current;
    String praiseSong1 = '';
    String praiseSong2 = '';
    String praiseSong3 = '';
    bool published = false;
    bool archived = false;
    String id = '';
    if (currentState is BulletinFormLoaded) {
      current = currentState.bulletin;
      praiseSong1 = current.praiseSong1;
      praiseSong2 = current.praiseSong2;
      praiseSong3 = current.praiseSong3;
      published = current.published;
      archived = current.archived;
      id = current.id;
    }
    // Ensure _selectedDate is a Dart DateTime (not a JS interop object)
    DateTime safeDate = _selectedDate is DateTime
        ? _selectedDate
        : DateTime.parse(_selectedDate.toString());
    final entry = BulletinEntry(
      id: id,
      title: _titleController.text,
      date: safeDate,
      callToWorship: _callToWorshipValue ?? '',
      praiseSong1: praiseSong1,
      praiseSong2: praiseSong2,
      praiseSong3: praiseSong3,
      invocation: _invocationController.text,
      hymn1: _hymn1Controller.text,
      scripture1: _scripture1Controller.text,
      prayerOfConfession: _prayerOfConfessionController.text,
      assuranceOfPardon: _assuranceOfPardonController.text,
      hymn2: _hymn2Controller.text,
      minuteForMission: _minuteForMissionController.text,
      scripture2: _scripture2Controller.text,
      sermon: _sermonController.text,
      sermonPresenter: _sermonPresenterController.text,
      sermonAuthor: _sermonAuthorController.text,
      hymn3: _hymn3Controller.text,
      prayerOfThePeople: _prayerOfThePeopleController.text,
      theLordsPrayer: _theLordsPrayerController.text,
      doxology: _doxologyController.text,
      dedicationOfGifts: _dedicationOfGiftsController.text,
      benediction: _benedictionController.text,
      response: _responseController.text,
      published: published,
      archived: archived,
      communionService: _communionService,
    );
    bloc.add(UpdateBulletinAllFields(entry));
    bloc.add(SaveBulletin());
  }

  Widget _buildDateSelector() {
    return InkWell(
      onTap: () async {
        DateTime? picked = await showDatePicker(
          context: context,
          initialDate: _selectedDate,
          firstDate: DateTime(2000),
          lastDate: DateTime(2100),
        );
        if (picked != null && picked != _selectedDate) {
          setState(() {
            _selectedDate = picked;
          });
          context.read<BulletinFormBloc>().add(
            UpdateBulletinField(field: 'date', value: picked),
          );
        }
      },
      child: InputDecorator(
        decoration: const InputDecoration(
          labelText: 'Service Date',
          border: OutlineInputBorder(),
          filled: true,
        ),
        child: Text(DateFormat.yMMMMd().format(_selectedDate)),
      ),
    );
  }
// Removed duplicate builder function and misplaced code after _buildDateSelector.

  Widget _buildTextField(
    String label,
    TextEditingController controller, {
    bool required = false,
    int maxLines = 1,
  }) {
    return TextFormField(
      controller: controller,
      maxLines: maxLines,
      decoration: InputDecoration(
        labelText: label + (required ? ' *' : ''),
        border: const OutlineInputBorder(),
        filled: true,
        fillColor: Colors.grey.shade50,
      ),
      validator: required
          ? (value) {
        if (value == null || value.isEmpty) {
          return 'Please enter $label';
        }
        return null;
      }
          : null,
      onChanged: (value) {
        // Map label to BulletinEntry field name
        String fieldName = _getFieldNameFromLabel(label);
        if (fieldName.isNotEmpty) {
          context.read<BulletinFormBloc>().add(
            UpdateBulletinField(field: fieldName, value: value),
          );
        }
      },
    );
  }

  // Helper to map label to BulletinEntry field name (moved to class scope)
  String _getFieldNameFromLabel(String label) {
    switch (label.replaceAll(' *', '')) {
      case 'Service Title':
        return 'title';
      case 'Call to Worship':
        return 'callToWorship';
      case 'Praise Song 1':
        return 'praiseSong1';
      case 'Praise Song 2':
        return 'praiseSong2';
      case 'Praise Song 3':
        return 'praiseSong3';
      case 'Invocation':
        return 'invocation';
      case 'Hymn 1':
        return 'hymn1';
      case 'Scripture 1':
        return 'scripture1';
      case 'Prayer of Confession':
        return 'prayerOfConfession';
      case 'Assurance of Pardon':
        return 'assuranceOfPardon';
      case 'Hymn 2':
        return 'hymn2';
      case 'Minute for Mission':
        return 'minuteForMission';
      case 'Scripture 2':
        return 'scripture2';
      case 'Sermon':
        return 'sermon';
      case 'Sermon Presenter':
        return 'sermonPresenter';
      case 'Sermon Author':
        return 'sermonAuthor';
      case 'Hymn 3':
        return 'hymn3';
      case 'Prayer of the People':
        return 'prayerOfThePeople';
      case "The Lord's Prayer":
        return 'theLordsPrayer';
      case 'Doxology':
        return 'doxology';
      case 'Dedication of Gifts':
        return 'dedicationOfGifts';
      case 'Benediction':
        return 'benediction';
      case 'Response':
        return 'response';
      default:
        return '';
    }
  }
  void _togglePublishStatus() {
    context.read<BulletinFormBloc>().add(TogglePublishStatus());
  }

  void _toggleArchiveStatus() {
    context.read<BulletinFormBloc>().add(ToggleArchiveStatus());
  }

  void _deleteBulletin() {
    context.read<BulletinFormBloc>().add(DeleteBulletin());
  }
  Widget _buildCommunionSwitch() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        const Text(
          'Communion',
          style: TextStyle(fontWeight: FontWeight.w600),
        ),
        Switch(
          value: _communionService,
          onChanged: (val) {
            setState(() => _communionService = val);
            context.read<BulletinFormBloc>().add(
              UpdateBulletinField(field: 'communionService', value: val),
            );
          },
        ),
      ],
    );
  }
  
  OpeningEditWidget _buildOpeningEditWidget(BulletinFormLoaded state) {
    return OpeningEditWidget(
      key: ValueKey(
        '${state.bulletin.praiseSong1}|${state.bulletin.praiseSong2}|${state.bulletin.praiseSong3}'
      ),
      praiseSong1Value: state.bulletin.praiseSong1,
      praiseSong2Value: state.bulletin.praiseSong2,
      praiseSong3Value: state.bulletin.praiseSong3,
      onPraiseSong1Changed: (val) => context.read<BulletinFormBloc>().add(
        UpdateBulletinField(field: 'praiseSong1', value: val)),
      onPraiseSong2Changed: (val) => context.read<BulletinFormBloc>().add(
        UpdateBulletinField(field: 'praiseSong2', value: val)),
      onPraiseSong3Changed: (val) => context.read<BulletinFormBloc>().add(
        UpdateBulletinField(field: 'praiseSong3', value: val)),
      invocationController: _invocationController,
      hymn1Controller: _hymn1Controller,
      scripture1Controller: _scripture1Controller,
      prayerOfConfessionController: _prayerOfConfessionController,
      assuranceOfPardonController: _assuranceOfPardonController,
      callToWorshipValue: _callToWorshipValue ?? '',
      onCallToWorshipChanged: (value) {
        setState(() {
          _callToWorshipValue = value;
        });
        context.read<BulletinFormBloc>().add(
          UpdateBulletinField(field: 'callToWorship', value: value),
        );
      },
    );
  }
}

