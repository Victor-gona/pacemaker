import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../data/services.dart';
import '../../models/app_user.dart';
import '../../models/profile_details.dart';
import '../../models/tarl_camp.dart';
import '../../theme/app_theme.dart';

/// The Profile tab. Name and school are shown but can't be edited.
/// Phone, email, classes and subjects are filled in by the volunteer.
class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key, required this.user});

  final AppUser user;

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  static const Color _green = Color(0xFF34C759);

  final _formKey = GlobalKey<FormState>();
  final _phone = TextEditingController();
  final _email = TextEditingController();
  final _classes = TextEditingController();
  final _subjects = TextEditingController();
  final _boys = TextEditingController();
  final _girls = TextEditingController();

  String _schoolName = '';
  bool _loading = true;
  bool _saving = false;
  bool _justSaved = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    _load();
  }

  @override
  void dispose() {
    _phone.dispose();
    _email.dispose();
    _classes.dispose();
    _subjects.dispose();
    _boys.dispose();
    _girls.dispose();
    super.dispose();
  }

  Future<void> _load() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final results = await Future.wait<Object>([
        profileRepository.getDetails(widget.user.id),
        tarlRepository.getCamp(widget.user.id),
      ]);
      if (!mounted) return;
      final details = results[0] as ProfileDetails;
      final camp = results[1] as TarlCamp;
      setState(() {
        _schoolName = camp.schoolName;
        _phone.text = details.phone;
        _email.text = details.email;
        _classes.text = details.classes;
        _subjects.text = details.subjects;
        _boys.text = details.boys?.toString() ?? '';
        _girls.text = details.girls?.toString() ?? '';
      });
    } catch (_) {
      if (!mounted) return;
      setState(() => _error = "Couldn't load your profile.");
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  void _edited() {
    if (_justSaved) setState(() => _justSaved = false);
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _saving = true);
    try {
      await profileRepository.saveDetails(
        widget.user.id,
        ProfileDetails(
          phone: _phone.text.trim(),
          email: _email.text.trim(),
          classes: _classes.text.trim(),
          subjects: _subjects.text.trim(),
          boys: int.tryParse(_boys.text.trim()),
          girls: int.tryParse(_girls.text.trim()),
        ),
      );
      if (!mounted) return;
      setState(() => _justSaved = true);
      Future<void>.delayed(const Duration(milliseconds: 1800), () {
        if (mounted) setState(() => _justSaved = false);
      });
    } catch (_) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Could not save. Try again.')),
      );
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  String? _validatePhone(String? value) {
    final v = (value ?? '').trim();
    if (v.isEmpty) return null; // optional until they fill it in
    final digits = v.replaceAll(RegExp(r'[^0-9]'), '');
    final onlyPhoneChars = RegExp(r'^[+0-9 ()-]+$').hasMatch(v);
    if (!onlyPhoneChars || digits.length < 9 || digits.length > 15) {
      return 'Enter a valid phone number';
    }
    return null;
  }

  String? _validateEmail(String? value) {
    final v = (value ?? '').trim();
    if (v.isEmpty) return null;
    return RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$').hasMatch(v)
        ? null
        : 'Enter a valid email address';
  }

  /// Boys and girls are optional, but if one is filled in the other must be.
  String? _validateCount(String? value, TextEditingController other) {
    final v = (value ?? '').trim();
    if (v.isEmpty) return other.text.trim().isEmpty ? null : 'Enter a number';
    final n = int.tryParse(v);
    if (n == null || n < 0) return 'Whole numbers only';
    return null;
  }

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final name = widget.user.name;
    final initial = name.isEmpty ? '?' : name[0].toUpperCase();

    return SafeArea(
      child: ListView(
        keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
        padding: const EdgeInsets.fromLTRB(24, 24, 24, 32),
        children: [
          // Name and school: shown, not editable.
          Center(
            child: Container(
              padding: const EdgeInsets.all(3),
              decoration: const BoxDecoration(
                color: AppColors.yellow,
                shape: BoxShape.circle,
              ),
              child: CircleAvatar(
                radius: 44,
                backgroundColor: AppColors.red,
                child: Text(
                  initial,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 36,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ),
          ),
          const SizedBox(height: 14),
          Text(name, textAlign: TextAlign.center, style: text.titleLarge),
          const SizedBox(height: 4),
          if (_schoolName.isNotEmpty)
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Icon(Icons.school_outlined,
                    size: 18, color: AppColors.muted),
                const SizedBox(width: 6),
                Text(
                  _schoolName,
                  style: text.bodyMedium?.copyWith(color: AppColors.muted),
                ),
              ],
            ),
          const SizedBox(height: 28),
          ..._body(text),
        ],
      ),
    );
  }

  List<Widget> _body(TextTheme text) {
    if (_loading) {
      return const [
        Padding(
          padding: EdgeInsets.symmetric(vertical: 24),
          child: Center(child: CircularProgressIndicator()),
        ),
      ];
    }

    if (_error != null) {
      return [
        Text(_error!, textAlign: TextAlign.center, style: text.bodyMedium),
        TextButton(onPressed: _load, child: const Text('Try again')),
      ];
    }

    return [
      Text('My details', style: text.titleMedium),
      const SizedBox(height: 4),
      Text(
        'Fill these in so your coordinator can reach you.',
        style: text.bodySmall?.copyWith(color: AppColors.muted),
      ),
      const SizedBox(height: 20),
      Form(
        key: _formKey,
        child: Column(
          children: [
            TextFormField(
              controller: _phone,
              keyboardType: TextInputType.phone,
              textInputAction: TextInputAction.next,
              onChanged: (_) => _edited(),
              validator: _validatePhone,
              decoration: const InputDecoration(
                labelText: 'PHONE NUMBER',
                hintText: 'e.g. 0712 345 678',
              ),
            ),
            const SizedBox(height: 20),
            TextFormField(
              controller: _email,
              keyboardType: TextInputType.emailAddress,
              textInputAction: TextInputAction.next,
              onChanged: (_) => _edited(),
              validator: _validateEmail,
              decoration: const InputDecoration(
                labelText: 'EMAIL ADDRESS',
                hintText: 'e.g. name@example.com',
              ),
            ),
            const SizedBox(height: 20),
            TextFormField(
              controller: _classes,
              textCapitalization: TextCapitalization.sentences,
              textInputAction: TextInputAction.next,
              maxLines: 2,
              minLines: 1,
              onChanged: (_) => _edited(),
              decoration: const InputDecoration(
                labelText: 'CLASSES SUPPORTED',
                hintText: 'e.g. Grade 3, Grade 4',
              ),
            ),
            const SizedBox(height: 20),
            TextFormField(
              controller: _subjects,
              textCapitalization: TextCapitalization.sentences,
              maxLines: 2,
              minLines: 1,
              onChanged: (_) => _edited(),
              decoration: const InputDecoration(
                labelText: 'SUBJECTS SUPPORTED',
                hintText: 'e.g. English, Kiswahili, Maths',
              ),
            ),
            const SizedBox(height: 32),
            Align(
              alignment: Alignment.centerLeft,
              child: Text('My school', style: text.titleMedium),
            ),
            const SizedBox(height: 4),
            Align(
              alignment: Alignment.centerLeft,
              child: Text(
                'Number of learners in the whole school. If another '
                    'volunteer at your school saves these, the latest save is kept.',
                style: text.bodySmall?.copyWith(color: AppColors.muted),
              ),
            ),
            const SizedBox(height: 16),
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: TextFormField(
                    controller: _boys,
                    keyboardType: TextInputType.number,
                    inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                    textInputAction: TextInputAction.next,
                    onChanged: (_) => _edited(),
                    validator: (v) => _validateCount(v, _girls),
                    decoration: const InputDecoration(
                      labelText: 'BOYS IN SCHOOL',
                    ),
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: TextFormField(
                    controller: _girls,
                    keyboardType: TextInputType.number,
                    inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                    textInputAction: TextInputAction.done,
                    onChanged: (_) => _edited(),
                    validator: (v) => _validateCount(v, _boys),
                    decoration: const InputDecoration(
                      labelText: 'GIRLS IN SCHOOL',
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
      const SizedBox(height: 28),
      _saveButton(),
    ];
  }

  Widget _saveButton() {
    return FilledButton(
      onPressed: _saving ? null : _save,
      style: _justSaved
          ? FilledButton.styleFrom(
        backgroundColor: _green,
        foregroundColor: Colors.white,
        minimumSize: const Size.fromHeight(48),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(4),
        ),
        textStyle:
        const TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
      )
          : null,
      child: _saving
          ? const SizedBox(
        width: 20,
        height: 20,
        child: CircularProgressIndicator(
          strokeWidth: 2,
          color: Colors.white,
        ),
      )
          : _justSaved
          ? const Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.check_rounded),
          SizedBox(width: 8),
          Text('SAVED'),
        ],
      )
          : const Text('SAVE'),
    );
  }
}