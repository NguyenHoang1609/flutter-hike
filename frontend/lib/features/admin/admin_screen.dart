import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import '../../services/api_service.dart';

final adminAllHikesProvider =
    FutureProvider.autoDispose<List<Map<String, dynamic>>>((ref) async {
      final api = ApiService();
      final list = await api.listHikes();
      return list.cast<Map<String, dynamic>>();
    });

final adminUsersProvider =
    FutureProvider.autoDispose<List<Map<String, dynamic>>>((ref) async {
      final api = ApiService();
      final list = await api.listUsers();
      return list.cast<Map<String, dynamic>>();
    });

final adminObservationsProvider =
    FutureProvider.autoDispose<List<Map<String, dynamic>>>((ref) async {
      final api = ApiService();
      final list = await api.listObservations();
      return list.cast<Map<String, dynamic>>();
    });

class AdminScreen extends ConsumerWidget {
  const AdminScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final colorScheme = Theme.of(context).colorScheme;
    return DefaultTabController(
      length: 3,
      child: Scaffold(
        appBar: AppBar(
          titleSpacing: 8,
          title: Row(
            children: [
              CircleAvatar(
                radius: 14,
                backgroundColor: colorScheme.primaryContainer,
                child: Icon(
                  Icons.shield_outlined,
                  color: colorScheme.onPrimaryContainer,
                  size: 18,
                ),
              ),
              const SizedBox(width: 12),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: const [
                  Text('Admin Console'),
                  Text(
                    'Professional tools for managing Hike',
                    style: TextStyle(fontSize: 12, fontWeight: FontWeight.w400),
                  ),
                ],
              ),
            ],
          ),
          bottom: const TabBar(
            tabs: [
              Tab(icon: Icon(Icons.terrain_outlined), text: 'Hikes'),
              Tab(icon: Icon(Icons.people_alt_outlined), text: 'Users'),
              Tab(icon: Icon(Icons.visibility_outlined), text: 'Observations'),
            ],
          ),
        ),
        body: const SafeArea(
          child: TabBarView(
            children: [
              _ManageHikesAdmin(),
              _ManageUsersAdmin(),
              _ManageObservationsAdmin(),
            ],
          ),
        ),
      ),
    );
  }
}

class _ManageHikesAdmin extends ConsumerStatefulWidget {
  const _ManageHikesAdmin();

  @override
  ConsumerState<_ManageHikesAdmin> createState() => _ManageHikesAdminState();
}

class _ManageHikesAdminState extends ConsumerState<_ManageHikesAdmin> {
  String _query = '';

