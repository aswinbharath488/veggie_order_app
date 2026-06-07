import 'package:flutter/material.dart';
import '../../../core/theme/store_theme.dart';
import '../../../core/utils/validators.dart';
import 'widgets/store_header.dart';

class AddEditStaffScreen extends StatefulWidget {
  final String? name;

  const AddEditStaffScreen({super.key, this.name});

  @override
  State<AddEditStaffScreen> createState() => _AddEditStaffScreenState();
}

class _AddEditStaffScreenState extends State<AddEditStaffScreen> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _nameController;
  late final TextEditingController _phoneController;
  String? _role;

  bool get isEditing => widget.name != null;

  static const _accessItems = [
    'Vegetable Management',
    'Store Management',
    'Role Management',
    'Order Management',
    'User Management',
  ];

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController(text: widget.name ?? '');
    _phoneController = TextEditingController();
  }

  @override
  void dispose() {
    _nameController.dispose();
    _phoneController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: StoreColors.surface,
      appBar: StoreAppBar(
        title: isEditing ? 'Edit Staff Details' : 'Add New Staff',
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(20),
          children: [
            _field(
              'Name *',
              _nameController,
              hint: 'Enter name',
              validator: (v) => Validators.required(v, fieldName: 'Name'),
            ),
            const SizedBox(height: 16),
            _field(
              'Mobile Number *',
              _phoneController,
              hint: 'Enter 10-digit mobile number',
              keyboard: TextInputType.phone,
              validator: Validators.phone,
            ),
            const SizedBox(height: 16),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Role *',
                  style: TextStyle(
                    fontSize: 13,
                    color: StoreColors.textSecondary,
                  ),
                ),
                const SizedBox(height: 6),
                DropdownButtonFormField<String>(
                  value: _role,
                  decoration: StoreDecorations.inputDecoration(
                    '',
                    hint: 'Select role',
                  ),
                  items: ['Manager', 'Staff', 'Billing']
                      .map((r) => DropdownMenuItem(value: r, child: Text(r)))
                      .toList(),
                  onChanged: (v) => setState(() => _role = v),
                  validator: (v) => v == null ? 'Please select a role' : null,
                ),
              ],
            ),
            const SizedBox(height: 20),
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: StoreColors.filterBg,
                borderRadius: BorderRadius.circular(14),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Available access',
                    style: TextStyle(
                      fontSize: 12,
                      color: StoreColors.textSecondary,
                    ),
                  ),
                  const SizedBox(height: 12),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: _accessItems
                        .map(
                          (a) => Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 12,
                              vertical: 8,
                            ),
                            decoration: BoxDecoration(
                              color: StoreColors.surface,
                              borderRadius: BorderRadius.circular(20),
                              border: Border.all(color: StoreColors.border),
                            ),
                            child: Text(
                              a,
                              style: const TextStyle(fontSize: 12),
                            ),
                          ),
                        )
                        .toList(),
                  ),
                ],
              ),
            ),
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
                    onPressed: () {
                      if (_formKey.currentState!.validate()) {
                        Navigator.pop(context);
                      }
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: StoreColors.dark,
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(vertical: 16),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(28),
                      ),
                    ),
                    child: Text(isEditing ? 'Save Staff' : 'Submit'),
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
