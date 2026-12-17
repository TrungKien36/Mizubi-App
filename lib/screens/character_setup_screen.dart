import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../constants.dart';
import '../main.dart';
import '../data/costume_data.dart';
import '../data/profile_data.dart';
import '../theme.dart';
import '../widgets/chibi_character_widget.dart';

class CharacterSetupScreen extends StatefulWidget {
  final bool isEditing;

  const CharacterSetupScreen({
    super.key,
    this.isEditing = false,
  });

  @override
  State<CharacterSetupScreen> createState() => _CharacterSetupScreenState();
}

class _CharacterSetupScreenState extends State<CharacterSetupScreen> {
  late TextEditingController _nameController;
  late CharacterGender _selectedGender;
  late String _selectedHairId;
  late String _selectedHairColor;
  late String _selectedSkinToneId;
  bool _previewingBaseHair = false;
  int _previewTick = 0;

  @override
  void initState() {
    super.initState();
    final profile = MizubiApp.read(context).profile;
    final initialName =
        profile.characterName == ProfileDefaults.defaultCharacterName
            ? ''
            : profile.characterName;
    _nameController = TextEditingController(text: initialName);
    _selectedGender = CharacterGenderExt.fromId(profile.characterGender);
    _selectedHairId = profile.baseHairId;
    _selectedHairColor = profile.baseHairColor;
    _selectedSkinToneId = profile.skinToneId;

    final validHairs = CharacterCreationCatalog.hairsForGender(_selectedGender);
    if (!validHairs.any((h) => h.id == _selectedHairId)) {
      _selectedHairId = validHairs.first.id;
    }
  }

  @override
  void dispose() {
    _nameController.dispose();
    super.dispose();
  }

  CharacterAppearance get _liveAppearance {
    final raw = _nameController.text.trim();
    return CharacterAppearance(
      characterName: raw.isEmpty ? ProfileDefaults.defaultCharacterName : raw,
      gender: _selectedGender,
      baseHairId: _selectedHairId,
      baseHairColor: _selectedHairColor,
      skinToneId: _selectedSkinToneId,
    );
  }

  void _selectGender(CharacterGender gender) {
    if (_selectedGender == gender) return;
    HapticFeedback.selectionClick();
    final hairs = CharacterCreationCatalog.hairsForGender(gender);
    setState(() {
      _selectedGender = gender;
      if (!hairs.any((h) => h.id == _selectedHairId)) {
        _selectedHairId = hairs.first.id;
      }
      _previewTick += 1;
    });
  }

