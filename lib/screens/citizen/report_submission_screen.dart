import 'dart:typed_data';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:provider/provider.dart';
import 'package:uuid/uuid.dart';
import '../../models/report_model.dart';
import '../../providers/auth_provider.dart';
import '../../services/firestore_service.dart';
import '../../services/location_service.dart';
import '../../services/storage_service.dart';
import '../../theme/app_colors.dart';
import '../../utilities/app_mode.dart';
import '../../utilities/demo_data.dart';
import '../../utilities/constants.dart';
import '../../utilities/helpers.dart';
import '../../utilities/validators.dart';
import '../../widgets/app_buttons.dart';

class ReportSubmissionScreen extends StatefulWidget {
  const ReportSubmissionScreen({super.key});

  @override
  State<ReportSubmissionScreen> createState() => _ReportSubmissionScreenState();
}

class _ReportSubmissionScreenState extends State<ReportSubmissionScreen> {
  final _formKey = GlobalKey<FormState>();
  final _titleController = TextEditingController();
  final _descriptionController = TextEditingController();
  final _latController = TextEditingController();
  final _lngController = TextEditingController();
  final _addressController = TextEditingController();

  String _category = AppConstants.categories.first;
  XFile? _image;
  Uint8List? _imageBytes;
  bool _loading = false;
  bool _gettingLocation = false;

  final _picker = ImagePicker();
  final _locationService = LocationService();
  final _storageService = StorageService();

  @override
  void dispose() {
    _titleController.dispose();
    _descriptionController.dispose();
    _latController.dispose();
    _lngController.dispose();
    _addressController.dispose();
    super.dispose();
  }

