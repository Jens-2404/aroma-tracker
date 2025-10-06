import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:aroma_tracker/core/constants/app_colors.dart';
import 'package:aroma_tracker/core/constants/app_sizes.dart';
import 'package:aroma_tracker/models/essential_oil.dart';
import 'package:aroma_tracker/repositories/essential_oil_repository.dart';
import 'package:aroma_tracker/core/database/app_database.dart';
import 'package:drift/drift.dart' as drift;

/// Add/Edit Oil Screen
class AddEditOilScreen extends ConsumerStatefulWidget {
  const AddEditOilScreen({
    this.oilId,
    super.key,
  });

  final String? oilId;

  @override
  ConsumerState<AddEditOilScreen> createState() => _AddEditOilScreenState();
}

class _AddEditOilScreenState extends ConsumerState<AddEditOilScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _brandController = TextEditingController();
  final _sizeController = TextEditingController();
  final _priceController = TextEditingController();
  final _locationController = TextEditingController();
  final _batchController = TextEditingController();

  OilCategory _selectedCategory = OilCategory.floral;
  OilStatus _selectedStatus = OilStatus.sealed;
  DateTime _purchaseDate = DateTime.now();
  DateTime? _openDate;
  bool _isLoading = false;

  @override
  void dispose() {
    _nameController.dispose();
    _brandController.dispose();
    _sizeController.dispose();
    _priceController.dispose();
    _locationController.dispose();
    _batchController.dispose();
    super.dispose();
  }

  bool get _isEditing => widget.oilId != null;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(_isEditing ? 'Öl bearbeiten' : 'Öl hinzufügen'),
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(AppSizes.spaceMD),
          children: [
            // Name
            TextFormField(
              controller: _nameController,
              decoration: const InputDecoration(
                labelText: 'Name *',
                hintText: 'z.B. Lavendel',
                prefixIcon: Icon(Icons.eco),
              ),
              validator: (value) {
                if (value == null || value.isEmpty) {
                  return 'Bitte Namen eingeben';
                }
                return null;
              },
            ),
            const SizedBox(height: AppSizes.spaceMD),

            // Brand
            TextFormField(
              controller: _brandController,
              decoration: const InputDecoration(
                labelText: 'Hersteller *',
                hintText: 'z.B. doTERRA',
                prefixIcon: Icon(Icons.business),
              ),
              validator: (value) {
                if (value == null || value.isEmpty) {
                  return 'Bitte Hersteller eingeben';
                }
                return null;
              },
            ),
            const SizedBox(height: AppSizes.spaceMD),

            // Category
            DropdownButtonFormField<OilCategory>(
              value: _selectedCategory,
              decoration: const InputDecoration(
                labelText: 'Kategorie *',
                prefixIcon: Icon(Icons.category),
              ),
              items: OilCategory.values.map((category) {
                return DropdownMenuItem(
                  value: category,
                  child: Text(_formatCategory(category)),
                );
              }).toList(),
              onChanged: (value) {
                if (value != null) {
                  setState(() => _selectedCategory = value);
                }
              },
            ),
            const SizedBox(height: AppSizes.spaceMD),

            // Status
            DropdownButtonFormField<OilStatus>(
              value: _selectedStatus,
              decoration: const InputDecoration(
                labelText: 'Status *',
                prefixIcon: Icon(Icons.info_outline),
              ),
              items: OilStatus.values.map((status) {
                return DropdownMenuItem(
                  value: status,
                  child: Text(_formatStatus(status)),
                );
              }).toList(),
              onChanged: (value) {
                if (value != null) {
                  setState(() => _selectedStatus = value);
                }
              },
            ),
            const SizedBox(height: AppSizes.spaceMD),

            // Purchase Date
            ListTile(
              contentPadding: EdgeInsets.zero,
              leading: const Icon(Icons.calendar_today),
              title: const Text('Kaufdatum *'),
              subtitle: Text(
                '${_purchaseDate.day}.${_purchaseDate.month}.${_purchaseDate.year}',
              ),
              trailing: const Icon(Icons.edit),
              onTap: () => _selectDate(context, true),
            ),
            const Divider(),

            // Open Date (conditional)
            if (_selectedStatus == OilStatus.open)
              ListTile(
                contentPadding: EdgeInsets.zero,
                leading: const Icon(Icons.calendar_today),
                title: const Text('Öffnungsdatum'),
                subtitle: Text(
                  _openDate != null
                      ? '${_openDate!.day}.${_openDate!.month}.${_openDate!.year}'
                      : 'Nicht gesetzt',
                ),
                trailing: const Icon(Icons.edit),
                onTap: () => _selectDate(context, false),
              ),
            if (_selectedStatus == OilStatus.open) const Divider(),

            const SizedBox(height: AppSizes.spaceSM),

            // Size
            TextFormField(
              controller: _sizeController,
              decoration: const InputDecoration(
                labelText: 'Größe (ml)',
                hintText: 'z.B. 15',
                prefixIcon: Icon(Icons.local_drink),
              ),
              keyboardType: TextInputType.number,
            ),
            const SizedBox(height: AppSizes.spaceMD),

            // Price
            TextFormField(
              controller: _priceController,
              decoration: const InputDecoration(
                labelText: 'Preis (€)',
                hintText: 'z.B. 29.90',
                prefixIcon: Icon(Icons.euro),
              ),
              keyboardType: TextInputType.number,
            ),
            const SizedBox(height: AppSizes.spaceMD),

            // Purchase Location
            TextFormField(
              controller: _locationController,
              decoration: const InputDecoration(
                labelText: 'Kaufort',
                hintText: 'z.B. Online Shop',
                prefixIcon: Icon(Icons.location_on),
              ),
            ),
            const SizedBox(height: AppSizes.spaceMD),

            // Batch Number
            TextFormField(
              controller: _batchController,
              decoration: const InputDecoration(
                labelText: 'Chargennummer',
                hintText: 'z.B. LOT12345',
                prefixIcon: Icon(Icons.qr_code),
              ),
            ),
            const SizedBox(height: AppSizes.spaceLG),

            // Save Button
            ElevatedButton(
              onPressed: _isLoading ? null : _saveOil,
              child: _isLoading
                  ? const SizedBox(
                      height: 20,
                      width: 20,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : Text(_isEditing ? 'Speichern' : 'Hinzufügen'),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _selectDate(BuildContext context, bool isPurchaseDate) async {
    final initialDate = isPurchaseDate ? _purchaseDate : (_openDate ?? DateTime.now());
    final picked = await showDatePicker(
      context: context,
      initialDate: initialDate,
      firstDate: DateTime(2020),
      lastDate: DateTime.now(),
    );

    if (picked != null) {
      setState(() {
        if (isPurchaseDate) {
          _purchaseDate = picked;
        } else {
          _openDate = picked;
        }
      });
    }
  }

  Future<void> _saveOil() async {
    if (!_formKey.currentState!.validate()) {
      return;
    }

    setState(() => _isLoading = true);

    try {
      final repository = ref.read(essentialOilRepositoryProvider);

      // TODO: Replace with actual user ID from auth
      const userId = 'temp-user-id';

      final oil = EssentialOilsCompanion(
        id: drift.Value(_isEditing ? widget.oilId! : DateTime.now().millisecondsSinceEpoch.toString()),
        userId: const drift.Value(userId),
        name: drift.Value(_nameController.text),
        brand: drift.Value(_brandController.text),
        category: drift.Value(_selectedCategory),
        status: drift.Value(_selectedStatus),
        purchaseDate: drift.Value(_purchaseDate),
        openDate: drift.Value(_openDate),
        sizeMl: drift.Value(_sizeController.text.isNotEmpty ? double.tryParse(_sizeController.text) : null),
        price: drift.Value(_priceController.text.isNotEmpty ? double.tryParse(_priceController.text) : null),
        purchaseLocation: drift.Value(_locationController.text.isNotEmpty ? _locationController.text : null),
        batchNumber: drift.Value(_batchController.text.isNotEmpty ? _batchController.text : null),
        photoUrl: const drift.Value(null),
        tags: const drift.Value([]),
        createdAt: drift.Value(DateTime.now()),
        updatedAt: drift.Value(DateTime.now()),
      );

      await repository.addOil(oil);

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(_isEditing ? 'Öl aktualisiert' : 'Öl hinzugefügt'),
            backgroundColor: AppColors.success,
          ),
        );
        context.pop();
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Fehler: $e'),
            backgroundColor: AppColors.error,
          ),
        );
      }
    } finally {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  String _formatCategory(OilCategory category) {
    switch (category) {
      case OilCategory.citrus:
        return 'Zitrus';
      case OilCategory.floral:
        return 'Blüten';
      case OilCategory.woody:
        return 'Holzig';
      case OilCategory.herbal:
        return 'Kräuter';
      case OilCategory.spicy:
        return 'Würzig';
      case OilCategory.earthy:
        return 'Erdig';
      case OilCategory.resinous:
        return 'Harzig';
      case OilCategory.minty:
        return 'Minzig';
    }
  }

  String _formatStatus(OilStatus status) {
    switch (status) {
      case OilStatus.sealed:
        return 'Verschlossen';
      case OilStatus.open:
        return 'Geöffnet';
      case OilStatus.expired:
        return 'Abgelaufen';
    }
  }
}
