import 'dart:math';
import 'package:flutter/material.dart';
import '../controllers/app_controller.dart';
import '../models/costume_item.dart';
import '../models/user_profile.dart';
import 'app_theme.dart';

/// 6 lớp cơ bản của nhân vật Chibi, sắp xếp từ sau ra trước.
/// Khung tọa độ chuẩn: 220x260 (tổng chiều cao nhân vật H = 224px từ y = 20 đến sàn y = 244):
///   - Đầu + tóc: y 20..148 (128px = 57.1% H, trong khoảng 55-60%), rộng đầu 120px (~1.62x vai)
///   - Thân tam giác/trapezoid mềm: y 148..199 (51px = 22.8% H, trong khoảng 20-25%)
///   - Chân củ cải ngắn + bàn chân nhỏ neo sàn: y 199..244 (45px = 20.0% H, phần lộ dưới áo 18.8% H)
///
/// Tương thích 1-1 với bộ ảnh PNG nền trong suốt trong tương lai:
///   1. hairBack  -> assets/images/hairs/{hair.id}_back.png
///   2. body      -> assets/images/body/chibi_base.png
///   3. outfit    -> {outfit.assetPath}
///   4. face      -> assets/images/expressions/{expression.name}.png
///   5. hairFront -> {hair.assetPath}
///   6. accessory -> {accessory.assetPath}
enum ChibiLayer {
  hairBack,
  body,
  outfit,
  face,
  hairFront,
  accessory,
}

/// Widget nhân vật Chibi văn phòng kiểu "đầu lớn, thân tam giác, chân củ cải" nguyên bản.
/// - Nhận cấu hình cá nhân hóa [CharacterAppearance] (giới tính, kiểu tóc cơ bản, màu tóc, tông da).
/// - Khi đứng yên: đứng vững hoàn toàn, bàn chân neo cố định trên sàn (không bob lên xuống).
/// - Khi bấm uống nước / nhận thưởng: phản hồi phóng to nhẹ 210ms neo tại đáy bàn chân.
class ChibiCharacterWidget extends StatefulWidget {
  final CostumeItem outfit;
  final CostumeItem hair;
  final CostumeItem accessory;
  final CharacterAppearance appearance;
  final DeskBackgroundItem? desk;
  final String mood;
  final ChibiExpression? expression;
  final double waterProgress;
  final int reactionTick;
  final int celebrationTick;
  final int ssrSparkleTick;
  final double height;
  final bool showDeskBadge;
  final bool enableIdleAnimation;

  const ChibiCharacterWidget({
    super.key,
    required this.outfit,
    required this.hair,
    required this.accessory,
    required this.mood,
    this.appearance = const CharacterAppearance(),
    this.expression,
    this.desk,
    this.waterProgress = 0.0,
    this.reactionTick = 0,
    this.celebrationTick = 0,
    this.ssrSparkleTick = 0,
    this.height = 250,
    this.showDeskBadge = false,
    this.enableIdleAnimation = true,
  });

  /// Ánh xạ chuỗi mood cũ sang ChibiExpression để tương thích ngược.
  static ChibiExpression resolveExpression(
    String mood,
    ChibiExpression? explicit,
  ) {
    if (explicit != null) return explicit;
    switch (mood) {
      case 'Mệt mỏi':
      case 'Thiếu nước':
        return ChibiExpression.dehydrated;
      case 'Cần kiểm tra':
      case 'Đã vượt mục tiêu':
        return ChibiExpression.worried;
      case 'Vui vẻ':
      case 'Đã đạt mục tiêu':
        return ChibiExpression.hydrated;
      case 'Bình thường':
      case 'Đang tập trung':
      case 'Gần đạt mục tiêu':
      default:
        return ChibiExpression.focused;
    }
  }

  @override
  State<ChibiCharacterWidget> createState() => _ChibiCharacterWidgetState();
}

