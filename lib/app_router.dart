
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:worship_app_v2/bloc/bulletin_form_bloc.dart';
import 'package:worship_app_v2/bloc/bulletin_pdf_bloc.dart';
import 'package:worship_app_v2/screens/bulletin_detail_edit_screen.dart';
import 'package:worship_app_v2/screens/bulletin_detail_screen.dart';
import 'package:worship_app_v2/screens/bulletin_list_screen.dart';
import 'package:worship_app_v2/screens/chordpro/chordpro_viewer_screen.dart';
import 'package:worship_app_v2/screens/pdf_viewer_screen.dart';

import 'package:worship_app_v2/screens/settings_screen.dart';
import 'package:worship_app_v2/screens/songbook_screen.dart';
import 'package:worship_app_v2/widgets/auth_wrapper.dart';
import 'package:worship_app_v2/widgets/app_debug_info.dart';
import 'package:worship_app_v2/screens/home_screen.dart';



class AppRouter {
  static final routes = <String, WidgetBuilder>{
    '/': (context) => const AuthWrapper(),
    '/home': (context) => HomeScreen(

    ),
    '/settings': (context) => const SettingsScreen(),    
    '/bulletin-list': (context) => const BulletinListScreen(),
    '/bulletin-detail': (context) => BlocProvider(
      create: (_) => BulletinPdfBloc(),
      child: BulletinDetailScreen()
      ),
      '/bulletin-detail-edit': (context) => BlocProvider(
          create: (_) => BulletinFormBloc(), // Should use singleton AppState
          child: BulletinDetailEditScreen(),
        ),
    '/songbook': (context) => const SongbookScreen(),
    '/songbook-filtered': (context) => SongbookScreen(),
    '/debug': (context) => const AppDebugInfo(),
    '/chordpro-viewer': (context) => const ChordProViewerScreen(),
    '/pdf-viewer': (context) => const PdfViewerScreen(),

  };
}

