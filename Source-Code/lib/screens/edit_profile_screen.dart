import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../core/app_constants.dart';
import '../providers/community_provider.dart';
import '../utils/validators.dart';
import '../widgets/responsive_body.dart';

/// Allows the member to edit and save their photo, contact info, location, skills, and interests.
class EditProfileScreen extends StatefulWidget {
  const EditProfileScreen({super.key});

  @override
  State<EditProfileScreen> createState() => _EditProfileScreenState();
}

class _EditProfileScreenState extends State<EditProfileScreen> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _nameController;
  late final TextEditingController _emailController;
  late final TextEditingController _phoneController;
  late final TextEditingController _locationController;
  late final TextEditingController _skillsController;
  late final TextEditingController _interestsController;
  late String _photoPreset;

  static const List<MapEntry<String, IconData>> _photoOptions =
      <MapEntry<String, IconData>>[
    MapEntry<String, IconData>('cobalt', Icons.person_rounded),
    MapEntry<String, IconData>('leaf', Icons.eco_rounded),
    MapEntry<String, IconData>('heart', Icons.volunteer_activism_rounded),
    MapEntry<String, IconData>('star', Icons.auto_awesome_rounded),
  ];

  @override
  void initState() {
    super.initState();
    final member = context.read<CommunityProvider>().member;
    _nameController = TextEditingController(text: member.name);
    _emailController = TextEditingController(text: member.email);
    _phoneController = TextEditingController(text: member.phone);
    _locationController = TextEditingController(text: member.neighborhood);
    _skillsController = TextEditingController(text: member.skills.join(', '));
    _interestsController = TextEditingController(text: member.interests.join(', '));
    _photoPreset = member.photoPreset;
  }

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _phoneController.dispose();
    _locationController.dispose();
    _skillsController.dispose();
    _interestsController.dispose();
    super.dispose();
  }

  List<String> _parseCommaList(String raw) {
    return raw
        .split(',')
        .map((item) => item.trim())
        .where((item) => item.isNotEmpty)
        .toList();
  }

  Future<void> _saveProfile() async {
    if (!_formKey.currentState!.validate()) return;

    final skills = _parseCommaList(_skillsController.text);
    final interests = _parseCommaList(_interestsController.text);

    await context.read<CommunityProvider>().updateMemberProfile(
          name: _nameController.text,
          email: _emailController.text,
          phone: _phoneController.text,
          neighborhood: _locationController.text,
          photoPreset: _photoPreset,
          skills: skills.isEmpty ? const <String>['Community Support'] : skills,
          interests: interests.isEmpty ? const <String>['Mutual Aid'] : interests,
        );

    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Profile updated successfully!')),
    );
    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Scaffold(
      appBar: AppBar(
        title: Text('Edit Profile', style: theme.textTheme.titleLarge),
      ),
      body: ResponsiveBody(
        child: Form(
          key: _formKey,
          child: ListView(
            padding: const EdgeInsets.all(AppConstants.pagePadding),
            children: [
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(18),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Profile Photo', style: theme.textTheme.titleMedium),
                      const SizedBox(height: 12),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceAround,
                        children: _photoOptions.map((option) {
                          final selected = option.key == _photoPreset;
                          return GestureDetector(
                            onTap: () => setState(() => _photoPreset = option.key),
                            child: AnimatedContainer(
                              duration: AppConstants.animDuration,
                              padding: const EdgeInsets.all(12),
                              decoration: BoxDecoration(
                                color: selected
                                    ? colorScheme.primary
                                    : colorScheme.primary.withValues(alpha: 0.10),
                                shape: BoxShape.circle,
                              ),
                              child: Icon(
                                option.value,
                                size: 28,
                                color: selected ? Colors.white : colorScheme.primary,
                              ),
                            ),
                          );
                        }).toList(),
                      ),
                      const SizedBox(height: 18),
                      TextFormField(
                        controller: _nameController,
                        decoration: const InputDecoration(
                          labelText: 'Full Name',
                          prefixIcon: Icon(Icons.person_outline_rounded),
                        ),
                        validator: Validators.name,
                      ),
                      const SizedBox(height: 14),
                      TextFormField(
                        controller: _emailController,
                        keyboardType: TextInputType.emailAddress,
                        decoration: const InputDecoration(
                          labelText: 'Email',
                          prefixIcon: Icon(Icons.email_outlined),
                        ),
                        validator: Validators.email,
                      ),
                      const SizedBox(height: 14),
                      TextFormField(
                        controller: _phoneController,
                        keyboardType: TextInputType.phone,
                        decoration: const InputDecoration(
                          labelText: 'Phone',
                          prefixIcon: Icon(Icons.phone_outlined),
                        ),
                        validator: (value) => (value == null || value.trim().length < 7)
                            ? 'Please enter a valid phone number'
                            : null,
                      ),
                      const SizedBox(height: 14),
                      TextFormField(
                        controller: _locationController,
                        decoration: const InputDecoration(
                          labelText: 'Location',
                          prefixIcon: Icon(Icons.location_on_outlined),
                        ),
                        validator: (value) => (value == null || value.trim().isEmpty)
                            ? 'Please enter your location'
                            : null,
                      ),
                      const SizedBox(height: 14),
                      TextFormField(
                        controller: _skillsController,
                        decoration: const InputDecoration(
                          labelText: 'Skills (comma separated)',
                          prefixIcon: Icon(Icons.build_outlined),
                        ),
                      ),
                      const SizedBox(height: 14),
                      TextFormField(
                        controller: _interestsController,
                        decoration: const InputDecoration(
                          labelText: 'Interests (comma separated)',
                          prefixIcon: Icon(Icons.favorite_border_rounded),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 18),
              FilledButton.icon(
                onPressed: _saveProfile,
                icon: const Icon(Icons.save_rounded),
                label: const Text('Save Profile'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
