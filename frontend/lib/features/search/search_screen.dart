import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import '../hike/hike_home_screen.dart';

class SearchScreen extends ConsumerStatefulWidget {
  const SearchScreen({super.key});

  @override
  ConsumerState<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends ConsumerState<SearchScreen> {
  String _query = '';

  @override
  Widget build(BuildContext context) {
    final hikes = ref.watch(hikesProvider);
    return Scaffold(
      appBar: AppBar(title: const Text('Search Hikes')),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(12),
            child: TextField(
              decoration: const InputDecoration(
                labelText: 'Search by name, location, or description',
                prefixIcon: Icon(Icons.search),
              ),
              onChanged: (v) => setState(() => _query = v.trim().toLowerCase()),
            ),
          ),
          Expanded(
            child: hikes.when(
              data: (data) {
                final filtered = data.where((h) {
                  if (_query.isEmpty) return true;
                  final query = _query.toLowerCase();
                  final name = (h['name']?.toString().toLowerCase() ?? '');
                  final location =
                      (h['location']?.toString().toLowerCase() ?? '');
                  final description =
                      (h['description']?.toString().toLowerCase() ?? '');
                  final difficulty =
                      (h['difficulty']?.toString().toLowerCase() ?? '');
                  final terrainType =
                      (h['terrainType']?.toString().toLowerCase() ?? '');
                  return name.contains(query) ||
                      location.contains(query) ||
                      description.contains(query) ||
                      difficulty.contains(query) ||
                      terrainType.contains(query);
                }).toList();
                if (filtered.isEmpty) {
                  return const Center(child: Text('No results'));
                }
                return ListView.builder(
                  itemCount: filtered.length,
                  itemBuilder: (context, index) {
                    final h = filtered[index];
                    final dateStr = h['date'] != null
                        ? DateFormat(
                            'yyyy-MM-dd',
                          ).format(DateTime.parse(h['date'].toString()))
                        : 'No date';
                    return Card(
                      margin: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 4,
                      ),
                      child: ListTile(
                        title: Text(h['name']?.toString() ?? 'Untitled Hike'),
                        subtitle: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            if (h['location'] != null)
                              Text('📍 ${h['location']}'),
                            Text('📅 $dateStr'),
                            if (h['lengthKm'] != null)
                              Text('📏 ${h['lengthKm']} km'),
                            if (h['difficulty'] != null)
                              Text('⚡ ${h['difficulty']}'),
                            if (h['description'] != null &&
                                h['description'].toString().isNotEmpty)
                              Text(
                                h['description'].toString(),
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis,
                              ),
                          ],
                        ),
                      ),
                    );
                  },
                );
              },
              loading: () => const Center(child: CircularProgressIndicator()),
              error: (e, _) => Center(child: Text('Error: $e')),
            ),
          ),
        ],
      ),
    );
  }
}
