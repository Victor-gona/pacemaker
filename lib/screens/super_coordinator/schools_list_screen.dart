import 'package:flutter/material.dart';

import '../../data/services.dart';
import '../../models/school.dart';
import 'add_school_screen.dart';

class SchoolsListScreen extends StatefulWidget {
  const SchoolsListScreen({super.key});

  @override
  State<SchoolsListScreen> createState() =>
      _SchoolsListScreenState();
}

class _SchoolsListScreenState extends State<SchoolsListScreen> {
  final TextEditingController _searchController =
  TextEditingController();

  late Future<List<School>> _schoolsFuture;

  @override
  void initState() {
    super.initState();
    _loadSchools();
  }

  void _loadSchools() {
    _schoolsFuture = schoolRepository.getSchools();
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _refreshSchools() {
    setState(() {
      _loadSchools();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Registered Schools'),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () async {
          await Navigator.push(
            context,
            MaterialPageRoute(
              builder: (_) => const AddSchoolScreen(),
            ),
          );

          _refreshSchools();
        },
        icon: const Icon(Icons.add),
        label: const Text('Add School'),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            TextField(
              controller: _searchController,
              decoration: const InputDecoration(
                hintText: 'Search schools...',
                prefixIcon: Icon(Icons.search),
                border: OutlineInputBorder(),
              ),
              onChanged: (_) => setState(() {}),
            ),

            const SizedBox(height: 16),

            Expanded(
              child: FutureBuilder<List<School>>(
                future: _schoolsFuture,
                builder: (context, snapshot) {
                  if (snapshot.connectionState ==
                      ConnectionState.waiting) {
                    return const Center(
                      child: CircularProgressIndicator(),
                    );
                  }

                  if (snapshot.hasError) {
                    return Center(
                      child: Text(
                        'Error loading schools: ${snapshot.error}',
                      ),
                    );
                  }

                  final schools = snapshot.data ?? [];

                  final filteredSchools = schools.where((school) {
                    return school.name.toLowerCase().contains(
                      _searchController.text.toLowerCase(),
                    );
                  }).toList();

                  if (schools.isEmpty) {
                    return const Center(
                      child: Text('No schools registered yet.'),
                    );
                  }

                  if (filteredSchools.isEmpty) {
                    return const Center(
                      child: Text('No matching schools found.'),
                    );
                  }

                  return Column(
                    children: [
                      Align(
                        alignment: Alignment.centerLeft,
                        child: Text(
                          'Total Schools: ${schools.length}',
                          style: const TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),

                      const SizedBox(height: 12),

                      Expanded(
                        child: ListView.builder(
                          itemCount: filteredSchools.length,
                          itemBuilder: (context, index) {
                            final school = filteredSchools[index];

                            return Card(
                              margin: const EdgeInsets.only(
                                bottom: 12,
                              ),
                              child: ListTile(
                                leading: const CircleAvatar(
                                  child: Icon(Icons.school),
                                ),
                                title: Text(
                                  school.name,
                                  style: const TextStyle(
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                                subtitle: Text(
                                  school.location ??
                                      'Location not provided',
                                ),
                                trailing: const Icon(
                                  Icons.arrow_forward_ios,
                                  size: 16,
                                ),
                                onTap: () {
                                  showDialog(
                                    context: context,
                                    builder: (context) => AlertDialog(
                                      title: Text(school.name),
                                      content: Column(
                                        mainAxisSize: MainAxisSize.min,
                                        crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                        children: [
                                          Text(
                                            'Location: ${school.location ?? "Not provided"}',
                                          ),
                                          const SizedBox(height: 12),
                                          Text(
                                            'Total Students: ${school.totalStudents ?? "Not recorded"}',
                                          ),
                                          Text(
                                            'Boys: ${school.boys ?? "Not recorded"}',
                                          ),
                                          Text(
                                            'Girls: ${school.girls ?? "Not recorded"}',
                                          ),
                                        ],
                                      ),
                                      actions: [
                                        TextButton(
                                          onPressed: () =>
                                              Navigator.pop(context),
                                          child: const Text('Close'),
                                        ),
                                      ],
                                    ),
                                  );
                                },
                              ),
                            );
                          },
                        ),
                      ),
                    ],
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}
