import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import '../../services/api_service.dart';

final observationsProvider =
    FutureProvider.autoDispose<List<Map<String, dynamic>>>((ref) async {
      final api = ApiService();
      final list = await api.listObservations();
      return list.cast<Map<String, dynamic>>();
    });

final hikesProvider = FutureProvider.autoDispose<List<Map<String, dynamic>>>((
  ref,
) async {
  final api = ApiService();
  final list = await api.listHikes();
  return list.cast<Map<String, dynamic>>();
});

class ObservationScreen extends ConsumerWidget {
  const ObservationScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final observations = ref.watch(observationsProvider);
    return Scaffold(
      appBar: AppBar(
        title: const Text('Observations'),
        actions: [
          IconButton(
            tooltip: 'Refresh',
            icon: const Icon(Icons.refresh),
            onPressed: () => ref.invalidate(observationsProvider),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _openObservationDialog(context, ref),
        label: const Text('Add Observation'),
        icon: const Icon(Icons.add_comment_outlined),
      ),
      body: SafeArea(
        child: observations.when(
          data: (items) {
            if (items.isEmpty) {
              return const Center(child: Text('No observations yet.'));
            }
            return RefreshIndicator(
              onRefresh: () async => ref.invalidate(observationsProvider),
              child: ListView.builder(
                itemCount: items.length,
                itemBuilder: (context, index) {
                  final o = items[index];
                  final dt = o['timeObserved'] != null
                      ? DateTime.tryParse(o['timeObserved'].toString())
                      : null;
                  return Card(
                    margin: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 6,
                    ),
                    child: ListTile(
                      leading: const CircleAvatar(
                        child: Icon(Icons.visibility_outlined),
                      ),
                      title: Text(
                        o['observationText']?.toString() ?? 'No text',
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                      subtitle: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          if (dt != null)
                            Text(DateFormat('yyyy-MM-dd HH:mm').format(dt)),
                          if ((o['comments']?.toString() ?? '').isNotEmpty)
                            Text(
                              o['comments'].toString(),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                          if (o['hikeId'] != null) Text('Hike #${o['hikeId']}'),
                        ],
                      ),
                      trailing: Wrap(
                        spacing: 2,
                        children: [
                          IconButton(
                            tooltip: 'Edit',
                            icon: const Icon(Icons.edit_outlined),
                            onPressed: () => _openObservationDialog(
                              context,
                              ref,
                              initial: o,
                            ),
                          ),
                          IconButton(
                            tooltip: 'Delete',
                            icon: const Icon(Icons.delete_outline),
                            onPressed: () async {
                              final ok =
                                  await showDialog<bool>(
                                    context: context,
                                    builder: (context) => AlertDialog(
                                      title: const Text('Delete observation'),
                                      content: const Text(
                                        'Are you sure? This cannot be undone.',
                                      ),
                                      actions: [
                                        TextButton(
                                          onPressed: () =>
                                              Navigator.of(context).pop(false),
                                          child: const Text('Cancel'),
                                        ),
                                        FilledButton.tonal(
                                          onPressed: () =>
                                              Navigator.of(context).pop(true),
                                          child: const Text('Delete'),
                                        ),
                                      ],
                                    ),
                                  ) ??
                                  false;
                              if (!ok) return;
                              await ApiService().deleteObservation(
                                o['id'] as int,
                              );
                              if (context.mounted)
                                ref.invalidate(observationsProvider);
                            },
                          ),
                        ],
                      ),
                    ),
                  );
                },
              ),
            );
          },
          loading: () => const Center(child: CircularProgressIndicator()),
          error: (e, _) => Center(child: Text('Failed to load: $e')),
        ),
      ),
    );
  }

