import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../constants.dart';
import '../main.dart';
import '../data/costume_data.dart';
import '../data/water_data.dart';
import '../theme.dart';

class CustomDrinkSheet extends StatefulWidget {
  final Future<void> Function({
    required DrinkType drinkType,
    required int rawVolumeMl,
    required int effectiveWaterMl,
    required String note,
  }) onSubmit;

  const CustomDrinkSheet({
    super.key,
    required this.onSubmit,
  });

  @override
  State<CustomDrinkSheet> createState() => _CustomDrinkSheetState();
}

class _CustomDrinkSheetState extends State<CustomDrinkSheet> {
  DrinkType _selectedDrink = DrinkType.water;
  double _volumeMl = HydrationConstants.customDrinkDefaultMl;
  final TextEditingController _noteController = TextEditingController();

  int get _effectiveWaterMl =>
      (_volumeMl * _selectedDrink.hydrationFactor).round();

  @override
  void dispose() {
    _noteController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final bottomInset = MediaQuery.viewInsetsOf(context).bottom;

    return Padding(
      padding: EdgeInsets.fromLTRB(16, 12, 16, bottomInset + 20),
      child: SingleChildScrollView(
        keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Center(
              child: Container(
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: AppColors.kraftBrown,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
            ),
            const SizedBox(height: 12),
            const Text(
              'Thêm Đồ Uống Tùy Chỉnh',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800),
            ),
            const SizedBox(height: 4),
            const Text(
              'Chọn loại đồ uống để tự động quy đổi lượng nước thực tế vào mục tiêu ngày.',
              style: TextStyle(fontSize: 12, color: AppColors.mutedInk),
            ),
            const SizedBox(height: 14),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: DrinkType.values.map((drink) {
                final selected = _selectedDrink == drink;
                final pct = (drink.hydrationFactor *
                        HydrationConstants.percentMultiplier)
                    .round();
                return ChoiceChip(
                  selected: selected,
                  showCheckmark: false,
                  avatar: Icon(
                    drink.icon,
                    size: 17,
                    color: selected ? AppColors.warmPaper : drink.color,
                  ),
                  label: Text('${drink.label} ($pct%)'),
                  selectedColor: drink.color,
                  backgroundColor: AppColors.paperCard,
                  labelStyle: TextStyle(
                    fontWeight: FontWeight.w700,
                    fontSize: 12,
                    color: selected ? AppColors.warmPaper : AppColors.charcoal,
                  ),
                  side: BorderSide(
                    color: selected ? drink.color : AppColors.kraftBrown,
                  ),
                  onSelected: (_) {
                    HapticFeedback.selectionClick();
                    setState(() => _selectedDrink = drink);
                  },
                );
              }).toList(),
            ),
            const SizedBox(height: 16),
            Card(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(14, 12, 14, 10),
                child: Column(
                  children: [
                    Text(
                      '${_volumeMl.round()} ml',
                      style: TextStyle(
                        fontSize: 28,
                        fontWeight: FontWeight.w800,
                        color: _selectedDrink.color,
                      ),
                    ),
                    Text(
                      'Quy đổi cấp nước: +$_effectiveWaterMl ml (${(_selectedDrink.hydrationFactor * HydrationConstants.percentMultiplier).round()}% ${_selectedDrink.label})',
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                        color: AppColors.successSage,
                      ),
                    ),
                    Slider(
                      value: _volumeMl,
                      min: HydrationConstants.customDrinkMinMl,
                      max: HydrationConstants.customDrinkMaxMl,
                      divisions: HydrationConstants.customDrinkDivisions,
                      activeColor: _selectedDrink.color,
                      onChanged: (val) => setState(() => _volumeMl = val),
                    ),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        for (final preset
                            in HydrationConstants.customDrinkPresetsMl)
                          TextButton(
                            style: TextButton.styleFrom(
                              minimumSize: const Size(44, 34),
                              padding:
                                  const EdgeInsets.symmetric(horizontal: 6),
                            ),
                            onPressed: () =>
                                setState(() => _volumeMl = preset.toDouble()),
                            child: Text('${preset}ml'),
                          ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _noteController,
              maxLength: HydrationConstants.maxNoteLength,
              textInputAction: TextInputAction.done,
              onTapOutside: (_) =>
                  FocusManager.instance.primaryFocus?.unfocus(),
              onSubmitted: (_) => FocusManager.instance.primaryFocus?.unfocus(),
              decoration: const InputDecoration(
                labelText: 'Ghi chú (tùy chọn)',
                hintText: 'VD: Sau giờ họp, Bình giữ nhiệt...',
                counterText: '',
              ),
            ),
            const SizedBox(height: 16),
            FilledButton.icon(
              onPressed: () async {
                Navigator.of(context).pop();
                await widget.onSubmit(
                  drinkType: _selectedDrink,
                  rawVolumeMl: _volumeMl.round(),
                  effectiveWaterMl: _effectiveWaterMl,
                  note: _noteController.text,
                );
              },
              icon: Icon(_selectedDrink.icon, size: 20),
              label: Text(
                'Ghi nhận +$_effectiveWaterMl ml (${_selectedDrink.label})',
              ),
              style: FilledButton.styleFrom(
                minimumSize: const Size(double.infinity, 50),
                backgroundColor: AppColors.inkBlue,
                foregroundColor: AppColors.warmPaper,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class GachaHistorySheet extends StatefulWidget {
  final MizubiAppState controller;

  const GachaHistorySheet({
    super.key,
    required this.controller,
  });

  @override
  State<GachaHistorySheet> createState() => _GachaHistorySheetState();
}

class _GachaHistorySheetState extends State<GachaHistorySheet> {
  String _rarityFilter = 'ALL';

  @override
  Widget build(BuildContext context) {
    final profile = widget.controller.profile;
    final allHistory = profile.gachaHistory;
    final filtered = _rarityFilter == 'ALL'
        ? allHistory
        : allHistory.where((e) => e.rarityLabel == _rarityFilter).toList();

    int ownedIn(CostumeCategory cat) => CostumeCatalog.getByCategory(cat)
        .where((i) => profile.unlockedItemIds.contains(i.id))
        .length;
    int totalIn(CostumeCategory cat) =>
        CostumeCatalog.getByCategory(cat).length;

    return DraggableScrollableSheet(
      expand: false,
      initialChildSize: AppLayout.historySheetInitialSize,
      minChildSize: AppLayout.historySheetMinSize,
      maxChildSize: AppLayout.historySheetMaxSize,
      builder: (context, scrollController) {
        return Padding(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Center(
                child: Container(
                  width: 40,
                  height: 4,
                  decoration: BoxDecoration(
                    color: AppColors.kraftBrown,
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  const Expanded(
                    child: Text(
                      'Lịch Sử Gacha & Bộ Sưu Tập',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                          fontSize: 16.5, fontWeight: FontWeight.w800),
                    ),
                  ),
                  const SizedBox(width: 8),
                  StatusPill(
                    icon: Icons.collections_bookmark_outlined,
                    label:
                        '${profile.unlockedItemIds.length}/${CostumeCatalog.allItems.length}',
                    foregroundColor: AppColors.charcoal,
                    backgroundColor: AppColors.amberGold.withAlpha(42),
                    borderColor: AppColors.amberGold,
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(12),
                  child: Column(
                    children: [
                      _buildCollectionBar(
                        'Trang phục',
                        ownedIn(CostumeCategory.outfit),
                        totalIn(CostumeCategory.outfit),
                        AppColors.inkBlue,
                      ),
                      const SizedBox(height: 8),
                      _buildCollectionBar(
                        'Kiểu tóc',
                        ownedIn(CostumeCategory.hair),
                        totalIn(CostumeCategory.hair),
                        AppColors.raritySR,
                      ),
                      const SizedBox(height: 8),
                      _buildCollectionBar(
                        'Phụ kiện',
                        ownedIn(CostumeCategory.accessory),
                        totalIn(CostumeCategory.accessory),
                        AppColors.amberGold,
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 12),
              Wrap(
                spacing: 8,
                children: [
                  for (final entry in const [
                    ('ALL', 'Tất cả'),
                    ('SSR', 'SSR'),
                    ('SR', 'SR'),
                    ('R', 'R'),
                  ])
                    ChoiceChip(
                      label: Text(entry.$2),
                      selected: _rarityFilter == entry.$1,
                      showCheckmark: false,
                      selectedColor: AppColors.inkBlue,
                      labelStyle: TextStyle(
                        fontWeight: FontWeight.w700,
                        fontSize: 12,
                        color: _rarityFilter == entry.$1
                            ? AppColors.warmPaper
                            : AppColors.charcoal,
                      ),
                      onSelected: (_) =>
                          setState(() => _rarityFilter = entry.$1),
                    ),
                ],
              ),
              const SizedBox(height: 10),
              Expanded(
                child: filtered.isEmpty
                    ? const Center(
                        child: Text(
                          'Chưa có lượt quay Gacha nào phù hợp bộ lọc này.',
                          style: TextStyle(
                            color: AppColors.mutedInk,
                            fontSize: 13,
                          ),
                        ),
                      )
                    : ListView.separated(
                        controller: scrollController,
                        itemCount: filtered.length,
                        separatorBuilder: (_, __) => const SizedBox(height: 8),
                        itemBuilder: (context, index) {
                          final entry = filtered[index];
                          final item = CostumeCatalog.getById(entry.itemId);
                          final color = AppColors.forRarity(item.rarity);
                          final dateStr =
                              '${entry.timestamp.day.toString().padLeft(2, '0')}/${entry.timestamp.month.toString().padLeft(2, '0')} • ${entry.timestamp.hour.toString().padLeft(2, '0')}:${entry.timestamp.minute.toString().padLeft(2, '0')}';

                          return Card(
                            child: Padding(
                              padding: const EdgeInsets.all(10),
                              child: Row(
                                children: [
                                  Container(
                                    width: 40,
                                    height: 36,
                                    alignment: Alignment.center,
                                    decoration: BoxDecoration(
                                      color: color,
                                      borderRadius: BorderRadius.circular(8),
                                    ),
                                    child: Text(
                                      entry.rarityLabel,
                                      style: const TextStyle(
                                        color: AppColors.warmPaper,
                                        fontWeight: FontWeight.w800,
                                        fontSize: 11.5,
                                      ),
                                    ),
                                  ),
                                  const SizedBox(width: 10),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          item.name,
                                          style: const TextStyle(
                                            fontWeight: FontWeight.w800,
                                            fontSize: 13.5,
                                          ),
                                        ),
                                        Text(
                                          '$dateStr • Quay x${entry.batchSize}${entry.wasPity ? ' (Bảo hiểm)' : ''}',
                                          style: const TextStyle(
                                            fontSize: 11.5,
                                            color: AppColors.mutedInk,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                  const SizedBox(width: 8),
                                  StatusPill(
                                    icon: entry.isDuplicate
                                        ? Icons.favorite_outline
                                        : Icons.fiber_new_rounded,
                                    label: entry.isDuplicate
                                        ? '+${entry.intimacyGained}đ'
                                        : 'MỚI',
                                    foregroundColor: entry.isDuplicate
                                        ? AppColors.brickRed
                                        : AppColors.successSage,
                                    backgroundColor: entry.isDuplicate
                                        ? AppColors.brickRed.withAlpha(22)
                                        : AppColors.successSoft,
                                  ),
                                ],
                              ),
                            ),
                          );
                        },
                      ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildCollectionBar(String label, int owned, int total, Color color) {
    final pct = total <= 0 ? 0.0 : (owned / total).clamp(0.0, 1.0);
    return Column(
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              label,
              style:
                  const TextStyle(fontSize: 12.5, fontWeight: FontWeight.w700),
            ),
            Text(
              '$owned / $total món',
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w800,
                color: color,
              ),
            ),
          ],
        ),
        const SizedBox(height: 5),
        ClipRRect(
          borderRadius: BorderRadius.circular(4),
          child: LinearProgressIndicator(
            value: pct,
            minHeight: 7,
            backgroundColor: AppColors.kraftBrown.withAlpha(65),
            color: color,
          ),
        ),
      ],
    );
  }
}
