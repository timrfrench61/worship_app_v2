import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:worship_app_v2/models/bulletin_entry.dart';
import 'package:worship_app_v2/bloc/bulletin_list_bloc.dart';
import 'package:worship_app_v2/widgets/app_scaffold.dart';

class BulletinListScreen extends StatefulWidget {
  const BulletinListScreen({super.key});

  @override
  State<BulletinListScreen> createState() => _BulletinListScreenState();
}

class _BulletinListScreenState extends State<BulletinListScreen> {
  late final BulletinListBloc _bloc;

  @override
  void initState() {
    super.initState();
    _bloc = BulletinListBloc()..add(LoadBulletins());
  }

  @override
  void dispose() {
    _bloc.close();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return BlocProvider.value(
      value: _bloc,
      child: AppScaffold(
        appBar: AppBar(
          title: const Text('All Bulletins'),
        ),
        body: BlocBuilder<BulletinListBloc, BulletinListState>(
          builder: (context, state) {
            if (state is BulletinListLoading) {
              return const Center(child: CircularProgressIndicator());
            } else if (state is BulletinListLoaded) {
              final bulletins = state.bulletins;
              if (bulletins.isEmpty) {
                return const Center(child: Text('No bulletins found.'));
              }
              return ListView.separated(
                itemCount: bulletins.length,
                separatorBuilder: (_, __) => const Divider(height: 1),
                itemBuilder: (context, index) {
                  final bulletinEntry = bulletins[index];
                  return ListTile(
                    title: Text(bulletinEntry.title),
                    subtitle: Text(
                      bulletinEntry.date.toLocal().toString().split(' ')[0],
                    ),
                    trailing: bulletinEntry.published
                        ? const Icon(Icons.check_circle, color: Colors.green)
                        : const Icon(Icons.edit, color: Colors.orange),
                    onTap: () {
                      Navigator.pushNamed(
                        context,
                        '/bulletin-detail',
                        arguments: bulletinEntry,
                      );
                    },
                  );
                },
              );
            } else {
              return const Center(child: Text('Failed to load bulletins.'));
            }
          },
        ),
        floatingActionButton: FloatingActionButton.extended(
          onPressed: () => Navigator.pushNamed(
            context,
            '/bulletin-detail-edit',
            arguments: BulletinEntry.empty(),
          ),
          icon: const Icon(Icons.add),
          label: const Text('Add Entry'),
        ),
        currentIndex: 1,
      ),
    );
  }
}
