import '../widgets/auth_guard.dart';
import 'experience_form.dart';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/experience.dart';
import '../services/api_client.dart';
import 'experience_detail_screen.dart';

class ExperienceListScreen extends StatefulWidget {
  const ExperienceListScreen({super.key});
  @override
  State<ExperienceListScreen> createState() => _ExperienceListScreenState();
}

class _ExperienceListScreenState extends State<ExperienceListScreen> {
  late Future<List<Experience>> _experiences;
  @override
  void initState() {
    super.initState();
    _experiences = context.read<ApiClient>().getExperiences();
  }

  Future<void> _reload() async {
    final future = context.read<ApiClient>().getExperiences();
    setState(() => _experiences = future);
    try {
      await future;
    } catch (_) {
      return;
    }
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('Daftar Pengalaman')),
    floatingActionButton: FloatingActionButton.extended(
      onPressed: () async {
        if (!await ensureLoggedIn(context) || !context.mounted) return;
        final saved = await Navigator.push<bool>(
          context,
          MaterialPageRoute(builder: (_) => const ExperienceFormPage()),
        );
        if (saved == true && context.mounted) {
          ScaffoldMessenger.of(
            context,
          ).showSnackBar(const SnackBar(content: Text('Pengalaman tersimpan')));
          await _reload();
        }
      },
      icon: const Icon(Icons.add),
      label: const Text('Tambah Pengalaman'),
    ),
    body: FutureBuilder<List<Experience>>(
      future: _experiences,
      builder: (context, snapshot) {
        if (snapshot.connectionState != ConnectionState.done) {
          return const Center(child: CircularProgressIndicator());
        }
        if (snapshot.hasError) {
          return Center(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text('Gagal memuat pengalaman: ${snapshot.error}'),
                TextButton(onPressed: _reload, child: const Text('Coba lagi')),
              ],
            ),
          );
        }
        final experiences = snapshot.requireData;
        return RefreshIndicator(
          onRefresh: _reload,
          child: experiences.isEmpty
              ? LayoutBuilder(
                  builder: (_, constraints) => SingleChildScrollView(
                    physics: const AlwaysScrollableScrollPhysics(),
                    child: SizedBox(
                      height: constraints.maxHeight,
                      child: const Center(child: Text('Belum ada pengalaman')),
                    ),
                  ),
                )
              : ListView.builder(
                  physics: const AlwaysScrollableScrollPhysics(),
                  padding: const EdgeInsets.only(bottom: 88),
                  itemCount: experiences.length,
                  itemBuilder: (context, index) {
                    final experience = experiences[index];
                    return Card(
                      child: ListTile(
                        title: Text(experience.title),
                        subtitle: Text(
                          '${experience.company}\n${experience.description}',
                        ),
                        onTap: () => Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) =>
                                ExperienceDetailScreen(experience: experience),
                          ),
                        ),
                      ),
                    );
                  },
                ),
        );
      },
    ),
  );
}
