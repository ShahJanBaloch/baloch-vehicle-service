// Form Widgets

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:formz/formz.dart';
import 'package:image_picker/image_picker.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:baloch_vehicle_service/src/constants/app_constants.dart';
import 'package:baloch_vehicle_service/src/utils/date_time_utils.dart';

// Form Field Wrapper
class FormFieldWrapper extends StatelessWidget {
  const FormFieldWrapper({
    super.key,
    required this.child,
    this.label,
    this.helperText,
    this.padding,
  });
  final Widget child;
  final String? label;
  final String? helperText;
  final EdgeInsetsGeometry? padding;

  @override
  Widget build(BuildContext context) {
    var theme = Theme.of(context);
    return Padding(
      padding: padding ?? const EdgeInsets.only(bottom: AppConstants.spacingMD),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (label != null) ...[
            Text(
              label!,
              style: theme.textTheme.labelLarge
                  ?.copyWith(fontWeight: FontWeight.w500),
            ),
            const SizedBox(height: AppConstants.spacingXS),
          ],
          child,
          if (helperText != null) ...[
            const SizedBox(height: AppConstants.spacingXS),
            Text(
              helperText!,
              style: theme.textTheme.bodySmall
                  ?.copyWith(color: theme.colorScheme.onSurfaceVariant),
            ),
          ],
        ],
      ),
    );
  }
}

// Dropdown Field
class CustomDropdown<T> extends StatelessWidget {
  const CustomDropdown({
    super.key,
    required this.label,
    this.hint,
    required this.value,
    required this.items,
    this.onChanged,
    this.validator,
    this.enabled = true,
    this.prefixIcon,
  });
  final String label;
  final String? hint;
  final T? value;
  final List<DropdownMenuItem<T>> items;
  final void Function(T?)? onChanged;
  final String? Function(T?)? validator;
  final bool enabled;
  final IconData? prefixIcon;

  @override
  Widget build(BuildContext context) {
    return FormFieldWrapper(
      label: label,
      child: DropdownButtonFormField<T>(
        initialValue: value,
        items: items,
        onChanged: enabled ? onChanged : null,
        validator: validator,
        decoration: InputDecoration(
          hintText: hint,
          prefixIcon: prefixIcon != null ? Icon(prefixIcon) : null,
        ),
        isExpanded: true,
      ),
    );
  }
}

// Date Picker Field
class DatePickerField extends StatelessWidget {
  const DatePickerField({
    super.key,
    required this.label,
    this.value,
    this.onChanged,
    this.firstDate,
    this.lastDate,
    this.validator,
    this.enabled = true,
    this.prefixIcon,
  });
  final String label;
  final DateTime? value;
  final void Function(DateTime?)? onChanged;
  final DateTime? firstDate;
  final DateTime? lastDate;
  final String? Function(DateTime?)? validator;
  final bool enabled;
  final IconData? prefixIcon;

  @override
  Widget build(BuildContext context) {
    var theme = Theme.of(context);
    return FormFieldWrapper(
      label: label,
      child: InkWell(
        onTap: enabled && onChanged != null
            ? () async {
                var picked = await showDatePicker(
                  context: context,
                  initialDate: value ?? DateTime.now(),
                  firstDate: firstDate ?? DateTime.now(),
                  lastDate: lastDate ??
                      DateTime.now().add(const Duration(days: 365 * 2)),
                  builder: (context, child) => Theme(
                    data: theme.copyWith(
                      colorScheme: theme.colorScheme.copyWith(
                        primary: theme.colorScheme.primary,
                      ),
                    ),
                    child: child!,
                  ),
                );
                if (picked != null) onChanged!(picked);
              }
            : null,
        child: InputDecorator(
          decoration: InputDecoration(
            hintText: 'Select date',
            prefixIcon: prefixIcon != null
                ? Icon(prefixIcon)
                : const Icon(Icons.calendar_today),
            suffixIcon: value != null
                ? IconButton(
                    icon: const Icon(Icons.clear),
                    onPressed: enabled ? () => onChanged?.call(null) : null,
                  )
                : null,
          ),
          child: Text(
            value != null ? DateTimeUtils.formatDate(value!) : '',
            style: theme.textTheme.bodyLarge?.copyWith(
              color: value != null
                  ? theme.colorScheme.onSurface
                  : theme.colorScheme.onSurfaceVariant,
            ),
          ),
        ),
      ),
    );
  }
}