  Future<void> _pickImage(ImageSource source) async {
    try {
      final picked = await _picker.pickImage(source: source, maxWidth: 1600, imageQuality: 80);
      if (picked == null) return;
      final bytes = await picked.readAsBytes();
      if (bytes.length > AppConstants.maxImageSizeBytes) {
        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Image is too large. Please choose an image under 5 MB.')),
        );
        return;
      }
      final ext = picked.name.split('.').last.toLowerCase();
      const allowed = ['jpg', 'jpeg', 'png', 'webp', 'heic'];
      if (!allowed.contains(ext) && !picked.name.contains('.')) {
        // Some camera captures may not include extension; allow if bytes exist.
      } else if (!allowed.contains(ext)) {
        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Unsupported image type. Please use JPG, PNG, or WEBP.')),
        );
        return;
      }
      setState(() {
        _image = picked;
        _imageBytes = bytes;
      });
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Could not pick image: $e')));
    }
  }

  Future<void> _getLocation() async {
    setState(() => _gettingLocation = true);
    try {
      final pos = await _locationService.getCurrentPosition();
      _latController.text = pos.latitude.toStringAsFixed(6);
      _lngController.text = pos.longitude.toStringAsFixed(6);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Location captured successfully.'), backgroundColor: AppColors.success),
        );
      }
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(e.toString().replaceFirst('Exception: ', '')), backgroundColor: AppColors.error),
      );
    } finally {
      if (mounted) setState(() => _gettingLocation = false);
    }
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    if (_image == null || _imageBytes == null) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Please add a photo of the issue.')));
      return;
    }
    final lat = double.tryParse(_latController.text.trim());
    final lng = double.tryParse(_lngController.text.trim());
    if (lat == null || lng == null) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Please capture a valid GPS location.')));
      return;
    }

    final user = context.read<AuthProvider>().profile;
    if (user == null) return;

    setState(() => _loading = true);
    try {
      final reportId = const Uuid().v4();
      final ext = _image!.name.contains('.') ? _image!.name.split('.').last.toLowerCase() : 'jpg';
      String imageUrl = '';
      if (AppMode.isDemo) {
        imageUrl = ''; // no storage in demo
      } else {
        imageUrl = await _storageService.uploadReportImageBytes(
          bytes: _imageBytes!,
          reportId: reportId,
          extension: ext,
        );
      }

      final report = ReportModel(
        id: reportId,
        citizenId: user.uid,
        citizenName: user.name,
        title: _titleController.text.trim(),
        description: _descriptionController.text.trim(),
        category: _category,
        imageUrl: imageUrl,
        latitude: lat,
        longitude: lng,
        addressNote: _addressController.text.trim().isEmpty ? null : _addressController.text.trim(),
        createdAt: DateTime.now(),
        status: AppConstants.statusPending,
      );

      if (AppMode.isDemo) {
        DemoData.reports.insert(0, report);
      } else {
        await ReportCreateHelper.createWithId(reportId, report);
        await _notifyAdmins(reportId, report.title);
      }

      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Report submitted successfully.'), backgroundColor: AppColors.success),
      );
      Navigator.of(context).pop();
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(Helpers.friendlyError(e)), backgroundColor: AppColors.error),
      );
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  Future<void> _notifyAdmins(String reportId, String title) async {
    try {
      await AdminNotifyHelper.notifyAdmins(reportId: reportId, title: title);
    } catch (_) {
      // Best-effort notification.
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Report an Issue')),
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 760),
              child: Form(
                key: _formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    const Text('Report an accessibility barrier', style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold)),
                    const SizedBox(height: 6),
                    const Text('Provide clear details so the responsible authority can take action.',
                        style: TextStyle(color: AppColors.textSecondary)),
                    const SizedBox(height: 20),
                    TextFormField(
                      controller: _titleController,
                      decoration: const InputDecoration(labelText: 'Obstacle title', hintText: 'e.g. Broken ramp near bus stop'),
                      validator: (v) => Validators.minLength(v, 5, fieldName: 'Title'),
                    ),
                    const SizedBox(height: 16),
                    DropdownButtonFormField<String>(
                      value: _category,
                      decoration: const InputDecoration(labelText: 'Category'),
                      items: AppConstants.categories.map((c) => DropdownMenuItem(value: c, child: Text(c))).toList(),
                      onChanged: (v) => setState(() => _category = v ?? _category),
                    ),
                    const SizedBox(height: 16),
                    TextFormField(
                      controller: _descriptionController,
                      maxLines: 4,
                      decoration: const InputDecoration(
                        labelText: 'Description',
                        hintText: 'Describe the barrier and how it affects accessibility...',
                        alignLabelWithHint: true,
                      ),
                      validator: (v) => Validators.minLength(v, 10, fieldName: 'Description'),
                    ),
                    const SizedBox(height: 20),
                    const Text('Photo', style: TextStyle(fontWeight: FontWeight.w600)),
                    const SizedBox(height: 8),
                    _buildImagePicker(),
                    const SizedBox(height: 20),
                    const Text('Location', style: TextStyle(fontWeight: FontWeight.w600)),
                    const SizedBox(height: 8),
                    Row(
                      children: [
                        Expanded(
                          child: TextFormField(
                            controller: _latController,
                            keyboardType: const TextInputType.numberWithOptions(decimal: true, signed: true),
                            decoration: const InputDecoration(labelText: 'Latitude'),
                            validator: (v) => Validators.requiredField(v, fieldName: 'Latitude'),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: TextFormField(
                            controller: _lngController,
                            keyboardType: const TextInputType.numberWithOptions(decimal: true, signed: true),
                            decoration: const InputDecoration(labelText: 'Longitude'),
                            validator: (v) => Validators.requiredField(v, fieldName: 'Longitude'),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 10),
                    Align(
                      alignment: Alignment.centerLeft,
                      child: OutlinedButton.icon(
                        onPressed: _gettingLocation ? null : _getLocation,
                        icon: _gettingLocation
                            ? const SizedBox(width: 16, height: 16, child: CircularProgressIndicator(strokeWidth: 2))
                            : const Icon(Icons.my_location),
                        label: Text(_gettingLocation ? 'Getting location...' : 'Use current location'),
                      ),
                    ),
                    const SizedBox(height: 12),
                    TextFormField(
                      controller: _addressController,
                      decoration: const InputDecoration(
                        labelText: 'Location note (optional)',
                        hintText: 'Nearby landmark or address',
                        prefixIcon: Icon(Icons.place_outlined),
                      ),
                    ),
                    const SizedBox(height: 28),
                    PrimaryButton(label: 'Submit Report', onPressed: _submit, isLoading: _loading, icon: Icons.send),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildImagePicker() {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        border: Border.all(color: AppColors.border),
        borderRadius: BorderRadius.circular(12),
      ),
      padding: const EdgeInsets.all(12),
      child: Column(
        children: [
          if (_imageBytes != null)
            Stack(
              children: [
                ClipRRect(
                  borderRadius: BorderRadius.circular(10),
                  child: Image.memory(_imageBytes!, height: 220, width: double.infinity, fit: BoxFit.cover),
                ),
                Positioned(
                  top: 8,
                  right: 8,
                  child: CircleAvatar(
                    backgroundColor: Colors.black54,
                    child: IconButton(
                      icon: const Icon(Icons.close, color: Colors.white),
                      onPressed: () => setState(() {
                        _image = null;
                        _imageBytes = null;
                      }),
                    ),
                  ),
                ),
              ],
            )
          else
            Container(
              height: 180,
              width: double.infinity,
              decoration: BoxDecoration(
                color: AppColors.primaryLight,
                borderRadius: BorderRadius.circular(10),
              ),
              child: const Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.add_a_photo_outlined, size: 48, color: AppColors.primary),
                  SizedBox(height: 8),
                  Text('Add a photo of the barrier', style: TextStyle(color: AppColors.textSecondary)),
                ],
              ),
            ),
          const SizedBox(height: 12),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              OutlinedButton.icon(
                onPressed: () => _pickImage(ImageSource.camera),
                icon: const Icon(Icons.camera_alt_outlined),
                label: const Text('Camera'),
              ),
              OutlinedButton.icon(
                onPressed: () => _pickImage(ImageSource.gallery),
                icon: const Icon(Icons.photo_library_outlined),
                label: const Text('Gallery'),
              ),
              if (_imageBytes != null)
                TextButton.icon(
                  onPressed: () => _pickImage(ImageSource.gallery),
                  icon: const Icon(Icons.swap_horiz),
                  label: const Text('Replace'),
                ),
            ],
          ),
        ],
      ),
    );
  }
}

