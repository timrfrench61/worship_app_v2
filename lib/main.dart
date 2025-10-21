import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'firebase_options.dart';
import 'services/application.dart';
import 'app_root.dart';
import 'app_state.dart';
import 'bloc/bulletin/bulletin_bloc.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Initialize Application singleton
  final app = Application.instance;
  await app.initialize();
  runApp(
    MultiBlocProvider(
      providers: [
        BlocProvider(
          create: (context) => BulletinBloc(firestore: app.firestore),
        ),
      ],
      child: const AppRoot(),
    ),
  );
}