  @override
  Widget build(BuildContext context) {
    final hikes = ref.watch(adminAllHikesProvider);
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
          child: TextField(
            decoration: InputDecoration(
              hintText: 'Search hikes by name, location, difficulty…',
              prefixIcon: const Icon(Icons.search),
              filled: true,
              isDense: true,
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
            onChanged: (v) => setState(() => _query = v.trim().toLowerCase()),
          ),
        ),
        Expanded(
          child: hikes.when(
            data: (data) {
              final filtered = data.where((h) {
                if (_query.isEmpty) return true;
                final q = _query;
                return (h['name']?.toString().toLowerCase() ?? '').contains(
                      q,
                    ) ||
                    (h['location']?.toString().toLowerCase() ?? '').contains(
                      q,
                    ) ||
                    (h['description']?.toString().toLowerCase() ?? '').contains(
                      q,
                    ) ||
                    (h['difficulty']?.toString().toLowerCase() ?? '').contains(
                      q,
                    );
              }).toList();
              if (filtered.isEmpty) {
                return const _EmptyState(
                  icon: Icons.terrain_outlined,
                  title: 'No hikes found',
                  subtitle: 'Try adjusting your search or create a new hike.',
                );
              }
              return RefreshIndicator(
                onRefresh: () async => ref.invalidate(adminAllHikesProvider),
                child: ListView.builder(
                  itemCount: filtered.length,
                  itemBuilder: (context, index) {
                    final h = filtered[index];
                    final dateStr = h['date'] != null
                        ? DateFormat(
                            'yyyy-MM-dd',
                          ).format(DateTime.parse(h['date'].toString()))
                        : 'No date';
                    final difficulty = h['difficulty']?.toString();
                    return Card(
                      margin: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 6,
                      ),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Padding(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 4,
                        ),
                        child: ListTile(
                          leading: CircleAvatar(
                            child: const Icon(Icons.terrain_outlined),
                          ),
                          title: Text(
                            h['name']?.toString() ?? 'Untitled Hike',
                            style: const TextStyle(fontWeight: FontWeight.w600),
                          ),
                          subtitle: Padding(
                            padding: const EdgeInsets.only(top: 4),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                if (h['location'] != null)
                                  Row(
                                    children: [
                                      const Icon(
                                        Icons.place_outlined,
                                        size: 16,
                                      ),
                                      const SizedBox(width: 4),
                                      Flexible(
                                        child: Text(h['location'].toString()),
                                      ),
                                    ],
                                  ),
                                Row(
                                  children: [
                                    const Icon(Icons.event_outlined, size: 16),
                                    const SizedBox(width: 4),
                                    Text(dateStr),
                                    const SizedBox(width: 8),
                                    if (difficulty != null &&
                                        difficulty.isNotEmpty)
                                      Chip(
                                        label: Text(difficulty),
                                        padding: EdgeInsets.zero,
                                        visualDensity: VisualDensity.compact,
                                        materialTapTargetSize:
                                            MaterialTapTargetSize.shrinkWrap,
                                      ),
                                  ],
                                ),
                                if (h['description'] != null &&
                                    h['description'].toString().isNotEmpty)
                                  Padding(
                                    padding: const EdgeInsets.only(top: 4),
                                    child: Text(
                                      h['description'].toString(),
                                      maxLines: 2,
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                  ),
                              ],
                            ),
                          ),
                          trailing: Wrap(
                            spacing: 2,
                            children: [
                              IconButton(
                                tooltip: 'Edit hike',
                                icon: const Icon(Icons.edit_outlined),
                                onPressed: () =>
                                    _openHikeDialog(context, ref, initial: h),
                              ),
                              IconButton(
                                tooltip: 'Delete hike',
                                icon: const Icon(Icons.delete_outline),
                                onPressed: () async {
                                  final ok =
                                      await showDialog<bool>(
                                        context: context,
                                        builder: (context) => AlertDialog(
                                          title: const Text('Delete hike'),
                                          content: Text(
                                            'Delete "${h['name'] ?? 'this hike'}"? This cannot be undone.',
                                          ),
                                          actions: [
                                            TextButton(
                                              onPressed: () => Navigator.of(
                                                context,
                                              ).pop(false),
                                              child: const Text('Cancel'),
                                            ),
                                            FilledButton.tonal(
                                              onPressed: () => Navigator.of(
                                                context,
                                              ).pop(true),
                                              child: const Text('Delete'),
                                            ),
                                          ],
                                        ),
                                      ) ??
                                      false;
                                  if (!ok) return;
                                  await ApiService().deleteHike(h['id'] as int);
                                  if (context.mounted) {
                                    ref.invalidate(adminAllHikesProvider);
                                  }
                                },
                              ),
                            ],
                          ),
                        ),
                      ),
                    );
                  },
                ),
              );
            },
            loading: () => const _LoadingState(),
            error: (e, _) => _ErrorState(message: 'Failed to load hikes. $e'),
          ),
        ),
      ],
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
    String? selectedDifficulty = initial?['difficulty']?.toString();

    DateTime? selectedDate;
    if (initial?['date'] != null) {
      try {
        selectedDate = DateTime.parse(initial!['date'].toString());
      } catch (_) {}
    }

    final formKey = GlobalKey<FormState>();
    final api = ApiService();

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
                      decoration: const InputDecoration(labelText: 'Name *'),
                      validator: (v) =>
                          (v == null || v.trim().isEmpty) ? 'Required' : null,
                    ),
                    const SizedBox(height: 16),
                    TextFormField(
                      controller: locationCtrl,
                      decoration: const InputDecoration(
                        labelText: 'Location *',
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
                          setState(() => selectedDate = date);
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
                        labelText: 'Difficulty',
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
                      onChanged: (v) => setState(() => selectedDifficulty = v),
                    ),
                    const SizedBox(height: 16),
                    TextFormField(
                      controller: descCtrl,
                      decoration: const InputDecoration(
                        labelText: 'Description',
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

                final payload = <String, dynamic>{
                  'name': nameCtrl.text.trim(),
                  'location': locationCtrl.text.trim(),
                  'date': DateFormat('yyyy-MM-dd').format(selectedDate!),
                };
                if ((selectedDifficulty ?? '').isNotEmpty) {
                  payload['difficulty'] = selectedDifficulty;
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
                    ref.invalidate(adminAllHikesProvider);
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

class _ManageUsersAdmin extends ConsumerStatefulWidget {
  const _ManageUsersAdmin();

  @override
  ConsumerState<_ManageUsersAdmin> createState() => _ManageUsersAdminState();
}

class _ManageUsersAdminState extends ConsumerState<_ManageUsersAdmin> {
  @override
  Widget build(BuildContext context) {
    final users = ref.watch(adminUsersProvider);
    return users.when(
      data: (data) {
        if (data.isEmpty) return const Center(child: Text('No users'));
        return RefreshIndicator(
          onRefresh: () async => ref.invalidate(adminUsersProvider),
          child: ListView.builder(
            itemCount: data.length,
            itemBuilder: (context, index) {
              final u = data[index];
              final role = (u['role']?.toString() ?? 'user');
              return Card(
                margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                child: ListTile(
                  leading: const CircleAvatar(
                    child: Icon(Icons.person_outline),
                  ),
                  title: Text(u['username']?.toString() ?? 'Unknown'),
                  subtitle: Row(
                    children: [
                      Text('ID: ${u['id']}'),
                      const SizedBox(width: 8),
                      Chip(
                        label: Text(role),
                        padding: EdgeInsets.zero,
                        visualDensity: VisualDensity.compact,
                        materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
                      ),
                    ],
                  ),
                  trailing: Wrap(
                    spacing: 2,
                    children: [
                      IconButton(
                        tooltip: 'Edit user',
                        icon: const Icon(Icons.edit_outlined),
                        onPressed: () =>
                            _openUserDialog(context, ref, initial: u),
                      ),
                      IconButton(
                        tooltip: 'Delete user',
                        icon: const Icon(Icons.delete_outline),
                        onPressed: () async {
                          final ok =
                              await showDialog<bool>(
                                context: context,
                                builder: (context) => AlertDialog(
                                  title: const Text('Delete user'),
                                  content: Text(
                                    'Delete user "${u['username']}"? This cannot be undone.',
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
                          await ApiService().deleteUser(u['id'] as int);
                          if (context.mounted) {
                            ref.invalidate(adminUsersProvider);
                          }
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
      loading: () => const _LoadingState(),
      error: (e, _) => _ErrorState(message: 'Failed to load users. $e'),
    );
  }

  Future<void> _openUserDialog(
    BuildContext context,
    WidgetRef ref, {
    Map<String, dynamic>? initial,
  }) async {
    final usernameCtrl = TextEditingController(
      text: initial?['username']?.toString(),
    );
    final roleCtrl = TextEditingController(
      text: initial?['role']?.toString() ?? 'user',
    );
    final formKey = GlobalKey<FormState>();
    final api = ApiService();

    await showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(initial == null ? 'Create User' : 'Edit User'),
        content: SizedBox(
          width: double.maxFinite,
          child: Form(
            key: formKey,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextFormField(
                  controller: usernameCtrl,
                  decoration: const InputDecoration(labelText: 'Username *'),
                  validator: (v) =>
                      (v == null || v.trim().isEmpty) ? 'Required' : null,
                ),
                const SizedBox(height: 16),
                TextFormField(
                  controller: roleCtrl,
                  decoration: const InputDecoration(labelText: 'Role'),
                ),
              ],
            ),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Cancel'),
          ),
          FilledButton.tonal(
            onPressed: () async {
              if (!formKey.currentState!.validate()) return;
              final payload = <String, dynamic>{
                'username': usernameCtrl.text.trim(),
                'role': (roleCtrl.text.trim().isEmpty)
                    ? 'user'
                    : roleCtrl.text.trim(),
              };
              try {
                if (initial == null) {
                  // For create, require a placeholder password in demo
                  payload['password'] = 'password';
                  await api.createUser(payload);
                } else {
                  await api.updateUser(initial['id'] as int, payload);
                }
                if (context.mounted) {
                  Navigator.of(context).pop();
                  ref.invalidate(adminUsersProvider);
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

class _ManageObservationsAdmin extends ConsumerStatefulWidget {
  const _ManageObservationsAdmin();

  @override
  ConsumerState<_ManageObservationsAdmin> createState() =>
      _ManageObservationsAdminState();
}

class _ManageObservationsAdminState
    extends ConsumerState<_ManageObservationsAdmin> {
  String _query = '';

  @override
  Widget build(BuildContext context) {
    final observations = ref.watch(adminObservationsProvider);
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
          child: Row(
            children: [
              Expanded(
                child: TextField(
                  decoration: InputDecoration(
                    hintText: 'Search observations…',
                    prefixIcon: const Icon(Icons.search),
                    filled: true,
                    isDense: true,
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  onChanged: (v) =>
                      setState(() => _query = v.trim().toLowerCase()),
                ),
              ),
              const SizedBox(width: 8),
              FilledButton.icon(
                onPressed: () => _openObservationDialog(context, ref),
                icon: const Icon(Icons.add_comment_outlined),
                label: const Text('Add'),
              ),
            ],
          ),
        ),
        Expanded(
          child: observations.when(
            data: (data) {
              final filtered = data.where((o) {
                if (_query.isEmpty) return true;
                final q = _query;
                return (o['observationText']?.toString().toLowerCase() ?? '')
                        .contains(q) ||
                    (o['comments']?.toString().toLowerCase() ?? '').contains(
                      q,
                    ) ||
                    (o['hikeId']?.toString() ?? '').contains(q);
              }).toList();
              if (filtered.isEmpty) {
                return const _EmptyState(
                  icon: Icons.visibility_outlined,
                  title: 'No observations found',
                  subtitle:
                      'Try adjusting your search or create a new observation.',
                );
              }
              return RefreshIndicator(
                onRefresh: () async =>
                    ref.invalidate(adminObservationsProvider),
                child: ListView.builder(
                  itemCount: filtered.length,
                  itemBuilder: (context, index) {
                    final o = filtered[index];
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
                        ),
                        subtitle: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            if ((o['comments']?.toString() ?? '').isNotEmpty)
                              Text(o['comments'].toString()),
                            if (o['hikeId'] != null)
                              Text('Hike #${o['hikeId']}'),
                          ],
                        ),
                        trailing: Wrap(
                          spacing: 2,
                          children: [
                            IconButton(
                              tooltip: 'Edit observation',
                              icon: const Icon(Icons.edit_outlined),
                              onPressed: () => _openObservationDialog(
                                context,
                                ref,
                                initial: o,
                              ),
                            ),
                            IconButton(
                              tooltip: 'Delete observation',
                              icon: const Icon(Icons.delete_outline),
                              onPressed: () async {
                                final ok =
                                    await showDialog<bool>(
                                      context: context,
                                      builder: (context) => AlertDialog(
                                        title: const Text('Delete observation'),
                                        content: const Text(
                                          'Delete this observation? This cannot be undone.',
                                        ),
                                        actions: [
                                          TextButton(
                                            onPressed: () => Navigator.of(
                                              context,
                                            ).pop(false),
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
                                  ref.invalidate(adminObservationsProvider);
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
            loading: () => const _LoadingState(),
            error: (e, _) =>
                _ErrorState(message: 'Failed to load observations. $e'),
          ),
        ),
      ],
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
        title: Text(
          initial == null ? 'Create Observation' : 'Edit Observation',
        ),
        content: SizedBox(
          width: 480,
          child: Form(
            key: formKey,
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Consumer(
                    builder: (context, ref, _) {
                      final hikes = ref.watch(adminAllHikesProvider);
                      return hikes.when(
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
                      );
                    },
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
                            ? DateFormat('yyyy-MM-dd HH:mm').format(observed!)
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
                    decoration: const InputDecoration(labelText: 'Comments'),
                    maxLines: 2,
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
                  ref.invalidate(adminObservationsProvider);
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

// Polite, professional helper states
class _EmptyState extends StatelessWidget {
  const _EmptyState({required this.icon, required this.title, this.subtitle});
  final IconData icon;
  final String title;
  final String? subtitle;

  @override
  Widget build(BuildContext context) {
    final color = Theme.of(context).colorScheme;
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 40, color: color.outline),
          const SizedBox(height: 12),
          Text(title, style: const TextStyle(fontWeight: FontWeight.w600)),
          if (subtitle != null) ...[
            const SizedBox(height: 4),
            Text(
              subtitle!,
              style: TextStyle(color: color.onSurfaceVariant),
              textAlign: TextAlign.center,
            ),
          ],
        ],
      ),
    );
  }
}

class _ErrorState extends StatelessWidget {
  const _ErrorState({required this.message});
  final String message;

  @override
  Widget build(BuildContext context) {
    final color = Theme.of(context).colorScheme;
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.error_outline, size: 40, color: color.error),
          const SizedBox(height: 12),
          Text(
            'Something went wrong',
            style: TextStyle(color: color.error, fontWeight: FontWeight.w600),
          ),
          const SizedBox(height: 6),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Text(
              message,
              style: TextStyle(color: color.onSurfaceVariant),
              textAlign: TextAlign.center,
            ),
          ),
        ],
      ),
    );
  }
}

class _LoadingState extends StatelessWidget {
  const _LoadingState();

  @override
  Widget build(BuildContext context) {
    return const Center(child: CircularProgressIndicator());
  }
}
