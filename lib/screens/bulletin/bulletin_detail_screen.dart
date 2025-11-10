import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:worship_app_v2/models/bulletin_entry.dart';
import 'package:worship_app_v2/services/application.dart';
import 'package:worship_app_v2/widgets/bulletin/bulletin_header_widget.dart';
import 'package:flutter/widgets.dart';
import 'package:worship_app_v2/widgets/bulletin/info_tab_widget.dart';
import 'package:worship_app_v2/widgets/bulletin/tabs/hearing_tab_widget.dart';
import 'package:worship_app_v2/widgets/bulletin/tabs/responding_tab_widget.dart';

import 'package:worship_app_v2/widgets/bulletin/tabs/opening_tab_widget.dart';
import 'package:worship_app_v2/app_root.dart';
import 'package:worship_app_v2/widgets/app_scaffold.dart';
import 'package:worship_app_v2/bloc/bulletin_pdf_bloc.dart';

/// Named route screen for showing bulletin details.
/// Expects the bulletin object to be passed via `RouteSettings.arguments`.
class BulletinDetailScreen extends StatefulWidget {
  final bool isPdf;
  final BulletinEntry? todaysBulletin;

  const BulletinDetailScreen({super.key, this.isPdf = false, this.todaysBulletin});

  @override
  State<BulletinDetailScreen> createState() => _BulletinDetailScreenState();
}

class _BulletinDetailScreenState extends State<BulletinDetailScreen> with RouteAware {
  BulletinEntry? _initialBulletin;
  PageRoute<dynamic>? _route;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_initialBulletin == null && widget.todaysBulletin != null) {
      _initialBulletin = widget.todaysBulletin;
    }
    final args = ModalRoute.of(context)?.settings.arguments;
    if (_initialBulletin == null && args is BulletinEntry) {
      _initialBulletin = args;
    }
    final route = ModalRoute.of(context);
    if (route is PageRoute && _route != route) {
      routeObserver.subscribe(this, route);
      _route = route;
    }
  }

  @override
  void dispose() {
    if (_route != null) {
      routeObserver.unsubscribe(this);
    }
    super.dispose();
  }

  @override
  void didPopNext() {
    setState(() {}); // Triggers a rebuild to get the latest bulletin
  }

  @override
  Widget build(BuildContext context) {
    if (_initialBulletin == null) {
      return _buildNoBulletinFound();
    }
    return AnimatedBuilder(
      animation: Application.appState,
      builder: (context, _) {
        final latest = Application.appState.bulletinEntries.firstWhere(
          (b) => b.id == _initialBulletin!.id,
          orElse: () => _initialBulletin!,
        );
        return DefaultTabController(
          length: 4,
          child: AppScaffold(
            appBar: AppBar(
              title: Text(latest.title),
              actions: [
                IconButton(
                  icon: const Icon(Icons.print),
                  onPressed: () {
                    context.read<BulletinPdfBloc>().add(GeneratePdf(latest));
                  },
                  tooltip: 'Print PDF',
                ),
                IconButton(
                  icon: const Icon(Icons.edit),
                  onPressed: () {
                    Navigator.pushNamed(
                      context,
                      '/bulletin-detail-edit',
                      arguments: latest,
                    );
                  },
                  tooltip: 'Edit Bulletin',
                ),
              ],
              bottom: _buildTabBar(),
            ),
            body: SingleChildScrollView(
              child: Card(
                margin: const EdgeInsets.all(16.0),
                child: Column(
                  children: [
                    _buildHeader(latest),
                    _buildTabContent(context, latest),
                  ],
                ),
              ),
            ),
            currentIndex: 1,
          ),
        );
      },
    );
  }

  // _buildAppBar is now inlined in build()

  Widget _buildHeader(BulletinEntry bulletin) {
    return BulletinHeaderWidget(
      bulletin: bulletin,
      isPdf: widget.isPdf,
    );
  }

  PreferredSizeWidget _buildTabBar() {
    return const TabBar(
      tabs: [
        Tab(text: '*'),
        Tab(text: 'Hearing God\'s Word'),
        Tab(text: 'Responding to God\'s Call'),
        Tab(text: 'Church Information'),
      ],
    );
  }

  Widget _buildTabContent(BuildContext context, BulletinEntry bulletin) {
    return SizedBox(
      height: MediaQuery.of(context).size.height * 0.7,
      child: TabBarView(
        children: [
          OpeningTabWidget(bulletin: bulletin),
          HearingTabWidget(bulletin: bulletin),
          RespondingTabWidget(bulletin: bulletin, showCommunion: bulletin.communionService),
          InfoTabWidget(bulletin: bulletin),
        ],
      ),
    );
  }

  Widget _buildNoBulletinFound() {
    return AppScaffold(
      appBar: AppBar(title: const Text('Bulletin')),
      body: const Center(child: Text('No bulletin found')),
      currentIndex: 1,
    );
  }
}