class _ChibiCharacterWidgetState extends State<ChibiCharacterWidget>
    with TickerProviderStateMixin {
  late final AnimationController _ambientController;
  late final AnimationController _pulseController;
  late final AnimationController _burstController;
  bool _isSsrBurst = false;

  @override
  void initState() {
    super.initState();
    // Chỉ phục vụ chớp mắt chu kỳ, rung rất nhẹ đuôi tóc (~1.2px) và hạt sáng; KHÔNG di chuyển cơ thể
    _ambientController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 4400),
    );
    // Phản hồi ngắn 210ms (180-250ms) khi ghi nhận uống nước hoặc nhận thưởng
    _pulseController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 210),
      value: 1.0,
    );
    // Hiệu ứng lấp lánh ngắn khi đạt mục tiêu hoặc nổ SSR
    _burstController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 700),
      value: 1.0,
    );
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _syncAmbientAnimation();
  }

  @override
  void didUpdateWidget(covariant ChibiCharacterWidget oldWidget) {
    super.didUpdateWidget(oldWidget);
    _syncAmbientAnimation();

    final reducedMotion = _isReducedMotion;
    if (!reducedMotion && widget.reactionTick != oldWidget.reactionTick) {
      _pulseController.forward(from: 0.0);
    }
    if (!reducedMotion && widget.ssrSparkleTick != oldWidget.ssrSparkleTick) {
      _isSsrBurst = true;
      _burstController.forward(from: 0.0);
    } else if (!reducedMotion &&
        widget.celebrationTick != oldWidget.celebrationTick) {
      _isSsrBurst = false;
      _burstController.forward(from: 0.0);
    }
  }

  bool get _isReducedMotion =>
      MediaQuery.maybeDisableAnimationsOf(context) ?? false;

  void _syncAmbientAnimation() {
    final shouldRun = widget.enableIdleAnimation && !_isReducedMotion;
    if (shouldRun && !_ambientController.isAnimating) {
      _ambientController.repeat();
    } else if (!shouldRun && _ambientController.isAnimating) {
      _ambientController.stop();
      _ambientController.value = 0.0;
    }
  }

  @override
  void dispose() {
    _ambientController.dispose();
    _pulseController.dispose();
    _burstController.dispose();
    super.dispose();
  }

  /// Cửa sổ chớp mắt ngắn (~150ms) mỗi ~4.4 giây
  double _computeBlinkAmount(double t) {
    const start = 0.935;
    const mid = 0.96;
    const end = 0.985;
    if (t < start || t > end) return 0.0;
    if (t <= mid) return (t - start) / (mid - start);
    return 1.0 - (t - mid) / (end - mid);
  }

  @override
  Widget build(BuildContext context) {
    final activeDesk = widget.desk ?? DeskCatalog.allDesks.first;
    final expression =
        ChibiCharacterWidget.resolveExpression(widget.mood, widget.expression);
    final reducedMotion = _isReducedMotion;

    return Semantics(
      label:
          'Nhân vật Chibi ${widget.appearance.characterName} đang ở trạng thái ${widget.mood}, mặc ${widget.outfit.name}',
      child: Container(
        height: widget.height,
        width: double.infinity,
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: [activeDesk.topGradient, activeDesk.bottomGradient],
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
          ),
          borderRadius: BorderRadius.circular(18),
          border: Border.all(
            color: expression == ChibiExpression.ssrSurprise
                ? AppColors.amberGlow
                : activeDesk.borderColor.withAlpha(185),
            width: expression == ChibiExpression.ssrSurprise ? 2.0 : 1.4,
          ),
          boxShadow: [
            BoxShadow(
              color: AppColors.charcoal.withAlpha(40),
              blurRadius: 12,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        clipBehavior: Clip.antiAlias,
        child: Stack(
          alignment: Alignment.bottomCenter,
          children: [
            // Phông nền văn phòng & đường mặt sàn cố định nơi bàn chân đứng
            Positioned.fill(
              child: CustomPaint(
                painter: _OfficeStageBackdropPainter(
                  deskColor: activeDesk.deskColor,
                  accentColor: expression == ChibiExpression.ssrSurprise
                      ? AppColors.amberGlow
                      : activeDesk.borderColor,
                  isDehydrated: expression == ChibiExpression.dehydrated,
                ),
              ),
            ),

            // Cột nước dịu nhẹ dâng ở nền đáy theo tiến độ uống nước
            Positioned(
              left: 0,
              right: 0,
              bottom: 0,
              child: AnimatedContainer(
                duration: reducedMotion
                    ? Duration.zero
                    : const Duration(milliseconds: 420),
                curve: Curves.easeOutCubic,
                height: widget.height *
                    widget.waterProgress.clamp(0.0, 1.0) *
                    0.20,
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [
                      AppColors.waterBlue.withAlpha(20),
                      AppColors.waterBlue.withAlpha(50),
                    ],
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                  ),
                ),
              ),
            ),

            // Nhân vật Chibi 6 lớp — neo đáy tại Alignment.bottomCenter để bàn chân KHÔNG rời sàn
            Positioned.fill(
              child: RepaintBoundary(
                child: AnimatedBuilder(
                  animation: Listenable.merge([
                    _ambientController,
                    _pulseController,
                    _burstController,
                  ]),
                  builder: (context, _) {
                    final ambientT =
                        reducedMotion ? 0.0 : _ambientController.value;
                    final blink =
                        reducedMotion ? 0.0 : _computeBlinkAmount(ambientT);
                    final bangSway =
                        reducedMotion ? 0.0 : sin(ambientT * 2 * pi) * 1.1;

                    // Phản hồi ngắn 210ms: phóng to nhẹ ~3.5% rồi trở về 1.0, neo cố định ở bàn chân
                    final pulseT = _pulseController.value;
                    final pulseScale =
                        pulseT >= 1.0 ? 1.0 : 1.0 + sin(pulseT * pi) * 0.036;

                    final burstProgress = _burstController.isAnimating
                        ? _burstController.value
                        : 0.0;

                    return Padding(
                      padding: const EdgeInsets.only(top: 12, bottom: 2),
                      child: Transform.scale(
                        scale: pulseScale,
                        alignment: Alignment.bottomCenter,
                        child: FittedBox(
                          fit: BoxFit.contain,
                          alignment: Alignment.bottomCenter,
                          child: SizedBox(
                            width: 220,
                            height: 260,
                            child: Stack(
                              children: [
                                for (final layer in ChibiLayer.values)
                                  _buildVectorLayer(
                                    layer: layer,
                                    expression: expression,
                                    blinkAmount: blink,
                                    bangSway: bangSway,
                                  ),
                                if (burstProgress > 0.0 ||
                                    expression == ChibiExpression.hydrated ||
                                    expression == ChibiExpression.ssrSurprise ||
                                    expression == ChibiExpression.eyeRested)
                                  CustomPaint(
                                    size: const Size(220, 260),
                                    painter: _AmbientEffectPainter(
                                      expression: expression,
                                      burstProgress: burstProgress,
                                      isSsrBurst: _isSsrBurst ||
                                          expression ==
                                              ChibiExpression.ssrSurprise,
                                      shimmerPhase: ambientT,
                                    ),
                                  ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    );
                  },
                ),
              ),
            ),

            // Phủ sắc trầm nhẹ khi thiếu nước
            if (expression == ChibiExpression.dehydrated)
              Positioned.fill(
                child: IgnorePointer(
                  child: Container(
                    color: AppColors.inkBlue.withAlpha(24),
                  ),
                ),
              ),

            // Nhãn góc làm việc ở góc trên trái
            if (widget.showDeskBadge)
              Positioned(
                top: 8,
                left: 10,
                child: Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
                  decoration: BoxDecoration(
                    color: AppColors.charcoal.withAlpha(195),
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(
                      color: AppColors.amberGold.withAlpha(130),
                      width: 1,
                    ),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        activeDesk.icon,
                        size: 13,
                        color: AppColors.amberGlow,
                      ),
                      const SizedBox(width: 5),
                      Text(
                        activeDesk.name,
                        style: const TextStyle(
                          color: AppColors.warmPaper,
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
      ),
    );
  }

  /// Xây dựng từng lớp nhân vật trên khung chuẩn 220x260.
  /// Khi có PNG nền trong suốt, thay CustomPaint bằng Image.asset(..., width: 220, height: 260, fit: BoxFit.contain).
  Widget _buildVectorLayer({
    required ChibiLayer layer,
    required ChibiExpression expression,
    required double blinkAmount,
    required double bangSway,
  }) {
    return CustomPaint(
      size: const Size(220, 260),
      painter: _RadishChibiPainter(
        layer: layer,
        outfit: widget.outfit,
        hair: widget.hair,
        accessory: widget.accessory,
        appearance: widget.appearance,
        mood: widget.mood,
        expression: expression,
        blinkAmount: blinkAmount,
        bangSway: bangSway,
      ),
    );
  }
}

/// Phông nền văn phòng trầm ấm với ánh đèn nhẹ và mặt sàn cố định.
class _OfficeStageBackdropPainter extends CustomPainter {
  final Color deskColor;
  final Color accentColor;
  final bool isDehydrated;

  const _OfficeStageBackdropPainter({
    required this.deskColor,
    required this.accentColor,
    required this.isDehydrated,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width * 0.5, size.height * 0.44);
    final haloRadius = size.shortestSide * 0.62;

    final glowPaint = Paint()
      ..shader = RadialGradient(
        colors: [
          accentColor.withAlpha(isDehydrated ? 20 : 48),
          accentColor.withAlpha(0),
        ],
      ).createShader(Rect.fromCircle(center: center, radius: haloRadius));
    canvas.drawCircle(center, haloRadius, glowPaint);

    final wallLine = Paint()
      ..color = AppColors.warmPaper.withAlpha(14)
      ..strokeWidth = 1;
    canvas.drawLine(
      Offset(size.width * 0.14, 0),
      Offset(size.width * 0.14, size.height * 0.87),
      wallLine,
    );
    canvas.drawLine(
      Offset(size.width * 0.86, 0),
      Offset(size.width * 0.86, size.height * 0.87),
      wallLine,
    );

    final floorY = size.height * 0.87;
    canvas.drawRect(
      Rect.fromLTRB(0, floorY, size.width, size.height),
      Paint()..color = AppColors.deepCharcoal.withAlpha(85),
    );
    canvas.drawLine(
      Offset(0, floorY),
      Offset(size.width, floorY),
      Paint()
        ..color = deskColor.withAlpha(120)
        ..strokeWidth = 1.4,
    );
  }

  @override
  bool shouldRepaint(covariant _OfficeStageBackdropPainter old) {
    return old.deskColor != deskColor ||
        old.accentColor != accentColor ||
        old.isDehydrated != isDehydrated;
  }
}

/// Painter vẽ nhân vật Chibi tỷ lệ 2 đầu (2-head chibi) theo phác họa bố cục cơ thể & bảng biểu cảm mới:
/// - Tổng chiều cao nhân vật H = 226px (y = 18 đến mặt sàn y = 244, tâm x = 110)
/// - Đầu + tóc: y 18..119 (101px, tỷ lệ 2 đầu chibi), má bầu bĩnh mềm mại, KHÔNG vẽ mũi
/// - Không cổ (chỉ khấc cổ rất ngắn y 118.5..125.5 kèm bóng cứng đậm dưới cằm)
/// - Thân hình quả lê mềm gọn (y 125..193), vai hẹp hơn đầu rõ rệt, bụng/hông tròn mềm
/// - Tay ngắn thả lỏng kết thúc ngang hông/đáy quần (y 126.5..193.5), bàn tay đơn giản không ngón tách rời (chỉ nét cong ngón cái chữ U nhỏ bên trong)
/// - Chân ngắn mũm mĩm vững chãi (y 192..244) tách gọn ở giữa, bàn chân đế phẳng hơi xoay nhẹ ra ngoài neo sàn y = 244
/// - 6 biểu cảm chi tiết (Bình thường, Mệt mỏi có quầng thâm, Lo lắng mồ hôi + miệng ngoằn ngoèo, U ám/Sốc có bóng trán, Vui vẻ mắt sao lấp lánh, Nghỉ mắt) — tuyệt đối KHÔNG vẽ mũi.
class _RadishChibiPainter extends CustomPainter {
  final ChibiLayer layer;
  final CostumeItem outfit;
  final CostumeItem hair;
  final CostumeItem accessory;
  final CharacterAppearance appearance;
  final String mood;
  final ChibiExpression expression;
  final double blinkAmount;
  final double bangSway;

  _RadishChibiPainter({
    required this.layer,
    required this.outfit,
    required this.hair,
    required this.accessory,
    required this.appearance,
    required this.mood,
    required this.expression,
    required this.blinkAmount,
    required this.bangSway,
  });

  static const Color _ink = Color(0xFF231819); // Nét viền nâu đen đồng nhất
  static const Color _bodyOutline = Color(0xFF231819);
  static const Color _blush = Color(0xFFE79FA2);
  static const Color _whiteCloth = Color(0xFFF7F5F0);
  static const Color _eyeIrisDark = Color(0xFF2B2133);
  static const Color _eyeIrisMid = Color(0xFF5A486B);

  // Bảng màu bộ mannequin cơ bản (áo ba lỗ & quần short xám nhạt trung tính)
  static const Color _tankGray = Color(0xFFD4D3CF);
  static const Color _tankGrayShadow = Color(0xFFC4C2BD);
  static const Color _shortsGray = Color(0xFFC8C7C3);
  static const Color _shortsGrayShadow = Color(0xFFB7B5B0);

  // Bảng màu đồng phục công sở than chì (khớp ảnh mẫu áo vest + sơ mi trắng + cà vạt đỏ)
  static const Color _charcoalSuit = Color(0xFF2C292A);
  static const Color _blackSkirt = Color(0xFF1D1B1C);
  static const Color _shoeBlack = Color(0xFF1D1B1C);
  static const Color _tieCrimson = Color(0xFFC7333B);
  static const Color _purpleAccent = Color(0xFF7E57C2);

  Color get _skin => appearance.resolvedSkinTone.skinColor;
  Color get _skinShadow => appearance.resolvedSkinTone.shadowColor;
  Color get _chinHardShadow => const Color(0xFF231819);

  bool get _isDehydrated => expression == ChibiExpression.dehydrated;
  bool get _isUrgentShock =>
      expression == ChibiExpression.worried && mood == 'Cần kiểm tra';
  double get _shoulderDroop => _isDehydrated ? 1.0 : 0.0;

  /// Nếu người dùng đang dùng slot tóc cơ bản ('hair_neat_black'), dùng kiểu tóc & màu tóc đã cá nhân hóa
  bool get _usingCustomBaseHair => hair.id == 'hair_neat_black';

  String get _effectiveHairStyleId =>
      _usingCustomBaseHair ? appearance.baseHairId : hair.id;

  Color get _hairMain =>
      _usingCustomBaseHair ? appearance.resolvedHairColor : hair.placeholderColor;

  Color get _hairShadow => Color.lerp(_hairMain, const Color(0xFF231819), 0.24)!;
  Color get _hairHighlight => Color.lerp(_hairMain, AppColors.warmPaper, 0.24)!;

  /// Bộ khởi đầu ('outfit_intern_shirt') hiển thị trang phục mannequin cơ bản trên bố cục 2 đầu mới
  bool get _isBaseMannequinOutfit =>
      outfit.id.isEmpty ||
      outfit.id == 'outfit_intern_shirt' ||
      outfit.id == 'outfit_base_mannequin';

  Color get _topGarmentColor {
    if (_isBaseMannequinOutfit) return _tankGray;
    if (outfit.id == 'outfit_senior_vest') return _charcoalSuit;
    if (outfit.id == 'outfit_ceo_gold') return const Color(0xFF28221D);
    return Color.lerp(outfit.placeholderColor, AppColors.charcoal, 0.34)!;
  }

  Color get _topGarmentShadow {
    if (_isBaseMannequinOutfit) return _tankGrayShadow;
    if (outfit.id == 'outfit_senior_vest') return const Color(0xFF1E1C1D);
    return Color.lerp(_topGarmentColor, AppColors.charcoal, 0.38)!;
  }

  Paint _fill(Color c) => Paint()..color = c;
  Paint _stroke(Color c, double w) => Paint()
    ..color = c
    ..style = PaintingStyle.stroke
    ..strokeWidth = w
    ..strokeCap = StrokeCap.round
    ..strokeJoin = StrokeJoin.round;

  @override
  void paint(Canvas canvas, Size size) {
    switch (layer) {
      case ChibiLayer.hairBack:
        _paintHairBack(canvas);
        break;
      case ChibiLayer.body:
        _paintRadishLegsAndFeet(canvas);
        break;
      case ChibiLayer.outfit:
        _paintTriangleTorsoAndShortArms(canvas);
        break;
      case ChibiLayer.face:
        _paintLargeCuteHead(canvas);
        break;
      case ChibiLayer.hairFront:
        _paintHairFront(canvas);
        break;
      case ChibiLayer.accessory:
        _paintAccessory(canvas);
        break;
    }
  }

  /// LỚP 1: Tóc sau trên hệ tọa độ trực tiếp 220x260 (đầu y: 25..119, vòm tóc trên y: 18)
  void _paintHairBack(Canvas canvas) {
    final styleId = _effectiveHairStyleId;
    final outline = _stroke(_ink, 2.35);

    final bool isLongHair = styleId == 'hair_f_long' ||
        styleId == 'hair_sakura_pink' ||
        styleId == 'hair_galaxy_aura' ||
        styleId == 'hair_honey_waves' ||
        styleId == 'hair_celestial_gold';
    final bool isTiedHair = styleId == 'hair_f_tied';
    final bool isTwinTail = styleId == 'hair_emerald_twin';
    final bool isMediumBob = styleId == 'hair_f_bob' ||
        styleId == 'hair_f_fringe' ||
        styleId == 'hair_brown_bob' ||
        styleId == 'hair_silver_tech';

    final backPath = Path();
    if (isLongHair) {
      // Tóc dài suôn mượt, phồng nhẹ quanh vòm đầu và hơi loe mềm xuống ngang hông (y = 190) giống ảnh mẫu
      backPath
        ..moveTo(57.5, 74.0)
        ..cubicTo(56.0, 14.0, 164.0, 14.0, 162.5, 74.0)
        ..cubicTo(165.5, 118.0, 168.5, 158.0, 173.0, 186.0)
        ..quadraticBezierTo(156.0, 194.5, 138.0, 190.5)
        ..quadraticBezierTo(110.0, 193.5, 82.0, 190.5)
        ..quadraticBezierTo(64.0, 194.5, 47.0, 186.0)
        ..cubicTo(51.5, 158.0, 54.5, 118.0, 57.5, 74.0)
        ..close();
    } else if (isMediumBob) {
      // Tóc bob ôm mềm ngang cổ/vai (y = 132)
      backPath
        ..moveTo(57.5, 74.0)
        ..cubicTo(56.0, 14.0, 164.0, 14.0, 162.5, 74.0)
        ..cubicTo(165.5, 102.0, 166.5, 120.0, 165.0, 131.0)
        ..quadraticBezierTo(148.0, 137.0, 110.0, 135.0)
        ..quadraticBezierTo(72.0, 137.0, 55.0, 131.0)
        ..cubicTo(53.5, 120.0, 54.5, 102.0, 57.5, 74.0)
        ..close();
    } else {
      // Tóc ngắn / tóc buộc nhẹ: ôm gọn vòm đầu tròn
      backPath
        ..moveTo(59.0, 74.0)
        ..cubicTo(57.5, 15.0, 162.5, 15.0, 161.0, 74.0)
        ..cubicTo(162.0, 96.0, 154.0, 112.0, 140.0, 116.5)
        ..quadraticBezierTo(110.0, 120.0, 80.0, 116.5)
        ..cubicTo(66.0, 112.0, 58.0, 96.0, 59.0, 74.0)
        ..close();
    }

    canvas.drawPath(backPath, _fill(_hairShadow));
    canvas.drawPath(backPath, outline);

    // Nếu là "Tóc buộc nhẹ" (hair_f_tied): vẽ đuôi tóc buộc mềm lệch nhẹ sau vai
    if (isTiedHair) {
      final ponytail = Path()
        ..moveTo(138.0, 106.0)
        ..cubicTo(158.0, 108.0, 168.0, 128.0, 160.0, 146.0)
        ..quadraticBezierTo(148.0, 150.0, 140.0, 136.0)
        ..quadraticBezierTo(135.0, 122.0, 138.0, 106.0)
        ..close();
      canvas.drawPath(ponytail, _fill(_hairMain));
      canvas.drawPath(ponytail, _stroke(_ink, 2.2));
      canvas.drawCircle(
        const Offset(140.0, 110.0),
        4.0,
        _fill(AppColors.amberGold),
      );
      canvas.drawCircle(const Offset(140.0, 110.0), 4.0, _stroke(_ink, 1.4));
    } else if (isTwinTail) {
      // Hai chùm tóc buộc cao hai bên cho Tóc Hai Chùm Ngọc Bích (SR)
      final leftTail = Path()
        ..moveTo(64.0, 56.0)
        ..cubicTo(42.0, 62.0, 34.0, 106.0, 42.0, 142.0)
        ..quadraticBezierTo(52.0, 146.0, 58.0, 130.0)
        ..cubicTo(56.0, 104.0, 59.0, 82.0, 66.0, 66.0)
        ..close();
      final rightTail = Path()
        ..moveTo(156.0, 56.0)
        ..cubicTo(178.0, 62.0, 186.0, 106.0, 178.0, 142.0)
        ..quadraticBezierTo(168.0, 146.0, 162.0, 130.0)
        ..cubicTo(164.0, 104.0, 161.0, 82.0, 154.0, 66.0)
        ..close();
      for (final tail in [leftTail, rightTail]) {
        canvas.drawPath(tail, _fill(_hairMain));
        canvas.drawPath(tail, _stroke(_ink, 2.2));
      }
      for (final x in [62.0, 158.0]) {
        canvas.drawCircle(Offset(x, 60.0), 4.8, _fill(AppColors.amberGlow));
        canvas.drawCircle(Offset(x, 60.0), 4.8, _stroke(_ink, 1.5));
      }
    }

    if (styleId == 'hair_celestial_gold') {
      // Hạt sao lấp lánh dọc đuôi tóc Ánh Trăng Hoàng Kim (SSR)
      for (final p in const [
        Offset(56.0, 152.0),
        Offset(164.0, 148.0),
        Offset(64.0, 176.0),
        Offset(156.0, 174.0),
      ]) {
        canvas.drawPath(_star(p, 4.4), _fill(AppColors.warmPaper));
      }
    }
  }

  /// LỚP 2 (ChibiLayer.body): Bố cục cơ thể Chibi tỷ lệ 2 đầu (2-head chibi) theo 2 ảnh phác họa:
  /// - Không cổ (No neck): chỉ có khấc cổ rất ngắn y: 118.5..125.0 kèm bóng cứng đậm dưới cằm.
  /// - Thân hình quả lê mềm gọn (y: 124.5..192.5): vai hẹp hơn đầu rõ rệt, phình nhẹ dễ thương ở bụng/hông.
  /// - Tay ngắn thả lỏng (Relaxed stubby hands, y: 126.5..193.5): dừng đúng ngang hông/đáy quần, bàn tay tròn đơn giản không tách ngón (chỉ nét cong chữ U nhỏ bên trong).
  /// - Chân ngắn mũm mĩm vững chãi (y: 192.0..244.0): tách gọn ở giữa, bàn chân đế phẳng hơi xoay nhẹ ra ngoài neo sàn y = 244.
  void _paintRadishLegsAndFeet(Canvas canvas) {
    final droop = _shoulderDroop;
    final outline = _stroke(_bodyOutline, 2.35);

    // 1. Bóng sàn dịu nhẹ cố định dưới hai bàn chân đế phẳng tại y = 244
    canvas.drawOval(
      const Rect.fromLTWH(76, 239.5, 68, 7.5),
      _fill(AppColors.deepCharcoal.withAlpha(82)),
    );

    // 1b. Áo choàng Hoàng bào CEO & Áo Choàng Khổng Tước Đêm (SSR) vẽ PHÍA SAU thân và chân
    if (outfit.id == 'outfit_ceo_gold') {
      _paintCeoGoldCapeBack(canvas, droop, outline);
    } else if (outfit.id == 'outfit_kimono_exec') {
      _paintKimonoExecCapeBack(canvas, droop, outline);
    }

    // 2. HAI CHÂN CHIBI NGẮN MŨM MĨM VỮNG CHÃI & BÀN CHÂN ĐẾ PHẲNG HƠI XOAY RA NGOÀI (y: 191.5..243.8)
    // Khớp 1:1 với hình Front View trong phác họa: đùi đầy đặn -> gối/cổ chân vững -> bàn chân đế phẳng hướng nhẹ ra ngoài
    final leftLegFoot = Path()
      ..moveTo(85.2, 191.5) // Đùi ngoài từ hông tròn
      ..cubicTo(
        85.5,
        203.0,
        86.8,
        213.0,
        87.8,
        219.5,
      ) // Thu gọn rất nhẹ xuống đầu gối
      ..cubicTo(
        88.2,
        224.0,
        88.5,
        227.5,
        88.4,
        231.0,
      ) // Cổ chân mũm mĩm vững chãi
      ..cubicTo(
        85.8,
        234.8,
        83.6,
        237.8,
        83.2,
        241.0,
      ) // Mu bàn chân xoay nhẹ vừa phải ra ngoài (giống phác họa Front View)
      ..quadraticBezierTo(83.2, 243.6, 85.5, 243.6) // Mũi chân bo nhẹ xuống đế
      ..lineTo(103.5, 243.6) // Đế bàn chân phẳng hoàn toàn neo cố định trên sàn
      ..quadraticBezierTo(105.6, 243.6, 105.6, 241.2) // Gót chân trong
      ..cubicTo(
        105.6,
        232.0,
        105.8,
        221.0,
        105.6,
        212.0,
      ) // Mặt trong cẳng chân thẳng gọn
      ..cubicTo(
        105.5,
        204.5,
        105.6,
        197.5,
        106.0,
        191.5,
      ) // Đùi trong tách khe gọn với chân phải
      ..close();

    final rightLegFoot = Path()
      ..moveTo(134.8, 191.5)
      ..cubicTo(
        134.5,
        203.0,
        133.2,
        213.0,
        132.2,
        219.5,
      )
      ..cubicTo(
        131.8,
        224.0,
        131.5,
        227.5,
        131.6,
        231.0,
      )
      ..cubicTo(
        134.2,
        234.8,
        136.4,
        237.8,
        136.8,
        241.0,
      )
      ..quadraticBezierTo(136.8, 243.6, 134.5, 243.6)
      ..lineTo(116.5, 243.6)
      ..quadraticBezierTo(114.4, 243.6, 114.4, 241.2)
      ..cubicTo(
        114.4,
        232.0,
        114.2,
        221.0,
        114.4,
        212.0,
      )
      ..cubicTo(
        114.5,
        204.5,
        114.4,
        197.5,
        114.0,
        191.5,
      )
      ..close();

    for (final leg in [leftLegFoot, rightLegFoot]) {
      canvas.drawPath(leg, _fill(_skin));
      canvas.drawPath(leg, outline);
    }

    // Bóng nhẹ ngay dưới gấu quần short trên hai đùi
    canvas.drawLine(
      const Offset(87.0, 198.2),
      const Offset(104.2, 198.2),
      _stroke(_skinShadow, 2.2),
    );
    canvas.drawLine(
      const Offset(115.8, 198.2),
      const Offset(133.0, 198.2),
      _stroke(_skinShadow, 2.2),
    );

    // 3. QUẦN SHORT XÁM NHẠT ÔM HÔNG QUẢ LÊ (y: 172.0..197.5)
    final shortsPath = Path()
      ..moveTo(85.2, 172.0) // Eo trái
      ..lineTo(134.8, 172.0) // Eo phải
      ..cubicTo(
        136.0,
        180.0,
        136.0,
        188.5,
        135.0,
        196.2,
      ) // Đường cong hông phải mềm mại như phác họa
      ..quadraticBezierTo(124.5, 197.8, 113.4, 197.2) // Gấu quần short phải
      ..lineTo(112.4, 191.5) // Đáy quần tròn gọn
      ..quadraticBezierTo(110.0, 192.6, 107.6, 191.5)
      ..lineTo(106.6, 197.2) // Gấu quần short trái
      ..quadraticBezierTo(95.5, 197.8, 85.0, 196.2)
      ..cubicTo(84.0, 188.5, 84.0, 180.0, 85.2, 172.0) // Đường cong hông trái
      ..close();
    canvas.drawPath(shortsPath, _fill(_shortsGray));

    final shortsTopShadow = Path()
      ..moveTo(85.2, 172.0)
      ..lineTo(134.8, 172.0)
      ..lineTo(135.2, 175.4)
      ..quadraticBezierTo(110.0, 176.8, 84.8, 175.4)
      ..close();
    canvas.drawPath(shortsTopShadow, _fill(_shortsGrayShadow));
    canvas.drawPath(shortsPath, outline);

    // Nếp gấp cong nhỏ gọn ở đáy quần short
    final crotchCrease = Path()
      ..moveTo(105.5, 189.2)
      ..quadraticBezierTo(110.0, 190.8, 114.5, 189.2);
    canvas.drawPath(crotchCrease, _stroke(_bodyOutline, 1.9));

    // 4. HAI CÁNH TAY NGẮN MŨM MĨM THẢ LỎNG & BÀN TAY ĐƠN GIẢN KHÔNG NGÓN (y: 126.0..193.5)
    // Kết thúc đúng ngang đường hông/đáy quần theo phác họa "Relaxed stubby hands / Tay thả lỏng"
    if (_isBaseMannequinOutfit) {
      _paintStubbyRelaxedArms(canvas, droop, outline);
    }

    // 5. KHẤC CỔ RẤT NGẮN ("No neck / Không cổ") & BÓNG CỨNG ĐẬM DƯỚI CẰM (y: 118.0..134.5)
    final neckChestSkin = Path()
      ..moveTo(102.2, 118.0 + droop)
      ..lineTo(117.8, 118.0 + droop)
      ..lineTo(122.0, 125.0 + droop)
      ..lineTo(123.0, 136.0 + droop)
      ..lineTo(97.0, 136.0 + droop)
      ..lineTo(98.0, 125.0 + droop)
      ..close();
    canvas.drawPath(neckChestSkin, _fill(_skin));

    // Mảng bóng cứng đậm ngay dưới đường cằm
    final chinShadow = Path()
      ..moveTo(102.0, 118.2 + droop)
      ..lineTo(118.0, 118.2 + droop)
      ..quadraticBezierTo(114.0, 122.0 + droop, 110.0, 122.6 + droop)
      ..quadraticBezierTo(106.0, 122.0 + droop, 102.0, 118.2 + droop)
      ..close();
    canvas.drawPath(chinShadow, _fill(_chinHardShadow));

    // Khấc cổ rất ngắn nối từ cằm xuống vai
    canvas.drawLine(
      Offset(102.4, 118.6 + droop),
      Offset(101.6, 124.2 + droop),
      outline,
    );
    canvas.drawLine(
      Offset(117.6, 118.6 + droop),
      Offset(118.4, 124.2 + droop),
      outline,
    );

    // 6. THÂN ÁO BA LỖ XÁM NHẠT HÌNH QUẢ LÊ MỀM GỌN (y: 124.0..173.8)
    // Vai hẹp gọn (x: 92.5..127.5), nở mềm dễ thương xuống phần bụng/eo (x: 84.8..135.2) theo phác họa Front View
    final tankTopPath = Path()
      ..moveTo(92.6, 124.8 + droop) // Vai trái gọn
      ..lineTo(99.2, 124.2 + droop) // Mép trong dây áo trái
      ..cubicTo(
        101.2,
        131.5 + droop,
        104.8,
        134.2 + droop,
        110.0,
        134.2 + droop,
      ) // Cổ tròn mềm mại
      ..cubicTo(
        115.2,
        134.2 + droop,
        118.8,
        131.5 + droop,
        120.8,
        124.2 + droop,
      )
      ..lineTo(127.4, 124.8 + droop) // Vai phải gọn
      ..cubicTo(
        128.2,
        134.5 + droop,
        130.5,
        146.5,
        132.4,
        156.5,
      ) // Thân trên nở mềm sang hông quả lê
      ..cubicTo(
        133.8,
        163.5,
        135.2,
        168.8,
        135.0,
        172.8,
      ) // Eo/bụng tròn mềm
      ..quadraticBezierTo(110.0, 175.6, 85.0, 172.8) // Gấu áo cong nhẹ xuống
      ..cubicTo(
        84.8,
        168.8,
        86.2,
        163.5,
        87.6,
        156.5,
      )
      ..cubicTo(
        89.5,
        146.5,
        91.8,
        134.5 + droop,
        92.6,
        124.8 + droop,
      )
      ..close();
    canvas.drawPath(tankTopPath, _fill(_tankGray));

    final leftTankShade = Path()
      ..moveTo(88.2, 148.0)
      ..lineTo(92.0, 149.0)
      ..lineTo(89.5, 173.0)
      ..lineTo(85.0, 172.8)
      ..close();
    final rightTankShade = Path()
      ..moveTo(131.8, 148.0)
      ..lineTo(128.0, 149.0)
      ..lineTo(130.5, 173.0)
      ..lineTo(135.0, 172.8)
      ..close();
    canvas.drawPath(leftTankShade, _fill(_tankGrayShadow.withAlpha(125)));
    canvas.drawPath(rightTankShade, _fill(_tankGrayShadow.withAlpha(125)));
    canvas.drawPath(tankTopPath, outline);
  }

  /// Hai cánh tay ngắn thả lỏng (Relaxed stubby hands) kết thúc ngang hông (y ~ 193.5),
  /// bàn tay tròn đơn giản không tách ngón (chỉ có đường cong ngón cái chữ U nhỏ bên trong như 2 ảnh phác họa).
  void _paintStubbyRelaxedArms(Canvas canvas, double droop, Paint outline) {
    final leftArm = Path()
      ..moveTo(93.2, 125.0 + droop) // Khớp vai gọn
      ..cubicTo(
        85.5,
        129.0 + droop,
        80.5,
        144.0,
        75.5,
        162.5,
      ) // Bắp tay tròn mập nhẹ
      ..cubicTo(
        72.0,
        175.0,
        70.2,
        184.5,
        72.0,
        190.5,
      ) // Cẳng tay xuống bàn tay tròn
      ..cubicTo(
        73.8,
        195.2,
        82.2,
        195.0,
        84.8,
        189.2,
      ) // Đầu bàn tay tròn đơn giản (không ngón tách rời)
      ..cubicTo(
        85.8,
        182.5,
        86.0,
        172.0,
        88.0,
        158.0,
      ) // Mặt trong cánh tay sát thân quả lê
      ..lineTo(92.6, 134.0 + droop)
      ..close();

    final rightArm = Path()
      ..moveTo(126.8, 125.0 + droop)
      ..cubicTo(
        134.5,
        129.0 + droop,
        139.5,
        144.0,
        144.5,
        162.5,
      )
      ..cubicTo(
        148.0,
        175.0,
        149.8,
        184.5,
        148.0,
        190.5,
      )
      ..cubicTo(
        146.2,
        195.2,
        137.8,
        195.0,
        135.2,
        189.2,
      )
      ..cubicTo(
        134.2,
        182.5,
        134.0,
        172.0,
        132.0,
        158.0,
      )
      ..lineTo(127.4, 134.0 + droop)
      ..close();

    for (final arm in [leftArm, rightArm]) {
      canvas.drawPath(arm, _fill(_skin));
      canvas.drawPath(arm, outline);
    }

    // Nét ngón cái chữ U nhỏ gọn nằm bên trong lòng bàn tay tròn (giống hệt phác họa)
    final leftThumbU = Path()
      ..moveTo(76.8, 185.0)
      ..quadraticBezierTo(78.8, 190.4, 81.2, 185.4);
    final rightThumbU = Path()
      ..moveTo(143.2, 185.0)
      ..quadraticBezierTo(141.2, 190.4, 138.8, 185.4);
    canvas.drawPath(leftThumbU, _stroke(_bodyOutline, 1.8));
    canvas.drawPath(rightThumbU, _stroke(_bodyOutline, 1.8));
  }

  /// Vẽ riêng hai bàn tay tròn đơn giản (stubby flat hands) khi nhân vật mặc áo dài tay
  void _paintStubbyHandsOnly(Canvas canvas, Paint outline) {
    final leftHand = Path()
      ..moveTo(72.0, 181.5)
      ..cubicTo(70.4, 187.5, 72.0, 194.5, 77.5, 194.5)
      ..cubicTo(82.4, 194.5, 85.2, 190.2, 85.0, 182.2)
      ..close();

    final rightHand = Path()
      ..moveTo(148.0, 181.5)
      ..cubicTo(149.6, 187.5, 148.0, 194.5, 142.5, 194.5)
      ..cubicTo(137.6, 194.5, 134.8, 190.2, 135.0, 182.2)
      ..close();

    for (final h in [leftHand, rightHand]) {
      canvas.drawPath(h, _fill(_skin));
      canvas.drawPath(h, outline);
    }

    final leftThumbU = Path()
      ..moveTo(76.8, 185.4)
      ..quadraticBezierTo(78.8, 190.4, 81.2, 185.6);
    final rightThumbU = Path()
      ..moveTo(143.2, 185.4)
      ..quadraticBezierTo(141.2, 190.4, 138.8, 185.6);
    canvas.drawPath(leftThumbU, _stroke(_bodyOutline, 1.8));
    canvas.drawPath(rightThumbU, _stroke(_bodyOutline, 1.8));
  }

  /// Giày đen đế phẳng ôm gọn theo dáng bàn chân phác họa khi mặc trang phục công sở
  void _paintFlatDressShoes(Canvas canvas, Paint outline) {
    final leftShoe = Path()
      ..moveTo(88.2, 231.5)
      ..cubicTo(85.8, 234.8, 83.6, 237.8, 83.2, 241.0)
      ..quadraticBezierTo(83.2, 243.6, 85.5, 243.6)
      ..lineTo(103.5, 243.6)
      ..quadraticBezierTo(105.6, 243.6, 105.6, 241.2)
      ..lineTo(105.6, 232.0)
      ..quadraticBezierTo(97.0, 235.5, 88.2, 231.5)
      ..close();

    final rightShoe = Path()
      ..moveTo(131.8, 231.5)
      ..cubicTo(134.2, 234.8, 136.4, 237.8, 136.8, 241.0)
      ..quadraticBezierTo(136.8, 243.6, 134.5, 243.6)
      ..lineTo(116.5, 243.6)
      ..quadraticBezierTo(114.4, 243.6, 114.4, 241.2)
      ..lineTo(114.4, 232.0)
      ..quadraticBezierTo(123.0, 235.5, 131.8, 231.5)
      ..close();

    for (final s in [leftShoe, rightShoe]) {
      canvas.drawPath(s, _fill(_shoeBlack));
      canvas.drawPath(s, outline);
    }
  }

  /// LỚP 3 (ChibiLayer.outfit): Trang phục mặc đè lên khung cơ thể Chibi 2 đầu mới.
  void _paintTriangleTorsoAndShortArms(Canvas canvas) {
    if (_isBaseMannequinOutfit) {
      return;
    }

    final droop = _shoulderDroop;
    final outline = _stroke(_bodyOutline, 2.35);

    if (outfit.id == 'outfit_senior_vest') {
      _paintDarkCharcoalOfficeSuit(canvas, droop, outline);
      return;
    }

    if (outfit.id == 'outfit_ceo_gold') {
      _paintCeoGoldOutfit(canvas, droop, outline);
      return;
    }

    if (outfit.id == 'outfit_kimono_exec') {
      _paintKimonoExecOutfit(canvas, droop, outline);
      return;
    }

    _paintGachaOutfitOnNewBody(canvas, droop, outline);
  }

  /// Bộ Vest Công Sở Than Chì (outfit_senior_vest): vest than chì, sơ mi trắng, cà vạt đỏ (như ảnh biểu cảm),
  /// chân váy đen (hoặc quần âu nam), băng tay bộ phận tím, thẻ nhân viên và giày đế phẳng.
  void _paintDarkCharcoalOfficeSuit(
    Canvas canvas,
    double droop,
    Paint outline,
  ) {
    // 1. Giày đen đế phẳng & bàn tay tròn thả lỏng
    _paintFlatDressShoes(canvas, outline);
    _paintStubbyHandsOnly(canvas, outline);

    // 2. Hai ống tay áo vest dài ôm theo dáng cánh tay thả lỏng ngắn
    final leftSleeve = Path()
      ..moveTo(93.2, 125.0 + droop)
      ..cubicTo(85.5, 129.0 + droop, 80.5, 144.0, 75.5, 162.5)
      ..cubicTo(73.2, 170.5, 71.8, 177.0, 71.6, 182.0)
      ..lineTo(85.2, 182.8)
      ..cubicTo(85.8, 174.5, 86.4, 166.0, 88.0, 158.0)
      ..lineTo(92.6, 134.0 + droop)
      ..close();

    final rightSleeve = Path()
      ..moveTo(126.8, 125.0 + droop)
      ..cubicTo(134.5, 129.0 + droop, 139.5, 144.0, 144.5, 162.5)
      ..cubicTo(146.8, 170.5, 148.2, 177.0, 148.4, 182.0)
      ..lineTo(134.8, 182.8)
      ..cubicTo(134.2, 174.5, 133.6, 166.0, 132.0, 158.0)
      ..lineTo(127.4, 134.0 + droop)
      ..close();

    for (final s in [leftSleeve, rightSleeve]) {
      canvas.drawPath(s, _fill(_charcoalSuit));
      canvas.drawPath(s, outline);
    }

    // Băng tay bộ phận màu tím bên cánh tay trái (phía phải màn hình)
    final armband = Path()
      ..moveTo(131.6, 148.0 + droop)
      ..lineTo(141.6, 145.6 + droop)
      ..lineTo(143.8, 154.0 + droop)
      ..lineTo(133.2, 156.2 + droop)
      ..close();
    canvas.drawPath(armband, _fill(_purpleAccent));
    canvas.drawPath(armband, _stroke(_bodyOutline, 1.8));

    // 3. Chân váy đen công sở hoặc quần âu đen cho Nam
    if (appearance.gender == CharacterGender.male) {
      final pants = Path()
        ..moveTo(84.8, 172.0)
        ..lineTo(135.2, 172.0)
        ..lineTo(132.0, 232.0)
        ..lineTo(114.2, 232.0)
        ..lineTo(112.4, 193.0)
        ..lineTo(107.6, 193.0)
        ..lineTo(105.8, 232.0)
        ..lineTo(88.0, 232.0)
        ..close();
      canvas.drawPath(pants, _fill(_blackSkirt));
      canvas.drawPath(pants, outline);
    } else {
      final blackSkirt = Path()
        ..moveTo(84.8, 172.0)
        ..lineTo(135.2, 172.0)
        ..lineTo(138.2, 198.5)
        ..quadraticBezierTo(110.0, 200.5, 81.8, 198.5)
        ..close();
      canvas.drawPath(blackSkirt, _fill(_blackSkirt));
      canvas.drawLine(
        const Offset(98.0, 176.0),
        const Offset(96.5, 198.8),
        _stroke(const Color(0xFF332F31), 1.5),
      );
      canvas.drawLine(
        const Offset(122.0, 176.0),
        const Offset(123.5, 198.8),
        _stroke(const Color(0xFF332F31), 1.5),
      );
      canvas.drawPath(blackSkirt, outline);
    }

    // 4. Thân áo vest than chì hình quả lê mềm gọn + sơ mi trắng cổ bẻ + cà vạt đỏ (khớp ảnh mẫu biểu cảm!)
    final suitTorso = Path()
      ..moveTo(92.0, 123.6 + droop)
      ..lineTo(128.0, 123.6 + droop)
      ..cubicTo(130.0, 140.5, 133.5, 158.0, 135.5, 173.5)
      ..quadraticBezierTo(110.0, 176.5, 84.5, 173.5)
      ..cubicTo(86.5, 158.0, 90.0, 140.5, 92.0, 123.6 + droop)
      ..close();
    canvas.drawPath(suitTorso, _fill(_charcoalSuit));
    canvas.drawPath(suitTorso, outline);

    // Sơ mi trắng hình chữ V dưới cổ (che kín hoàn toàn dây áo ba lỗ bên dưới)
    final shirtV = Path()
      ..moveTo(97.5, 122.4 + droop)
      ..lineTo(122.5, 122.4 + droop)
      ..lineTo(110.0, 156.0 + droop)
      ..close();
    canvas.drawPath(shirtV, _fill(_whiteCloth));
    canvas.drawPath(shirtV, _stroke(_bodyOutline, 1.7));

    // Cà vạt đỏ sắc nét giống hệt trang phục trong bảng biểu cảm
    final redTie = Path()
      ..moveTo(107.6, 127.6 + droop)
      ..lineTo(112.4, 127.6 + droop)
      ..lineTo(113.4, 150.5 + droop)
      ..lineTo(110.0, 156.0 + droop)
      ..lineTo(106.6, 150.5 + droop)
      ..close();
    canvas.drawPath(redTie, _fill(_tieCrimson));
    canvas.drawPath(redTie, _stroke(_bodyOutline, 1.5));

    // Hai lá cổ sơ mi trắng bẻ nhọn
    final collarL = Path()
      ..moveTo(101.2, 122.2 + droop)
      ..lineTo(109.5, 128.4 + droop)
      ..lineTo(103.5, 134.5 + droop)
      ..lineTo(96.8, 126.2 + droop)
      ..close();
    final collarR = Path()
      ..moveTo(118.8, 122.2 + droop)
      ..lineTo(110.5, 128.4 + droop)
      ..lineTo(116.5, 134.5 + droop)
      ..lineTo(123.2, 126.2 + droop)
      ..close();
    canvas.drawPath(collarL, _fill(_whiteCloth));
    canvas.drawPath(collarR, _fill(_whiteCloth));
    canvas.drawPath(collarL, _stroke(_bodyOutline, 1.6));
    canvas.drawPath(collarR, _stroke(_bodyOutline, 1.6));

    // Đường ve áo vest hai bên
    final leftLapel = Path()
      ..moveTo(95.5, 125.0 + droop)
      ..lineTo(92.0, 141.0 + droop)
      ..lineTo(96.8, 143.5 + droop)
      ..lineTo(108.5, 158.0 + droop);
    final rightLapel = Path()
      ..moveTo(124.5, 125.0 + droop)
      ..lineTo(128.0, 141.0 + droop)
      ..lineTo(123.2, 143.5 + droop)
      ..lineTo(111.5, 158.0 + droop);
    canvas.drawPath(leftLapel, _stroke(_bodyOutline, 1.7));
    canvas.drawPath(rightLapel, _stroke(_bodyOutline, 1.7));

    // Thẻ nhân viên nhỏ cài ngực trái
    final badgeRect = RRect.fromRectAndRadius(
      Rect.fromLTWH(117.5, 152.0 + droop, 8.5, 11.0),
      const Radius.circular(1.5),
    );
    canvas.drawRRect(badgeRect, _fill(_whiteCloth));
    canvas.drawRRect(badgeRect, _stroke(_bodyOutline, 1.3));
    canvas.drawRect(
      Rect.fromLTWH(118.5, 153.5 + droop, 6.5, 2.4),
      _fill(_purpleAccent),
    );
  }

  /// Lớp áo choàng sau lưng cho bộ SSR Hoàng bào CEO Tập đoàn (vẽ phía sau cơ thể/chân ở Layer 2)
  void _paintCeoGoldCapeBack(Canvas canvas, double droop, Paint outline) {
    const capeCrimson = Color(0xFF7B1F29);
    const capeShadow = Color(0xFF4F131A);
    const royalGold = Color(0xFFE8B949);

    final capePath = Path()
      ..moveTo(86.0, 125.0 + droop)
      ..lineTo(134.0, 125.0 + droop)
      ..cubicTo(148.0, 150.0, 158.0, 186.0, 162.0, 223.0)
      ..quadraticBezierTo(110.0, 232.0, 58.0, 223.0)
      ..cubicTo(62.0, 186.0, 72.0, 150.0, 86.0, 125.0 + droop)
      ..close();
    canvas.drawPath(capePath, _fill(capeCrimson));

    // Lớp lót tối ở giữa phía sau thân tạo chiều sâu áo choàng 2D cel-shading
    final innerShadow = Path()
      ..moveTo(92.0, 128.0 + droop)
      ..lineTo(128.0, 128.0 + droop)
      ..lineTo(144.0, 224.0)
      ..quadraticBezierTo(110.0, 230.0, 76.0, 224.0)
      ..close();
    canvas.drawPath(innerShadow, _fill(capeShadow));

    // Viền vàng kim chạy dọc mép ngoài và gấu áo choàng
    final goldTrim = Path()
      ..moveTo(84.5, 134.0 + droop)
      ..cubicTo(74.0, 156.0, 66.0, 188.0, 62.5, 220.2)
      ..quadraticBezierTo(110.0, 228.4, 157.5, 220.2)
      ..cubicTo(154.0, 188.0, 146.0, 156.0, 135.5, 134.0 + droop);
    canvas.drawPath(goldTrim, _stroke(royalGold, 3.0));

    // Viền mực ngoài sắc nét
    canvas.drawPath(capePath, outline);
  }

  /// Lớp áo choàng lụa sau lưng cho bộ SSR Áo Choàng Khổng Tước Đêm (outfit_kimono_exec)
  void _paintKimonoExecCapeBack(Canvas canvas, double droop, Paint outline) {
    const peacockBlue = Color(0xFF173D5E);
    const peacockDeep = Color(0xFF0E263D);
    const moonGold = Color(0xFFE9C46A);

    final cloak = Path()
      ..moveTo(86.0, 125.0 + droop)
      ..lineTo(134.0, 125.0 + droop)
      ..cubicTo(150.0, 152.0, 160.0, 188.0, 162.0, 224.0)
      ..quadraticBezierTo(110.0, 234.0, 58.0, 224.0)
      ..cubicTo(60.0, 188.0, 70.0, 152.0, 86.0, 125.0 + droop)
      ..close();
    canvas.drawPath(cloak, _fill(peacockBlue));

    final inner = Path()
      ..moveTo(93.0, 130.0 + droop)
      ..lineTo(127.0, 130.0 + droop)
      ..lineTo(143.0, 224.0)
      ..quadraticBezierTo(110.0, 231.0, 77.0, 224.0)
      ..close();
    canvas.drawPath(inner, _fill(peacockDeep));

    final hem = Path()
      ..moveTo(62.0, 220.0)
      ..quadraticBezierTo(110.0, 229.0, 158.0, 220.0);
    canvas.drawPath(hem, _stroke(moonGold, 2.8));
    canvas.drawPath(cloak, outline);
  }

  /// Bộ SSR Áo Choàng Khổng Tước Đêm (outfit_kimono_exec):
  /// Cổ chéo viền vàng ánh trăng, đai lụa obi hổ phách thắt nơ ngang eo và tay áo rộng thanh lịch.
  void _paintKimonoExecOutfit(Canvas canvas, double droop, Paint outline) {
    const peacockMain = Color(0xFF1D4D75);
    const peacockDark = Color(0xFF143554);
    const obiAmber = Color(0xFFD99838);
    const moonGold = Color(0xFFF3D58D);

    _paintFlatDressShoes(canvas, outline);
    _paintStubbyHandsOnly(canvas, outline);

    // Tay áo cách tân rộng nhẹ phối viền vàng cổ tay
    final leftSleeve = Path()
      ..moveTo(93.0, 125.0 + droop)
      ..cubicTo(84.0, 130.0 + droop, 78.0, 146.0, 72.5, 166.0)
      ..lineTo(69.5, 182.5)
      ..lineTo(86.0, 183.0)
      ..cubicTo(87.0, 173.0, 87.5, 164.0, 89.0, 156.0)
      ..lineTo(92.8, 134.0 + droop)
      ..close();
    final rightSleeve = Path()
      ..moveTo(127.0, 125.0 + droop)
      ..cubicTo(136.0, 130.0 + droop, 142.0, 146.0, 147.5, 166.0)
      ..lineTo(150.5, 182.5)
      ..lineTo(134.0, 183.0)
      ..cubicTo(133.0, 173.0, 132.5, 164.0, 131.0, 156.0)
      ..lineTo(127.2, 134.0 + droop)
      ..close();
    for (final sl in [leftSleeve, rightSleeve]) {
      canvas.drawPath(sl, _fill(peacockMain));
      canvas.drawPath(sl, outline);
    }
    canvas.drawLine(
      const Offset(70.5, 178.5),
      const Offset(85.5, 179.0),
      _stroke(moonGold, 2.2),
    );
    canvas.drawLine(
      const Offset(149.5, 178.5),
      const Offset(134.5, 179.0),
      _stroke(moonGold, 2.2),
    );

    // Phần tà dưới hakama / chân váy dài xanh đậm thêu viền vàng
    final hakama = Path()
      ..moveTo(84.5, 170.0)
      ..lineTo(135.5, 170.0)
      ..lineTo(140.0, 212.0)
      ..quadraticBezierTo(110.0, 216.0, 80.0, 212.0)
      ..close();
    canvas.drawPath(hakama, _fill(peacockDark));
    final hakamaHem = Path()
      ..moveTo(81.5, 208.5)
      ..quadraticBezierTo(110.0, 212.5, 138.5, 208.5);
    canvas.drawPath(hakamaHem, _stroke(moonGold, 2.0));
    canvas.drawPath(hakama, outline);

    // Thân áo cổ chéo
    final torso = Path()
      ..moveTo(92.0, 123.8 + droop)
      ..lineTo(128.0, 123.8 + droop)
      ..cubicTo(130.0, 141.0, 133.5, 158.0, 135.5, 172.0)
      ..quadraticBezierTo(110.0, 174.5, 84.5, 172.0)
      ..cubicTo(86.5, 158.0, 90.0, 141.0, 92.0, 123.8 + droop)
      ..close();
    canvas.drawPath(torso, _fill(peacockMain));
    canvas.drawPath(torso, outline);

    // Cổ chéo lót trắng viền vàng
    final innerCollar = Path()
      ..moveTo(99.0, 123.2 + droop)
      ..lineTo(121.0, 123.2 + droop)
      ..lineTo(110.0, 147.0 + droop)
      ..close();
    canvas.drawPath(innerCollar, _fill(_whiteCloth));
    canvas.drawPath(innerCollar, _stroke(moonGold, 2.2));
    canvas.drawLine(
      Offset(98.0, 124.0 + droop),
      const Offset(116.0, 158.0),
      _stroke(moonGold, 2.3),
    );
    canvas.drawLine(
      Offset(122.0, 124.0 + droop),
      const Offset(105.0, 153.0),
      _stroke(moonGold, 2.0),
    );

    // Đai lụa Obi hổ phách ngang eo + dây thắt vàng
    final obi = RRect.fromRectAndRadius(
      const Rect.fromLTWH(85.0, 160.0, 50.0, 13.5),
      const Radius.circular(3.0),
    );
    canvas.drawRRect(obi, _fill(obiAmber));
    canvas.drawRRect(obi, _stroke(_bodyOutline, 1.8));
    canvas.drawLine(
      const Offset(86.0, 166.8),
      const Offset(134.0, 166.8),
      _stroke(moonGold, 2.0),
    );
    canvas.drawCircle(const Offset(110.0, 166.8), 3.6, _fill(moonGold));
    canvas.drawCircle(
      const Offset(110.0, 166.8),
      3.6,
      _stroke(_bodyOutline, 1.3),
    );
  }

  /// Bộ SSR Hoàng bào CEO Tập đoàn (outfit_ceo_gold):
  /// Áo vest quyền lực đen tuyền hai hàng khuy vàng, cầu vai viền vàng kim, dây xích khóa áo choàng,
  /// quần âu / chân váy xếp ly viền vàng đồng bộ và giày đen khóa vàng (áo choàng vẽ riêng phía sau lưng).
  void _paintCeoGoldOutfit(
    Canvas canvas,
    double droop,
    Paint outline,
  ) {
    const ceoObsidian = Color(0xFF241F1D);
    const ceoBottom = Color(0xFF1C1817);
    const royalCrimson = Color(0xFF8C1F2B);
    const royalGold = Color(0xFFE8B949);
    const goldBright = Color(0xFFF6D57A);

    // 1. Giày đen đế phẳng có khóa vàng nhỏ & bàn tay tròn thả lỏng
    _paintFlatDressShoes(canvas, outline);
    for (final bx in [90.5, 123.5]) {
      final buckle = RRect.fromRectAndRadius(
        Rect.fromLTWH(bx, 235.5, 6.0, 3.2),
        const Radius.circular(1.0),
      );
      canvas.drawRRect(buckle, _fill(royalGold));
      canvas.drawRRect(buckle, _stroke(_bodyOutline, 1.0));
    }
    _paintStubbyHandsOnly(canvas, outline);

    // 2. Hai ống tay áo CEO đen tuyền + viền cổ tay vàng kim sang trọng
    final leftSleeve = Path()
      ..moveTo(93.2, 125.0 + droop)
      ..cubicTo(85.5, 129.0 + droop, 80.5, 144.0, 75.5, 162.5)
      ..cubicTo(73.2, 170.5, 71.8, 177.0, 71.6, 182.0)
      ..lineTo(85.2, 182.8)
      ..cubicTo(85.8, 174.5, 86.4, 166.0, 88.0, 158.0)
      ..lineTo(92.6, 134.0 + droop)
      ..close();

    final rightSleeve = Path()
      ..moveTo(126.8, 125.0 + droop)
      ..cubicTo(134.5, 129.0 + droop, 139.5, 144.0, 144.5, 162.5)
      ..cubicTo(146.8, 170.5, 148.2, 177.0, 148.4, 182.0)
      ..lineTo(134.8, 182.8)
      ..cubicTo(134.2, 174.5, 133.6, 166.0, 132.0, 158.0)
      ..lineTo(127.4, 134.0 + droop)
      ..close();

    for (final s in [leftSleeve, rightSleeve]) {
      canvas.drawPath(s, _fill(ceoObsidian));
      canvas.drawPath(s, outline);
    }

    // Dải vàng kim ở cổ tay áo hai bên
    final leftCuff = Path()
      ..moveTo(72.4, 176.2)
      ..lineTo(85.5, 177.0)
      ..lineTo(85.2, 182.0)
      ..lineTo(71.8, 181.2)
      ..close();
    final rightCuff = Path()
      ..moveTo(147.6, 176.2)
      ..lineTo(134.5, 177.0)
      ..lineTo(134.8, 182.0)
      ..lineTo(148.2, 181.2)
      ..close();
    for (final c in [leftCuff, rightCuff]) {
      canvas.drawPath(c, _fill(royalGold));
      canvas.drawPath(c, _stroke(_bodyOutline, 1.4));
    }

    // 3. Quần âu đen viền sọc vàng (Nam) hoặc Chân váy xếp ly đen viền gấu vàng kim (Nữ)
    if (appearance.gender == CharacterGender.male) {
      final pants = Path()
        ..moveTo(84.8, 172.0)
        ..lineTo(135.2, 172.0)
        ..lineTo(132.0, 232.0)
        ..lineTo(114.2, 232.0)
        ..lineTo(112.4, 193.0)
        ..lineTo(107.6, 193.0)
        ..lineTo(105.8, 232.0)
        ..lineTo(88.0, 232.0)
        ..close();
      canvas.drawPath(pants, _fill(ceoBottom));
      canvas.drawLine(
        const Offset(87.2, 176.0),
        const Offset(89.6, 230.0),
        _stroke(royalGold, 1.8),
      );
      canvas.drawLine(
        const Offset(132.8, 176.0),
        const Offset(130.4, 230.0),
        _stroke(royalGold, 1.8),
      );
      canvas.drawPath(pants, outline);
    } else {
      final ceoSkirt = Path()
        ..moveTo(84.8, 172.0)
        ..lineTo(135.2, 172.0)
        ..lineTo(138.6, 199.0)
        ..quadraticBezierTo(110.0, 201.5, 81.4, 199.0)
        ..close();
      canvas.drawPath(ceoSkirt, _fill(ceoBottom));
      // Hai đường xếp ly thanh lịch
      canvas.drawLine(
        const Offset(98.0, 175.0),
        const Offset(96.5, 197.5),
        _stroke(const Color(0xFF3A3432), 1.5),
      );
      canvas.drawLine(
        const Offset(122.0, 175.0),
        const Offset(123.5, 197.5),
        _stroke(const Color(0xFF3A3432), 1.5),
      );
      // Viền gấu váy ánh vàng kim
      final skirtGoldHem = Path()
        ..moveTo(82.4, 196.2)
        ..quadraticBezierTo(110.0, 198.6, 137.6, 196.2);
      canvas.drawPath(skirtGoldHem, _stroke(royalGold, 2.2));
      canvas.drawPath(ceoSkirt, outline);
    }

    // 4. Thân áo vest Hoàng bào CEO đen tuyền + viền gấu áo vàng kim
    final ceoTorso = Path()
      ..moveTo(92.0, 123.6 + droop)
      ..lineTo(128.0, 123.6 + droop)
      ..cubicTo(130.0, 140.5, 133.5, 158.0, 135.8, 174.5)
      ..quadraticBezierTo(110.0, 177.8, 84.2, 174.5)
      ..cubicTo(86.5, 158.0, 90.0, 140.5, 92.0, 123.6 + droop)
      ..close();
    canvas.drawPath(ceoTorso, _fill(ceoObsidian));

    // Viền vàng kim chạy dọc gấu áo vest
    final torsoHemGold = Path()
      ..moveTo(85.4, 172.4)
      ..quadraticBezierTo(110.0, 175.5, 134.6, 172.4);
    canvas.drawPath(torsoHemGold, _stroke(royalGold, 2.2));
    canvas.drawPath(ceoTorso, outline);

    // 5. Sơ mi trắng + cà vạt đỏ hoàng gia kèm ghim vàng + lá cổ sơ mi
    final shirtV = Path()
      ..moveTo(98.0, 122.4 + droop)
      ..lineTo(122.0, 122.4 + droop)
      ..lineTo(110.0, 152.5 + droop)
      ..close();
    canvas.drawPath(shirtV, _fill(_whiteCloth));
    canvas.drawPath(shirtV, _stroke(_bodyOutline, 1.6));

    final royalTie = Path()
      ..moveTo(107.6, 127.4 + droop)
      ..lineTo(112.4, 127.4 + droop)
      ..lineTo(113.2, 147.8 + droop)
      ..lineTo(110.0, 152.5 + droop)
      ..lineTo(106.8, 147.8 + droop)
      ..close();
    canvas.drawPath(royalTie, _fill(royalCrimson));
    canvas.drawPath(royalTie, _stroke(_bodyOutline, 1.4));
    // Ghim cà vạt vàng kim
    canvas.drawLine(
      Offset(107.6, 140.5 + droop),
      Offset(112.4, 140.5 + droop),
      _stroke(goldBright, 2.0),
    );

    final collarL = Path()
      ..moveTo(101.2, 122.2 + droop)
      ..lineTo(109.5, 128.0 + droop)
      ..lineTo(103.8, 133.5 + droop)
      ..lineTo(97.2, 126.0 + droop)
      ..close();
    final collarR = Path()
      ..moveTo(118.8, 122.2 + droop)
      ..lineTo(110.5, 128.0 + droop)
      ..lineTo(116.2, 133.5 + droop)
      ..lineTo(122.8, 126.0 + droop)
      ..close();
    canvas.drawPath(collarL, _fill(_whiteCloth));
    canvas.drawPath(collarR, _fill(_whiteCloth));
    canvas.drawPath(collarL, _stroke(_bodyOutline, 1.5));
    canvas.drawPath(collarR, _stroke(_bodyOutline, 1.5));

    // Ve áo vest viền chỉ vàng kim hai bên
    final leftLapel = Path()
      ..moveTo(96.0, 125.0 + droop)
      ..lineTo(92.6, 140.0 + droop)
      ..lineTo(97.5, 142.2 + droop)
      ..lineTo(108.5, 153.5 + droop);
    final rightLapel = Path()
      ..moveTo(124.0, 125.0 + droop)
      ..lineTo(127.4, 140.0 + droop)
      ..lineTo(122.5, 142.2 + droop)
      ..lineTo(111.5, 153.5 + droop);
    canvas.drawPath(leftLapel, _stroke(royalGold, 1.9));
    canvas.drawPath(rightLapel, _stroke(royalGold, 1.9));

    // 6. Hai hàng cúc vàng kim đối xứng (4 cúc)
    for (final bx in [103.0, 117.0]) {
      for (final by in [157.5, 165.5]) {
        canvas.drawCircle(Offset(bx, by), 2.3, _fill(goldBright));
        canvas.drawCircle(Offset(bx, by), 2.3, _stroke(_bodyOutline, 1.1));
      }
    }

    // 7. Cầu vai Hoàng bào viền vàng kim (Golden Shoulder Epaulettes) hai bên vai
    final leftEpaulette = Path()
      ..moveTo(81.5, 126.8 + droop)
      ..quadraticBezierTo(88.5, 121.0 + droop, 97.2, 123.5 + droop)
      ..lineTo(96.2, 129.6 + droop)
      ..quadraticBezierTo(88.0, 130.5 + droop, 80.8, 131.5 + droop)
      ..close();
    final rightEpaulette = Path()
      ..moveTo(138.5, 126.8 + droop)
      ..quadraticBezierTo(131.5, 121.0 + droop, 122.8, 123.5 + droop)
      ..lineTo(123.8, 129.6 + droop)
      ..quadraticBezierTo(132.0, 130.5 + droop, 139.2, 131.5 + droop)
      ..close();

    for (final ep in [leftEpaulette, rightEpaulette]) {
      canvas.drawPath(ep, _fill(royalCrimson));
      canvas.drawPath(ep, _stroke(royalGold, 2.4));
      canvas.drawPath(ep, _stroke(_bodyOutline, 1.3));
    }
    // Tua vàng nhỏ dưới cầu vai
    for (final tx in [83.2, 86.5, 89.8, 130.2, 133.5, 136.8]) {
      canvas.drawLine(
        Offset(tx, 130.5 + droop),
        Offset(tx, 134.0 + droop),
        _stroke(goldBright, 1.8),
      );
    }

    // 8. Khóa áo choàng tròn & dây xích vàng rũ nhẹ ngang ngực trên
    final goldChain = Path()
      ..moveTo(95.5, 130.2 + droop)
      ..quadraticBezierTo(110.0, 137.8 + droop, 124.5, 130.2 + droop);
    canvas.drawPath(goldChain, _stroke(_bodyOutline, 3.0));
    canvas.drawPath(goldChain, _stroke(goldBright, 1.8));
    for (final cx in [95.5, 124.5]) {
      canvas.drawCircle(Offset(cx, 130.2 + droop), 3.4, _fill(royalGold));
      canvas.drawCircle(
        Offset(cx, 130.2 + droop),
        3.4,
        _stroke(_bodyOutline, 1.3),
      );
      canvas.drawCircle(Offset(cx, 130.2 + droop), 1.3, _fill(royalCrimson));
    }
  }

  /// Các trang phục Gacha khác (Hoodie Deadline, Blazer Hồng Pastel) ôm theo bố cục 2 đầu mới
  void _paintGachaOutfitOnNewBody(
    Canvas canvas,
    double droop,
    Paint outline,
  ) {
    _paintFlatDressShoes(canvas, outline);
    _paintStubbyHandsOnly(canvas, outline);

    // Phần quần / chân váy gọn gàng che kín quần short cơ bản
    final bottomColor = outfit.id == 'outfit_casual_hoodie'
        ? const Color(0xFF2D353C)
        : const Color(0xFF332D3B);
    if (appearance.gender == CharacterGender.male ||
        outfit.id == 'outfit_casual_hoodie') {
      final pants = Path()
        ..moveTo(84.8, 172.0)
        ..lineTo(135.2, 172.0)
        ..lineTo(132.0, 232.0)
        ..lineTo(114.2, 232.0)
        ..lineTo(112.4, 193.0)
        ..lineTo(107.6, 193.0)
        ..lineTo(105.8, 232.0)
        ..lineTo(88.0, 232.0)
        ..close();
      canvas.drawPath(pants, _fill(bottomColor));
      canvas.drawPath(pants, outline);
    } else {
      final skirt = Path()
        ..moveTo(84.8, 172.0)
        ..lineTo(135.2, 172.0)
        ..lineTo(138.2, 198.5)
        ..quadraticBezierTo(110.0, 200.5, 81.8, 198.5)
        ..close();
      canvas.drawPath(skirt, _fill(bottomColor));
      canvas.drawPath(skirt, outline);
    }

    final leftSleeve = Path()
      ..moveTo(93.2, 125.0 + droop)
      ..cubicTo(85.5, 129.0 + droop, 80.5, 144.0, 75.5, 162.5)
      ..cubicTo(73.2, 170.5, 71.8, 177.0, 71.6, 182.0)
      ..lineTo(85.2, 182.8)
      ..cubicTo(85.8, 174.5, 86.4, 166.0, 88.0, 158.0)
      ..lineTo(92.6, 134.0 + droop)
      ..close();

    final rightSleeve = Path()
      ..moveTo(126.8, 125.0 + droop)
      ..cubicTo(134.5, 129.0 + droop, 139.5, 144.0, 144.5, 162.5)
      ..cubicTo(146.8, 170.5, 148.2, 177.0, 148.4, 182.0)
      ..lineTo(134.8, 182.8)
      ..cubicTo(134.2, 174.5, 133.6, 166.0, 132.0, 158.0)
      ..lineTo(127.4, 134.0 + droop)
      ..close();

    for (final s in [leftSleeve, rightSleeve]) {
      canvas.drawPath(s, _fill(_topGarmentColor));
      canvas.drawPath(s, outline);
    }

    final torso = Path()
      ..moveTo(92.4, 124.2 + droop)
      ..lineTo(127.6, 124.2 + droop)
      ..cubicTo(129.8, 141.0, 133.5, 158.0, 135.5, 173.5)
      ..quadraticBezierTo(110.0, 176.5, 84.5, 173.5)
      ..cubicTo(86.5, 158.0, 90.2, 141.0, 92.4, 124.2 + droop)
      ..close();
    canvas.drawPath(torso, _fill(_topGarmentColor));
    canvas.drawPath(torso, outline);

    if (outfit.id == 'outfit_casual_hoodie') {
      final pocket = Path()
        ..moveTo(94, 154)
        ..lineTo(126, 154)
        ..lineTo(129, 172)
        ..lineTo(91, 172)
        ..close();
      canvas.drawPath(pocket, _fill(_topGarmentShadow));
      canvas.drawPath(pocket, _stroke(_bodyOutline, 1.6));
      canvas.drawLine(
        Offset(104, 128 + droop),
        Offset(103, 146 + droop),
        _stroke(_whiteCloth, 2.0),
      );
      canvas.drawLine(
        Offset(116, 128 + droop),
        Offset(117, 146 + droop),
        _stroke(_whiteCloth, 2.0),
      );
    } else if (outfit.id == 'outfit_pastel_blazer') {
      final shirtV = Path()
        ..moveTo(100, 124.0 + droop)
        ..lineTo(120, 124.0 + droop)
        ..lineTo(110, 149 + droop)
        ..close();
      canvas.drawPath(shirtV, _fill(_whiteCloth));
      canvas.drawPath(shirtV, _stroke(_bodyOutline, 1.5));
      canvas.drawCircle(
        Offset(110, 133 + droop),
        3.5,
        _fill(const Color(0xFFD66A82)),
      );
    } else if (outfit.id == 'outfit_cardigan_latte') {
      // Áo len Cardigan Latte: sơ mi kem giữa + nẹp khuy gỗ ấm
      final innerShirt = Path()
        ..moveTo(101.0, 124.0 + droop)
        ..lineTo(119.0, 124.0 + droop)
        ..lineTo(115.0, 174.0)
        ..lineTo(105.0, 174.0)
        ..close();
      canvas.drawPath(innerShirt, _fill(_whiteCloth));
      canvas.drawPath(innerShirt, _stroke(_bodyOutline, 1.4));
      for (final by in [142.0, 154.0, 165.0]) {
        canvas.drawCircle(Offset(110.0, by), 2.1, _fill(const Color(0xFF6B4C35)));
      }
    } else if (outfit.id == 'outfit_cyber_jacket') {
      // Áo Khoác Tech Dev: khóa kéo giữa & sọc phát sáng xanh ngọc
      canvas.drawLine(
        Offset(110.0, 126.0 + droop),
        const Offset(110.0, 174.0),
        _stroke(const Color(0xFF5CE1E6), 2.2),
      );
      canvas.drawLine(
        const Offset(88.0, 145.0),
        const Offset(104.0, 152.0),
        _stroke(const Color(0xFF5CE1E6), 2.0),
      );
      canvas.drawLine(
        const Offset(132.0, 145.0),
        const Offset(116.0, 152.0),
        _stroke(const Color(0xFF5CE1E6), 2.0),
      );
      canvas.drawCircle(
        const Offset(122.0, 138.0),
        3.0,
        _fill(AppColors.amberGlow),
      );
    }
  }

  /// LỚP 4: Đầu Chibi tỷ lệ 2 đầu (y: 25..119, rộng 92px x: 64..156) có hai má bầu bĩnh mềm mại
  /// và hệ biểu cảm mới chi tiết theo bảng mẫu — TUYỆT ĐỐI KHÔNG VẼ MŨI.
  void _paintLargeCuteHead(Canvas canvas) {
    final styleId = _effectiveHairStyleId;
    final bool showSmallEars = styleId == 'hair_m_short' ||
        styleId == 'hair_m_parted' ||
        styleId == 'hair_m_wavy' ||
        styleId == 'hair_m_fringe';
    if (showSmallEars) {
      for (final cx in [64.0, 156.0]) {
        canvas.drawCircle(Offset(cx, 88.5), 4.6, _fill(_skin));
        canvas.drawCircle(Offset(cx, 88.5), 4.6, _stroke(_ink, 2.0));
      }
    }

    // Khuôn mặt bầu bĩnh dễ thương với má hơi phồng nhẹ ở nửa dưới và cằm bo mềm (khớp ảnh mẫu 1 & 2)
    final headPath = Path()
      ..moveTo(64.5, 76.0)
      ..cubicTo(62.5, 22.0, 157.5, 22.0, 155.5, 76.0)
      ..cubicTo(157.2, 96.5, 153.5, 107.0, 141.5, 113.0)
      ..quadraticBezierTo(125.5, 119.2, 110.0, 119.2)
      ..quadraticBezierTo(94.5, 119.2, 78.5, 113.0)
      ..cubicTo(66.5, 107.0, 62.8, 96.5, 64.5, 76.0)
      ..close();
    canvas.drawPath(headPath, _fill(_skin));

    canvas.save();
    canvas.clipPath(headPath);

    // Bóng nhẹ ở đỉnh trán dưới mái tóc
    canvas.drawRect(
      const Rect.fromLTWH(56, 22, 108, 36),
      _fill(_skinShadow.withAlpha(80)),
    );

    // Trạng thái U ám / Sốc (Image 1 Bottom-Left): mảng bóng tím xám phủ từ trán xuống qua mắt
    if (_isUrgentShock) {
      final gloomPaint = Paint()
        ..shader = const LinearGradient(
          colors: [
            Color(0xD2655470),
            Color(0xA88A7A96),
            Color(0x008A7A96),
          ],
          stops: [0.0, 0.58, 1.0],
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
        ).createShader(const Rect.fromLTWH(60, 52, 100, 52));
      canvas.drawRect(const Rect.fromLTWH(60, 52, 100, 52), gloomPaint);
    }

    canvas.restore();

    canvas.drawPath(headPath, _stroke(_ink, 2.45));
    _paintFacialFeatures(canvas);
  }

  /// Hệ biểu cảm mới theo bảng 5 biểu cảm mẫu + nghỉ mắt — LƯU Ý: KHÔNG VẼ MŨI.
  void _paintFacialFeatures(Canvas canvas) {
    const leftEye = Offset(87.0, 86.5);
    const rightEye = Offset(133.0, 86.5);

    // 1. Nghỉ mắt 20s xong: nhắm mắt cười thư giãn, má hồng dịu, không mũi
    if (expression == ChibiExpression.eyeRested) {
      for (final isLeft in [true, false]) {
        final c = isLeft ? leftEye : rightEye;
        final calmEye = Path()
          ..moveTo(c.dx - 10.5, c.dy + 1.5)
          ..quadraticBezierTo(c.dx, c.dy - 5.5, c.dx + 10.5, c.dy + 1.5);
        canvas.drawPath(calmEye, _stroke(_ink, 2.5));
        // Đuôi mi cong nhẹ ở khóe mắt ngoài
        final wingX = isLeft ? c.dx - 10.5 : c.dx + 10.5;
        canvas.drawLine(
          Offset(wingX, c.dy + 1.5),
          Offset(wingX + (isLeft ? -2.6 : 2.6), c.dy - 0.5),
          _stroke(_ink, 2.0),
        );
      }
      _drawBrows(canvas, style: 'calm');
      _drawCheekBlush(canvas, alpha: 95);
      final smile = Path()
        ..moveTo(105.5, 105.0)
        ..quadraticBezierTo(110.0, 108.4, 114.5, 105.0);
      canvas.drawPath(smile, _stroke(_ink, 1.8));
      return;
    }

    // 2. U ám / Sốc nặng (Image 1 Bottom-Left — cảnh báo 'Cần kiểm tra'):
    // Mắt trắng dã trống rỗng, vạch dọc u ám giữa hai mắt, quầng dưới mắt và miệng mếu mở
    if (_isUrgentShock) {
      _drawShockedGloomFeatures(canvas, leftEye, rightEye);
      return;
    }

    // 3. Chớp mắt chu kỳ tự nhiên
    if (blinkAmount > 0.65 && expression != ChibiExpression.ssrSurprise) {
      for (final isLeft in [true, false]) {
        final c = isLeft ? leftEye : rightEye;
        final closed = Path()
          ..moveTo(c.dx - 10.5, c.dy + 1.0)
          ..quadraticBezierTo(c.dx, c.dy + 4.0, c.dx + 10.5, c.dy + 1.0);
        canvas.drawPath(closed, _stroke(_ink, 2.5));
      }
    } else {
      for (final isLeft in [true, false]) {
        final c = isLeft ? leftEye : rightEye;
        _drawSingleEye(canvas, c, isLeft: isLeft);
      }
    }

    switch (expression) {
      // Top-Middle: Mệt mỏi / Thiếu nước — mí sụp nửa mắt, quầng thâm tím nhạt + 2 nét bọng mắt, lông mày rũ, miệng nhỏ buồn
      case ChibiExpression.dehydrated:
        _drawBrows(canvas, style: 'tired');
        for (final c in [leftEye, rightEye]) {
          // Quầng thâm tím xám nhẹ dưới mắt
          canvas.drawArc(
            Rect.fromCenter(
              center: c.translate(0, 5.8),
              width: 18.0,
              height: 9.0,
            ),
            0.15,
            pi - 0.3,
            false,
            _stroke(const Color(0xFF9F89A6).withAlpha(115), 3.2),
          );
          // 2 đường nếp mệt mỏi mảnh bên dưới bọng mắt
          canvas.drawArc(
            Rect.fromCenter(
              center: c.translate(0, 6.6),
              width: 16.5,
              height: 7.5,
            ),
            0.22,
            pi - 0.44,
            false,
            _stroke(_ink.withAlpha(175), 1.1),
          );
          canvas.drawArc(
            Rect.fromCenter(
              center: c.translate(0, 9.2),
              width: 12.5,
              height: 5.5,
            ),
            0.28,
            pi - 0.56,
            false,
            _stroke(_ink.withAlpha(145), 0.95),
          );
        }
        // Miệng nhỏ ngắn hơi rũ xuống (giống hệt ảnh Top-Middle)
        final tiredMouth = Path()
          ..moveTo(107.0, 106.5)
          ..quadraticBezierTo(110.0, 105.6, 113.0, 106.5);
        canvas.drawPath(tiredMouth, _stroke(_ink, 1.7));
        break;

      // Top-Left: Bình thường / Tập trung — mắt to long lanh có đuôi mi cong, lông mày nhẹ nhàng, nụ cười mỉm nhỏ tinh tế
      case ChibiExpression.focused:
        _drawBrows(canvas, style: 'calm');
        _drawCheekBlush(canvas, alpha: 45);
        final calmSmile = Path()
          ..moveTo(105.5, 105.0)
          ..quadraticBezierTo(110.0, 108.2, 114.5, 105.0);
        canvas.drawPath(calmSmile, _stroke(_ink, 1.8));
        break;

      // Bottom-Right: Vui vẻ / Đủ nước — mắt sao 4 cánh lấp lánh, má ửng hồng, lông mày vui, miệng cười chữ D mở màu hồng
      case ChibiExpression.hydrated:
        _drawBrows(canvas, style: 'happy');
        _drawCheekBlush(canvas, alpha: 118);
        _drawOpenHappyMouth(canvas);
        break;

      // Top-Right: Lo lắng / Hốt hoảng — mắt mở to đồng tử thu nhỏ, lông mày nhíu + 2 vạch lo, giọt mồ hôi má trái, miệng lượn sóng
      case ChibiExpression.worried:
        _drawBrows(canvas, style: 'worried');
        for (final c in [leftEye, rightEye]) {
          canvas.drawArc(
            Rect.fromCenter(
              center: c.translate(0, 7.2),
              width: 14.0,
              height: 6.2,
            ),
            0.35,
            pi - 0.7,
            false,
            _stroke(_ink.withAlpha(165), 1.05),
          );
        }
        // Giọt mồ hôi trắng viền đen bên má trái (khớp ảnh Top-Right)
        final sweat = Path()
          ..moveTo(74.2, 95.8)
          ..quadraticBezierTo(71.5, 101.8, 74.2, 103.8)
          ..quadraticBezierTo(76.9, 101.8, 74.2, 95.8)
          ..close();
        canvas.drawPath(sweat, _fill(Colors.white));
        canvas.drawPath(sweat, _stroke(_ink, 1.35));
        // Miệng lượn sóng lo lắng (〰)
        final wavyMouth = Path()
          ..moveTo(101.8, 106.2)
          ..quadraticBezierTo(103.8, 104.2, 105.8, 106.2)
          ..quadraticBezierTo(107.8, 108.0, 110.0, 106.0)
          ..quadraticBezierTo(112.2, 104.2, 114.2, 106.2)
          ..quadraticBezierTo(116.2, 108.0, 118.2, 106.2);
        canvas.drawPath(wavyMouth, _stroke(_ink, 1.75));
        break;

      // Bất ngờ nổ SSR: mắt sao hổ phách rực rỡ, má ửng hồng, miệng cười mở phấn khích
      case ChibiExpression.ssrSurprise:
        _drawBrows(canvas, style: 'happy');
        _drawCheekBlush(canvas, alpha: 135);
        _drawOpenHappyMouth(canvas);
        break;

      case ChibiExpression.eyeRested:
        break;
    }
  }

  /// Biểu cảm Bottom-Left (U ám / Sốc nặng): vạch dọc u ám giữa trán, mắt trắng dã viền đen, miệng mếu mở
  void _drawShockedGloomFeatures(
    Canvas canvas,
    Offset leftEye,
    Offset rightEye,
  ) {
    // 7 nét vạch dọc u ám giữa hai mắt
    for (int i = 0; i < 7; i++) {
      final x = 101.5 + i * 2.85;
      final halfLen = 7.5 - (i - 3).abs() * 0.9;
      canvas.drawLine(
        Offset(x, 81.5 - halfLen),
        Offset(x, 81.5 + halfLen),
        _stroke(const Color(0xFF3E3245).withAlpha(175), 1.05),
      );
    }

    // Hai mắt trắng dã (hollow white eyes) với mí trên cắt ngang & quầng dưới mắt
    for (final isLeft in [true, false]) {
      final c = isLeft ? leftEye : rightEye;
      final eyeRect = Rect.fromCenter(center: c, width: 19.0, height: 15.5);

      canvas.drawOval(eyeRect, _fill(Colors.white));

      // Mí trên cắt ngang hơi nặng xuống
      final lidY = c.dy - 3.0;
      canvas.save();
      canvas.clipPath(Path()..addOval(eyeRect));
      canvas.drawRect(
        Rect.fromLTRB(eyeRect.left - 2, eyeRect.top - 2, eyeRect.right + 2, lidY),
        _fill(const Color(0xFF9C8EA6)),
      );
      canvas.restore();

      // Vòng tròng mắt trắng rỗng ở giữa (không đồng tử đen)
      canvas.drawOval(
        Rect.fromCenter(center: c.translate(0, 1.2), width: 10.8, height: 10.8),
        _fill(Colors.white),
      );
      canvas.drawOval(
        Rect.fromCenter(center: c.translate(0, 1.2), width: 10.8, height: 10.8),
        _stroke(_ink, 1.65),
      );

      // Đường mí trên dày hơi cụp ở khóe ngoài
      final upperLid = Path()
        ..moveTo(eyeRect.left - 2.2, lidY + (isLeft ? 1.5 : 0.0))
        ..quadraticBezierTo(c.dx, lidY - 2.6, eyeRect.right + 2.2, lidY + (isLeft ? 0.0 : 1.5));
      canvas.drawPath(upperLid, _stroke(_ink, 2.7));

      // Nét viền dưới mắt và bọng mắt
      canvas.drawArc(
        Rect.fromCenter(center: c.translate(0, 5.2), width: 16.5, height: 7.2),
        0.15,
        pi - 0.3,
        false,
        _stroke(_ink.withAlpha(190), 1.35),
      );
      canvas.drawArc(
        Rect.fromCenter(center: c.translate(0, 8.2), width: 12.5, height: 5.0),
        0.25,
        pi - 0.5,
        false,
        _stroke(_ink.withAlpha(140), 1.0),
      );
    }

    // Lông mày nhíu u ám
    canvas.drawLine(
      const Offset(75.5, 74.5),
      const Offset(96.5, 71.0),
      _stroke(_ink, 1.9),
    );
    canvas.drawLine(
      const Offset(144.5, 74.5),
      const Offset(123.5, 71.0),
      _stroke(_ink, 1.9),
    );

    // Miệng mếu cong ngược mở nhỏ có lòng hồng rõ (khớp ảnh Bottom-Left)
    final shockedMouth = Path()
      ..moveTo(103.2, 108.4)
      ..quadraticBezierTo(110.0, 101.2, 116.8, 108.4)
      ..quadraticBezierTo(110.0, 107.6, 103.2, 108.4)
      ..close();
    canvas.drawPath(shockedMouth, _fill(const Color(0xFFDF858C)));
    canvas.drawPath(shockedMouth, _stroke(_ink, 1.65));
  }

  /// Miệng cười chữ D mở màu hồng rạng rỡ (ảnh Bottom-Right)
  void _drawOpenHappyMouth(Canvas canvas) {
    final happyMouth = Path()
      ..moveTo(103.8, 103.0)
      ..lineTo(116.2, 103.0)
      ..cubicTo(116.4, 109.2, 113.4, 111.5, 110.0, 111.5)
      ..cubicTo(106.6, 111.5, 103.6, 109.2, 103.8, 103.0)
      ..close();
    canvas.drawPath(happyMouth, _fill(const Color(0xFFE08389)));
    canvas.drawPath(happyMouth, _stroke(_ink, 1.85));
  }

  /// Vẽ từng mắt Chibi theo phong cách bảng 5 biểu cảm mẫu (mi trên cong dày có đuôi mi ngoài, tròng mắt long lanh)
  void _drawSingleEye(Canvas canvas, Offset center, {required bool isLeft}) {
    final bool isWorried = expression == ChibiExpression.worried;
    final bool isStarry = expression == ChibiExpression.hydrated ||
        expression == ChibiExpression.ssrSurprise;

    final double eyeW = isWorried ? 19.5 : 19.0;
    final double eyeH = isStarry ? 20.0 : (isWorried ? 18.5 : 18.5);
    final eyeRect = Rect.fromCenter(center: center, width: eyeW, height: eyeH);

    // Lòng trắng mắt
    canvas.drawOval(eyeRect, _fill(Colors.white));

    if (isWorried) {
      // Mắt lo lắng (Top-Right): đồng tử thu nhỏ để lộ nhiều lòng trắng xung quanh
      final irisCenter = center.translate(isLeft ? 0.6 : -0.6, 0.4);
      canvas.drawOval(
        Rect.fromCenter(center: irisCenter, width: 10.6, height: 11.4),
        _fill(_eyeIrisDark),
      );
      canvas.drawCircle(
        irisCenter.translate(0, 0.5),
        2.9,
        _fill(const Color(0xFF16101C)),
      );
      canvas.drawCircle(
        irisCenter.translate(-2.0, -2.2),
        1.7,
        _fill(Colors.white),
      );
      canvas.drawCircle(
        irisCenter.translate(2.0, 2.2),
        0.9,
        _fill(Colors.white),
      );
    } else {
      // Mắt thường / Mệt / Mắt sao vui vẻ
      final double irisW = isStarry ? 15.8 : 15.2;
      final double irisH = isStarry ? 17.6 : 16.4;
      final irisCenter = center.translate(isLeft ? 0.8 : -0.8, 0.8);
      final irisRect = Rect.fromCenter(
        center: irisCenter,
        width: irisW,
        height: irisH,
      );

      final Color baseIris = expression == ChibiExpression.ssrSurprise
          ? const Color(0xFF4A3628)
          : _eyeIrisDark;
      final Color lowerIris = expression == ChibiExpression.ssrSurprise
          ? AppColors.amberGold
          : _eyeIrisMid;

      canvas.save();
      canvas.clipPath(Path()..addOval(eyeRect));

      // Tròng mắt chính
      canvas.drawOval(irisRect, _fill(baseIris));
      // Khối ánh sáng phần dưới tròng mắt tạo chiều sâu anime
      canvas.drawOval(
        Rect.fromCenter(
          center: irisCenter.translate(0, 4.8),
          width: irisW * 0.72,
          height: irisH * 0.44,
        ),
        _fill(lowerIris),
      );
      // Đồng tử đen giữa tròng
      canvas.drawOval(
        Rect.fromCenter(center: irisCenter, width: 7.4, height: 8.2),
        _fill(const Color(0xFF15101B)),
      );

      if (isStarry) {
        // Ngôi sao 4 cánh lớn lấp lánh ngay giữa mắt (giống hệt ảnh Bottom-Right)
        final starColor = expression == ChibiExpression.ssrSurprise
            ? AppColors.amberGlow
            : Colors.white;
        canvas.drawPath(_star(irisCenter.translate(0, -0.3), 5.6), _fill(starColor));
        canvas.drawCircle(
          irisCenter.translate(-3.6, -4.4),
          1.7,
          _fill(Colors.white),
        );
        canvas.drawCircle(
          irisCenter.translate(3.4, 4.2),
          1.2,
          _fill(Colors.white),
        );
      } else {
        // Điểm sáng mắt long lanh chuẩn anime chibi (Top-Left)
        canvas.drawOval(
          Rect.fromCenter(
            center: irisCenter.translate(-3.2, -3.5),
            width: 4.2,
            height: 4.8,
          ),
          _fill(Colors.white.withAlpha(_isDehydrated ? 150 : 255)),
        );
        canvas.drawCircle(
          irisCenter.translate(3.2, 3.6),
          1.5,
          _fill(Colors.white.withAlpha(_isDehydrated ? 130 : 240)),
        );
      }

      // Mí mắt sụp nửa mắt cho trạng thái Mệt mỏi (Top-Middle) hoặc khi chớp mắt
      final double lidRatio = _isDehydrated ? max(0.46, blinkAmount) : blinkAmount;
      if (lidRatio > 0.05) {
        final lidBottom = eyeRect.top + eyeRect.height * lidRatio;
        canvas.drawRect(
          Rect.fromLTRB(
            eyeRect.left - 3,
            eyeRect.top - 3,
            eyeRect.right + 3,
            lidBottom,
          ),
          _fill(_skin),
        );
        canvas.restore();
        // Nét mí sụp ngang dày kèm đuôi mi ngoài nhẹ
        final sleepyLid = Path()
          ..moveTo(eyeRect.left - 2.0, lidBottom + (isLeft ? 0.8 : -0.4))
          ..quadraticBezierTo(center.dx, lidBottom - 1.2, eyeRect.right + 2.0, lidBottom + (isLeft ? -0.4 : 0.8));
        canvas.drawPath(sleepyLid, _stroke(_ink, 2.8));
        // Đuôi mi cong nhỏ ở góc ngoài
        final wingX = isLeft ? eyeRect.left - 2.0 : eyeRect.right + 2.0;
        canvas.drawLine(
          Offset(wingX, lidBottom + 0.6),
          Offset(wingX + (isLeft ? -2.8 : 2.8), lidBottom - 1.2),
          _stroke(_ink, 2.1),
        );
        return;
      }

      canvas.restore();
    }

    // Đường mi trên cong dày sắc nét kèm đuôi mi vểnh duyên dáng ở khóe ngoài (khớp ảnh mẫu)
    final upperLash = Path()
      ..moveTo(eyeRect.left - 1.4, center.dy - 1.0)
      ..cubicTo(
        eyeRect.left + 1.5,
        eyeRect.top - 3.2,
        eyeRect.right - 1.5,
        eyeRect.top - 3.2,
        eyeRect.right + 1.4,
        center.dy - 1.0,
      );
    canvas.drawPath(upperLash, _stroke(_ink, 2.85));

    // Đuôi mi vểnh nhẹ ở khóe mắt ngoài (wing flick)
    final outerX = isLeft ? eyeRect.left - 1.2 : eyeRect.right + 1.2;
    final wingPath = Path()
      ..moveTo(outerX, center.dy - 1.2)
      ..quadraticBezierTo(
        outerX + (isLeft ? -2.4 : 2.4),
        center.dy - 1.8,
        outerX + (isLeft ? -3.4 : 3.4),
        center.dy - 3.6,
      );
    canvas.drawPath(wingPath, _stroke(_ink, 2.1));

    // Đường viền mắt dưới rất mảnh nhẹ ở cung đáy (không đóng vòng đen thô)
    final lowerSubtle = Path()
      ..moveTo(eyeRect.left + 4.0, eyeRect.bottom - 0.6)
      ..quadraticBezierTo(
        center.dx,
        eyeRect.bottom + 0.9,
        eyeRect.right - 4.0,
        eyeRect.bottom - 0.6,
      );
    canvas.drawPath(lowerSubtle, _stroke(_ink.withAlpha(110), 1.1));
  }

  void _drawBrows(Canvas canvas, {required String style}) {
    final p = _stroke(_ink, 1.65);
    switch (style) {
      case 'tired':
        // Lông mày rũ nhẹ xuống phía ngoài (Top-Middle)
        final l = Path()
          ..moveTo(76.5, 73.2)
          ..quadraticBezierTo(86.0, 72.2, 95.5, 70.2);
        final r = Path()
          ..moveTo(143.5, 73.2)
          ..quadraticBezierTo(134.0, 72.2, 124.5, 70.2);
        canvas.drawPath(l, p);
        canvas.drawPath(r, p);
        break;

      case 'worried':
        // Lông mày lo lắng nhướng vào giữa kèm 2 vạch căng thẳng nhỏ (Top-Right)
        final l = Path()
          ..moveTo(76.0, 73.8)
          ..quadraticBezierTo(86.5, 72.5, 95.8, 69.2);
        final r = Path()
          ..moveTo(144.0, 73.8)
          ..quadraticBezierTo(133.5, 72.5, 124.2, 69.2);
        canvas.drawPath(l, p);
        canvas.drawPath(r, p);
        // 2 vạch nhỏ căng thẳng gần đầu mày trái
        canvas.drawLine(
          const Offset(97.5, 69.5),
          const Offset(99.2, 67.2),
          _stroke(_ink, 1.15),
        );
        canvas.drawLine(
          const Offset(100.2, 70.4),
          const Offset(101.8, 68.2),
          _stroke(_ink, 1.15),
        );
        break;

      case 'happy':
        // Lông mày cong vui vẻ nâng nhẹ lên trên (Bottom-Right)
        final l = Path()
          ..moveTo(78.5, 71.0)
          ..quadraticBezierTo(87.0, 66.8, 95.5, 70.5);
        final r = Path()
          ..moveTo(141.5, 71.0)
          ..quadraticBezierTo(133.0, 66.8, 124.5, 70.5);
        canvas.drawPath(l, p);
        canvas.drawPath(r, p);
        break;

      case 'calm':
      default:
        // Lông mày cong dịu nhẹ tự nhiên (Top-Left)
        final l = Path()
          ..moveTo(78.5, 72.2)
          ..quadraticBezierTo(87.0, 69.6, 95.5, 71.8);
        final r = Path()
          ..moveTo(141.5, 72.2)
          ..quadraticBezierTo(133.0, 69.6, 124.5, 71.8);
        canvas.drawPath(l, p);
        canvas.drawPath(r, p);
        break;
    }
  }

  void _drawCheekBlush(Canvas canvas, {required int alpha}) {
    for (final c in [const Offset(76.5, 99.5), const Offset(143.5, 99.5)]) {
      final blushPaint = Paint()
        ..shader = RadialGradient(
          colors: [
            _blush.withAlpha(alpha),
            _blush.withAlpha(0),
          ],
        ).createShader(Rect.fromCenter(center: c, width: 19.0, height: 11.5));
      canvas.drawOval(
        Rect.fromCenter(center: c, width: 19.0, height: 11.5),
        blushPaint,
      );
    }
  }

  /// LỚP 5: Tóc trước trực tiếp trên khung 220x260 (đầu y: 25..119, đỉnh tóc y: 18)
  /// Thiết kế mái tỉa mềm chuẩn ảnh bảng biểu cảm + hỗ trợ đủ 8 kiểu tóc cơ bản & 4 kiểu tóc Gacha.
  void _paintHairFront(Canvas canvas) {
    final fillMain = _fill(_hairMain);
    final outline = _stroke(_ink, 2.35);
    final styleId = _effectiveHairStyleId;

    // 1. Hai lọn tóc mai ôm má hai bên nằm gọn bên trong đường viền tóc sau (khớp ảnh bảng biểu cảm)
    final bool isShortSide = styleId == 'hair_m_short' ||
        styleId == 'hair_m_parted' ||
        styleId == 'hair_m_wavy' ||
        styleId == 'hair_m_fringe';
    final double sideBottomY = isShortSide ? 94.0 : 148.0;

    final leftSideLock = Path()
      ..moveTo(61.5, 65.0)
      ..cubicTo(
        59.5,
        85.0,
        58.5,
        65.0 + (sideBottomY - 65.0) * 0.65,
        56.5 + bangSway * 0.3,
        sideBottomY,
      )
      ..lineTo(66.5 + bangSway * 0.25, sideBottomY - (isShortSide ? 4.0 : 7.0))
      ..cubicTo(
        67.2,
        65.0 + (sideBottomY - 65.0) * 0.55,
        67.5,
        88.0,
        68.5,
        70.0,
      )
      ..close();

    final rightSideLock = Path()
      ..moveTo(158.5, 65.0)
      ..cubicTo(
        160.5,
        85.0,
        161.5,
        65.0 + (sideBottomY - 65.0) * 0.65,
        163.5 + bangSway * 0.3,
        sideBottomY,
      )
      ..lineTo(153.5 + bangSway * 0.25, sideBottomY - (isShortSide ? 4.0 : 7.0))
      ..cubicTo(
        152.8,
        65.0 + (sideBottomY - 65.0) * 0.55,
        152.5,
        88.0,
        151.5,
        70.0,
      )
      ..close();

    for (final lock in [leftSideLock, rightSideLock]) {
      canvas.drawPath(lock, fillMain);
      canvas.drawPath(lock, outline);
    }

    // 2. Vòm tóc đỉnh đầu & phần mái theo từng kiểu tóc
    final bangs = Path();
    if (styleId == 'hair_m_parted') {
      // Tóc Nam rẽ ngôi 6/4
      bangs
        ..moveTo(59.0, 78.0)
        ..cubicTo(56.0, 20.0, 88.0, 16.0, 110.0, 17.5)
        ..cubicTo(132.0, 16.0, 164.0, 20.0, 161.0, 78.0)
        ..lineTo(148.0 + bangSway * 0.4, 62.0)
        ..quadraticBezierTo(132.0, 54.0, 121.0, 42.0)
        ..quadraticBezierTo(106.0, 58.0, 88.0 + bangSway * 0.6, 66.0)
        ..lineTo(74.0 + bangSway * 0.4, 56.0)
        ..close();
    } else if (styleId == 'hair_m_short') {
      // Tóc Nam ngắn gọn thoáng trán
      bangs
        ..moveTo(60.0, 75.0)
        ..cubicTo(57.0, 20.0, 88.0, 16.0, 110.0, 17.5)
        ..cubicTo(132.0, 16.0, 163.0, 20.0, 160.0, 75.0)
        ..lineTo(146.0, 56.0)
        ..lineTo(132.0 + bangSway * 0.4, 63.0)
        ..lineTo(118.0, 50.0)
        ..lineTo(104.0 + bangSway * 0.4, 62.0)
        ..lineTo(88.0, 50.0)
        ..lineTo(74.0, 61.0)
        ..close();
    } else if (styleId == 'hair_m_wavy') {
      // Tóc Nam xoăn nhẹ
      bangs
        ..moveTo(58.0, 78.0)
        ..cubicTo(55.0, 18.0, 88.0, 14.5, 110.0, 16.0)
        ..cubicTo(132.0, 14.5, 165.0, 18.0, 162.0, 78.0)
        ..quadraticBezierTo(148.0, 58.0, 136.0 + bangSway * 0.6, 67.0)
        ..quadraticBezierTo(124.0, 50.0, 110.0 + bangSway * 0.6, 65.5)
        ..quadraticBezierTo(96.0, 50.0, 84.0 + bangSway * 0.6, 67.0)
        ..quadraticBezierTo(72.0, 56.0, 58.0, 78.0)
        ..close();
    } else if (styleId == 'hair_f_fringe' || styleId == 'hair_m_fringe') {
      // Tóc mái bằng mềm mại
      bangs
        ..moveTo(58.5, 78.0)
        ..cubicTo(56.0, 20.0, 88.0, 16.0, 110.0, 17.5)
        ..cubicTo(132.0, 16.0, 164.0, 20.0, 161.5, 78.0)
        ..lineTo(150.0, 62.5)
        ..quadraticBezierTo(110.0 + bangSway * 0.6, 68.5, 70.0, 62.5)
        ..close();
    } else {
      // Tóc mái tỉa phân lọn mềm đẹp theo bảng biểu cảm (lọn giữa rộng êm + 2 rãnh tỉa duyên hai bên)
      bangs
        ..moveTo(58.5, 78.0)
        ..cubicTo(56.0, 19.0, 88.0, 15.5, 110.0, 17.0)
        ..cubicTo(132.0, 15.5, 164.0, 19.0, 161.5, 78.0)
        ..quadraticBezierTo(154.0, 69.0, 149.0 + bangSway * 0.3, 60.5)
        ..quadraticBezierTo(145.5, 65.0, 141.5 + bangSway * 0.5, 68.0)
        ..quadraticBezierTo(136.0, 62.0, 133.5 + bangSway * 0.3, 52.5)
        ..quadraticBezierTo(128.0, 64.0, 121.5 + bangSway * 0.5, 66.5)
        ..quadraticBezierTo(110.0 + bangSway * 0.5, 67.8, 98.5 + bangSway * 0.5, 66.5)
        ..quadraticBezierTo(92.0, 64.0, 86.5 + bangSway * 0.3, 52.5)
        ..quadraticBezierTo(84.0, 62.0, 78.5 + bangSway * 0.5, 68.0)
        ..quadraticBezierTo(74.5, 65.0, 71.0 + bangSway * 0.3, 60.5)
        ..quadraticBezierTo(66.0, 69.0, 58.5, 78.0)
        ..close();
    }

    canvas.drawPath(bangs, fillMain);

    final sheen = Path()
      ..moveTo(82.0, 34.0)
      ..quadraticBezierTo(110.0, 26.5, 138.0, 34.0);
    canvas.drawPath(sheen, _stroke(_hairHighlight.withAlpha(140), 2.8));
    canvas.drawPath(bangs, outline);

    // Điểm nhấn phụ của tóc Gacha / tóc xoăn
    if (styleId == 'hair_silver_tech' || styleId == 'hair_m_wavy') {
      final ahoge = Path()
        ..moveTo(110.0, 17.0)
        ..quadraticBezierTo(122.0 + bangSway, 3.0, 133.0 + bangSway, 11.0)
        ..quadraticBezierTo(120.0, 13.5, 113.0, 18.0)
        ..close();
      canvas.drawPath(ahoge, fillMain);
      canvas.drawPath(ahoge, _stroke(_ink, 1.9));
    } else if (styleId == 'hair_sakura_pink') {
      for (final x in [72.0, 148.0]) {
        final clip = RRect.fromRectAndRadius(
          Rect.fromCenter(center: Offset(x, 56.0), width: 13.0, height: 5.0),
          const Radius.circular(2.5),
        );
        canvas.drawRRect(clip, _fill(AppColors.amberGlow));
        canvas.drawRRect(clip, _stroke(_ink, 1.3));
      }
    } else if (styleId == 'hair_celestial_gold') {
      // Kẹp trăng sao hoàng kim cho Tóc Ánh Trăng Hoàng Kim (SSR)
      canvas.drawPath(_star(const Offset(74.0, 54.0), 6.2), _fill(AppColors.amberGlow));
      canvas.drawPath(_star(const Offset(74.0, 54.0), 6.2), _stroke(_ink, 1.1));
      canvas.drawPath(_star(const Offset(146.0, 52.0), 5.0), _fill(AppColors.warmPaper));
    }
  }

  /// LỚP 6: Phụ kiện Gacha căn trực tiếp trên hệ tọa độ 220x260 mới
  void _paintAccessory(Canvas canvas) {
    if (accessory.id.isEmpty || accessory.id == 'acc_none') return;

    switch (accessory.id) {
      case 'acc_blue_glasses':
        final frame = _stroke(AppColors.amberGold, 2.2);
        final lensFill = _fill(AppColors.waterBlue.withAlpha(30));
        canvas.drawCircle(const Offset(87.0, 86.5), 14.5, lensFill);
        canvas.drawCircle(const Offset(133.0, 86.5), 14.5, lensFill);
        canvas.drawCircle(const Offset(87.0, 86.5), 14.5, frame);
        canvas.drawCircle(const Offset(133.0, 86.5), 14.5, frame);
        canvas.drawLine(
          const Offset(101.5, 86.0),
          const Offset(118.5, 86.0),
          frame,
        );
        canvas.drawLine(const Offset(72.5, 85.0), const Offset(63.5, 82.5), frame);
        canvas.drawLine(
          const Offset(147.5, 85.0),
          const Offset(156.5, 82.5),
          frame,
        );
        break;

      case 'acc_coffee_mug':
        final mug = RRect.fromRectAndRadius(
          const Rect.fromLTWH(143, 174, 15, 17),
          const Radius.circular(3.2),
        );
        canvas.drawRRect(mug, _fill(AppColors.warmPaper));
        canvas.drawRRect(mug, _stroke(_ink, 1.7));
        canvas.drawRect(
          const Rect.fromLTWH(144.8, 179.5, 11.4, 4.8),
          _fill(AppColors.kraftBrown),
        );
        canvas.drawArc(
          const Rect.fromLTWH(156, 177.5, 6.5, 8.5),
          -pi / 2,
          pi,
          false,
          _stroke(_ink, 1.8),
        );
        for (final x in [148.0, 152.5]) {
          canvas.drawLine(
            Offset(x, 170),
            Offset(x + 1, 164),
            _stroke(AppColors.warmPaper.withAlpha(155), 1.6),
          );
        }
        break;

      case 'acc_cat_headphone':
        const accent = Color(0xFF8C68BD);
        for (final isLeft in [true, false]) {
          final ear = Path()
            ..moveTo(isLeft ? 68.0 : 152.0, 42.0)
            ..lineTo(isLeft ? 71.0 : 149.0, 14.0)
            ..lineTo(isLeft ? 94.0 : 126.0, 24.5)
            ..close();
          canvas.drawPath(ear, _fill(accent));
          canvas.drawPath(ear, _stroke(_ink, 2.0));
        }
        final band = Path()
          ..moveTo(60.5, 83.0)
          ..cubicTo(55.0, 15.0, 165.0, 15.0, 159.5, 83.0);
        canvas.drawPath(band, _stroke(AppColors.charcoalSurface, 5.2));
        canvas.drawPath(band, _stroke(accent, 2.6));
        for (final x in [54.0, 153.5]) {
          final cup = RRect.fromRectAndRadius(
            Rect.fromLTWH(x, 72.0, 12.5, 24.0),
            const Radius.circular(6),
          );
          canvas.drawRRect(cup, _fill(accent));
          canvas.drawRRect(cup, _stroke(_ink, 2.0));
        }
        break;

      case 'acc_golden_duck':
        const c = Offset(160, 234);
        canvas.drawCircle(c, 10.0, _fill(const Color(0xFFE7B662)));
        canvas.drawCircle(c, 10.0, _stroke(_ink, 1.7));
        canvas.drawCircle(
          c.translate(-5, -11),
          6.8,
          _fill(const Color(0xFFE7B662)),
        );
        canvas.drawCircle(c.translate(-5, -11), 6.8, _stroke(_ink, 1.7));
        canvas.drawCircle(c.translate(-7, -12.5), 1.4, _fill(_ink));
        final beak = Path()
          ..moveTo(c.dx - 11, c.dy - 10)
          ..lineTo(c.dx - 17, c.dy - 8.5)
          ..lineTo(c.dx - 11, c.dy - 7)
          ..close();
        canvas.drawPath(beak, _fill(AppColors.brickRed));
        break;

      case 'acc_royal_crown':
        final crown = Path()
          ..moveTo(86.0, 23.0)
          ..lineTo(83.0, 5.5)
          ..lineTo(98.0, 14.0)
          ..lineTo(110.0, 3.0)
          ..lineTo(122.0, 14.0)
          ..lineTo(137.0, 5.5)
          ..lineTo(134.0, 23.0)
          ..close();
        canvas.drawPath(crown, _fill(AppColors.amberGold));
        canvas.drawPath(crown, _stroke(_ink, 2.0));
        for (final p in [
          const Offset(83.0, 5.5),
          const Offset(110.0, 3.0),
          const Offset(137.0, 5.5),
        ]) {
          canvas.drawCircle(p, 2.5, _fill(AppColors.brickRed));
        }
        break;

      case 'acc_water_bottle':
        // Bình giữ nhiệt Mizubi cầm bên tay phải
        final body = RRect.fromRectAndRadius(
          const Rect.fromLTWH(144.0, 166.0, 14.0, 26.0),
          const Radius.circular(4.5),
        );
        canvas.drawRRect(body, _fill(AppColors.tealProgress));
        canvas.drawRRect(body, _stroke(_ink, 1.8));
        final cap = RRect.fromRectAndRadius(
          const Rect.fromLTWH(146.5, 161.0, 9.0, 5.5),
          const Radius.circular(2.0),
        );
        canvas.drawRRect(cap, _fill(AppColors.warmPaper));
        canvas.drawRRect(cap, _stroke(_ink, 1.5));
        // Biểu tượng giọt nước nhỏ giữa bình
        final drop = Path()
          ..moveTo(151.0, 174.0)
          ..quadraticBezierTo(147.2, 180.5, 151.0, 183.0)
          ..quadraticBezierTo(154.8, 180.5, 151.0, 174.0)
          ..close();
        canvas.drawPath(drop, _fill(AppColors.warmPaper));
        break;

      case 'acc_cool_shades':
        // Kính Râm Chốt Deadline (SR)
        final shadeFrame = _stroke(AppColors.amberGold, 2.2);
        final lensPaint = _fill(const Color(0xD8292138));
        final leftLens = RRect.fromRectAndRadius(
          const Rect.fromLTWH(72.0, 77.5, 29.0, 17.0),
          const Radius.circular(5.5),
        );
        final rightLens = RRect.fromRectAndRadius(
          const Rect.fromLTWH(119.0, 77.5, 29.0, 17.0),
          const Radius.circular(5.5),
        );
        for (final lens in [leftLens, rightLens]) {
          canvas.drawRRect(lens, lensPaint);
          canvas.drawRRect(lens, shadeFrame);
        }
        // Vệt sáng chéo trên tròng kính
        canvas.drawLine(
          const Offset(78.0, 90.0),
          const Offset(86.0, 81.0),
          _stroke(AppColors.warmPaper.withAlpha(155), 1.8),
        );
        canvas.drawLine(
          const Offset(125.0, 90.0),
          const Offset(133.0, 81.0),
          _stroke(AppColors.warmPaper.withAlpha(155), 1.8),
        );
        canvas.drawLine(
          const Offset(101.0, 83.5),
          const Offset(119.0, 83.5),
          shadeFrame,
        );
        canvas.drawLine(
          const Offset(72.0, 82.0),
          const Offset(63.0, 80.5),
          shadeFrame,
        );
        canvas.drawLine(
          const Offset(148.0, 82.0),
          const Offset(157.0, 80.5),
          shadeFrame,
        );
        break;

      case 'acc_angel_halo':
        // Vầng Hào Quang Thủy Thần (SSR) lơ lửng phía trên đầu + tinh thể giọt nước
        const haloRect = Rect.fromLTWH(76.0, 4.0, 68.0, 12.5);
        canvas.drawOval(haloRect, _stroke(AppColors.amberGlow.withAlpha(90), 6.0));
        canvas.drawOval(haloRect, _stroke(AppColors.amberGold, 3.0));
        canvas.drawOval(haloRect, _stroke(AppColors.warmPaper, 1.1));
        final crystal = Path()
          ..moveTo(110.0, 5.0)
          ..lineTo(114.5, 11.0)
          ..lineTo(110.0, 17.0)
          ..lineTo(105.5, 11.0)
          ..close();
        canvas.drawPath(crystal, _fill(const Color(0xFF63D2FF)));
        canvas.drawPath(crystal, _stroke(_ink, 1.3));
        break;

      default:
        break;
    }
  }

  Path _star(Offset c, double r) {
    const k = 0.24;
    return Path()
      ..moveTo(c.dx, c.dy - r)
      ..quadraticBezierTo(c.dx + r * k, c.dy - r * k, c.dx + r, c.dy)
      ..quadraticBezierTo(c.dx + r * k, c.dy + r * k, c.dx, c.dy + r)
      ..quadraticBezierTo(c.dx - r * k, c.dy + r * k, c.dx - r, c.dy)
      ..quadraticBezierTo(c.dx - r * k, c.dy - r * k, c.dx, c.dy - r)
      ..close();
  }

  @override
  bool shouldRepaint(covariant _RadishChibiPainter old) {
    return old.layer != layer ||
        old.outfit.id != outfit.id ||
        old.hair.id != hair.id ||
        old.accessory.id != accessory.id ||
        old.appearance.gender != appearance.gender ||
        old.appearance.baseHairId != appearance.baseHairId ||
        old.appearance.baseHairColor != appearance.baseHairColor ||
        old.appearance.skinToneId != appearance.skinToneId ||
        old.mood != mood ||
        old.expression != expression ||
        (old.blinkAmount - blinkAmount).abs() > 0.04 ||
        (old.bangSway - bangSway).abs() > 0.06;
  }
}

/// Ánh sáng nhỏ quanh nhân vật khi đạt mục tiêu, nghỉ mắt xong hoặc nổ SSR.
class _AmbientEffectPainter extends CustomPainter {
  final ChibiExpression expression;
  final double burstProgress;
  final bool isSsrBurst;
  final double shimmerPhase;

  const _AmbientEffectPainter({
    required this.expression,
    required this.burstProgress,
    required this.isSsrBurst,
    required this.shimmerPhase,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final pulseAlpha = 140 + (sin(shimmerPhase * 2 * pi) * 55).round();

    if (expression == ChibiExpression.hydrated) {
      _drawDrop(
        canvas,
        const Offset(32, 76),
        5.0,
        AppColors.waterBlue.withAlpha(pulseAlpha),
      );
      _drawDrop(
        canvas,
        const Offset(188, 94),
        4.2,
        AppColors.waterBlue.withAlpha(pulseAlpha),
      );
      _drawDiamond(
        canvas,
        const Offset(182, 48),
        5.5,
        AppColors.amberGlow.withAlpha(pulseAlpha),
      );
    }

    if (expression == ChibiExpression.ssrSurprise) {
      for (final p in const [
        Offset(28, 60),
        Offset(192, 52),
        Offset(36, 158),
        Offset(186, 154),
      ]) {
        _drawDiamond(canvas, p, 7.0, AppColors.amberGlow.withAlpha(pulseAlpha));
      }
    }

    if (expression == ChibiExpression.eyeRested) {
      _drawDiamond(
        canvas,
        const Offset(36, 66),
        5.0,
        AppColors.successSage.withAlpha(pulseAlpha),
      );
      _drawDiamond(
        canvas,
        const Offset(184, 70),
        4.6,
        AppColors.amberGlow.withAlpha(pulseAlpha),
      );
    }

    if (burstProgress > 0.0 && burstProgress < 1.0) {
      final opacity = ((1.0 - burstProgress) * 220).round().clamp(0, 220);
      final burstColor = (isSsrBurst ? AppColors.amberGlow : AppColors.waterBlue)
          .withAlpha(opacity);
      final radius = 48.0 + burstProgress * 46.0;
      const center = Offset(110, 118);
      for (int i = 0; i < 8; i++) {
        final angle = i * (pi / 4);
        final pos = center + Offset(cos(angle) * radius, sin(angle) * radius);
        _drawDiamond(canvas, pos, isSsrBurst ? 6.5 : 5.0, burstColor);
      }
    }
  }

  void _drawDrop(Canvas canvas, Offset c, double r, Color color) {
    final path = Path()
      ..moveTo(c.dx, c.dy - r)
      ..quadraticBezierTo(c.dx - r * 0.9, c.dy + r * 0.5, c.dx, c.dy + r)
      ..quadraticBezierTo(c.dx + r * 0.9, c.dy + r * 0.5, c.dx, c.dy - r);
    canvas.drawPath(path, Paint()..color = color);
  }

  void _drawDiamond(Canvas canvas, Offset c, double r, Color color) {
    const k = 0.22;
    final path = Path()
      ..moveTo(c.dx, c.dy - r)
      ..quadraticBezierTo(c.dx + r * k, c.dy - r * k, c.dx + r, c.dy)
      ..quadraticBezierTo(c.dx + r * k, c.dy + r * k, c.dx, c.dy + r)
      ..quadraticBezierTo(c.dx - r * k, c.dy + r * k, c.dx - r, c.dy)
      ..quadraticBezierTo(c.dx - r * k, c.dy - r * k, c.dx, c.dy - r)
      ..close();
    canvas.drawPath(path, Paint()..color = color);
  }

  @override
  bool shouldRepaint(covariant _AmbientEffectPainter old) {
    return old.expression != expression ||
        old.burstProgress != burstProgress ||
        old.isSsrBurst != isSsrBurst ||
        (old.shimmerPhase - shimmerPhase).abs() > 0.03;
  }
}
