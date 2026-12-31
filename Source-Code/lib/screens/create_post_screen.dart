import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../core/app_constants.dart';
import '../providers/community_provider.dart';
import '../widgets/category_icon.dart';
import '../widgets/responsive_body.dart';

/// Form screen for publishing a new neighborhood post or help request.
class CreatePostScreen extends StatefulWidget {
  const CreatePostScreen({super.key});

  @override
  State<CreatePostScreen> createState() => _CreatePostScreenState();
}

class _CreatePostScreenState extends State<CreatePostScreen> {
  final _formKey = GlobalKey<FormState>();
  final _titleController = TextEditingController();
  final _locationController = TextEditingController();
  final _descriptionController = TextEditingController();

  late String _selectedCategory = AppConstants.categories[1];

  @override
  void dispose() {
    _titleController.dispose();
    _locationController.dispose();
    _descriptionController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;

    await context.read<CommunityProvider>().addPost(
          title: _titleController.text,
          description: _descriptionController.text,
          category: _selectedCategory,
          location: _locationController.text,
        );

    if (!mounted) return;
    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    final postCategories = AppConstants.categories.where((c) => c != 'All').toList();
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Scaffold(
      appBar: AppBar(
        title: Text('Share with Community', style: theme.textTheme.titleLarge),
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
                      Row(
                        children: [
                          Icon(Icons.campaign_rounded, color: colorScheme.primary),
                          const SizedBox(width: 8),
                          Text('Post Details', style: theme.textTheme.titleMedium),
                        ],
                      ),
                      const SizedBox(height: 16),
                      TextFormField(
                        controller: _titleController,
                        decoration: const InputDecoration(
                          labelText: 'Title',
                          prefixIcon: Icon(Icons.title_rounded),
                          hintText: 'e.g., Need 2 volunteers for book sorting',
                        ),
                        validator: (value) => (value == null || value.trim().isEmpty)
                            ? 'Please enter a title'
                            : null,
                      ),
                      const SizedBox(height: 14),
                      DropdownButtonFormField<String>(
                        initialValue: _selectedCategory,
                        decoration: const InputDecoration(
                          labelText: 'Category',
                          prefixIcon: Icon(Icons.category_rounded),
                        ),
                        items: postCategories
                            .map(
                              (cat) => DropdownMenuItem<String>(
                                value: cat,
                                child: Row(
                                  children: [
                                    Icon(categoryIconFor(cat),
                                        size: 18, color: colorScheme.primary),
                                    const SizedBox(width: 8),
                                    Text(cat),
                                  ],
                                ),
                              ),
                            )
                            .toList(),
                        onChanged: (value) {
                          if (value != null) setState(() => _selectedCategory = value);
                        },
                      ),
                      const SizedBox(height: 14),
                      TextFormField(
                        controller: _locationController,
                        decoration: const InputDecoration(
                          labelText: 'Neighborhood / Venue',
                          prefixIcon: Icon(Icons.place_rounded),
                          hintText: 'e.g., Cedar Street Library',
                        ),
                        validator: (value) => (value == null || value.trim().isEmpty)
                            ? 'Please enter a location'
                            : null,
                      ),
                      const SizedBox(height: 14),
                      TextFormField(
                        controller: _descriptionController,
                        maxLines: 4,
                        decoration: const InputDecoration(
                          labelText: 'Details',
                          alignLabelWithHint: true,
                          hintText:
                              'Share times, items needed, or how neighbors can help...',
                        ),
                        validator: (value) => (value == null || value.trim().length < 10)
                            ? 'Please add at least 10 characters'
                            : null,
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 18),
              FilledButton.icon(
                onPressed: _submit,
                icon: const Icon(Icons.send_rounded),
                label: const Text('Publish Post'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
