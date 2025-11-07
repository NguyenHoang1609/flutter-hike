import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import '../../services/api_service.dart';
import '../../core/session/auth_provider.dart';

final hikesProvider = FutureProvider.autoDispose<List<Map<String, dynamic>>>((
  ref,
) async {
  final api = ApiService();
  final auth = await ref.watch(authStateProvider.future);
  final userId = auth?.id;
  final list = await api.listHikes(userId: userId);
  return list.cast<Map<String, dynamic>>();
});

class HikeHomeScreen extends ConsumerWidget {
  const HikeHomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final hikes = ref.watch(hikesProvider);
    return Scaffold(
      appBar: AppBar(title: const Text('My Hikes')),
      body: hikes.when(
        data: (data) => RefreshIndicator(
          onRefresh: () async {
            ref.invalidate(hikesProvider);
          },
          child: ListView.builder(
            itemCount: data.length,
            itemBuilder: (context, index) {
              final h = data[index];
              final dateStr = h['date'] != null
                  ? DateFormat(
                      'yyyy-MM-dd',
                    ).format(DateTime.parse(h['date'].toString()))
                  : 'No date';
              return Card(
                margin: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                child: ListTile(
                  title: Text(h['name']?.toString() ?? 'Untitled Hike'),
                  subtitle: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      if (h['location'] != null) Text('📍 ${h['location']}'),
                      Text('📅 $dateStr'),
                      if (h['lengthKm'] != null) Text('📏 ${h['lengthKm']} km'),
                      if (h['difficulty'] != null) Text('⚡ ${h['difficulty']}'),
                      if (h['parkingAvailable'] != null)
                        Text('🅿️ Parking: ${h['parkingAvailable']}'),
                      if (h['elevationGainM'] != null)
                        Text('⛰️ Elevation: ${h['elevationGainM']} m'),
                      if (h['averageDurationHr'] != null)
                        Text('⏱️ Duration: ${h['averageDurationHr']} hrs'),
                      if (h['description'] != null &&
                          h['description'].toString().isNotEmpty)
                        Text(
                          h['description'].toString(),
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                        ),
                    ],
                  ),
                  trailing: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      IconButton(
                        icon: const Icon(Icons.edit),
                        onPressed: () =>
                            _openHikeDialog(context, ref, initial: h),
                      ),
                      IconButton(
                        icon: const Icon(Icons.delete),
                        onPressed: () async {
                          await ApiService().deleteHike(h['id'] as int);
                          if (context.mounted) {
                            ref.invalidate(hikesProvider);
                          }
                        },
                      ),
                    ],
                  ),
                ),
              );
            },
          ),
        ),
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => Center(child: Text('Error: $e')),
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _openHikeDialog(context, ref),
        child: const Icon(Icons.add),
      ),
    );
  }

  Future<void> _openHikeDialog(
    BuildContext context,
    WidgetRef ref, {
    Map<String, dynamic>? initial,
  }) async {
    final nameCtrl = TextEditingController(text: initial?['name']?.toString());
    final locationCtrl = TextEditingController(
      text: initial?['location']?.toString(),
    );
    final descCtrl = TextEditingController(
      text: initial?['description']?.toString(),
    );
    final lengthCtrl = TextEditingController(
      text: initial?['lengthKm']?.toString(),
    );
    final elevationCtrl = TextEditingController(
      text: initial?['elevationGainM']?.toString(),
    );
    final durationCtrl = TextEditingController(
      text: initial?['averageDurationHr']?.toString(),
    );
    final terrainCtrl = TextEditingController(
      text: initial?['terrainType']?.toString(),
    );
    final weatherCtrl = TextEditingController(
      text: initial?['weatherForecast']?.toString(),
    );

    DateTime? selectedDate;
    if (initial?['date'] != null) {
      try {
        selectedDate = DateTime.parse(initial!['date'].toString());
      } catch (e) {
        // Ignore parse error
      }
    }

    String? selectedDifficulty = initial?['difficulty']?.toString();
    String? selectedParking = initial?['parkingAvailable']?.toString();

    final formKey = GlobalKey<FormState>();
    final api = ApiService();
    final auth = await ref.read(authStateProvider.future);

    await showDialog(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setState) => AlertDialog(
          title: Text(initial == null ? 'Create Hike' : 'Edit Hike'),
          content: SizedBox(
            width: double.maxFinite,
            child: Form(
              key: formKey,
              child: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    TextFormField(
                      controller: nameCtrl,
                      decoration: const InputDecoration(
                        labelText: 'Name *',
                        hintText: 'Hike name',
                      ),
                      validator: (v) =>
                          (v == null || v.trim().isEmpty) ? 'Required' : null,
                    ),
                    const SizedBox(height: 16),
                    TextFormField(
                      controller: locationCtrl,
                      decoration: const InputDecoration(
                        labelText: 'Location *',
                        hintText: 'Hike location',
                      ),
                      validator: (v) =>
                          (v == null || v.trim().isEmpty) ? 'Required' : null,
                    ),
                    const SizedBox(height: 16),
                    InkWell(
                      onTap: () async {
                        final date = await showDatePicker(
                          context: context,
                          initialDate: selectedDate ?? DateTime.now(),
                          firstDate: DateTime(2020),
                          lastDate: DateTime(2100),
                        );
                        if (date != null) {
                          setState(() {
                            selectedDate = date;
                          });
                        }
                      },
                      child: InputDecorator(
                        decoration: const InputDecoration(
                          labelText: 'Date *',
                          suffixIcon: Icon(Icons.calendar_today),
                        ),
                        child: Text(
                          selectedDate != null
                              ? DateFormat('yyyy-MM-dd').format(selectedDate!)
                              : 'Select date',
                          style: TextStyle(
                            color: selectedDate != null
                                ? null
                                : Theme.of(context).hintColor,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 16),
                    DropdownButtonFormField<String>(
                      value: selectedDifficulty,
                      decoration: const InputDecoration(
                        labelText: 'Difficulty *',
                        hintText: 'Select difficulty',
                      ),
                      items: const [
                        DropdownMenuItem(value: 'Easy', child: Text('Easy')),
                        DropdownMenuItem(
                          value: 'Moderate',
                          child: Text('Moderate'),
                        ),
                        DropdownMenuItem(value: 'Hard', child: Text('Hard')),
                        DropdownMenuItem(
                          value: 'Very Hard',
                          child: Text('Very Hard'),
                        ),
                      ],
                      onChanged: (value) {
                        setState(() {
                          selectedDifficulty = value;
                        });
                      },
                      validator: (v) =>
                          (v == null || v.isEmpty) ? 'Required' : null,
                    ),
                    const SizedBox(height: 16),
                    TextFormField(
                      controller: lengthCtrl,
                      decoration: const InputDecoration(
                        labelText: 'Length (km) *',
                        hintText: 'e.g., 5.5',
                      ),
                      keyboardType: TextInputType.number,
                      validator: (v) {
                        if (v == null || v.trim().isEmpty) {
                          return 'Required';
                        }
                        final parsed = double.tryParse(v);
                        if (parsed == null || parsed < 0) {
                          return 'Invalid number';
                        }
                        return null;
                      },
                    ),
                    const SizedBox(height: 16),
                    DropdownButtonFormField<String>(
                      value: selectedParking,
                      decoration: const InputDecoration(
                        labelText: 'Parking Available *',
                        hintText: 'Select parking option',
                      ),
                      items: const [
                        DropdownMenuItem(value: 'Yes', child: Text('Yes')),
                        DropdownMenuItem(value: 'No', child: Text('No')),
                        DropdownMenuItem(
                          value: 'Limited',
                          child: Text('Limited'),
                        ),
                      ],
                      onChanged: (value) {
                        setState(() {
                          selectedParking = value;
                        });
                      },
                      validator: (v) =>
                          (v == null || v.isEmpty) ? 'Required' : null,
                    ),
                    const SizedBox(height: 16),
                    TextFormField(
                      controller: elevationCtrl,
                      decoration: const InputDecoration(
                        labelText: 'Elevation Gain (m)',
                        hintText: 'e.g., 500',
                      ),
                      keyboardType: TextInputType.number,
                      validator: (v) {
                        if (v != null && v.trim().isNotEmpty) {
                          final parsed = double.tryParse(v);
                          if (parsed == null || parsed < 0) {
                            return 'Invalid number';
                          }
                        }
                        return null;
                      },
                    ),
                    const SizedBox(height: 16),
                    TextFormField(
                      controller: durationCtrl,
                      decoration: const InputDecoration(
                        labelText: 'Average Duration (hrs)',
                        hintText: 'e.g., 3.5',
                      ),
                      keyboardType: TextInputType.number,
                      validator: (v) {
                        if (v != null && v.trim().isNotEmpty) {
                          final parsed = double.tryParse(v);
                          if (parsed == null || parsed < 0) {
                            return 'Invalid number';
                          }
                        }
                        return null;
                      },
                    ),
                    const SizedBox(height: 16),
                    TextFormField(
                      controller: terrainCtrl,
                      decoration: const InputDecoration(
                        labelText: 'Terrain Type',
                        hintText: 'e.g., Mountain, Forest, Desert',
                      ),
                    ),
                    const SizedBox(height: 16),
                    TextFormField(
                      controller: weatherCtrl,
                      decoration: const InputDecoration(
                        labelText: 'Weather Forecast',
                        hintText: 'Expected weather conditions',
                      ),
                    ),
                    const SizedBox(height: 16),
                    TextFormField(
                      controller: descCtrl,
                      decoration: const InputDecoration(
                        labelText: 'Description',
                        hintText: 'Additional details about the hike',
                      ),
                      maxLines: 3,
                    ),
                  ],
                ),
              ),
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: const Text('Cancel'),
            ),
            FilledButton(
              onPressed: () async {
                if (!formKey.currentState!.validate()) return;
                if (selectedDate == null) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Please select a date')),
                  );
                  return;
                }
                if (selectedDifficulty == null || selectedDifficulty!.isEmpty) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Please select a difficulty')),
                  );
                  return;
                }
                if (selectedParking == null || selectedParking!.isEmpty) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text('Please select parking availability'),
                    ),
                  );
                  return;
                }

                final payload = <String, dynamic>{
                  'name': nameCtrl.text.trim(),
                  'location': locationCtrl.text.trim(),
                  'date': DateFormat('yyyy-MM-dd').format(selectedDate!),
                  'difficulty': selectedDifficulty!,
                  'lengthKm': double.parse(lengthCtrl.text.trim()),
                  'parkingAvailable': selectedParking!,
                  if (auth != null) 'userId': auth.id,
                };
                if (elevationCtrl.text.trim().isNotEmpty) {
                  payload['elevationGainM'] = double.parse(
                    elevationCtrl.text.trim(),
                  );
                }
                if (durationCtrl.text.trim().isNotEmpty) {
                  payload['averageDurationHr'] = double.parse(
                    durationCtrl.text.trim(),
                  );
                }
                if (terrainCtrl.text.trim().isNotEmpty) {
                  payload['terrainType'] = terrainCtrl.text.trim();
                }
                if (weatherCtrl.text.trim().isNotEmpty) {
                  payload['weatherForecast'] = weatherCtrl.text.trim();
                }
                if (descCtrl.text.trim().isNotEmpty) {
                  payload['description'] = descCtrl.text.trim();
                }

                try {
                  if (initial == null) {
                    await api.createHike(payload);
                  } else {
                    await api.updateHike(initial['id'] as int, payload);
                  }
                  if (context.mounted) {
                    Navigator.of(context).pop();
                    ref.invalidate(hikesProvider);
                  }
                } catch (e) {
                  if (context.mounted) {
                    ScaffoldMessenger.of(
                      context,
                    ).showSnackBar(SnackBar(content: Text('Error: $e')));
                  }
                }
              },
              child: Text(initial == null ? 'Create' : 'Save'),
            ),
          ],
        ),
      ),
    );
  }
}
