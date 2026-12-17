import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../constants.dart';
import '../main.dart';
import '../data/costume_data.dart';
import 'achievements_screen.dart';
import '../theme.dart';
import '../widgets/chibi_character_widget.dart';

class WardrobeScreen extends StatefulWidget {
  const WardrobeScreen({super.key});

  @override
  State<WardrobeScreen> createState() => _WardrobeScreenState();
}

class _WardrobeScreenState extends State<WardrobeScreen> {
  String? _focusedItemId;

  @override
  Widget build(BuildContext context) {
    final controller = MizubiApp.of(context);
    final unlockedCount = controller.profile.unlockedItemIds.length;
    final totalCount = CostumeCatalog.allItems.length;
    final focused = _focusedItemId == null
        ? controller.equippedOutfit
        : CostumeCatalog.getById(_focusedItemId!);

    final isFocusedUnlocked = controller.isUnlocked(focused.id);

    final previewOutfit = focused.category == CostumeCategory.outfit
        ? focused
        : controller.equippedOutfit;
    final previewHair = focused.category == CostumeCategory.hair
        ? focused
        : controller.equippedHair;
    final previewAccessory = focused.category == CostumeCategory.accessory
        ? focused
        : controller.equippedAccessory;

    final previewStyleScore = previewOutfit.styleScore +
        previewHair.styleScore +
        previewAccessory.styleScore;
    final styleDelta = previewStyleScore - controller.totalStyleScore;

    return DefaultTabController(
      length: GachaConstants.wardrobeCategoryTabCount,
      child: Scaffold(
        backgroundColor: AppColors.warmPaper,
        appBar: AppBar(
          toolbarHeight: AppLayout.wardrobeAppBarHeight,
          title: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text(
                'Phòng Trang Bị',
                style: TextStyle(
                  fontWeight: FontWeight.w800,
                  fontSize: 17,
                  color: AppColors.charcoal,
                ),
              ),
              Text(
                controller.styleRankTitle,
                maxLines: 2,
                softWrap: true,
                style: const TextStyle(
                  color: AppColors.inkBlue,
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                  height: 1.15,
                ),
              ),
              Text(
                '${controller.totalStyleScore}đ phong cách • ${controller.profile.intimacyPoints}đ thân mật',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  color: AppColors.mutedInk,
                  fontSize: 10.5,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
          actions: [
            Padding(
              padding: const EdgeInsets.only(right: 14),
              child: Center(
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: AppColors.amberGold.withAlpha(36),
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(
                      color: AppColors.amberGold,
                    ),
                  ),
                  child: Text(
                    '$unlockedCount/$totalCount',
                    style: const TextStyle(
                      fontWeight: FontWeight.w800,
                      color: AppColors.charcoal,
                      fontFamily: 'monospace',
                      fontSize: 12.5,
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
        body: SafeArea(
          child: NestedScrollView(
            headerSliverBuilder: (headerContext, _) => [
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Stack(
                        children: [
                          ChibiCharacterWidget(
                            outfit: previewOutfit,
                            hair: previewHair,
                            accessory: previewAccessory,
                            appearance: controller.profile.appearance,
                            desk: controller.equippedDesk,
                            mood: controller.characterMood,
                            expression: controller.activeExpression,
                            waterProgress: controller.waterProgress,
                            reactionTick: controller.reactionTick,
                            height: 208,
                          ),
                          if (!isFocusedUnlocked)
                            Positioned(
                              top: 10,
                              right: 10,
                              child: Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 10,
                                  vertical: 5,
                                ),
                                decoration: BoxDecoration(
                                  color: AppColors.charcoal.withAlpha(225),
                                  borderRadius: BorderRadius.circular(8),
                                  border: Border.all(
                                    color: AppColors.amberGlow,
                                    width: 1.2,
                                  ),
                                ),
                                child: const Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Icon(
                                      Icons.visibility_outlined,
                                      size: 14,
                                      color: AppColors.amberGlow,
                                    ),
                                    SizedBox(width: 5),
                                    Text(
                                      'Xem thử • Chưa mở khóa',
                                      style: TextStyle(
                                        color: AppColors.amberGlow,
                                        fontSize: 11,
                                        fontWeight: FontWeight.w700,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                        ],
                      ),
                      const SizedBox(height: 10),
                      _buildStyleBenefitBar(controller),
                      const SizedBox(height: 10),
                      _buildDetailPanel(
                        context,
                        focused,
                        controller,
                        styleDelta: styleDelta,
                      ),
                    ],
                  ),
                ),
              ),
              SliverOverlapAbsorber(
                handle: NestedScrollView.sliverOverlapAbsorberHandleFor(
                  headerContext,
                ),
                sliver: const SliverPersistentHeader(
                  pinned: true,
                  delegate: _PinnedTabBarDelegate(
                    TabBar(
                      labelColor: AppColors.inkBlue,
                      unselectedLabelColor: AppColors.mutedInk,
                      indicatorColor: AppColors.inkBlue,
                      indicatorWeight: 2.5,
                      dividerColor: Colors.transparent,
                      labelPadding: EdgeInsets.symmetric(horizontal: 6),
                      labelStyle: TextStyle(
                        fontWeight: FontWeight.w800,
                        fontSize: 12.5,
                      ),
                      unselectedLabelStyle: TextStyle(
                        fontWeight: FontWeight.w600,
                        fontSize: 12.5,
                      ),
                      tabs: [
                        Tab(
                          icon: Icon(Icons.checkroom, size: 20),
                          child: Text(
                            'Trang phục',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                        Tab(
                          icon: Icon(Icons.face, size: 20),
                          child: Text(
                            'Kiểu tóc',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                        Tab(
                          icon: Icon(Icons.auto_awesome, size: 20),
                          child: Text(
                            'Phụ kiện',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ],
            body: TabBarView(
              children: [
                _buildCategoryGrid(controller, CostumeCategory.outfit),
                _buildCategoryGrid(controller, CostumeCategory.hair),
                _buildCategoryGrid(controller, CostumeCategory.accessory),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildStyleBenefitBar(MizubiAppState controller) {
    final score = controller.totalStyleScore;
    final nextTier = controller.nextStyleRankTier;
    final nextMilestone = nextTier == null
        ? 'Đã đạt danh hiệu cao nhất!'
        : '${nextTier.minScore}đ → ${nextTier.title}';

    return Card(
      child: InkWell(
        borderRadius: BorderRadius.circular(14),
        onTap: () => Navigator.of(context).push(
          MaterialPageRoute(builder: (_) => const AchievementsScreen()),
        ),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
          child: Row(
            children: [
              Container(
                width: 34,
                height: 34,
                decoration: BoxDecoration(
                  color: AppColors.amberGold.withAlpha(32),
                  borderRadius: BorderRadius.circular(9),
                ),
                child: const Icon(
                  Icons.workspace_premium_outlined,
                  color: AppColors.amberGold,
                  size: 20,
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Danh hiệu: ${controller.styleRankTitle} ($scoređ phong cách)',
                      style: const TextStyle(
                        color: AppColors.charcoal,
                        fontSize: 12.5,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      'Mốc tiếp theo: $nextMilestone • Chạm xem Thành tựu.',
                      style: const TextStyle(
                        color: AppColors.mutedInk,
                        fontSize: 11.5,
                        height: 1.3,
                      ),
                    ),
                  ],
                ),
              ),
              const Icon(
                Icons.chevron_right_rounded,
                color: AppColors.mutedInk,
                size: 20,
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildDetailPanel(
    BuildContext context,
    CostumeItem item,
    MizubiAppState controller, {
    required int styleDelta,
  }) {
    final isUnlocked = controller.isUnlocked(item.id);
    final isEquipped = controller.isEquipped(item);
    final currentPoints = controller.profile.intimacyPoints;
    final canRedeem = !isUnlocked &&
        item.isRedeemableWithIntimacy &&
        currentPoints >= item.shopIntimacyCost;
    final missingPoints = (item.shopIntimacyCost - currentPoints)
        .clamp(0, GachaConstants.maxMissingPointsClamp);
    final tierColor = AppColors.forRarity(item.rarity);

    return Card(
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(14),
        side: BorderSide(
          color: isEquipped
              ? AppColors.successSage
              : AppColors.kraftBrown.withAlpha(190),
          width: isEquipped ? 1.5 : 1.1,
        ),
      ),
      clipBehavior: Clip.antiAlias,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Container(
            padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 12),
            decoration: BoxDecoration(
              color: AppColors.warmPaper,
              border: Border(
                bottom: BorderSide(
                  color: AppColors.kraftBrown.withAlpha(150),
                  width: 1,
                ),
              ),
            ),
            child: Wrap(
              alignment: WrapAlignment.spaceBetween,
              crossAxisAlignment: WrapCrossAlignment.center,
              spacing: 8,
              runSpacing: 4,
              children: [
                Text(
                  'HỒ SƠ ${item.categoryLabel} • ${item.code}',
                  style: const TextStyle(
                    color: AppColors.inkBlue,
                    fontWeight: FontWeight.w800,
                    fontSize: 11.5,
                    letterSpacing: 0.9,
                    fontFamily: 'monospace',
                  ),
                ),
                StatusPill(
                  icon: isEquipped
                      ? Icons.check_circle
                      : (isUnlocked
                          ? Icons.inventory_2_outlined
                          : Icons.lock_outline),
                  label: isEquipped
                      ? 'Đang mặc'
                      : (isUnlocked ? 'Đã sở hữu' : 'Chưa mở khóa'),
                  foregroundColor: isEquipped
                      ? AppColors.successSage
                      : (isUnlocked
                          ? AppColors.inkBlue
                          : AppColors.amberWarning),
                  backgroundColor: isEquipped
                      ? AppColors.successSoft
                      : (isUnlocked
                          ? AppColors.waterSoft
                          : AppColors.amberGold.withAlpha(32)),
                  borderColor: isEquipped
                      ? AppColors.successSage.withAlpha(150)
                      : (isUnlocked
                          ? AppColors.waterBlue.withAlpha(110)
                          : AppColors.amberGold.withAlpha(150)),
                ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      width: 54,
                      height: 54,
                      decoration: BoxDecoration(
                        color: isUnlocked
                            ? item.placeholderColor.withAlpha(42)
                            : AppColors.warmPaper,
                        border: Border.all(
                          color: isUnlocked ? tierColor : AppColors.kraftBrown,
                          width: 1.5,
                        ),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Icon(
                        isUnlocked ? item.placeholderIcon : Icons.lock_outline,
                        color: isUnlocked
                            ? AppColors.charcoal
                            : AppColors.mutedInk,
                        size: 26,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Wrap(
                            spacing: 6,
                            runSpacing: 4,
                            crossAxisAlignment: WrapCrossAlignment.center,
                            children: [
                              _buildTierTag(item),
                              Text(
                                '${item.styleScore}đ phong cách',
                                style: TextStyle(
                                  color: item.rarity == Rarity.ssr
                                      ? AppColors.amberWarning
                                      : tierColor,
                                  fontWeight: FontWeight.w800,
                                  fontSize: 12,
                                ),
                              ),
                              if (styleDelta != 0)
                                Text(
                                  '(${styleDelta > 0 ? '+' : ''}$styleDeltađ)',
                                  style: TextStyle(
                                    color: styleDelta > 0
                                        ? AppColors.successSage
                                        : AppColors.mutedInk,
                                    fontSize: 11.5,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                            ],
                          ),
                          const SizedBox(height: 4),
                          Text(
                            item.name,
                            style: const TextStyle(
                              color: AppColors.charcoal,
                              fontWeight: FontWeight.w800,
                              fontSize: 15,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            item.description,
                            style: const TextStyle(
                              color: AppColors.mutedInk,
                              fontSize: 12,
                              height: 1.35,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(
                      child: _buildStatRow(item, ItemStat.focus, isUnlocked),
                    ),
                    const SizedBox(width: 14),
                    Expanded(
                      child: _buildStatRow(item, ItemStat.calm, isUnlocked),
                    ),
                  ],
                ),
                const SizedBox(height: 6),
                Row(
                  children: [
                    Expanded(
                      child: _buildStatRow(item, ItemStat.energy, isUnlocked),
                    ),
                    const SizedBox(width: 14),
                    Expanded(
                      child: _buildStatRow(item, ItemStat.charm, isUnlocked),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                if (isEquipped)
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 10,
                    ),
                    decoration: BoxDecoration(
                      color: AppColors.successSoft,
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(
                        color: AppColors.successSage.withAlpha(160),
                      ),
                    ),
                    child: const Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          Icons.check_circle,
                          size: 18,
                          color: AppColors.successSage,
                        ),
                        SizedBox(width: 8),
                        Flexible(
                          child: Text(
                            'Đang trang bị trên nhân vật',
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              color: AppColors.successSage,
                              fontWeight: FontWeight.w800,
                              fontSize: 13.5,
                            ),
                          ),
                        ),
                      ],
                    ),
                  )
                else if (isUnlocked)
                  FilledButton.icon(
                    onPressed: () {
                      HapticFeedback.lightImpact();
                      controller.equipItem(item);
                    },
                    icon: const Icon(Icons.checkroom_outlined, size: 19),
                    label: const Text('Mặc trang bị này'),
                    style: FilledButton.styleFrom(
                      backgroundColor: AppColors.inkBlue,
                      foregroundColor: AppColors.warmPaper,
                    ),
                  )
                else if (!item.isRedeemableWithIntimacy)
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 10,
                    ),
                    decoration: BoxDecoration(
                      color: AppColors.amberGold.withAlpha(32),
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(color: AppColors.amberGold),
                    ),
                    child: const Row(
                      children: [
                        Icon(
                          Icons.auto_awesome,
                          size: 18,
                          color: AppColors.amberWarning,
                        ),
                        SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            'Độc quyền Gacha • SSR không đổi bằng điểm, chỉ mở qua quay Gacha (bảo hiểm ${GachaConstants.ssrPityLimit} lượt).',
                            style: TextStyle(
                              color: AppColors.charcoal,
                              fontWeight: FontWeight.w700,
                              fontSize: 12,
                            ),
                          ),
                        ),
                      ],
                    ),
                  )
                else
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Text(
                        'Cách mở khóa: Quay Gacha (bậc ${item.rarityLabel}) hoặc đổi trực tiếp bằng ${item.shopIntimacyCost} Điểm thân mật.',
                        style: const TextStyle(
                          color: AppColors.mutedInk,
                          fontSize: 12,
                        ),
                      ),
                      const SizedBox(height: 8),
                      FilledButton.icon(
                        onPressed: canRedeem
                            ? () async {
                                HapticFeedback.mediumImpact();
                                await controller
                                    .redeemCostumeWithIntimacy(item);
                              }
                            : null,
                        icon: Icon(
                          canRedeem
                              ? Icons.lock_open_rounded
                              : Icons.lock_outline,
                          size: 18,
                        ),
                        label: Text(
                          canRedeem
                              ? 'Đổi ngay (${item.shopIntimacyCost} Điểm thân mật)'
                              : 'Cần thêm $missingPoints Điểm để đổi (${item.shopIntimacyCost}đ)',
                        ),
                        style: FilledButton.styleFrom(
                          backgroundColor: AppColors.amberGold,
                          foregroundColor: AppColors.charcoal,
                          disabledBackgroundColor: AppColors.warmPaper,
                          disabledForegroundColor: AppColors.mutedInk,
                        ),
                      ),
                    ],
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStatRow(CostumeItem item, ItemStat stat, bool isUnlocked) {
    final value = item.stats[stat] ?? 0;
    final fillColor =
        isUnlocked ? AppColors.forRarity(item.rarity) : AppColors.kraftBrown;

    return Row(
      children: [
        Icon(stat.icon, size: 13, color: AppColors.mutedInk),
        const SizedBox(width: 5),
        Expanded(
          child: Text(
            stat.label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              color: AppColors.charcoal,
              fontSize: 11.5,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
        ...List.generate(GachaConstants.maxStatBars, (i) {
          final filled = i < value;
          return Container(
            width: 7,
            height: 7,
            margin: const EdgeInsets.only(left: 2.5),
            decoration: BoxDecoration(
              color: filled ? fillColor : Colors.transparent,
              borderRadius: BorderRadius.circular(1.5),
              border: Border.all(
                color: filled ? fillColor : AppColors.kraftBrown.withAlpha(170),
              ),
            ),
          );
        }),
      ],
    );
  }

  Widget _buildTierTag(CostumeItem item) {
    final color = AppColors.forRarity(item.rarity);
    final fg =
        item.rarity == Rarity.ssr ? AppColors.charcoal : AppColors.warmPaper;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(5),
      ),
      child: Text(
        item.rarityLabel,
        style: TextStyle(
          color: fg,
          fontWeight: FontWeight.w900,
          fontSize: 11,
          fontFamily: 'monospace',
        ),
      ),
    );
  }

  Widget _buildCategoryGrid(
    MizubiAppState controller,
    CostumeCategory category,
  ) {
    final items = CostumeCatalog.getByCategory(category);

    return Builder(
      builder: (innerContext) {
        return LayoutBuilder(
          builder: (context, constraints) {
            final textScale = MediaQuery.textScalerOf(context).scale(1.0);
            final bottomSafe = MediaQuery.paddingOf(context).bottom;
            final columns =
                (constraints.maxWidth < AppLayout.compactWardrobeWidth ||
                        textScale > AppLayout.largeTextScaleThreshold)
                    ? AppLayout.wardrobeGridColumnsCompact
                    : AppLayout.wardrobeGridColumnsWide;

            return CustomScrollView(
              key: ValueKey('wardrobe_grid_${category.name}'),
              slivers: [
                SliverOverlapInjector(
                  handle: NestedScrollView.sliverOverlapAbsorberHandleFor(
                    innerContext,
                  ),
                ),
                SliverPadding(
                  padding: EdgeInsets.fromLTRB(
                    16,
                    12,
                    16,
                    bottomSafe +
                        kBottomNavigationBarHeight +
                        AppLayout.minTouchTarget,
                  ),
                  sliver: SliverGrid(
                    gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: columns,
                      mainAxisSpacing: 10,
                      crossAxisSpacing: 10,
                      childAspectRatio:
                          columns == AppLayout.wardrobeGridColumnsCompact
                              ? AppLayout.wardrobeCardAspectCompact
                              : AppLayout.wardrobeCardAspectWide,
                    ),
                    delegate: SliverChildBuilderDelegate(
                      (context, index) {
                        final item = items[index];
                        final isUnlocked = controller.isUnlocked(item.id);
                        final isEquipped = controller.isEquipped(item);
                        final isFocused = _focusedItemId == item.id;
                        final tierColor = AppColors.forRarity(item.rarity);
                        final statusShort = isEquipped
                            ? 'Đang mặc'
                            : (isUnlocked
                                ? 'Đã có'
                                : (item.isRedeemableWithIntimacy
                                    ? '${item.shopIntimacyCost}đ'
                                    : 'Gacha'));
                        final ribbonFg = isUnlocked
                            ? (item.rarity == Rarity.ssr
                                ? AppColors.charcoal
                                : AppColors.warmPaper)
                            : tierColor;

                        return Semantics(
                          button: true,
                          label:
                              '${item.name}, bậc ${item.rarityLabel}, ${isEquipped ? "đang mặc" : (isUnlocked ? "đã sở hữu" : "chưa mở khóa, giá ${item.shopIntimacyCost} điểm thân mật")}',
                          child: InkWell(
                            key: ValueKey('wardrobe_item_${item.id}'),
                            borderRadius: BorderRadius.circular(12),
                            onTap: () {
                              HapticFeedback.selectionClick();
                              setState(() => _focusedItemId = item.id);
                              if (isUnlocked) {
                                controller.equipItem(item);
                              }
                            },
                            child: Container(
                              decoration: BoxDecoration(
                                color: AppColors.paperCard,
                                borderRadius: BorderRadius.circular(12),
                                border: Border.all(
                                  color: isEquipped
                                      ? AppColors.successSage
                                      : (isFocused
                                          ? AppColors.inkBlue
                                          : AppColors.kraftBrown
                                              .withAlpha(165)),
                                  width: isEquipped || isFocused ? 2.0 : 1.1,
                                ),
                              ),
                              clipBehavior: Clip.antiAlias,
                              child: Column(
                                children: [
                                  Expanded(
                                    child: Stack(
                                      alignment: Alignment.center,
                                      children: [
                                        Container(
                                          width: 44,
                                          height: 44,
                                          decoration: BoxDecoration(
                                            color: isUnlocked
                                                ? item.placeholderColor
                                                    .withAlpha(38)
                                                : AppColors.warmPaper,
                                            shape: BoxShape.circle,
                                            border: Border.all(
                                              color: isUnlocked
                                                  ? tierColor
                                                  : AppColors.kraftBrown,
                                              width: 1.4,
                                            ),
                                          ),
                                          child: Icon(
                                            isUnlocked
                                                ? item.placeholderIcon
                                                : Icons.lock_outline,
                                            color: isUnlocked
                                                ? AppColors.charcoal
                                                : AppColors.mutedInk,
                                            size: 22,
                                          ),
                                        ),
                                        Positioned(
                                          top: 6,
                                          right: 6,
                                          child: Icon(
                                            isEquipped
                                                ? Icons.check_circle
                                                : (isUnlocked
                                                    ? Icons.verified_outlined
                                                    : Icons.lock),
                                            color: isEquipped
                                                ? AppColors.successSage
                                                : (isUnlocked
                                                    ? AppColors.inkBlue
                                                        .withAlpha(170)
                                                    : AppColors.amberWarning),
                                            size: 16,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                  Padding(
                                    padding: const EdgeInsets.symmetric(
                                        horizontal: 6),
                                    child: Text(
                                      item.name,
                                      maxLines: 2,
                                      textAlign: TextAlign.center,
                                      overflow: TextOverflow.ellipsis,
                                      style: TextStyle(
                                        color: isUnlocked
                                            ? AppColors.charcoal
                                            : AppColors.mutedInk,
                                        fontSize: 11,
                                        fontWeight: FontWeight.w700,
                                        height: 1.2,
                                      ),
                                    ),
                                  ),
                                  const SizedBox(height: 5),
                                  Container(
                                    width: double.infinity,
                                    padding: const EdgeInsets.symmetric(
                                      vertical: 4.5,
                                      horizontal: 7,
                                    ),
                                    color: isUnlocked
                                        ? tierColor
                                        : AppColors.warmPaper,
                                    child: Row(
                                      mainAxisAlignment:
                                          MainAxisAlignment.spaceBetween,
                                      children: [
                                        Text(
                                          item.rarityLabel,
                                          style: TextStyle(
                                            color: ribbonFg,
                                            fontWeight: FontWeight.w900,
                                            fontSize: 10.5,
                                            fontFamily: 'monospace',
                                          ),
                                        ),
                                        Flexible(
                                          child: Text(
                                            statusShort,
                                            maxLines: 1,
                                            overflow: TextOverflow.ellipsis,
                                            style: TextStyle(
                                              color: isUnlocked
                                                  ? ribbonFg
                                                  : AppColors.amberWarning,
                                              fontWeight: FontWeight.w800,
                                              fontSize: 10.5,
                                            ),
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        );
                      },
                      childCount: items.length,
                    ),
                  ),
                ),
              ],
            );
          },
        );
      },
    );
  }
}

class _PinnedTabBarDelegate extends SliverPersistentHeaderDelegate {
  final TabBar tabBar;

  const _PinnedTabBarDelegate(this.tabBar);

  @override
  double get minExtent => tabBar.preferredSize.height;

  @override
  double get maxExtent => tabBar.preferredSize.height;

  @override
  Widget build(
    BuildContext context,
    double shrinkOffset,
    bool overlapsContent,
  ) {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.warmPaper,
        border: Border(
          top: BorderSide(color: AppColors.kraftBrown.withAlpha(140)),
          bottom: BorderSide(color: AppColors.kraftBrown.withAlpha(140)),
        ),
      ),
      child: tabBar,
    );
  }

  @override
  bool shouldRebuild(covariant _PinnedTabBarDelegate oldDelegate) => false;
}
