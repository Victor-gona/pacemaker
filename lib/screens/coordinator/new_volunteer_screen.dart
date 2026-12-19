import 'package:flutter/material.dart';

import '../../data/auth_repository.dart';
import '../../data/services.dart';
import '../../models/school.dart';
import '../../models/volunteer.dart';
import '../../theme/app_theme.dart';

/// Create a volunteer's account. The coordinator chooses a temporary
/// password and gives it to the volunteer, who must replace it the first
/// time they log in.
class NewVolunteerScreen extends StatefulWidget {
  const NewVolunteerScreen({super.key});

  @override
  State<NewVolunteerScreen> createState() => _NewVolunteerScreenState();
}

class _NewVolunteerScreenState extends State<NewVolunteerScreen> {
  static const List<int> _cohorts = [1, 2];

  final _formKey = GlobalKey<FormState>();
  final _name = TextEditingController();
  final _email = TextEditingController();
  final _phone = TextEditingController();
  final _password = TextEditingController();

  List<School> _schools = [];
  String? _school;
  int? _cohort;
  bool _hidePassword = false;
  bool _loadingSchools = true;
  bool _saving = false;
  String? _error;

  /// Changes after each account, so the two dropdowns start empty again.
  int _round = 0;

  @override
  void initState() {
    super.initState();
    _loadSchools();
  }

  @override
  void dispose() {
    _name.dispose();
    _email.dispose();
    _phone.dispose();
    _password.dispose();
    super.dispose();
  }

  Future<void> _loadSchools() async {
    try {
      final schools = await schoolRepository.getSchools();
      if (!mounted) return;
      setState(() => _schools = schools);
    } catch (_) {
      if (!mounted) return;
      setState(() => _error = "Couldn't load the schools.");
    } finally {
      if (mounted) setState(() => _loadingSchools = false);
    }
  }

  String? _validatePhone(String? value) {
    final v = (value ?? '').trim();
    if (v.isEmpty) return null;
    final digits = v.replaceAll(RegExp(r'[^0-9]'), '');
    final ok = RegExp(r'^[+0-9 ()-]+$').hasMatch(v);
    return (!ok || digits.length < 9 || digits.length > 15)
        ? 'Enter a valid phone number'
        : null;
  }

