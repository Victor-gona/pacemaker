
import 'package:flutter/material.dart';

import '../../data/services.dart';
import '../../models/school.dart';
import '../../models/volunteer.dart';
import 'change_volunteer_school_screen.dart';

class ChangeVolunteerSchoolScreen extends StatefulWidget {
  const ChangeVolunteerSchoolScreen({super.key});

  @override
  State<ChangeVolunteerSchoolScreen> createState() =>
      _ChangeVolunteerSchoolScreenState();
}

class _ChangeVolunteerSchoolScreenState
    extends State<ChangeVolunteerSchoolScreen> {
  List<Volunteer> _volunteers = [];
  List<School> _schools = [];

  String? _selectedVolunteerId;
  String? _selectedSchoolId;

  bool _isLoading = true;
  bool _isSaving = false;
  String? _errorMessage;

  Volunteer? get _selectedVolunteer {
    for (final volunteer in _volunteers) {
      if (volunteer.id == _selectedVolunteerId) {
        return volunteer;
      }
    }
    return null;
  }

  School? get _selectedSchool {
    for (final school in _schools) {
      if (school.id == _selectedSchoolId) {
        return school;
      }
    }
    return null;
  }

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData() async {
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    try {
      final results = await Future.wait([
        volunteerRepository.getVolunteers(),
        schoolRepository.getSchools(),
      ]);

      if (!mounted) return;

      setState(() {
        _volunteers = results[0] as List<Volunteer>;
        _schools = results[1] as List<School>;
        _isLoading = false;
      });
    } catch (e) {
      if (!mounted) return;

      setState(() {
        _errorMessage = e.toString();
        _isLoading = false;
      });
    }
  }

  Future<void> _changeSchool() async {
    final volunteer = _selectedVolunteer;
    final school = _selectedSchool;

    if (volunteer == null || school == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please select a volunteer and a school.'),
        ),
      );
      return;
    }

    if (volunteer.schoolName == school.name) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('This volunteer is already assigned to that school.'),
        ),
      );
      return;
    }

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Confirm School Transfer'),
        content: Text(
          'Are you sure you want to transfer ${volunteer.name} '
              'from ${volunteer.schoolName} to ${school.name}?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            child: const Text('Confirm Transfer'),
          ),
        ],
      ),
    );

    if (confirmed != true || !mounted) return;

    setState(() {
      _isSaving = true;
    });

    try {
      await volunteerRepository.updateVolunteerSchool(
        volunteer.id,
        school.name,
      );

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            '${volunteer.name} has been transferred to ${school.name}.',
          ),
          backgroundColor: Colors.green,
        ),
      );

      setState(() {
        _selectedVolunteerId = null;
        _selectedSchoolId = null;
      });

      await _loadData();
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Transfer failed: $e'),
          backgroundColor: Colors.red,
        ),
      );
    } finally {
      if (mounted) {
        setState(() {
          _isSaving = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Change Volunteer School'),
        actions: [
          IconButton(
            onPressed: _isLoading ? null : _loadData,
            icon: const Icon(Icons.refresh),
            tooltip: 'Refresh',
          ),
        ],
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : _errorMessage != null
          ? Center(
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(
                Icons.error_outline,
                size: 50,
                color: Colors.red,
              ),
              const SizedBox(height: 12),
              Text(
                'Could not load data:\n$_errorMessage',
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 16),
              ElevatedButton(
                onPressed: _loadData,
                child: const Text('Try Again'),
              ),
            ],
          ),
        ),
      )
          : _buildContent(),
    );
  }

  Widget _buildContent() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Icon(
            Icons.swap_horiz,
            size: 55,
            color: Colors.blue,
          ),
          const SizedBox(height: 12),
          const Text(
            'Transfer Volunteer',
            style: TextStyle(
              fontSize: 23,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 8),
          const Text(
            'Select a volunteer and assign them to another registered school.',
            style: TextStyle(fontSize: 15),
          ),
          const SizedBox(height: 25),

          if (_volunteers.isEmpty)
            const Text('No volunteers have been registered yet.')
          else ...[
            const Text(
              'Select Volunteer',
              style: TextStyle(fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            DropdownButtonFormField<String>(
              value: _selectedVolunteerId,
              isExpanded: true,
              decoration: const InputDecoration(
                border: OutlineInputBorder(),
                prefixIcon: Icon(Icons.person),
                hintText: 'Choose a volunteer',
              ),
              items: _volunteers.map((volunteer) {
                return DropdownMenuItem<String>(
                  value: volunteer.id,
                  child: Text(
                    '${volunteer.name} (${volunteer.schoolName})',
                    overflow: TextOverflow.ellipsis,
                  ),
                );
              }).toList(),
              onChanged: (value) {
                setState(() {
                  _selectedVolunteerId = value;
                  _selectedSchoolId = null;
                });
              },
            ),
          ],

          const SizedBox(height: 22),

          if (_selectedVolunteer != null) ...[
            Card(
              child: Padding(
                padding: const EdgeInsets.all(14),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      _selectedVolunteer!.name,
                      style: const TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 17,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text('Current school: ${_selectedVolunteer!.schoolName}'),
                    Text('Cohort: ${_selectedVolunteer!.cohort}'),
                    Text(
                      'Status: ${_selectedVolunteer!.active ? 'Active' : 'Inactive'}',
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 20),
            const Text(
              'Select Destination School',
              style: TextStyle(fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            DropdownButtonFormField<String>(
              value: _selectedSchoolId,
              isExpanded: true,
              decoration: const InputDecoration(
                border: OutlineInputBorder(),
                prefixIcon: Icon(Icons.school),
                hintText: 'Choose destination school',
              ),
              items: _schools
                  .where(
                    (school) =>
                school.name != _selectedVolunteer!.schoolName,
              )
                  .map((school) {
                return DropdownMenuItem<String>(
                  value: school.id,
                  child: Text(
                    school.name,
                    overflow: TextOverflow.ellipsis,
                  ),
                );
              }).toList(),
              onChanged: (value) {
                setState(() {
                  _selectedSchoolId = value;
                });
              },
            ),
            const SizedBox(height: 28),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                onPressed: _isSaving ||
                    _selectedSchoolId == null ||
                    _schools.isEmpty
                    ? null
                    : _changeSchool,
                icon: _isSaving
                    ? const SizedBox(
                  width: 18,
                  height: 18,
                  child: CircularProgressIndicator(
                    strokeWidth: 2,
                  ),
                )
                    : const Icon(Icons.swap_horiz),
                label: Text(
                  _isSaving ? 'Transferring...' : 'Confirm School Transfer',
                ),
                style: ElevatedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(vertical: 15),
                ),
              ),
            ),
          ],

          if (_schools.isEmpty) ...[
            const SizedBox(height: 12),
            const Text(
              'No registered schools are available. Register a school first.',
              style: TextStyle(color: Colors.red),
            ),
          ],
        ],
      ),
    );
  }
}
