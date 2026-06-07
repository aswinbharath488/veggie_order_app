import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../core/constants/app_enums.dart';
import '../../../core/constants/store_assets.dart';
import '../../../core/theme/store_theme.dart';
import '../../../core/widgets/store_asset_icon.dart';
import '../../../domain/entities/vegetable_entity.dart';
import '../../providers/vegetable_provider.dart';
import 'add_edit_vegetable_screen.dart';
import 'widgets/store_order_card.dart';

enum _VegetableFilter { all, available, unavailable }

class StoreVegetablesScreen extends StatefulWidget {
  const StoreVegetablesScreen({super.key});

  @override
  State<StoreVegetablesScreen> createState() => _StoreVegetablesScreenState();
}

class _StoreVegetablesScreenState extends State<StoreVegetablesScreen> {
  _VegetableFilter _filter = _VegetableFilter.all;

  List<VegetableEntity> _filtered(VegetableProvider provider) {
    switch (_filter) {
      case _VegetableFilter.available:
        return provider.vegetables
            .where((v) => v.status == VegetableStatus.available)
            .toList();
      case _VegetableFilter.unavailable:
        return provider.vegetables
            .where((v) => v.status == VegetableStatus.outOfStock)
            .toList();
      case _VegetableFilter.all:
        return provider.vegetables;
    }
  }

  String _emptyMessage() {
    switch (_filter) {
      case _VegetableFilter.available:
        return 'No available vegetables';
      case _VegetableFilter.unavailable:
        return 'No unavailable vegetables';
      case _VegetableFilter.all:
        return 'No vegetables found';
    }
  }

  @override
  Widget build(BuildContext context) {
    final bottomPadding = MediaQuery.of(context).padding.bottom;

    return Consumer<VegetableProvider>(
      builder: (context, provider, _) {
        final list = _filtered(provider);

        return SafeArea(
          top: false,
          bottom: false,
          child: Column(
            children: [
              const SizedBox(height: 16),
              SizedBox(
                height: 44,
                child: ListView(
                  scrollDirection: Axis.horizontal,
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  clipBehavior: Clip.none,
                  children: [
                    _FilterChip(
                      label: 'All ${provider.vegetables.length}',
                      selected: _filter == _VegetableFilter.all,
                      onTap: () =>
                          setState(() => _filter = _VegetableFilter.all),
                    ),
                    _FilterChip(
                      label: 'Available ${provider.availableCount}',
                      selected: _filter == _VegetableFilter.available,
                      onTap: () =>
                          setState(() => _filter = _VegetableFilter.available),
                    ),
                    _FilterChip(
                      label: 'Unavailable ${provider.unavailableCount}',
                      selected: _filter == _VegetableFilter.unavailable,
                      onTap: () => setState(
                        () => _filter = _VegetableFilter.unavailable,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),
              Expanded(
                child: provider.isLoading && provider.vegetables.isEmpty
                    ? const Center(child: CircularProgressIndicator())
                    : list.isEmpty
                    ? Center(
                        child: Text(
                          _emptyMessage(),
                          style: const TextStyle(
                            color: StoreColors.textSecondary,
                          ),
                        ),
                      )
                    : ListView.builder(
                        padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
                        itemCount: list.length,
                        itemBuilder: (context, index) {
                          return _VegetableCard(
                            vegetable: list[index],
                            onEdit: () => Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (_) => AddEditVegetableScreen(
                                  vegetable: list[index],
                                ),
                              ),
                            ),
                            onToggle: () =>
                                provider.toggleAvailability(list[index]),
                          );
                        },
                      ),
              ),
              Padding(
                padding: EdgeInsets.fromLTRB(16, 0, 16, 16 + bottomPadding),
                child: StoreDarkButton(
                  label: '+ Add New Vegetable',
                  onTap: () => Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => const AddEditVegetableScreen(),
                    ),
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

class _FilterChip extends StatelessWidget {
  final String label;
  final bool selected;
  final VoidCallback onTap;

  const _FilterChip({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(right: 8),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(24),
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
            decoration: BoxDecoration(
              color: selected ? StoreColors.surface : StoreColors.filterBg,
              borderRadius: BorderRadius.circular(24),
              border: selected
                  ? Border.all(color: StoreColors.textPrimary, width: 1.5)
                  : null,
            ),
            child: Text(
              label,
              style: TextStyle(
                fontWeight: selected ? FontWeight.w600 : FontWeight.normal,
                fontSize: 13,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _VegetableCard extends StatelessWidget {
  final VegetableEntity vegetable;
  final VoidCallback onEdit;
  final VoidCallback onToggle;

  const _VegetableCard({
    required this.vegetable,
    required this.onEdit,
    required this.onToggle,
  });

  Widget _vegetableThumb() {
    return Image.asset(
      StoreAssets.vegetablePlaceholder,
      width: 56,
      height: 56,
      fit: BoxFit.cover,
    );
  }

  @override
  Widget build(BuildContext context) {
    final isAvailable = vegetable.status == VegetableStatus.available;

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(14),
      decoration: StoreDecorations.card,
      child: Column(
        children: [
          Row(
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(12),
                child:
                    vegetable.imageUrl != null && vegetable.imageUrl!.isNotEmpty
                    ? Image.network(
                        vegetable.imageUrl!,
                        width: 56,
                        height: 56,
                        fit: BoxFit.cover,
                        errorBuilder: (_, __, ___) => _vegetableThumb(),
                      )
                    : _vegetableThumb(),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  vegetable.name,
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              OutlinedButton(
                onPressed: onEdit,
                style: OutlinedButton.styleFrom(
                  foregroundColor: StoreColors.textPrimary,
                  side: const BorderSide(color: StoreColors.border),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(20),
                  ),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    StoreAssetIcon(
                      asset: StoreAssets.edit,
                      size: 16,
                      color: StoreColors.textPrimary,
                    ),
                    const SizedBox(width: 6),
                    const Text('Edit'),
                  ],
                ),
              ),
              const Spacer(),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 6,
                ),
                decoration: BoxDecoration(
                  color: isAvailable
                      ? StoreColors.activeGreen
                      : StoreColors.inactiveRed,
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      isAvailable ? 'Available' : 'Unavailable',
                      style: TextStyle(
                        fontSize: 13,
                        color: isAvailable
                            ? StoreColors.activeGreenText
                            : StoreColors.inactiveRedText,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                    const SizedBox(width: 8),
                    SizedBox(
                      height: 24,
                      child: Switch(
                        value: isAvailable,
                        onChanged: (_) => onToggle(),
                        activeThumbColor: StoreColors.completed,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
