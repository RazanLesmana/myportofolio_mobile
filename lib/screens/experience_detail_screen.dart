import 'package:flutter/material.dart';

import '../models/experience.dart';

class ExperienceDetailScreen extends StatelessWidget {
  const ExperienceDetailScreen({super.key, required this.experience});
  final Experience experience;

  @override
  Widget build(BuildContext context) {
    final details = <String, Object?>{
      'ID': experience.id,
      'Perusahaan / organisasi': experience.company,
      'Logo': experience.companyLogo,
      'Urutan perusahaan': experience.companyOrder,
      'Deskripsi': experience.description,
      'Kode kategori': experience.category,
      'Kategori': experience.categoryDisplay,
      'Periode': experience.period,
      'Berakhir': experience.endedAt,
      'Masih berlangsung': experience.isOngoing,
      'Unggulan': experience.isFeatured,
      'Urutan': experience.order,
      'Jumlah bintang': experience.starCount,
      'Dibintangi': experience.isStarred,
      'Dibintangi oleh': experience.starredByNames,
    };
    return Scaffold(
      appBar: AppBar(title: Text(experience.title)),
      body: ListView(
        children: [
          for (final entry in details.entries)
            ListTile(
              title: Text(entry.key),
              subtitle: SelectableText(switch (entry.value) {
                null || '' => '—',
                true => 'Ya',
                false => 'Tidak',
                final value => value.toString(),
              }),
            ),
        ],
      ),
    );
  }
}
