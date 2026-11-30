import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/experience.dart';
import '../services/api_client.dart';
import '../services/auth_state.dart';
import '../widgets/auth_guard.dart';

class ExperienceFormPage extends StatefulWidget {
  const ExperienceFormPage({super.key});

  @override
  State<ExperienceFormPage> createState() => _ExperienceFormPageState();
}

class _ExperienceFormPageState extends State<ExperienceFormPage> {
  final _key = GlobalKey<FormState>();
  String title = '', company = '', description = '', period = '', endedAt = '';
  String category = 'volunteer';
  bool busy = false;

  Future<void> _save() async {
    if (busy || !_key.currentState!.validate()) return;
    _key.currentState!.save();
    setState(() => busy = true);
    try {
      if (!await ensureLoggedIn(context) || !mounted) return;
      await context.read<ApiClient>().createExperience(
        Experience(
          title: title,
          company: company,
          category: category,
          description: description,
          period: period,
          endedAt: endedAt,
        ),
        token: context.read<AuthState>().token!,
      );
      if (mounted) Navigator.pop(context, true);
    } on ApiException catch (error) {
      if (!mounted) return;
      if (error.statusCode == 401) {
        await logoutWithFeedback(context);
        if (mounted) await ensureLoggedIn(context);
      } else {
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text(error.toString())));
      }
    } catch (error) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Gagal menyimpan pengalaman: $error')),
        );
      }
    } finally {
      if (mounted) setState(() => busy = false);
    }
  }

  Widget _field(
    String label,
    ValueChanged<String> save, {
    int? limit,
    bool required = false,
  }) => TextFormField(
    decoration: InputDecoration(labelText: label),
    enabled: !busy,
    maxLength: limit,
    validator: (value) =>
        required && (value ?? '').trim().isEmpty ? 'Isi $label' : null,
    onSaved: (value) => save(value!.trim()),
  );

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('Tambah Pengalaman')),
    body: Form(
      key: _key,
      child: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          _field(
            'Posisi',
            (value) => title = value,
            limit: 255,
            required: true,
          ),
          _field(
            'Perusahaan / organisasi',
            (value) => company = value,
            limit: 255,
          ),
          DropdownButtonFormField<String>(
            initialValue: category,
            decoration: const InputDecoration(labelText: 'Kategori'),
            items: const [
              DropdownMenuItem(value: 'internship', child: Text('Magang')),
              DropdownMenuItem(
                value: 'organization',
                child: Text('Organisasi'),
              ),
              DropdownMenuItem(value: 'committee', child: Text('Kepanitiaan')),
              DropdownMenuItem(value: 'volunteer', child: Text('Relawan')),
            ],
            onChanged: busy
                ? null
                : (value) => setState(() => category = value!),
          ),
          _field('Deskripsi', (value) => description = value),
          _field('Periode', (value) => period = value, limit: 100),
          _field(
            'Berakhir (kosongkan jika masih berlangsung)',
            (value) => endedAt = value,
            limit: 50,
          ),
          ElevatedButton(
            onPressed: busy ? null : _save,
            child: Text(busy ? 'Menyimpan…' : 'Simpan'),
          ),
        ],
      ),
    ),
  );
}