  Future<void> _submit() async {
    HapticFeedback.mediumImpact();
    final controller = MizubiApp.read(context);
    await controller.saveCharacterSetup(
      name: _nameController.text,
      gender: _selectedGender,
      baseHairId: _selectedHairId,
      baseHairColor: _selectedHairColor,
      skinToneId: _selectedSkinToneId,
    );
    if (!mounted) return;
    if (widget.isEditing) {
      if (Navigator.of(context).canPop()) {
        Navigator.of(context).pop();
      }
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          backgroundColor: AppColors.successSage,
          content: Text(
            'Đã cập nhật hồ sơ nhân vật ${controller.characterDisplayName}!',
          ),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final controller = MizubiApp.of(context);
    final hairsForGender =
        CharacterCreationCatalog.hairsForGender(_selectedGender);
    final starterOutfit =
        CostumeCatalog.getById(ProfileDefaults.defaultOutfitId);
    final baseHairSlot = CostumeCatalog.getById(ProfileDefaults.defaultHairId);
    final previewOutfit =
        widget.isEditing ? controller.equippedOutfit : starterOutfit;
    final previewHair = (widget.isEditing && !_previewingBaseHair)
        ? controller.equippedHair
        : baseHairSlot;
    final previewAccessory = widget.isEditing
        ? controller.equippedAccessory
        : CostumeCatalog.noneAccessory;

    return Scaffold(
      appBar: AppBar(
        title: Text(
          widget.isEditing ? 'Tùy Chỉnh Nhân Vật' : 'Hồ Sơ Nhân Sự Mới',
          style: const TextStyle(fontWeight: FontWeight.w800),
        ),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
          padding: EdgeInsets.fromLTRB(
            18,
            8,
            18,
            MediaQuery.paddingOf(context).bottom + 24,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              ChibiCharacterWidget(
                outfit: previewOutfit,
                hair: previewHair,
                accessory: previewAccessory,
                appearance: _liveAppearance,
                desk: controller.equippedDesk,
                mood: 'Bình thường',
                expression: ChibiExpression.focused,
                reactionTick: _previewTick,
                height: 220,
              ),
              const SizedBox(height: 10),
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 12, vertical: 9),
                decoration: BoxDecoration(
                  color: AppColors.paperCard,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: AppColors.kraftBrown),
                ),
                child: Row(
                  children: [
                    Icon(
                      widget.isEditing
                          ? Icons.checkroom_outlined
                          : Icons.badge_outlined,
                      size: 18,
                      color: AppColors.inkBlue,
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        widget.isEditing
                            ? 'Trang phục đang mặc: ${controller.equippedOutfit.name} (giữ nguyên ngoại trang Gacha khi lưu).'
                            : (_selectedGender == CharacterGender.male
                                ? 'Trang phục khởi đầu (Miễn phí): Trang phục cơ bản dành cho Nam.'
                                : 'Trang phục khởi đầu (Miễn phí): Trang phục cơ bản dành cho Nữ.'),
                        style: const TextStyle(
                          fontSize: 12,
                          color: AppColors.mutedInk,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(14),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Tên nhân vật (tối đa ${HydrationConstants.maxCharacterNameLength} ký tự)',
                        style: TextStyle(
                          fontWeight: FontWeight.w800,
                          fontSize: 14,
                        ),
                      ),
                      const SizedBox(height: 8),
                      TextField(
                        controller: _nameController,
                        maxLength: HydrationConstants.maxCharacterNameLength,
                        textInputAction: TextInputAction.done,
                        onTapOutside: (_) =>
                            FocusManager.instance.primaryFocus?.unfocus(),
                        onSubmitted: (_) =>
                            FocusManager.instance.primaryFocus?.unfocus(),
                        decoration: const InputDecoration(
                          hintText: ProfileDefaults.defaultCharacterName,
                          prefixIcon: Icon(Icons.person_outline),
                          counterText: '',
                        ),
                        onChanged: (_) => setState(() {}),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 12),
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(14),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Giới tính',
                        style: TextStyle(
                          fontWeight: FontWeight.w800,
                          fontSize: 14,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Row(
                        children: [
                          Expanded(
                            child: _buildGenderButton(
                              gender: CharacterGender.female,
                              icon: Icons.face_3_outlined,
                              label: 'Nữ',
                            ),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: _buildGenderButton(
                              gender: CharacterGender.male,
                              icon: Icons.face_6_outlined,
                              label: 'Nam',
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 12),
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(14),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Kiểu tóc (${_selectedGender.label})',
                        style: const TextStyle(
                          fontWeight: FontWeight.w800,
                          fontSize: 14,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        children: hairsForGender.map((hairOpt) {
                          final isSelected = _selectedHairId == hairOpt.id;
                          return ChoiceChip(
                            label: Text(hairOpt.name),
                            selected: isSelected,
                            selectedColor: AppColors.amberGold.withAlpha(60),
                            backgroundColor: AppColors.warmPaper,
                            labelStyle: TextStyle(
                              fontWeight: isSelected
                                  ? FontWeight.w800
                                  : FontWeight.w600,
                              color: AppColors.charcoal,
                            ),
                            side: BorderSide(
                              color: isSelected
                                  ? AppColors.amberGold
                                  : AppColors.kraftBrown,
                              width: isSelected ? 1.6 : 1.0,
                            ),
                            onSelected: (_) {
                              HapticFeedback.selectionClick();
                              setState(() {
                                _selectedHairId = hairOpt.id;
                                _previewingBaseHair = true;
                                _previewTick += 1;
                              });
                            },
                          );
                        }).toList(),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 12),
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(14),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Màu tóc',
                        style: TextStyle(
                          fontWeight: FontWeight.w800,
                          fontSize: 14,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        children:
                            CharacterCreationCatalog.hairColors.map((colorOpt) {
                          final isSelected = _selectedHairColor == colorOpt.id;
                          return InkWell(
                            borderRadius: BorderRadius.circular(10),
                            onTap: () {
                              HapticFeedback.selectionClick();
                              setState(() {
                                _selectedHairColor = colorOpt.id;
                                _previewingBaseHair = true;
                                _previewTick += 1;
                              });
                            },
                            child: Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 11,
                                vertical: 8,
                              ),
                              decoration: BoxDecoration(
                                color: isSelected
                                    ? AppColors.amberGold.withAlpha(45)
                                    : AppColors.warmPaper,
                                borderRadius: BorderRadius.circular(10),
                                border: Border.all(
                                  color: isSelected
                                      ? AppColors.amberGold
                                      : AppColors.kraftBrown,
                                  width: isSelected ? 1.6 : 1.0,
                                ),
                              ),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Container(
                                    width: 16,
                                    height: 16,
                                    decoration: BoxDecoration(
                                      color: colorOpt.color,
                                      shape: BoxShape.circle,
                                      border: Border.all(
                                        color: AppColors.charcoal,
                                        width: 1.2,
                                      ),
                                    ),
                                  ),
                                  const SizedBox(width: 6),
                                  Text(
                                    colorOpt.name,
                                    style: TextStyle(
                                      fontSize: 12.5,
                                      fontWeight: isSelected
                                          ? FontWeight.w800
                                          : FontWeight.w600,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          );
                        }).toList(),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 12),
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(14),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Tông da',
                        style: TextStyle(
                          fontWeight: FontWeight.w800,
                          fontSize: 14,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        children:
                            CharacterCreationCatalog.skinTones.map((skinOpt) {
                          final isSelected = _selectedSkinToneId == skinOpt.id;
                          return InkWell(
                            borderRadius: BorderRadius.circular(10),
                            onTap: () {
                              HapticFeedback.selectionClick();
                              setState(() {
                                _selectedSkinToneId = skinOpt.id;
                                _previewTick += 1;
                              });
                            },
                            child: Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 11,
                                vertical: 8,
                              ),
                              decoration: BoxDecoration(
                                color: isSelected
                                    ? AppColors.amberGold.withAlpha(45)
                                    : AppColors.warmPaper,
                                borderRadius: BorderRadius.circular(10),
                                border: Border.all(
                                  color: isSelected
                                      ? AppColors.amberGold
                                      : AppColors.kraftBrown,
                                  width: isSelected ? 1.6 : 1.0,
                                ),
                              ),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Container(
                                    width: 16,
                                    height: 16,
                                    decoration: BoxDecoration(
                                      color: skinOpt.skinColor,
                                      shape: BoxShape.circle,
                                      border: Border.all(
                                        color: AppColors.charcoal,
                                        width: 1.2,
                                      ),
                                    ),
                                  ),
                                  const SizedBox(width: 6),
                                  Text(
                                    skinOpt.name.trim(),
                                    style: TextStyle(
                                      fontSize: 12.5,
                                      fontWeight: isSelected
                                          ? FontWeight.w800
                                          : FontWeight.w600,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          );
                        }).toList(),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 20),
              FilledButton.icon(
                onPressed: _submit,
                icon: Icon(
                  widget.isEditing ? Icons.save_outlined : Icons.work_outline,
                ),
                label: Text(
                  widget.isEditing ? 'Lưu thay đổi' : 'Bắt đầu ngày làm việc',
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                style: FilledButton.styleFrom(
                  minimumSize: const Size(double.infinity, 54),
                  backgroundColor: AppColors.inkBlue,
                  foregroundColor: AppColors.warmPaper,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildGenderButton({
    required CharacterGender gender,
    required IconData icon,
    required String label,
  }) {
    final isSelected = _selectedGender == gender;
    return OutlinedButton.icon(
      onPressed: () => _selectGender(gender),
      icon: Icon(icon, size: 19),
      label: Text(label),
      style: OutlinedButton.styleFrom(
        backgroundColor: isSelected
            ? AppColors.amberGold.withAlpha(48)
            : AppColors.warmPaper,
        foregroundColor: AppColors.charcoal,
        side: BorderSide(
          color: isSelected ? AppColors.amberGold : AppColors.kraftBrown,
          width: isSelected ? 1.8 : 1.1,
        ),
      ),
    );
  }
}
