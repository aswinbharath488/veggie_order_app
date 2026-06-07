import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../core/constants/app_enums.dart';
import '../../../core/constants/store_assets.dart';
import '../../../core/theme/store_theme.dart';
import '../../../core/utils/validators.dart';
import '../../../core/widgets/error_widget.dart';
import '../../../domain/entities/vegetable_entity.dart';
import '../../providers/vegetable_provider.dart';
import 'widgets/store_header.dart';

class AddEditVegetableScreen extends StatefulWidget {
  final VegetableEntity? vegetable;

  const AddEditVegetableScreen({super.key, this.vegetable});

  @override
  State<AddEditVegetableScreen> createState() => _AddEditVegetableScreenState();
}

class _AddEditVegetableScreenState extends State<AddEditVegetableScreen> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _sortController;
  late final TextEditingController _nameController;
  late final TextEditingController _priceController;
  late final TextEditingController _stockController;
  VegetableUnit _unit = VegetableUnit.kg;
  bool _isSaving = false;

  bool get isEditing => widget.vegetable != null;

  @override
  void initState() {
    super.initState();
    _sortController = TextEditingController(
      text: widget.vegetable?.sortNumber.toString() ?? '',
    );
    _nameController = TextEditingController(text: widget.vegetable?.name ?? '');
    _priceController = TextEditingController(
      text: widget.vegetable?.price.toString() ?? '',
    );
    _stockController = TextEditingController(
      text: widget.vegetable?.stockQuantity.toString() ?? '',
    );
    if (widget.vegetable != null) {
      _unit = widget.vegetable!.unit;
    }
  }

  @override
  void dispose() {
    _sortController.dispose();
    _nameController.dispose();
    _priceController.dispose();
    _stockController.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isSaving = true);
    final provider = context.read<VegetableProvider>();
    final price = double.parse(_priceController.text.trim());
    final stock = int.parse(_stockController.text.trim());
    final sortNumber = int.tryParse(_sortController.text.trim()) ?? 0;

    bool success;
    if (isEditing) {
      success = await provider.updateVegetable(
        id: widget.vegetable!.id,
        name: _nameController.text,
        price: price,
        unit: _unit,
        stockQuantity: stock,
        status: widget.vegetable!.status,
        sortNumber: sortNumber,
      );
    } else {
      success = await provider.addVegetable(
        name: _nameController.text,
        price: price,
        unit: _unit,
        stockQuantity: stock,
        status: VegetableStatus.available,
        sortNumber: sortNumber,
      );
    }

    if (!mounted) return;
    setState(() => _isSaving = false);

    if (success) {
      showSuccessSnackBar(
        context,
        isEditing ? 'Vegetable updated.' : 'Vegetable added.',
      );
      Navigator.pop(context);
    } else {
      showErrorSnackBar(context, provider.error ?? 'Failed to save.');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: StoreColors.surface,
      appBar: StoreAppBar(
        title: isEditing ? 'Edit Vegetable' : 'Add New Vegetable',
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(20),
          children: [
            GestureDetector(
              onTap: () {},
              child: Container(
                height: 160,
                width: double.infinity,
                decoration: BoxDecoration(
                  border: isEditing
                      ? null
                      : Border.all(color: StoreColors.border, width: 1.5),
                  borderRadius: BorderRadius.circular(16),
                ),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(16),
                  child: Stack(
                    fit: StackFit.expand,
                    children: [
                      Image.asset(
                        StoreAssets.vegetablePlaceholder,
                        fit: BoxFit.cover,
                      ),
                      if (!isEditing)
                        Container(
                          color: Colors.black.withValues(alpha: 0.35),
                          child: const Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(Icons.upload, size: 40, color: Colors.white),
                              SizedBox(height: 8),
                              Text(
                                'Click to upload image',
                                style: TextStyle(color: Colors.white),
                              ),
                            ],
                          ),
                        ),
                    ],
                  ),
                ),
              ),
            ),
            const SizedBox(height: 24),
            _buildField(
              'Sort Number *',
              _sortController,
              hint: 'Enter sort number',
              validator: (v) =>
                  Validators.positiveInteger(v, fieldName: 'Sort number'),
            ),
            const SizedBox(height: 16),
            _buildField(
              'Vegetable Name *',
              _nameController,
              hint: 'e.g., Tomato',
              validator: (v) =>
                  Validators.required(v, fieldName: 'Vegetable name'),
            ),
            const SizedBox(height: 16),
            _buildField(
              'Price (₹) *',
              _priceController,
              hint: 'Enter price',
              keyboard: TextInputType.number,
              validator: (v) =>
                  Validators.positiveNumber(v, fieldName: 'Price'),
            ),
            const SizedBox(height: 16),
            _buildField(
              'Stock Quantity *',
              _stockController,
              hint: 'Enter stock',
              keyboard: TextInputType.number,
              validator: (v) =>
                  Validators.positiveInteger(v, fieldName: 'Stock'),
            ),
            const SizedBox(height: 16),
            const Text(
              'Select Default unit',
              style: TextStyle(fontSize: 13, color: StoreColors.textSecondary),
            ),
            const SizedBox(height: 10),
            Wrap(
              spacing: 10,
              runSpacing: 10,
              children: VegetableUnit.values.map((u) {
                final selected = _unit == u;
                return GestureDetector(
                  onTap: () => setState(() => _unit = u),
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 24,
                      vertical: 12,
                    ),
                    decoration: BoxDecoration(
                      color: selected ? StoreColors.dark : StoreColors.surface,
                      borderRadius: BorderRadius.circular(24),
                      border: Border.all(
                        color: selected ? StoreColors.dark : StoreColors.border,
                      ),
                    ),
                    child: Text(
                      u.label,
                      style: TextStyle(
                        color: selected
                            ? Colors.white
                            : StoreColors.textPrimary,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ),
                );
              }).toList(),
            ),
            const SizedBox(height: 40),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton(
                    onPressed: () => Navigator.pop(context),
                    style: OutlinedButton.styleFrom(
                      padding: const EdgeInsets.symmetric(vertical: 16),
                      side: const BorderSide(color: StoreColors.border),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(28),
                      ),
                    ),
                    child: const Text('Cancel'),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: ElevatedButton(
                    onPressed: _isSaving ? null : _save,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: StoreColors.dark,
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(vertical: 16),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(28),
                      ),
                    ),
                    child: _isSaving
                        ? const SizedBox(
                            width: 22,
                            height: 22,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              color: Colors.white,
                            ),
                          )
                        : Text(isEditing ? 'Submit' : 'Submit'),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildField(
    String label,
    TextEditingController controller, {
    String? hint,
    TextInputType keyboard = TextInputType.text,
    String? Function(String?)? validator,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: const TextStyle(
            fontSize: 13,
            color: StoreColors.textSecondary,
          ),
        ),
        const SizedBox(height: 6),
        TextFormField(
          controller: controller,
          keyboardType: keyboard,
          validator: validator,
          decoration: StoreDecorations.inputDecoration('', hint: hint),
        ),
      ],
    );
  }
}