  Future<void> _create() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() {
      _saving = true;
      _error = null;
    });

    final password = _password.text;
    try {
      final volunteer = await volunteerRepository.createVolunteer(
        NewVolunteer(
          name: _name.text.trim(),
          email: _email.text.trim(),
          phone: _phone.text.trim(),
          schoolName: _school!,
          cohort: _cohort!,
          temporaryPassword: password,
        ),
      );
      if (!mounted) return;
      await _showCreated(volunteer, _email.text.trim(), password);
      if (!mounted) return;
      _reset();
    } on AuthException catch (e) {
      if (!mounted) return;
      setState(() => _error = e.message);
    } catch (_) {
      if (!mounted) return;
      setState(() => _error = "Couldn't create the account. Try again.");
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  void _reset() {
    _formKey.currentState?.reset();
    _name.clear();
    _email.clear();
    _phone.clear();
    _password.clear();
    setState(() {
      _school = null;
      _cohort = null;
      _round++;
    });
  }

  Future<void> _showCreated(Volunteer v, String email, String password) {
    return showDialog<void>(
      context: context,
      barrierDismissible: false,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Account created'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(v.name, style: const TextStyle(fontWeight: FontWeight.w700)),
            Text(email),
            const SizedBox(height: 14),
            const Text(
              'Temporary password',
              style: TextStyle(fontSize: 12, color: AppColors.muted),
            ),
            SelectableText(
              password,
              style: const TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w700,
                fontFamily: 'monospace',
              ),
            ),
            const SizedBox(height: 14),
            const Text(
              'Give these to the volunteer. They will be asked to choose '
                  'their own password when they first log in.',
              style: TextStyle(fontSize: 13),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(),
            child: const Text('DONE'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;

    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.white,
        surfaceTintColor: Colors.transparent,
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
          padding: const EdgeInsets.fromLTRB(24, 8, 24, 32),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  children: [
                    const Icon(Icons.add_rounded,
                        size: 48, color: AppColors.muted),
                    const SizedBox(width: 8),
                    Text('New Volunteer', style: text.titleLarge),
                  ],
                ),
                const SizedBox(height: 4),
                Text(
                  "Let's make them one of us",
                  style: text.bodyMedium?.copyWith(color: AppColors.muted),
                ),
                const SizedBox(height: 24),
                TextFormField(
                  controller: _name,
                  textCapitalization: TextCapitalization.words,
                  textInputAction: TextInputAction.next,
                  decoration: const InputDecoration(labelText: 'NAME'),
                  validator: (v) => (v == null || v.trim().isEmpty)
                      ? "Enter the volunteer's name"
                      : null,
                ),
                const SizedBox(height: 20),
                TextFormField(
                  controller: _email,
                  keyboardType: TextInputType.emailAddress,
                  textInputAction: TextInputAction.next,
                  decoration: const InputDecoration(labelText: 'EMAIL ADDRESS'),
                  validator: (v) => RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$')
                      .hasMatch((v ?? '').trim())
                      ? null
                      : 'Enter a valid email address',
                ),
                const SizedBox(height: 20),
                TextFormField(
                  controller: _phone,
                  keyboardType: TextInputType.phone,
                  textInputAction: TextInputAction.next,
                  decoration: const InputDecoration(labelText: 'PHONE NUMBER'),
                  validator: _validatePhone,
                ),
                const SizedBox(height: 20),
                DropdownButtonFormField<String>(
                  key: ValueKey('school$_round'),
                  value: _school,
                  isExpanded: true,
                  hint: Text(_loadingSchools ? 'Loading...' : 'Select school'),
                  decoration:
                  const InputDecoration(labelText: 'SCHOOL ASSIGNED'),
                  items: [
                    for (final s in _schools)
                      DropdownMenuItem(
                        value: s.name,
                        child: Text(s.name, overflow: TextOverflow.ellipsis),
                      ),
                  ],
                  onChanged: (v) => setState(() => _school = v),
                  validator: (v) => v == null ? 'Choose a school' : null,
                ),
                const SizedBox(height: 20),
                DropdownButtonFormField<int>(
                  key: ValueKey('cohort$_round'),
                  value: _cohort,
                  isExpanded: true,
                  hint: const Text('Select cohort'),
                  decoration: const InputDecoration(labelText: 'COHORT'),
                  items: [
                    for (final c in _cohorts)
                      DropdownMenuItem(value: c, child: Text('Cohort $c')),
                  ],
                  onChanged: (v) => setState(() => _cohort = v),
                  validator: (v) => v == null ? 'Choose a cohort' : null,
                ),
                const SizedBox(height: 20),
                TextFormField(
                  controller: _password,
                  obscureText: _hidePassword,
                  textInputAction: TextInputAction.done,
                  decoration: InputDecoration(
                    labelText: 'TEMPORARY PASSWORD',
                    hintText: 'At least 6 characters',
                    suffixIcon: IconButton(
                      icon: Icon(_hidePassword
                          ? Icons.visibility_outlined
                          : Icons.visibility_off_outlined),
                      onPressed: () =>
                          setState(() => _hidePassword = !_hidePassword),
                    ),
                  ),
                  validator: (v) => (v == null || v.length < 6)
                      ? 'Use at least 6 characters'
                      : null,
                ),
                if (_error != null) ...[
                  const SizedBox(height: 16),
                  Text(
                    _error!,
                    style: text.bodyMedium?.copyWith(color: AppColors.red),
                  ),
                ],
                const SizedBox(height: 28),
                FilledButton(
                  onPressed: _saving ? null : _create,
                  child: _saving
                      ? const SizedBox(
                    width: 20,
                    height: 20,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      color: Colors.white,
                    ),
                  )
                      : const Text('CREATE ACCOUNT'),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}