// Time Picker Field
class TimePickerField extends StatelessWidget {
  const TimePickerField({
    super.key,
    required this.label,
    this.value,
    this.onChanged,
    this.validator,
    this.enabled = true,
    this.prefixIcon,
  });
  final String label;
  final TimeOfDay? value;
  final void Function(TimeOfDay?)? onChanged;
  final String? Function(TimeOfDay?)? validator;
  final bool enabled;
  final IconData? prefixIcon;

  @override
  Widget build(BuildContext context) {
    var theme = Theme.of(context);
    return FormFieldWrapper(
      label: label,
      child: InkWell(
        onTap: enabled && onChanged != null
            ? () async {
                var picked = await showTimePicker(
                  context: context,
                  initialTime: value ?? TimeOfDay.now(),
                  builder: (context, child) => Theme(
                    data: theme.copyWith(
                      colorScheme: theme.colorScheme.copyWith(
                        primary: theme.colorScheme.primary,
                      ),
                    ),
                    child: child!,
                  ),
                );
                if (picked != null) onChanged!(picked);
              }
            : null,
        child: InputDecorator(
          decoration: InputDecoration(
            hintText: 'Select time',
            prefixIcon: prefixIcon != null
                ? Icon(prefixIcon)
                : const Icon(Icons.access_time),
            suffixIcon: value != null
                ? IconButton(
                    icon: const Icon(Icons.clear),
                    onPressed: enabled ? () => onChanged?.call(null) : null,
                  )
                : null,
          ),
          child: Text(
            value != null ? value!.format(context) : '',
            style: theme.textTheme.bodyLarge?.copyWith(
              color: value != null
                  ? theme.colorScheme.onSurface
                  : theme.colorScheme.onSurfaceVariant,
            ),
          ),
        ),
      ),
    );
  }
}

// Multi-select Chip Field
class MultiSelectChips<T> extends StatelessWidget {
  const MultiSelectChips({
    super.key,
    required this.label,
    required this.selectedItems,
    required this.availableItems,
    required this.getLabel,
    required this.onChanged,
    this.enabled = true,
  });
  final String label;
  final List<T> selectedItems;
  final List<T> availableItems;
  final String Function(T) getLabel;
  final void Function(List<T>) onChanged;
  final bool enabled;

  @override
  Widget build(BuildContext context) {
    var theme = Theme.of(context);
    return FormFieldWrapper(
      label: label,
      child: Wrap(
        spacing: AppConstants.spacingSM,
        runSpacing: AppConstants.spacingSM,
        children: availableItems.map((item) {
          var isSelected = selectedItems.contains(item);
          return FilterChip(
            label: Text(getLabel(item)),
            selected: isSelected,
            onSelected: enabled
                ? (selected) {
                    var newList = List<T>.from(selectedItems);
                    if (selected) {
                      newList.add(item);
                    } else {
                      newList.remove(item);
                    }
                    onChanged(newList);
                  }
                : null,
            selectedColor: theme.colorScheme.primaryContainer,
            checkmarkColor: theme.colorScheme.primary,
            labelStyle: TextStyle(
              color: isSelected
                  ? theme.colorScheme.primary
                  : theme.colorScheme.onSurface,
              fontWeight: isSelected ? FontWeight.w600 : FontWeight.w400,
            ),
          );
        }).toList(),
      ),
    );
  }
}

// Image Picker Field
class ImagePickerField extends StatefulWidget {
  const ImagePickerField({
    super.key,
    required this.label,
    this.imageUrl,
    required this.onImageChanged,
    this.enabled = true,
    this.height = 150,
    this.width,
  });
  final String label;
  final String? imageUrl;
  final void Function(String?) onImageChanged;
  final bool enabled;
  final double height;
  final double? width;