  Future<void> _openObservationDialog(
    BuildContext context,
    WidgetRef ref, {
    Map<String, dynamic>? initial,
  }) async {
    final api = ApiService();
    final textCtrl = TextEditingController(
      text: initial?['observationText']?.toString(),
    );
    final commentsCtrl = TextEditingController(
      text: initial?['comments']?.toString(),
    );
    DateTime? observed = initial?['timeObserved'] != null
        ? DateTime.tryParse(initial!['timeObserved'].toString())
        : DateTime.now();
    int? selectedHikeId = (initial?['hikeId'] as int?);
    final formKey = GlobalKey<FormState>();

    await showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(initial == null ? 'Add Observation' : 'Edit Observation'),
        content: SizedBox(
          width: 420,
          child: Form(
            key: formKey,
            child: SingleChildScrollView(
              child: Consumer(
                builder: (context, ref, _) {
                  final hikes = ref.watch(hikesProvider);
                  return Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      hikes.when(
                        data: (data) {
                          final items = data;
                          selectedHikeId ??= (items.isNotEmpty)
                              ? (items.first['id'] as int)
                              : null;
                          return DropdownButtonFormField<int>(
                            value: selectedHikeId,
                            decoration: const InputDecoration(
                              labelText: 'Hike *',
                            ),
                            items: items
                                .map(
                                  (h) => DropdownMenuItem<int>(
                                    value: h['id'] as int,
                                    child: Text(
                                      h['name']?.toString() ??
                                          'Hike ${h['id']}',
                                    ),
                                  ),
                                )
                                .toList(),
                            onChanged: (v) => selectedHikeId = v,
                            validator: (v) => v == null ? 'Required' : null,
                          );
                        },
                        loading: () => const LinearProgressIndicator(),
                        error: (e, _) => Text('Failed to load hikes: $e'),
                      ),
                      const SizedBox(height: 12),
                      TextFormField(
                        controller: textCtrl,
                        decoration: const InputDecoration(
                          labelText: 'Observation *',
                        ),
                        maxLines: 3,
                        validator: (v) =>
                            (v == null || v.trim().isEmpty) ? 'Required' : null,
                      ),
                      const SizedBox(height: 12),
                      InkWell(
                        onTap: () async {
                          final date = await showDatePicker(
                            context: context,
                            initialDate: observed ?? DateTime.now(),
                            firstDate: DateTime(2020),
                            lastDate: DateTime(2100),
                          );
                          if (date == null) return;
                          final time = await showTimePicker(
                            context: context,
                            initialTime: TimeOfDay.fromDateTime(
                              observed ?? DateTime.now(),
                            ),
                          );
                          if (time != null) {
                            observed = DateTime(
                              date.year,
                              date.month,
                              date.day,
                              time.hour,
                              time.minute,
                            );
                          }
                        },
                        child: InputDecorator(
                          decoration: const InputDecoration(
                            labelText: 'Observed at *',
                            suffixIcon: Icon(Icons.schedule),
                          ),
                          child: Text(
                            observed != null
                                ? DateFormat(
                                    'yyyy-MM-dd HH:mm',
                                  ).format(observed!)
                                : 'Select date & time',
                            style: TextStyle(
                              color: observed != null
                                  ? null
                                  : Theme.of(context).hintColor,
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(height: 12),
                      TextFormField(
                        controller: commentsCtrl,
                        decoration: const InputDecoration(
                          labelText: 'Comments',
                        ),
                        maxLines: 2,
                      ),
                    ],
                  );
                },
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
              final payload = <String, dynamic>{
                'hikeId': selectedHikeId,
                'observationText': textCtrl.text.trim(),
                'timeObserved': DateFormat(
                  'yyyy-MM-ddTHH:mm:ss',
                ).format(observed!),
              };
              if (commentsCtrl.text.trim().isNotEmpty)
                payload['comments'] = commentsCtrl.text.trim();
              try {
                if (initial == null) {
                  await api.createObservation(payload);
                } else {
                  await api.updateObservation(initial['id'] as int, payload);
                }
                if (context.mounted) {
                  Navigator.of(context).pop();
                  ref.invalidate(observationsProvider);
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
    );
  }
}
