import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:worship_app_v2/models/bulletin_entry.dart';
import 'package:worship_app_v2/bloc/bulletin_list_bloc.dart';

class BulletinListScreen extends StatelessWidget {
  const BulletinListScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) => BulletinListBloc()..add(LoadBulletins()),
      child: Scaffold(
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
      ),
    );
  }
}