  @override
  State<ImagePickerField> createState() => _ImagePickerFieldState();
}

class _ImagePickerFieldState extends State<ImagePickerField> {
  final ImagePicker _picker = ImagePicker();
  XFile? _pickedFile;

  Future<void> _pickImage() async {
    if (!widget.enabled) return;

    var source = await showModalBottomSheet<ImageSource>(
      context: context,
      builder: (context) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: const Icon(Icons.camera_alt),
              title: const Text('Camera'),
              onTap: () => Navigator.pop(context, ImageSource.camera),
            ),
            ListTile(
              leading: const Icon(Icons.photo_library),
              title: const Text('Gallery'),
              onTap: () => Navigator.pop(context, ImageSource.gallery),
            ),
          ],
        ),
      ),
    );

    if (source != null) {
      var picked = await _picker.pickImage(
        source: source,
        maxWidth: 1024,
        maxHeight: 1024,
        imageQuality: 80,
      );
      if (picked != null) {
        setState(() => _pickedFile = picked);
        widget.onImageChanged(picked.path);
      }
    }
  }

  Future<void> _removeImage() async {
    setState(() => _pickedFile = null);
    widget.onImageChanged(null);
  }

  @override
  Widget build(BuildContext context) {
    var theme = Theme.of(context);
    var displayImage =
        _pickedFile != null || (widget.imageUrl?.isNotEmpty ?? false);

    return FormFieldWrapper(
      label: widget.label,
      child: GestureDetector(
        onTap: _pickImage,
        child: Container(
          height: widget.height,
          width: widget.width ?? double.infinity,
          decoration: BoxDecoration(
            color: theme.colorScheme.surfaceContainerHighest,
            borderRadius: BorderRadius.circular(AppConstants.radiusMD),
            border: Border.all(
              color: theme.colorScheme.outline,
            ),
          ),
          child: displayImage
              ? Stack(
                  fit: StackFit.expand,
                  children: [
                    ClipRRect(
                      borderRadius:
                          BorderRadius.circular(AppConstants.radiusMD),
                      child: _pickedFile != null
                          ? Image.network(
                              _pickedFile!.path,
                              fit: BoxFit.cover,
                            )
                          : CachedNetworkImage(
                              imageUrl: widget.imageUrl!,
                              fit: BoxFit.cover,
                              placeholder: (context, url) => const Center(
                                  child: CircularProgressIndicator()),
                              errorWidget: (context, url, error) =>
                                  const Icon(Icons.error),
                            ),
                    ),
                    Positioned(
                      top: AppConstants.spacingSM,
                      right: AppConstants.spacingSM,
                      child: CircleAvatar(
                        backgroundColor: theme.colorScheme.error,
                        radius: 16,
                        child: IconButton(
                          icon: const Icon(Icons.close,
                              size: 16, color: Colors.white),
                          onPressed: _removeImage,
                          padding: EdgeInsets.zero,
                        ),
                      ),
                    ),
                  ],
                )
              : Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(
                      Icons.add_photo_alternate_outlined,
                      size: 48,
                      color: theme.colorScheme.onSurfaceVariant,
                    ),
                    const SizedBox(height: AppConstants.spacingSM),
                    Text(
                      'Tap to add photo',
                      style: theme.textTheme.bodyMedium?.copyWith(
                        color: theme.colorScheme.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
        ),
      ),
    );
  }
}

// Formz Input Widget
class FormzInputWidget<T extends FormzInput> extends StatelessWidget {
  const FormzInputWidget({
    super.key,
    required this.input,
    required this.label,
    this.hint,
    required this.onChanged,
    this.keyboardType = TextInputType.text,
    this.obscureText = false,
    this.prefixIcon,
    this.suffixIcon,
    this.maxLines = 1,
  });
  final T input;
  final String label;
  final String? hint;
  final void Function(String) onChanged;
  final TextInputType keyboardType;
  final bool obscureText;
  final IconData? prefixIcon;
  final Widget? suffixIcon;
  final int maxLines;

  @override
  Widget build(BuildContext context) {
    var theme = Theme.of(context);
    var error = input.displayError;
    var errorText = error?.toString().split('.').last;

    return FormFieldWrapper(
      label: label,
      helperText: input.isPure
          ? hint
          : (errorText != null ? _getErrorMessage(errorText) : null),
      child: TextFormField(
        initialValue: input.value,
        keyboardType: keyboardType,
        obscureText: obscureText,
        maxLines: maxLines,
        onChanged: onChanged,
        decoration: InputDecoration(
          hintText: hint,
          prefixIcon: prefixIcon != null ? Icon(prefixIcon) : null,
          suffixIcon: suffixIcon,
          errorText: errorText != null ? _getErrorMessage(errorText) : null,
          filled: true,
          fillColor: errorText != null
              ? theme.colorScheme.errorContainer.withValues(alpha: 0.1)
              : theme.colorScheme.surface,
        ),
        style: theme.textTheme.bodyLarge,
      ),
    );
  }

  String _getErrorMessage(String error) {
    switch (error) {
      case 'invalid':
        return 'Invalid format';
      case 'tooShort':
        return 'Too short';
      case 'tooLong':
        return 'Too long';
      case 'empty':
        return 'This field is required';
      case 'mismatch':
        return 'Passwords do not match';
      case 'noUppercase':
        return 'Must contain uppercase letter';
      case 'noLowercase':
        return 'Must contain lowercase letter';
      case 'noDigit':
        return 'Must contain a number';
      case 'noSpecialChar':
        return 'Must contain special character';
      case 'invalidCharacters':
        return 'Invalid characters';
      case 'notANumber':
        return 'Must be a number';
      case 'negative':
        return 'Cannot be negative';
      case 'tooLarge':
        return 'Value too large';
      case 'tooOld':
        return 'Year too old';
      case 'futureYear':
        return 'Year cannot be in future';
      case 'invalidFormat':
        return 'Invalid format';
      default:
        return 'Invalid input';
    }
  }
}

// OTP Input Field
class OtpInputField extends StatefulWidget {
  const OtpInputField({
    super.key,
    this.length = 6,
    required this.onCompleted,
    this.onChanged,
    this.autoFocus = true,
  });
  final int length;
  final void Function(String) onCompleted;
  final void Function(String)? onChanged;
  final bool autoFocus;

  @override
  State<OtpInputField> createState() => _OtpInputFieldState();
}

class _OtpInputFieldState extends State<OtpInputField> {
  late List<TextEditingController> _controllers;
  late List<FocusNode> _focusNodes;

  @override
  void initState() {
    super.initState();
    _controllers = List.generate(widget.length, (_) => TextEditingController());
    _focusNodes = List.generate(widget.length, (_) => FocusNode());
  }

  @override
  void dispose() {
    for (final controller in _controllers) {
      controller.dispose();
    }
    for (final node in _focusNodes) {
      node.dispose();
    }
    super.dispose();
  }

  void _onChanged(String value, int index) {
    if (value.length == 1 && index < widget.length - 1) {
      _focusNodes[index + 1].requestFocus();
    } else if (value.isEmpty && index > 0) {
      _focusNodes[index - 1].requestFocus();
    }

    var code = _controllers.map((c) => c.text).join();
    widget.onChanged?.call(code);

    if (code.length == widget.length) {
      widget.onCompleted(code);
    }
  }

  @override
  Widget build(BuildContext context) {
    var theme = Theme.of(context);
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: List.generate(widget.length, (index) {
        return SizedBox(
          width: 48,
          child: TextFormField(
            controller: _controllers[index],
            focusNode: _focusNodes[index],
            textAlign: TextAlign.center,
            keyboardType: TextInputType.number,
            inputFormatters: [
              FilteringTextInputFormatter.digitsOnly,
              LengthLimitingTextInputFormatter(1),
            ],
            style: theme.textTheme.headlineSmall
                ?.copyWith(fontWeight: FontWeight.w600),
            decoration: InputDecoration(
              counterText: '',
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(AppConstants.radiusMD),
              ),
            ),
            onChanged: (value) => _onChanged(value, index),
            autofocus: widget.autoFocus && index == 0,
          ),
        );
      }),
    );
  }
}
