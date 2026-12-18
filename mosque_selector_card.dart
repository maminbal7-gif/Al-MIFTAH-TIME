import 'package:flutter/material.dart';

class MosqueOption {
  final String code;
  final String name;
  final String city;
  final Map<String, String> times;

  const MosqueOption({
    required this.code,
    required this.name,
    required this.city,
    required this.times,
  });
}

class MosqueSelectorCard extends StatelessWidget {
  final List<MosqueOption> mosques;
  final MosqueOption selected;
  final ValueChanged<MosqueOption> onChanged;

  const MosqueSelectorCard({
    super.key,
    required this.mosques,
    required this.selected,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      color: const Color(0xFF0D2329),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const Text(
              'فعال جامع مسجد منتخب کریں',
              style: TextStyle(fontWeight: FontWeight.bold, color: Color(0xFFF5D061)),
            ),
            const SizedBox(height: 8),
            DropdownButtonFormField<MosqueOption>(
              value: selected,
              decoration: const InputDecoration(
                border: OutlineInputBorder(),
                prefixIcon: Icon(Icons.mosque),
              ),
              items: mosques.map((m) {
                return DropdownMenuItem(
                  value: m,
                  child: Text('${m.name} (${m.code}) — ${m.city}'),
                );
              }).toList(),
              onChanged: (v) {
                if (v != null) onChanged(v);
              },
            ),
            const SizedBox(height: 12),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: selected.times.entries.map((e) {
                return Chip(
                  backgroundColor: const Color(0xFF0F6B4A).withOpacity(0.35),
                  label: Text('${e.key}: ${e.value}'),
                );
              }).toList(),
            ),
          ],
        ),
      ),
    );
  }
}