class ReportCreateHelper {
  static Future<void> createWithId(String id, ReportModel report) async {
    final db = FirebaseFirestore.instance;
    await db.collection(AppConstants.reportsCollection).doc(id).set({
      'citizenId': report.citizenId,
      'citizenName': report.citizenName,
      'title': report.title,
      'description': report.description,
      'category': report.category,
      'imageUrl': report.imageUrl,
      'latitude': report.latitude,
      'longitude': report.longitude,
      'addressNote': report.addressNote,
      'createdAt': FieldValue.serverTimestamp(),
      'status': AppConstants.statusPending,
      'assignedDepartmentId': null,
      'assignedDepartmentName': null,
      'assignedAuthorityId': null,
      'assignedAuthorityName': null,
      'resolutionComments': null,
      'updatedAt': FieldValue.serverTimestamp(),
      'lastUpdatedBy': report.citizenId,
    });
    await db.collection(AppConstants.reportsCollection).doc(id).collection('statusHistory').add({
      'status': AppConstants.statusPending,
      'actorId': report.citizenId,
      'note': 'Report submitted.',
      'createdAt': FieldValue.serverTimestamp(),
    });
  }
}

class AdminNotifyHelper {
  static Future<void> notifyAdmins({required String reportId, required String title}) async {
    final db = FirebaseFirestore.instance;
    final admins = await db.collection(AppConstants.usersCollection).where('role', isEqualTo: AppConstants.roleAdmin).get();
    for (final doc in admins.docs) {
      await db.collection(AppConstants.notificationsCollection).add({
        'userId': doc.id,
        'title': 'New report submitted',
        'message': 'A new accessibility report was submitted: $title',
        'type': 'report_submitted',
        'reportId': reportId,
        'isRead': false,
        'createdAt': FieldValue.serverTimestamp(),
      });
    }
  }
}



