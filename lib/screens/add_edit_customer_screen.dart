import 'dart:io';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../core/errors/app_error_presenter.dart';
import '../features/attachments/domain/attachment_payload.dart';
import '../features/authentication/domain/shop_access_controller.dart';
import '../features/authentication/domain/shop_membership.dart';
import '../features/customers/domain/customer.dart';
import '../features/customers/domain/customer_repository.dart';
import '../widgets/customer_avatar.dart';
import '../widgets/image_picker_helper.dart';

/// Screen to add a new customer or edit an existing customer's profile.
class AddEditCustomerScreen extends StatefulWidget {
  final String shopId;
  final Customer? customer;

  const AddEditCustomerScreen({super.key, required this.shopId, this.customer});

  @override
  State<AddEditCustomerScreen> createState() => _AddEditCustomerScreenState();
}

class _AddEditCustomerScreenState extends State<AddEditCustomerScreen> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _nameController;
  late final TextEditingController _phoneController;

  File? _pickedPhoto;
  bool _saving = false;

  bool get _isEditing => widget.customer != null;

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController(text: widget.customer?.name ?? '');
    _phoneController = TextEditingController(
      text: widget.customer?.phone ?? '',
    );
  }

  @override
  void dispose() {
    _nameController.dispose();
    _phoneController.dispose();
    super.dispose();
  }

  Future<void> _pickPhoto() async {
    try {
      final file = await pickImageWithSheet(context);
      if (file != null && mounted) {
        setState(() => _pickedPhoto = file);
      }
    } catch (error, stackTrace) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              AppErrorPresenter.messageFor(
                error,
                operation: 'attachments.pick_customer_photo',
                fallbackMessage: 'Unable to select an image. Please try again.',
                stackTrace: stackTrace,
              ),
            ),
          ),
        );
      }
    }
  }

  Future<void> _save() async {
    if (context.read<ShopAccessController>().state !=
        ShopMemberAccessState.active) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('This shop is read-only during removal.')),
      );
      return;
    }
    if (!_formKey.currentState!.validate()) return;

    final repository = context.read<CustomerRepository>();
    setState(() => _saving = true);
    try {
      final photoPayload = _pickedPhoto == null
          ? null
          : AttachmentPayload(bytes: await _pickedPhoto!.readAsBytes());
      await repository.saveCustomer(
        accountId: widget.shopId,
        customerId: widget.customer?.id,
        name: _nameController.text,
        phone: _phoneController.text,
        photo: photoPayload,
        existingPhotoUrl: widget.customer?.photoUrl,
      );
      if (mounted) Navigator.pop(context);
    } catch (error, stackTrace) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              AppErrorPresenter.messageFor(
                error,
                operation: 'customers.save',
                fallbackMessage: 'Failed to save customer. Please try again.',
                stackTrace: stackTrace,
              ),
            ),
          ),
        );
      }
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(_isEditing ? 'Edit Customer' : 'Add Customer'),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Center(
                child: Stack(
                  children: [
                    CustomerAvatar(
                      name: _nameController.text,
                      photoUrl: widget.customer?.photoUrl,
                      photoPath: widget.customer?.photoPath,
                      localFile: _pickedPhoto,
                      radius: 48,
                    ),
                    Positioned(
                      bottom: 0,
                      right: 0,
                      child: CircleAvatar(
                        radius: 18,
                        backgroundColor: Theme.of(context).colorScheme.primary,
                        child: IconButton(
                          padding: EdgeInsets.zero,
                          icon: const Icon(
                            Icons.camera_alt,
                            size: 18,
                            color: Colors.white,
                          ),
                          onPressed: _saving ? null : _pickPhoto,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 8),
              TextButton(
                onPressed: _saving ? null : _pickPhoto,
                child: const Text('Add / Change Customer Photo'),
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _nameController,
                textCapitalization: TextCapitalization.words,
                decoration: const InputDecoration(
                  labelText: 'Customer Name',
                  prefixIcon: Icon(Icons.person_outline),
                  border: OutlineInputBorder(),
                ),
                onChanged: (_) => setState(() {}),
                validator: (v) {
                  if (v == null || v.trim().isEmpty) {
                    return 'Customer name is required';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _phoneController,
                keyboardType: TextInputType.phone,
                decoration: const InputDecoration(
                  labelText: 'Phone Number (for WhatsApp)',
                  hintText: 'e.g. 03001234567 or +923001234567',
                  prefixIcon: Icon(Icons.phone_outlined),
                  border: OutlineInputBorder(),
                ),
                validator: (v) {
                  if (v == null || v.trim().length < 7) {
                    return 'Enter a valid phone number';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 28),
              FilledButton.icon(
                onPressed: _saving ? null : _save,
                icon: _saving
                    ? const SizedBox(
                        width: 18,
                        height: 18,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : const Icon(Icons.check),
                label: Text(_isEditing ? 'Update Customer' : 'Save Customer'),
                style: FilledButton.styleFrom(
                  padding: const EdgeInsets.symmetric(vertical: 14),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
