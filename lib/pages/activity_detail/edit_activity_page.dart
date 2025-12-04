import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:image_picker/image_picker.dart';
import 'dart:io';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:cached_network_image/cached_network_image.dart';
import '../../config/theme.dart';
import '../../models/activity_model.dart';
import '../../providers/activity_provider.dart';
import '../../providers/category_provider.dart';
import '../../providers/tag_provider.dart';
import '../../utils/validators.dart';
import '../../constants/app_constants.dart';

class EditActivityPage extends ConsumerStatefulWidget {
  final ActivityModel activity;

  const EditActivityPage({super.key, required this.activity});

  @override
  ConsumerState<EditActivityPage> createState() => _EditActivityPageState();
}

class _EditActivityPageState extends ConsumerState<EditActivityPage> {
  final _formKey = GlobalKey<FormState>();
  late TextEditingController _titleController;
  late TextEditingController _descriptionController;
  late TextEditingController _locationController;
  late TextEditingController _durationController;

  int? _selectedCategoryId;
  List<int> _selectedTagIds = [];
  int _moodScore = 3;
  
  // Image handling
  List<String> _existingImageUrls = [];
  List<XFile> _newImages = [];
  bool _isUploading = false;

  final ImagePicker _picker = ImagePicker();

  @override
  void initState() {
    super.initState();
    _initializeControllers();
    _loadInitialData();
  }

  void _initializeControllers() {
    _titleController = TextEditingController(text: widget.activity.title);
    _descriptionController = TextEditingController(text: widget.activity.description);
    _locationController = TextEditingController(text: widget.activity.location.name);
    _durationController = TextEditingController(
      text: widget.activity.metrics.duration?.toString() ?? '',
    );
    
    _selectedCategoryId = widget.activity.category?.id;
    _selectedTagIds = widget.activity.tags.map((t) => t.id).toList();
    _moodScore = widget.activity.metrics.mood ?? 3;
    _existingImageUrls = widget.activity.images.map((i) => i.imageUrl).toList();
  }

  void _loadInitialData() {
    Future.microtask(() {
      ref.read(categoryProvider.notifier).loadCategories();
      ref.read(tagProvider.notifier).loadTags();
    });
  }

  @override
  void dispose() {
    _titleController.dispose();
    _descriptionController.dispose();
    _locationController.dispose();
    _durationController.dispose();
    super.dispose();
  }

