import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:image_picker/image_picker.dart';

import 'package:baloch_vehicle_service/src/widgets/widgets.dart';
import 'package:baloch_vehicle_service/src/providers/providers.dart';
import 'package:baloch_vehicle_service/src/models/vehicle_model.dart';
import 'package:baloch_vehicle_service/src/constants/app_constants.dart';

class AddVehicleScreen extends ConsumerStatefulWidget {
  const AddVehicleScreen({super.key, this.vehicleId});
  final String? vehicleId;

  @override
  ConsumerState<AddVehicleScreen> createState() => _AddVehicleScreenState();
}

class _AddVehicleScreenState extends ConsumerState<AddVehicleScreen> {
  final _formKey = GlobalKey<FormState>();
  final _brandController = TextEditingController();
  final _modelController = TextEditingController();
  final _regController = TextEditingController();
  final _mileageController = TextEditingController();
  final _yearController = TextEditingController();
  final _colorController = TextEditingController();
  final _notesController = TextEditingController();

  String? _vehicleType;
  String? _fuelType;
  XFile? _pickedImage;
  String? _existingImageUrl;
  bool _isLoading = false;
  String? _errorMessage;

  bool get _isEditing => widget.vehicleId != null;

  @override
  void initState() {
    super.initState();
    if (_isEditing) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        _loadExistingVehicle();
      });
    }
  }

  Future<void> _loadExistingVehicle() async {
    final result = await ref
        .read(vehicleStateProvider.notifier)
        .getVehicle(widget.vehicleId!);
    final vehicle = result.dataOrNull;
    if (!mounted || vehicle == null) return;
    setState(() {
      _brandController.text = vehicle.brand;
      _modelController.text = vehicle.model;
      _regController.text = vehicle.registrationNumber;
      _mileageController.text = vehicle.currentMileage.toString();
      _yearController.text = vehicle.manufacturingYear.toString();
      _colorController.text = vehicle.color ?? '';
      _notesController.text = vehicle.notes ?? '';
      _vehicleType = vehicle.vehicleType;
      _fuelType = vehicle.fuelType;
      _existingImageUrl = vehicle.imageUrl;
    });
  }

  @override
  void dispose() {
    _brandController.dispose();
    _modelController.dispose();
    _regController.dispose();
    _mileageController.dispose();
    _yearController.dispose();
    _colorController.dispose();
    _notesController.dispose();
    super.dispose();
  }

  Future<void> _pickImage() async {
    var picker = ImagePicker();
    var picked = await picker.pickImage(
        source: ImageSource.gallery,
        maxWidth: 1024,
        maxHeight: 1024,
        imageQuality: 80);
    if (picked != null) {
      setState(() => _pickedImage = picked);
    }
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    if (_vehicleType == null || _fuelType == null) {
      setState(
          () => _errorMessage = 'Please select vehicle type and fuel type');
      return;
    }

    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    var user = ref.read(currentUserProvider);
    if (user == null) {
      setState(() {
        _isLoading = false;
        _errorMessage = 'Not authenticated';
      });
      return;
    }

    var formData = VehicleFormData(
      vehicleType: _vehicleType,
      brand: _brandController.text.trim(),
      model: _modelController.text.trim(),
      manufacturingYear: int.tryParse(_yearController.text),
      registrationNumber: _regController.text.trim(),
      fuelType: _fuelType,
      currentMileage: int.tryParse(_mileageController.text) ?? 0,
      imageUrl: _pickedImage?.path,
      imageBytes:
          _pickedImage == null ? null : await _pickedImage!.readAsBytes(),
      color: _colorController.text.trim().isEmpty
          ? null
          : _colorController.text.trim(),
      notes: _notesController.text.trim().isEmpty
          ? null
          : _notesController.text.trim(),
    );

    var notifier = ref.read(vehicleStateProvider.notifier);
    var result = _isEditing
        ? await notifier.updateVehicle(widget.vehicleId!, formData)
        : await notifier.addVehicle(formData, user.id);

    if (!mounted) return;
    result.when(
      success: (_) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(
            content: Text(_isEditing ? 'Vehicle updated' : 'Vehicle added')));
        context.go('/vehicles');
      },
      failure: (e) => setState(() {
        _errorMessage = e.message;
        _isLoading = false;
      }),
    );
  }

  @override
  Widget build(BuildContext context) {
    var theme = Theme.of(context);
    return Scaffold(
      appBar: AppBar(title: Text(_isEditing ? 'Edit Vehicle' : 'Add Vehicle')),
      body: SafeArea(
        child: Form(
          key: _formKey,
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // Image picker
                GestureDetector(
                  onTap: _pickImage,
                  child: Container(
                    height: 180,
                    decoration: BoxDecoration(
                      color: theme.colorScheme.surfaceContainerLow,
                      borderRadius: BorderRadius.circular(12),
                      border:
                          Border.all(color: theme.colorScheme.outlineVariant),
                    ),
                    child: _pickedImage != null
                        ? FutureBuilder(
                            future: _pickedImage!.readAsBytes(),
                            builder: (context, snapshot) {
                              if (snapshot.hasData) {
                                return ClipRRect(
                                  borderRadius: BorderRadius.circular(12),
                                  child: Image.memory(
                                    snapshot.data!,
                                    fit: BoxFit.cover,
                                    width: double.infinity,
                                    height: 180,
                                  ),
                                );
                              }
                              return const Center(
                                child: CircularProgressIndicator(),
                              );
                            },
                          )
                        : _existingImageUrl != null &&
                                _existingImageUrl!.isNotEmpty
                            ? ClipRRect(
                                borderRadius: BorderRadius.circular(12),
                                child: Image.network(
                                  _existingImageUrl!,
                                  fit: BoxFit.cover,
                                  width: double.infinity,
                                  height: 180,
                                ),
                              )
                            : Column(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Icon(Icons.add_photo_alternate_outlined,
                                      size: 48,
                                      color:
                                          theme.colorScheme.onSurfaceVariant),
                                  const SizedBox(height: 8),
                                  Text('Tap to add photo',
                                      style: theme.textTheme.bodyMedium
                                          ?.copyWith(
                                              color: theme.colorScheme
                                                  .onSurfaceVariant)),
                                ],
                              ),
                  ),
                ),
                const SizedBox(height: 20),
                // Vehicle Type
                DropdownButtonFormField<String>(
                  initialValue: _vehicleType,
                  decoration: const InputDecoration(labelText: 'Vehicle Type'),
                  items: AppConstants.vehicleTypes
                      .map((t) => DropdownMenuItem(value: t, child: Text(t)))
                      .toList(),
                  onChanged: (v) => setState(() => _vehicleType = v),
                  validator: (v) => v == null ? 'Required' : null,
                ),
                const SizedBox(height: 16),
                // Brand
                CustomTextField(
                    label: 'Brand',
                    controller: _brandController,
                    validator: (v) =>
                        v == null || v.trim().isEmpty ? 'Required' : null),
                const SizedBox(height: 16),
                // Model
                CustomTextField(
                    label: 'Model',
                    controller: _modelController,
                    validator: (v) =>
                        v == null || v.trim().isEmpty ? 'Required' : null),
                const SizedBox(height: 16),
                // Year
                CustomTextField(
                    label: 'Manufacturing Year',
                    controller: _yearController,
                    keyboardType: TextInputType.number,
                    validator: (v) {
                      if (v == null || v.trim().isEmpty) return 'Required';
                      var y = int.tryParse(v);
                      if (y == null) return 'Invalid year';
                      if (y < 1900 || y > DateTime.now().year + 1) {
                        return 'Invalid year';
                      }
                      return null;
                    }),
                const SizedBox(height: 16),
                // Registration Number
                CustomTextField(
                    label: 'Registration Number',
                    controller: _regController,
                    validator: (v) =>
                        v == null || v.trim().isEmpty ? 'Required' : null),
                const SizedBox(height: 16),
                // Fuel Type
                DropdownButtonFormField<String>(
                  initialValue: _fuelType,
                  decoration: const InputDecoration(labelText: 'Fuel Type'),
                  items: AppConstants.fuelTypes
                      .map((t) => DropdownMenuItem(value: t, child: Text(t)))
                      .toList(),
                  onChanged: (v) => setState(() => _fuelType = v),
                  validator: (v) => v == null ? 'Required' : null,
                ),
                const SizedBox(height: 16),
                // Mileage
                CustomTextField(
                    label: 'Current Mileage (km)',
                    controller: _mileageController,
                    keyboardType: TextInputType.number,
                    validator: (v) {
                      if (v == null || v.trim().isEmpty) return 'Required';
                      if (int.tryParse(v) == null) return 'Invalid number';
                      return null;
                    }),
                const SizedBox(height: 16),
                // Color
                CustomTextField(
                    label: 'Color (optional)', controller: _colorController),
                const SizedBox(height: 16),
                // Notes
                CustomTextField(
                    label: 'Notes (optional)',
                    controller: _notesController,
                    maxLines: 3),
                const SizedBox(height: 24),
                if (_errorMessage != null) ...[
                  Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                          color: theme.colorScheme.errorContainer
                              .withValues(alpha: 0.3),
                          borderRadius: BorderRadius.circular(8)),
                      child: Text(_errorMessage!,
                          style: theme.textTheme.bodySmall
                              ?.copyWith(color: theme.colorScheme.error))),
                  const SizedBox(height: 16),
                ],
                PrimaryButton(
                    label: _isEditing ? 'Update Vehicle' : 'Add Vehicle',
                    isLoading: _isLoading,
                    onPressed: _isLoading ? null : _submit),
                const SizedBox(height: 24),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
