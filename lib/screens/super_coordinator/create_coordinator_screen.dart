
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';

import '../../firebase_options.dart';
import '../../models/school.dart';
import '../../data/services.dart';

class CreateCoordinatorScreen extends StatefulWidget {
  const CreateCoordinatorScreen({super.key});

  @override
  State<CreateCoordinatorScreen> createState() =>
      _CreateCoordinatorScreenState();
}

class _CreateCoordinatorScreenState
    extends State<CreateCoordinatorScreen> {
  final _formKey = GlobalKey<FormState>();

  final _nameController = TextEditingController();
  final _emailController = TextEditingController();
  final _phoneController = TextEditingController();
  final _passwordController = TextEditingController();

  List<School> _schools = [];
  School? _selectedSchool;

  bool _loadingSchools = true;
  bool _creating = false;

  @override
  void initState() {
    super.initState();
    _loadSchools();
  }

  Future<void> _loadSchools() async {
    try {
      final schools = await schoolRepository.getSchools();

      if (!mounted) return;

      setState(() {
        _schools = schools;
        _loadingSchools = false;
      });
    } catch (e) {
      if (!mounted) return;

      setState(() => _loadingSchools = false);
      _showMessage('Could not load schools: $e');
    }
  }

  Future<FirebaseAuth> _getSecondaryAuth() async {
    const appName = 'VolunteerAccountCreator';

    final existing = Firebase.apps.where(
          (app) => app.name == appName,
    );

    final app = existing.isNotEmpty
        ? existing.first
        : await Firebase.initializeApp(
      name: appName,
      options: DefaultFirebaseOptions.currentPlatform,
    );

    return FirebaseAuth.instanceFor(app: app);
  }

  Future<void> _createCoordinator() async {
    if (!_formKey.currentState!.validate()) return;

    if (_selectedSchool == null) {
      _showMessage('Please select a school.');
      return;
    }

    setState(() => _creating = true);

    FirebaseAuth? secondaryAuth;
    User? createdUser;

    try {
      secondaryAuth = await _getSecondaryAuth();

      final credential =
      await secondaryAuth.createUserWithEmailAndPassword(
        email: _emailController.text.trim(),
        password: _passwordController.text,
      );

      createdUser = credential.user;

      if (createdUser == null) {
        throw Exception('Firebase could not create the account.');
      }

      final coordinatorUid = createdUser.uid;

      await FirebaseFirestore.instance
          .collection('users')
          .doc(coordinatorUid)
          .set({
        'name': _nameController.text.trim(),
        'email': _emailController.text.trim(),
        'phone': _phoneController.text.trim(),
        'schoolId': _selectedSchool!.id,
        'schoolName': _selectedSchool!.name,
        'role': 'coordinator',
        'active': true,
        'mustChangePassword': true,
        'createdBy': FirebaseAuth.instance.currentUser?.uid,
        'createdAt': FieldValue.serverTimestamp(),
      });

      if (!mounted) return;

      await showDialog<void>(
        context: context,
        builder: (context) => AlertDialog(
          title: const Text('Coordinator Created'),
          content: Text(
            'Account created successfully for '
                '${_nameController.text.trim()}.\n\n'
                'Email: ${_emailController.text.trim()}\n'
                'School: ${_selectedSchool!.name}\n\n'
                'Temporary password: ${_passwordController.text}',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('OK'),
            ),
          ],
        ),
      );

      if (!mounted) return;
      Navigator.pop(context);
    } on FirebaseAuthException catch (e) {
      if (mounted) {
        _showMessage(
          switch (e.code) {
            'email-already-in-use' =>
            'This email already has an account.',
            'weak-password' => 'Please use a stronger password.',
            'invalid-email' => 'Enter a valid email address.',
            _ => e.message ?? 'Could not create the account.',
          },
        );
      }
    } catch (e) {
      if (createdUser != null && secondaryAuth != null) {
        try {
          await createdUser.delete();
        } catch (_) {}
      }

      if (mounted) {
        _showMessage('Could not create coordinator: $e');
      }
    } finally {
      if (secondaryAuth != null) {
        await secondaryAuth.signOut();
      }

      if (mounted) {
        setState(() => _creating = false);
      }
    }
  }

  void _showMessage(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message)),
    );
  }

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _phoneController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Create Coordinator'),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const Text(
                'Coordinator Account Details',
                style: TextStyle(
                  fontSize: 21,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 20),

              TextFormField(
                controller: _nameController,
                decoration: const InputDecoration(
                  labelText: 'Full Name',
                  border: OutlineInputBorder(),
                ),
                validator: (value) =>
                value == null || value.trim().isEmpty
                    ? 'Enter the coordinator name'
                    : null,
              ),
              const SizedBox(height: 15),

              TextFormField(
                controller: _emailController,
                keyboardType: TextInputType.emailAddress,
                decoration: const InputDecoration(
                  labelText: 'Email Address',
                  border: OutlineInputBorder(),
                ),
                validator: (value) =>
                value == null ||
                    !RegExp(r'^[^@]+@[^@]+\.[^@]+$')
                        .hasMatch(value.trim())
                    ? 'Enter a valid email'
                    : null,
              ),
              const SizedBox(height: 15),

              TextFormField(
                controller: _phoneController,
                keyboardType: TextInputType.phone,
                decoration: const InputDecoration(
                  labelText: 'Phone Number',
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 15),

              if (_loadingSchools)
                const Center(child: CircularProgressIndicator())
              else if (_schools.isEmpty)
                const Text(
                  'No schools found. Register a school first.',
                  style: TextStyle(color: Colors.red),
                )
              else
                DropdownButtonFormField<School>(
                  value: _selectedSchool,
                  decoration: const InputDecoration(
                    labelText: 'Assigned School',
                    border: OutlineInputBorder(),
                  ),
                  items: _schools.map((school) {
                    return DropdownMenuItem(
                      value: school,
                      child: Text(school.name),
                    );
                  }).toList(),
                  onChanged: (school) {
                    setState(() => _selectedSchool = school);
                  },
                  validator: (value) =>
                  value == null ? 'Select a school' : null,
                ),

              const SizedBox(height: 15),

              TextFormField(
                controller: _passwordController,
                obscureText: true,
                decoration: const InputDecoration(
                  labelText: 'Temporary Password',
                  border: OutlineInputBorder(),
                ),
                validator: (value) =>
                value == null || value.length < 6
                    ? 'Password must have at least 6 characters'
                    : null,
              ),

              const SizedBox(height: 25),

              ElevatedButton(
                onPressed: _creating || _loadingSchools || _schools.isEmpty
                    ? null
                    : _createCoordinator,
                child: _creating
                    ? const CircularProgressIndicator()
                    : const Text('Create Coordinator Account'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
