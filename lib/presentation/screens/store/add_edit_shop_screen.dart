import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../core/theme/store_theme.dart';
import '../../../core/utils/validators.dart';
import '../../../core/widgets/error_widget.dart';
import '../../../domain/entities/shop_entity.dart';
import '../../providers/shop_provider.dart';
import 'widgets/store_header.dart';

class AddEditShopScreen extends StatefulWidget {
  final ShopEntity? shop;

  const AddEditShopScreen({super.key, this.shop});

  @override
  State<AddEditShopScreen> createState() => _AddEditShopScreenState();
}

class _AddEditShopScreenState extends State<AddEditShopScreen> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _shopNameController;
  late final TextEditingController _ownerController;
  late final TextEditingController _phoneController;
  late final TextEditingController _addressController;
  late final TextEditingController _emailController;
  late final TextEditingController _passwordController;
  bool _isSaving = false;

  bool get isEditing => widget.shop != null;

  @override
  void initState() {
    super.initState();
    _shopNameController = TextEditingController(
      text: widget.shop?.shopName ?? '',
    );
    _ownerController = TextEditingController(
      text: widget.shop?.ownerName ?? '',
    );
    _phoneController = TextEditingController(text: widget.shop?.phone ?? '');
    _addressController = TextEditingController(
      text: widget.shop?.address ?? '',
    );
    _emailController = TextEditingController(text: widget.shop?.email ?? '');
    _passwordController = TextEditingController();
  }

  @override
  void dispose() {
    _shopNameController.dispose();
    _ownerController.dispose();
    _phoneController.dispose();
    _addressController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isSaving = true);
    final provider = context.read<ShopProvider>();

    bool success;
    if (isEditing) {
      success = await provider.updateShop(
        id: widget.shop!.id,
        shopName: _shopNameController.text,
        ownerName: _ownerController.text,
        email: _emailController.text,
        phone: _phoneController.text,
        address: _addressController.text,
      );
    } else {
      success = await provider.addShop(
        shopName: _shopNameController.text,
        ownerName: _ownerController.text,
        email: _emailController.text,
        phone: _phoneController.text,
        address: _addressController.text,
        password: _passwordController.text,
      );
    }

    if (!mounted) return;
    setState(() => _isSaving = false);

    if (success) {
      showSuccessSnackBar(context, isEditing ? 'Shop updated.' : 'Shop added.');
      Navigator.pop(context);
    } else {
      showErrorSnackBar(context, provider.error ?? 'Failed to save.');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: StoreColors.surface,
      appBar: StoreAppBar(title: isEditing ? 'Edit Store' : 'Add New Shop'),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(20),
          children: [
            _field(
              'Store Name *',
              _shopNameController,
              hint: 'Enter shop name',
              validator: (v) => Validators.required(v, fieldName: 'Store name'),
            ),
            const SizedBox(height: 16),
            _field(
              'Contact Person Name *',
              _ownerController,
              hint: 'Enter contact person name',
              validator: (v) =>
                  Validators.required(v, fieldName: 'Contact person'),
            ),
            const SizedBox(height: 16),
            _field(
              'Mobile Number',
              _phoneController,
              hint: 'Enter 10-digit mobile number',
              keyboard: TextInputType.phone,
              validator: Validators.phone,
            ),
            const SizedBox(height: 16),
            _field(
              'Location / Address',
              _addressController,
              hint: 'Enter Location',
              maxLines: 3,
              validator: (v) => Validators.required(v, fieldName: 'Location'),
            ),
            if (!isEditing) ...[
              const SizedBox(height: 16),
              _field(
                'Email (for shop login) *',
                _emailController,
                hint: 'Enter shop email',
                keyboard: TextInputType.emailAddress,
                validator: Validators.email,
              ),
              const SizedBox(height: 16),
              _field(
                'Password (for shop login) *',
                _passwordController,
                hint: 'Enter password',
                obscure: true,
                validator: Validators.password,
              ),
            ],
            const SizedBox(height: 40),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton(
                    onPressed: () => Navigator.pop(context),
                    style: OutlinedButton.styleFrom(
                      padding: const EdgeInsets.symmetric(vertical: 16),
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
                        : Text(isEditing ? 'Save Store' : 'Submit'),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _field(
    String label,
    TextEditingController controller, {
    String? hint,
    TextInputType keyboard = TextInputType.text,
    int maxLines = 1,
    bool obscure = false,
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
          maxLines: maxLines,
          obscureText: obscure,
          validator: validator,
          decoration: StoreDecorations.inputDecoration('', hint: hint),
        ),
      ],
    );
  }
}