  Future<void> _pickImages() async {
    int totalImages = _existingImageUrls.length + _newImages.length;
    if (totalImages >= AppConstants.maxImagesPerActivity) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Maximum ${AppConstants.maxImagesPerActivity} images allowed'),
          backgroundColor: AppTheme.warningColor,
        ),
      );
      return;
    }

    final List<XFile> images = await _picker.pickMultiImage();
    if (images.isNotEmpty) {
      List<String> errors = [];
      List<XFile> validImages = [];

      for (var image in images) {
        // Check size
        final size = await image.length();
        if (size > AppConstants.maxImageSize) {
          errors.add('Image too large: ${(size / 1024 / 1024).toStringAsFixed(2)}MB. Max 5MB.');
          continue;
        }

        // Check extension
        final ext = image.name.split('.').last.toLowerCase();
        if (!AppConstants.allowedImageTypes.contains(ext)) {
          errors.add('Invalid format: $ext. Only JPG & PNG allowed.');
          continue;
        }

        validImages.add(image);
      }

      if (errors.isNotEmpty && mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(errors.join('\n')),
            backgroundColor: AppTheme.errorColor,
            duration: const Duration(seconds: 4),
          ),
        );
      }

      setState(() {
        for (var image in validImages) {
          if (_existingImageUrls.length + _newImages.length < AppConstants.maxImagesPerActivity) {
            _newImages.add(image);
          }
        }
      });
    }
  }

  void _removeExistingImage(int index) {
    setState(() {
      _existingImageUrls.removeAt(index);
    });
  }

  void _removeNewImage(int index) {
    setState(() {
      _newImages.removeAt(index);
    });
  }

  Future<void> _handleSubmit() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isUploading = true);

    try {
      // 1. Upload new images
      List<String> newUploadedUrls = [];
      if (_newImages.isNotEmpty) {
        for (var imageFile in _newImages) {
          final imageUrl = await ref.read(activityProvider.notifier).uploadImage(imageFile);
          newUploadedUrls.add(imageUrl);
        }
      }

      // 2. Combine all images
      final allImageUrls = [..._existingImageUrls, ...newUploadedUrls];

      // 3. Update Activity
      await ref.read(activityProvider.notifier).updateActivity(
            id: widget.activity.id,
            title: _titleController.text.trim(),
            description: _descriptionController.text.trim(),
            categoryId: _selectedCategoryId,
            locationName: _locationController.text.trim(),
            durationMinutes: _durationController.text.isNotEmpty
                ? int.tryParse(_durationController.text)
                : null,
            moodScore: _moodScore,
            tagIds: _selectedTagIds,
            imageUrls: allImageUrls,
          );

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Activity updated successfully!'),
            backgroundColor: AppTheme.successColor,
          ),
        );
        Navigator.pop(context); // Go back to details
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(e.toString()),
            backgroundColor: AppTheme.errorColor,
          ),
        );
      }
    } finally {
      if (mounted) {
        setState(() => _isUploading = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final categoryState = ref.watch(categoryProvider);
    final tagState = ref.watch(tagProvider);
    final activityState = ref.watch(activityProvider);

    return Scaffold(
      appBar: AppBar(
        title: Text(
          'Edit Activity',
          style: GoogleFonts.inter(fontWeight: FontWeight.w600),
        ),
        actions: [
          TextButton(
            onPressed: activityState.isLoading || _isUploading ? null : _handleSubmit,
            child: Text(
              'Update',
              style: GoogleFonts.inter(
                color: AppTheme.primaryColor,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(AppTheme.spacingMd),
          children: [
            // Title Field
            TextFormField(
              controller: _titleController,
              decoration: const InputDecoration(
                labelText: 'Title *',
                prefixIcon: Icon(Icons.title),
              ),
              textInputAction: TextInputAction.next,
              validator: (value) => Validators.required(value, fieldName: 'Title'),
            ),
            const SizedBox(height: AppTheme.spacingMd),

            // Description Field
            TextFormField(
              controller: _descriptionController,
              decoration: const InputDecoration(
                labelText: 'Description',
                prefixIcon: Icon(Icons.description),
                alignLabelWithHint: true,
              ),
              maxLines: 4,
              textInputAction: TextInputAction.newline,
            ),
            const SizedBox(height: AppTheme.spacingMd),

            // Category Dropdown
            DropdownButtonFormField<int>(
              value: _selectedCategoryId,
              decoration: const InputDecoration(
                labelText: 'Category',
                prefixIcon: Icon(Icons.category),
              ),
              items: categoryState.categories.map((category) {
                return DropdownMenuItem(
                  value: category.id,
                  child: Row(
                    children: [
                      Icon(
                        Icons.category,
                        color: Color(int.parse(category.color)),
                        size: 20,
                      ),
                      const SizedBox(width: 8),
                      Text(category.name),
                    ],
                  ),
                );
              }).toList(),
              onChanged: (value) {
                setState(() => _selectedCategoryId = value);
              },
            ),
            const SizedBox(height: AppTheme.spacingMd),

            // Tags Selection
            Text(
              'Tags',
              style: GoogleFonts.inter(
                fontSize: 16,
                fontWeight: FontWeight.w500,
              ),
            ),
            const SizedBox(height: AppTheme.spacingSm),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: tagState.tags.map((tag) {
                final isSelected = _selectedTagIds.contains(tag.id);
                return FilterChip(
                  label: Text(tag.name),
                  selected: isSelected,
                  onSelected: (selected) {
                    setState(() {
                      if (selected) {
                        _selectedTagIds.add(tag.id);
                      } else {
                        _selectedTagIds.remove(tag.id);
                      }
                    });
                  },
                  selectedColor: AppTheme.primaryColor.withOpacity(0.2),
                  checkmarkColor: AppTheme.primaryColor,
                );
              }).toList(),
            ),
            const SizedBox(height: AppTheme.spacingMd),

            // Location Field
            TextFormField(
              controller: _locationController,
              decoration: const InputDecoration(
                labelText: 'Location',
                prefixIcon: Icon(Icons.location_on),
              ),
              textInputAction: TextInputAction.next,
            ),
            const SizedBox(height: AppTheme.spacingMd),

            // Duration Field
            TextFormField(
              controller: _durationController,
              decoration: const InputDecoration(
                labelText: 'Duration (minutes)',
                prefixIcon: Icon(Icons.timer),
              ),
              keyboardType: TextInputType.number,
              textInputAction: TextInputAction.done,
            ),
            const SizedBox(height: AppTheme.spacingMd),

            // Mood Slider
            Text(
              'Mood: ${AppConstants.moodEmojis[_moodScore]} ${AppConstants.moodLabels[_moodScore]}',
              style: GoogleFonts.inter(
                fontSize: 16,
                fontWeight: FontWeight.w500,
              ),
            ),
            Slider(
              value: _moodScore.toDouble(),
              min: 1,
              max: 5,
              divisions: 4,
              label: AppConstants.moodEmojis[_moodScore],
              onChanged: (value) {
                setState(() => _moodScore = value.toInt());
              },
            ),
            const SizedBox(height: AppTheme.spacingMd),

            // Images Section
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Photos (${_existingImageUrls.length + _newImages.length}/${AppConstants.maxImagesPerActivity})',
                  style: GoogleFonts.inter(
                    fontSize: 16,
                    fontWeight: FontWeight.w500,
                  ),
                ),
                ElevatedButton.icon(
                  onPressed: _pickImages,
                  icon: const Icon(Icons.add_photo_alternate),
                  label: const Text('Add Photos'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppTheme.secondaryColor,
                  ),
                ),
              ],
            ),
            const SizedBox(height: AppTheme.spacingSm),

            // Image Grid
            if (_existingImageUrls.isNotEmpty || _newImages.isNotEmpty)
              GridView.builder(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 3,
                  crossAxisSpacing: 8,
                  mainAxisSpacing: 8,
                ),
                itemCount: _existingImageUrls.length + _newImages.length,
                itemBuilder: (context, index) {
                  // Determine if this is an existing image or a new one
                  final isExisting = index < _existingImageUrls.length;
                  
                  Widget imageWidget;
                  if (isExisting) {
                    imageWidget = CachedNetworkImage(
                      imageUrl: _existingImageUrls[index],
                      fit: BoxFit.cover,
                      width: double.infinity,
                      height: double.infinity,
                      placeholder: (context, url) => Container(
                        color: Colors.grey[200],
                        child: const Center(child: CircularProgressIndicator()),
                      ),
                      errorWidget: (context, url, error) => const Icon(Icons.error),
                    );
                  } else {
                    final newIndex = index - _existingImageUrls.length;
                    imageWidget = kIsWeb
                        ? Image.network(
                            _newImages[newIndex].path,
                            fit: BoxFit.cover,
                            width: double.infinity,
                            height: double.infinity,
                          )
                        : Image.file(
                            File(_newImages[newIndex].path),
                            fit: BoxFit.cover,
                            width: double.infinity,
                            height: double.infinity,
                          );
                  }

                  return Stack(
                    children: [
                      ClipRRect(
                        borderRadius: BorderRadius.circular(8),
                        child: imageWidget,
                      ),
                      Positioned(
                        top: 4,
                        right: 4,
                        child: GestureDetector(
                          onTap: () {
                            if (isExisting) {
                              _removeExistingImage(index);
                            } else {
                              _removeNewImage(index - _existingImageUrls.length);
                            }
                          },
                          child: Container(
                            padding: const EdgeInsets.all(4),
                            decoration: BoxDecoration(
                              color: Colors.black54,
                              shape: BoxShape.circle,
                            ),
                            child: const Icon(
                              Icons.close,
                              color: Colors.white,
                              size: 16,
                            ),
                          ),
                        ),
                      ),
                      if (index == 0)
                        Positioned(
                          bottom: 4,
                          left: 4,
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 6,
                              vertical: 2,
                            ),
                            decoration: BoxDecoration(
                              color: AppTheme.primaryColor,
                              borderRadius: BorderRadius.circular(4),
                            ),
                            child: Text(
                              'Cover',
                              style: GoogleFonts.inter(
                                color: Colors.white,
                                fontSize: 10,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                        ),
                    ],
                  );
                },
              ),

            const SizedBox(height: AppTheme.spacingXl),

            // Submit Button
            if (_isUploading)
              const Center(child: CircularProgressIndicator())
            else
              ElevatedButton(
                onPressed: activityState.isLoading ? null : _handleSubmit,
                style: ElevatedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(vertical: 16),
                ),
                child: activityState.isLoading
                    ? const SizedBox(
                        height: 20,
                        width: 20,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                        ),
                      )
                    : Text(
                        'Update Activity',
                        style: GoogleFonts.inter(
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
              ),
          ],
        ),
      ),
    );
  }
}