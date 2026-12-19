
import 'package:flutter/material.dart';

import '../../data/services.dart';
import '../../models/volunteer.dart';

class ManageVolunteersScreen extends StatefulWidget {
  const ManageVolunteersScreen({super.key});

  @override
  State<ManageVolunteersScreen> createState() =>
      _ManageVolunteersScreenState();
}

class _ManageVolunteersScreenState
    extends State<ManageVolunteersScreen> {
  List<Volunteer> volunteers = [];
  bool isLoading = true;
  String searchQuery = '';

  @override
  void initState() {
    super.initState();
    loadVolunteers();
  }

  Future<void> loadVolunteers() async {
    setState(() {
      isLoading = true;
    });

    try {
      final result = await volunteerRepository.getVolunteers();

      if (!mounted) return;

      setState(() {
        volunteers = result;
        isLoading = false;
      });
    } catch (e) {
      if (!mounted) return;

      setState(() {
        isLoading = false;
      });

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Could not load volunteers: $e'),
        ),
      );
    }
  }

  List<Volunteer> get filteredVolunteers {
    final query = searchQuery.toLowerCase().trim();

    if (query.isEmpty) return volunteers;

    return volunteers.where((volunteer) {
      return volunteer.name.toLowerCase().contains(query) ||
          volunteer.schoolName.toLowerCase().contains(query) ||
          volunteer.phone.toLowerCase().contains(query);
    }).toList();
  }

  Future<void> changeVolunteerStatus(
      Volunteer volunteer,
      ) async {
    final newStatus = !volunteer.active;

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(
          newStatus
              ? 'Activate Volunteer?'
              : 'Deactivate Volunteer?',
        ),
        content: Text(
          'Are you sure you want to ${newStatus ? 'activate' : 'deactivate'} ${volunteer.name}?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(context, true),
            child: Text(newStatus ? 'Activate' : 'Deactivate'),
          ),
        ],
      ),
    );

    if (confirmed != true) return;

    try {
      await volunteerRepository.updateVolunteerStatus(
        volunteer.id,
        newStatus,
      );

      if (!mounted) return;

      setState(() {
        final index = volunteers.indexWhere(
              (item) => item.id == volunteer.id,
        );

        if (index != -1) {
          final old = volunteers[index];

          volunteers[index] = Volunteer(
            id: old.id,
            name: old.name,
            cohort: old.cohort,
            schoolName: old.schoolName,
            phone: old.phone,
            classes: old.classes,
            subjects: old.subjects,
            active: newStatus,
          );
        }
      });

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            '${volunteer.name} has been ${newStatus ? 'activated' : 'deactivated'}.',
          ),
        ),
      );
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Could not update volunteer status: $e'),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final displayedVolunteers = filteredVolunteers;

    final activeCount =
        volunteers.where((v) => v.active).length;

    final inactiveCount =
        volunteers.where((v) => !v.active).length;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Manage Volunteers'),
        actions: [
          IconButton(
            onPressed: loadVolunteers,
            icon: const Icon(Icons.refresh),
            tooltip: 'Refresh volunteers',
          ),
        ],
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              children: [
                Row(
                  children: [
                    Expanded(
                      child: _countCard(
                        'Total',
                        volunteers.length,
                        Colors.blue,
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: _countCard(
                        'Active',
                        activeCount,
                        Colors.green,
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: _countCard(
                        'Inactive',
                        inactiveCount,
                        Colors.red,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),

                TextField(
                  onChanged: (value) {
                    setState(() {
                      searchQuery = value;
                    });
                  },
                  decoration: InputDecoration(
                    hintText: 'Search by name, school or phone...',
                    prefixIcon: const Icon(Icons.search),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                ),
              ],
            ),
          ),

          Expanded(
            child: isLoading
                ? const Center(
              child: CircularProgressIndicator(),
            )
                : displayedVolunteers.isEmpty
                ? Center(
              child: Text(
                searchQuery.isEmpty
                    ? 'No volunteers registered yet.'
                    : 'No matching volunteers found.',
              ),
            )
                : RefreshIndicator(
              onRefresh: loadVolunteers,
              child: ListView.builder(
                padding: const EdgeInsets.symmetric(
                  horizontal: 16,
                ),
                itemCount: displayedVolunteers.length,
                itemBuilder: (context, index) {
                  final volunteer =
                  displayedVolunteers[index];

                  return Card(
                    margin: const EdgeInsets.only(
                      bottom: 12,
                    ),
                    child: Padding(
                      padding: const EdgeInsets.all(12),
                      child: Column(
                        crossAxisAlignment:
                        CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              CircleAvatar(
                                backgroundColor:
                                Colors.blue.shade100,
                                child: const Icon(
                                  Icons.person,
                                  color: Colors.blue,
                                ),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Text(
                                  volunteer.name,
                                  style: const TextStyle(
                                    fontSize: 16,
                                    fontWeight:
                                    FontWeight.bold,
                                  ),
                                ),
                              ),
                              Container(
                                padding:
                                const EdgeInsets.symmetric(
                                  horizontal: 10,
                                  vertical: 5,
                                ),
                                decoration: BoxDecoration(
                                  color: volunteer.active
                                      ? Colors.green.shade100
                                      : Colors.red.shade100,
                                  borderRadius:
                                  BorderRadius.circular(20),
                                ),
                                child: Text(
                                  volunteer.active
                                      ? 'Active'
                                      : 'Inactive',
                                  style: TextStyle(
                                    color: volunteer.active
                                        ? Colors.green.shade800
                                        : Colors.red.shade800,
                                    fontWeight:
                                    FontWeight.bold,
                                  ),
                                ),
                              ),
                            ],
                          ),

                          const SizedBox(height: 12),

                          _detailRow(
                            Icons.school,
                            volunteer.schoolName,
                          ),

                          _detailRow(
                            Icons.groups,
                            'Cohort ${volunteer.cohort}',
                          ),

                          _detailRow(
                            Icons.phone,
                            volunteer.phone.isEmpty
                                ? 'No phone number'
                                : volunteer.phone,
                          ),

                          const SizedBox(height: 8),

                          SizedBox(
                            width: double.infinity,
                            child: OutlinedButton.icon(
                              onPressed: () =>
                                  changeVolunteerStatus(
                                    volunteer,
                                  ),
                              icon: Icon(
                                volunteer.active
                                    ? Icons.block
                                    : Icons.check_circle,
                              ),
                              label: Text(
                                volunteer.active
                                    ? 'Deactivate Account'
                                    : 'Activate Account',
                              ),
                              style: OutlinedButton.styleFrom(
                                foregroundColor:
                                volunteer.active
                                    ? Colors.red
                                    : Colors.green,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  );
                },
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _countCard(
      String title,
      int count,
      Color color,
      ) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.symmetric(
          vertical: 14,
          horizontal: 8,
        ),
        child: Column(
          children: [
            Text(
              '$count',
              style: TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.bold,
                color: color,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              title,
              style: const TextStyle(fontSize: 12),
            ),
          ],
        ),
      ),
    );
  }

  Widget _detailRow(
      IconData icon,
      String value,
      ) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        children: [
          Icon(
            icon,
            size: 18,
            color: Colors.grey,
          ),
          const SizedBox(width: 8),
          Expanded(child: Text(value)),
        ],
      ),
    );
  }
}
