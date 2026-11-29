import 'package:flutter/material.dart';

/// Danh mục ngoại trang của nhân vật Chibi
enum CostumeCategory {
  outfit, // Trang phục
  hair, // Kiểu tóc
  accessory, // Phụ kiện
}

/// Độ hiếm của vật phẩm trong Gacha
enum Rarity {
  r, // Rare (65%)
  sr, // Super Rare (28%)
  ssr, // Super Super Rare (7%)
}

/// 4 chỉ số phong cách văn phòng của vật phẩm (mở khóa danh hiệu & hội thoại đặc biệt trong app)
enum ItemStat {
  focus, // Tập trung
  calm, // Bình tĩnh
  energy, // Năng lượng
  charm, // Duyên dáng
}

extension ItemStatLabel on ItemStat {
  String get label {
    switch (this) {
      case ItemStat.focus:
        return 'Tập trung';
      case ItemStat.calm:
        return 'Bình tĩnh';
      case ItemStat.energy:
        return 'Năng lượng';
      case ItemStat.charm:
        return 'Duyên dáng';
    }
  }

  IconData get icon {
    switch (this) {
      case ItemStat.focus:
        return Icons.center_focus_strong;
      case ItemStat.calm:
        return Icons.spa;
      case ItemStat.energy:
        return Icons.bolt;
      case ItemStat.charm:
        return Icons.favorite;
    }
  }
}

/// Model đại diện cho một vật phẩm ngoại trang trong Gacha & Tủ đồ
class CostumeItem {
  final String id;
  final String code; // Mã hồ sơ vật phẩm, VD: OFC-01
  final String name;
  final String description;
  final CostumeCategory category;
  final Rarity rarity;
  final Map<ItemStat, int> stats; // Mỗi chỉ số từ 1 đến 5
  final Color placeholderColor;
  final IconData placeholderIcon;
  final String assetPath;

  const CostumeItem({
    required this.id,
    required this.code,
    required this.name,
    required this.description,
    required this.category,
    required this.rarity,
    required this.stats,
    required this.placeholderColor,
    required this.placeholderIcon,
    required this.assetPath,
  });

  /// Tên hiển thị độ hiếm
  String get rarityLabel {
    switch (rarity) {
      case Rarity.r:
        return 'R';
      case Rarity.sr:
        return 'SR';
      case Rarity.ssr:
        return 'SSR';
    }
  }

  /// Màu sắc đặc trưng theo độ hiếm (đồng bộ bảng màu Dark Corporate)
  Color get rarityColor {
    switch (rarity) {
      case Rarity.r:
        return const Color(0xFF5A8FB8);
      case Rarity.sr:
        return const Color(0xFF9E7ACC);
      case Rarity.ssr:
        return const Color(0xFFD99B38);
    }
  }

  /// Tên danh mục hiển thị trên giao diện
  String get categoryLabel {
    switch (category) {
      case CostumeCategory.outfit:
        return 'TRANG PHỤC';
      case CostumeCategory.hair:
        return 'KIỂU TÓC';
      case CostumeCategory.accessory:
        return 'PHỤ KIỆN';
    }
  }

  /// Điểm phong cách = tổng 4 chỉ số x 2 (dùng để mở khóa danh hiệu & thoại văn phòng)
  int get styleScore => stats.values.fold(0, (sum, v) => sum + v) * 2;

  /// Điểm thân mật nhận được khi quay trùng vật phẩm
  int get duplicateIntimacyPoints {
    switch (rarity) {
      case Rarity.r:
        return 10;
      case Rarity.sr:
        return 30;
      case Rarity.ssr:
        return 100;
    }
  }

  /// Giá quy đổi trực tiếp trong Cửa hàng Thân mật
  int get shopIntimacyCost {
    switch (rarity) {
      case Rarity.r:
        return 60;
      case Rarity.sr:
        return 150;
      case Rarity.ssr:
        return 400;
    }
  }
}

/// Model phông nền góc làm việc có thể đổi bằng Điểm thân mật
class DeskBackgroundItem {
  final String id;
  final String name;
  final String description;
  final int intimacyCost;
  final Color topGradient;
  final Color bottomGradient;
  final Color deskColor;
  final Color borderColor;
  final IconData icon;

  const DeskBackgroundItem({
    required this.id,
    required this.name,
    required this.description,
    required this.intimacyCost,
    required this.topGradient,
    required this.bottomGradient,
    required this.deskColor,
    required this.borderColor,
    required this.icon,
  });
}

/// Danh mục phông nền bàn làm việc (tông văn phòng ấm trầm đồng bộ)
class DeskCatalog {
  static const List<DeskBackgroundItem> allDesks = [
    DeskBackgroundItem(
      id: 'desk_cozy_wood',
      name: 'Bàn Giấy Ấm',
      description: 'Góc bàn làm việc giấy kem dịu mắt với đèn bàn ấm áp.',
      intimacyCost: 0,
      topGradient: Color(0xFF332A24),
      bottomGradient: Color(0xFF211B17),
      deskColor: Color(0xFF8C6E54),
      borderColor: Color(0xFFC98B3C),
      icon: Icons.desk,
    ),
    DeskBackgroundItem(
      id: 'desk_sunset_window',
      name: 'Cửa Sổ Hoàng Hôn',
      description: 'Ánh chiều hổ phách và nâu gạch ấm dịu sau giờ cao điểm.',
      intimacyCost: 60,
      topGradient: Color(0xFF472F27),
      bottomGradient: Color(0xFF241B19),
      deskColor: Color(0xFF9C765A),
      borderColor: Color(0xFFD49252),
      icon: Icons.wb_twilight,
    ),
    DeskBackgroundItem(
      id: 'desk_amber_archive',
      name: 'Phòng Lưu Trữ Hổ Phách',
      description: 'Không gian hồ sơ cổ điển tông than chì và đèn đồng ấm.',
      intimacyCost: 120,
      topGradient: Color(0xFF2B2118),
      bottomGradient: Color(0xFF17120F),
      deskColor: Color(0xFF7D532B),
      borderColor: Color(0xFFC98B3C),
      icon: Icons.inventory_2_outlined,
    ),
    DeskBackgroundItem(
      id: 'desk_neon_server',
      name: 'Phòng Mực Đêm',
      description: 'Phòng trực đêm tông xanh mực sâu và ánh đèn vàng đồng.',
      intimacyCost: 200,
      topGradient: Color(0xFF29324A),
      bottomGradient: Color(0xFF191D2A),
      deskColor: Color(0xFF4B5570),
      borderColor: Color(0xFF9E7ACC),
      icon: Icons.hub_outlined,
    ),
    DeskBackgroundItem(
      id: 'desk_zen_garden',
      name: 'Góc Trà Zen Dịu Mắt',
      description: 'Không gian xanh rêu trầm ấm giúp đôi mắt thư giãn sau giờ họp.',
      intimacyCost: 150,
      topGradient: Color(0xFF223631),
      bottomGradient: Color(0xFF14211E),
      deskColor: Color(0xFF4E7568),
      borderColor: Color(0xFF5FB8A6),
      icon: Icons.spa_outlined,
    ),
    DeskBackgroundItem(
      id: 'desk_starlight_penthouse',
      name: 'Tầng Thượng Ánh Sao CEO',
      description: 'Văn phòng tầng cao lung linh ánh sao đêm và khung đồng hoàng kim.',
      intimacyCost: 280,
      topGradient: Color(0xFF282036),
      bottomGradient: Color(0xFF15111F),
      deskColor: Color(0xFF6B548A),
      borderColor: Color(0xFFE7B662),
      icon: Icons.nights_stay_outlined,
    ),
  ];

  static DeskBackgroundItem getById(String id) {
    return allDesks.firstWhere(
      (d) => d.id == id,
      orElse: () => allDesks.first,
    );
  }
}

/// Danh mục toàn bộ vật phẩm ngoại trang mặc định (100% Offline)
class CostumeCatalog {
  /// Phụ kiện rỗng khi người dùng không đeo phụ kiện (kính không phải mặc định)
  static const CostumeItem noneAccessory = CostumeItem(
    id: '',
    code: 'ACC-00',
    name: 'Không đeo phụ kiện',
    description: 'Diện mạo tự nhiên, chưa gắn phụ kiện hỗ trợ.',
    category: CostumeCategory.accessory,
    rarity: Rarity.r,
    stats: {
      ItemStat.focus: 0,
      ItemStat.calm: 0,
      ItemStat.energy: 0,
      ItemStat.charm: 0,
    },
    placeholderColor: Color(0xFF8C6E54),
    placeholderIcon: Icons.block,
    assetPath: '',
  );

  static const List<CostumeItem> allItems = [
    // ================= TRANG PHỤC (OUTFIT) =================
    CostumeItem(
      id: 'outfit_intern_shirt',
      code: 'OFC-01',
      name: 'Đồng Phục Trắng Khởi Đầu',
      description: 'Trang phục khởi đầu: áo sơ mi sáng, quần trắng công sở gọn gàng.',
      category: CostumeCategory.outfit,
      rarity: Rarity.r,
      stats: {
        ItemStat.focus: 2,
        ItemStat.calm: 2,
        ItemStat.energy: 1,
        ItemStat.charm: 1,
      },
      placeholderColor: Color(0xFFEAE3D5),
      placeholderIcon: Icons.checkroom,
      assetPath: 'assets/images/outfits/outfit_intern_shirt.png',
    ),
    CostumeItem(
      id: 'outfit_casual_hoodie',
      code: 'OFC-02',
      name: 'Áo Hoodie Deadline',
      description: 'Có mũ trùm ấm áp và túi trước bụng, mặc vào là code mượt.',
      category: CostumeCategory.outfit,
      rarity: Rarity.r,
      stats: {
        ItemStat.focus: 1,
        ItemStat.calm: 3,
        ItemStat.energy: 2,
        ItemStat.charm: 1,
      },
      placeholderColor: Color(0xFF26A69A),
      placeholderIcon: Icons.dry_cleaning,
      assetPath: 'assets/images/outfits/outfit_casual_hoodie.png',
    ),
    CostumeItem(
      id: 'outfit_senior_vest',
      code: 'OFC-03',
      name: 'Vest Senior Lịch lãm',
      description: 'Bộ vest 3 mảnh kèm khăn cài túi ngực của người qua 10 đợt release.',
      category: CostumeCategory.outfit,
      rarity: Rarity.sr,
      stats: {
        ItemStat.focus: 4,
        ItemStat.calm: 3,
        ItemStat.energy: 2,
        ItemStat.charm: 3,
      },
      placeholderColor: Color(0xFF3949AB),
      placeholderIcon: Icons.business_center,
      assetPath: 'assets/images/outfits/outfit_senior_vest.png',
    ),
    CostumeItem(
      id: 'outfit_pastel_blazer',
      code: 'OFC-04',
      name: 'Blazer Hồng Pastel',
      description: 'Blazer đính nơ cổ thanh lịch, nhẹ nhàng nhưng chốt việc cực nhanh.',
      category: CostumeCategory.outfit,
      rarity: Rarity.sr,
      stats: {
        ItemStat.focus: 2,
        ItemStat.calm: 3,
        ItemStat.energy: 3,
        ItemStat.charm: 4,
      },
      placeholderColor: Color(0xFFEC407A),
      placeholderIcon: Icons.style,
      assetPath: 'assets/images/outfits/outfit_pastel_blazer.png',
    ),
    CostumeItem(
      id: 'outfit_ceo_gold',
      code: 'OFC-05',
      name: 'Hoàng bào CEO Tập đoàn',
      description: 'Áo choàng cầu vai viền vàng kim, tỏa khí chất lãnh đạo.',
      category: CostumeCategory.outfit,
      rarity: Rarity.ssr,
      stats: {
        ItemStat.focus: 5,
        ItemStat.calm: 4,
        ItemStat.energy: 4,
        ItemStat.charm: 5,
      },
      placeholderColor: Color(0xFFFFB300),
      placeholderIcon: Icons.workspace_premium,
      assetPath: 'assets/images/outfits/outfit_ceo_gold.png',
    ),
    CostumeItem(
      id: 'outfit_cardigan_latte',
      code: 'OFC-06',
      name: 'Cardigan Len Latte',
      description: 'Áo len cardigan nâu kem khoác ngoài sơ mi trắng, chống lạnh máy điều hòa.',
      category: CostumeCategory.outfit,
      rarity: Rarity.r,
      stats: {
        ItemStat.focus: 2,
        ItemStat.calm: 3,
        ItemStat.energy: 1,
        ItemStat.charm: 2,
      },
      placeholderColor: Color(0xFFA9825A),
      placeholderIcon: Icons.checkroom_outlined,
      assetPath: 'assets/images/outfits/outfit_cardigan_latte.png',
    ),
    CostumeItem(
      id: 'outfit_cyber_jacket',
      code: 'OFC-07',
      name: 'Áo Khoác Tech Dev',
      description: 'Bomber xanh mực phối dải phát sáng xanh ngọc chuẩn dân công nghệ.',
      category: CostumeCategory.outfit,
      rarity: Rarity.sr,
      stats: {
        ItemStat.focus: 4,
        ItemStat.calm: 2,
        ItemStat.energy: 4,
        ItemStat.charm: 2,
      },
      placeholderColor: Color(0xFF1F6F78),
      placeholderIcon: Icons.terminal_rounded,
      assetPath: 'assets/images/outfits/outfit_cyber_jacket.png',
    ),
    CostumeItem(
      id: 'outfit_kimono_exec',
      code: 'OFC-08',
      name: 'Áo Choàng Khổng Tước Đêm',
      description: 'Áo choàng cách tân xanh lam sâu dệt chỉ ánh trăng cùng đai lụa hoàng kim.',
      category: CostumeCategory.outfit,
      rarity: Rarity.ssr,
      stats: {
        ItemStat.focus: 4,
        ItemStat.calm: 5,
        ItemStat.energy: 4,
        ItemStat.charm: 5,
      },
      placeholderColor: Color(0xFF1E4E79),
      placeholderIcon: Icons.auto_awesome,
      assetPath: 'assets/images/outfits/outfit_kimono_exec.png',
    ),

    // ================= KIỂU TÓC (HAIR) =================
    CostumeItem(
      id: 'hair_neat_black',
      code: 'HAR-01',
      name: 'Tóc Xanh Mực Công Sở',
      description: 'Mái dài sắc xanh mực gọn gàng, hợp mọi ca làm việc yên tĩnh.',
      category: CostumeCategory.hair,
      rarity: Rarity.r,
      stats: {
        ItemStat.focus: 2,
        ItemStat.calm: 1,
        ItemStat.energy: 1,
        ItemStat.charm: 2,
      },
      placeholderColor: Color(0xFF29324A),
      placeholderIcon: Icons.face,
      assetPath: 'assets/images/hairs/hair_neat_black.png',
    ),
    CostumeItem(
      id: 'hair_brown_bob',
      code: 'HAR-02',
      name: 'Tóc Bob Nâu Hạt dẻ',
      description: 'Tóc ngắn ôm cằm mềm mại như ly latte đầu ngày.',
      category: CostumeCategory.hair,
      rarity: Rarity.r,
      stats: {
        ItemStat.focus: 1,
        ItemStat.calm: 2,
        ItemStat.energy: 2,
        ItemStat.charm: 2,
      },
      placeholderColor: Color(0xFF795548),
      placeholderIcon: Icons.face_retouching_natural,
      assetPath: 'assets/images/hairs/hair_brown_bob.png',
    ),
    CostumeItem(
      id: 'hair_silver_tech',
      code: 'HAR-03',
      name: 'Tóc Bạc Tech Lead',
      description: 'Kiểu tóc tỉa layer kèm chỏm tóc ahoge sau 100 lần merge code.',
      category: CostumeCategory.hair,
      rarity: Rarity.sr,
      stats: {
        ItemStat.focus: 4,
        ItemStat.calm: 2,
        ItemStat.energy: 3,
        ItemStat.charm: 3,
      },
      placeholderColor: Color(0xFF90A4AE),
      placeholderIcon: Icons.auto_awesome,
      assetPath: 'assets/images/hairs/hair_silver_tech.png',
    ),
    CostumeItem(
      id: 'hair_sakura_pink',
      code: 'HAR-04',
      name: 'Tóc Hồng Anh đào',
      description: 'Tóc dài buộc nơ kép hai bên như cánh hoa mùa xuân.',
      category: CostumeCategory.hair,
      rarity: Rarity.sr,
      stats: {
        ItemStat.focus: 2,
        ItemStat.calm: 4,
        ItemStat.energy: 2,
        ItemStat.charm: 4,
      },
      placeholderColor: Color(0xFFEC407A),
      placeholderIcon: Icons.spa,
      assetPath: 'assets/images/hairs/hair_sakura_pink.png',
    ),
    CostumeItem(
      id: 'hair_galaxy_aura',
      code: 'HAR-05',
      name: 'Tóc Tinh vân Vũ trụ',
      description: 'Mái tóc bồng bềnh điểm những vì sao lấp lánh quanh đầu.',
      category: CostumeCategory.hair,
      rarity: Rarity.ssr,
      stats: {
        ItemStat.focus: 4,
        ItemStat.calm: 5,
        ItemStat.energy: 4,
        ItemStat.charm: 5,
      },
      placeholderColor: Color(0xFF7E57C2),
      placeholderIcon: Icons.stars,
      assetPath: 'assets/images/hairs/hair_galaxy_aura.png',
    ),
    CostumeItem(
      id: 'hair_honey_waves',
      code: 'HAR-06',
      name: 'Tóc Gợn Sóng Mật Ong',
      description: 'Mái tóc vàng mật ong uốn nhẹ mang năng lượng ấm áp đầu ngày.',
      category: CostumeCategory.hair,
      rarity: Rarity.r,
      stats: {
        ItemStat.focus: 1,
        ItemStat.calm: 2,
        ItemStat.energy: 2,
        ItemStat.charm: 3,
      },
      placeholderColor: Color(0xFFC58B43),
      placeholderIcon: Icons.waves_rounded,
      assetPath: 'assets/images/hairs/hair_honey_waves.png',
    ),
    CostumeItem(
      id: 'hair_emerald_twin',
      code: 'HAR-07',
      name: 'Tóc Hai Chùm Ngọc Bích',
      description: 'Kiểu tóc buộc hai chùm cao sắc xanh ngọc đính nơ vàng trẻ trung.',
      category: CostumeCategory.hair,
      rarity: Rarity.sr,
      stats: {
        ItemStat.focus: 3,
        ItemStat.calm: 3,
        ItemStat.energy: 3,
        ItemStat.charm: 3,
      },
      placeholderColor: Color(0xFF2D7D72),
      placeholderIcon: Icons.face_3_outlined,
      assetPath: 'assets/images/hairs/hair_emerald_twin.png',
    ),
    CostumeItem(
      id: 'hair_celestial_gold',
      code: 'HAR-08',
      name: 'Tóc Ánh Trăng Hoàng Kim',
      description: 'Mái tóc dài bạch kim ánh vàng rực rỡ kèm kẹp trăng sao tinh xảo.',
      category: CostumeCategory.hair,
      rarity: Rarity.ssr,
      stats: {
        ItemStat.focus: 5,
        ItemStat.calm: 4,
        ItemStat.energy: 4,
        ItemStat.charm: 5,
      },
      placeholderColor: Color(0xFFDAB466),
      placeholderIcon: Icons.wb_sunny_outlined,
      assetPath: 'assets/images/hairs/hair_celestial_gold.png',
    ),

    // ================= PHỤ KIỆN (ACCESSORY) =================
    CostumeItem(
      id: 'acc_blue_glasses',
      code: 'ACC-01',
      name: 'Kính Chống ánh sáng xanh',
      description: 'Bảo vệ đôi mắt khỏi 10 tiếng nhìn màn hình mỗi ngày.',
      category: CostumeCategory.accessory,
      rarity: Rarity.r,
      stats: {
        ItemStat.focus: 3,
        ItemStat.calm: 1,
        ItemStat.energy: 1,
        ItemStat.charm: 1,
      },
      placeholderColor: Color(0xFF26C6DA),
      placeholderIcon: Icons.visibility,
      assetPath: 'assets/images/accessories/acc_blue_glasses.png',
    ),
    CostumeItem(
      id: 'acc_coffee_mug',
      code: 'ACC-02',
      name: 'Cốc Cà phê Tăng ca',
      description: 'Ly cà phê nóng bốc khói thơm lừng trên tay.',
      category: CostumeCategory.accessory,
      rarity: Rarity.r,
      stats: {
        ItemStat.focus: 2,
        ItemStat.calm: 1,
        ItemStat.energy: 3,
        ItemStat.charm: 1,
      },
      placeholderColor: Color(0xFF8D6E63),
      placeholderIcon: Icons.coffee,
      assetPath: 'assets/images/accessories/acc_coffee_mug.png',
    ),
    CostumeItem(
      id: 'acc_cat_headphone',
      code: 'ACC-03',
      name: 'Tai nghe Tai mèo RGB',
      description: 'Phát nhạc lo-fi êm dịu giúp tập trung cao độ.',
      category: CostumeCategory.accessory,
      rarity: Rarity.sr,
      stats: {
        ItemStat.focus: 3,
        ItemStat.calm: 4,
        ItemStat.energy: 2,
        ItemStat.charm: 3,
      },
      placeholderColor: Color(0xFFAB47BC),
      placeholderIcon: Icons.headphones,
      assetPath: 'assets/images/accessories/acc_cat_headphone.png',
    ),
    CostumeItem(
      id: 'acc_golden_duck',
      code: 'ACC-04',
      name: 'Vịt Vàng Fix Bug',
      description: 'Chú vịt cao su đứng cạnh bàn: kể bug cho nó nghe, bug tự biến mất.',
      category: CostumeCategory.accessory,
      rarity: Rarity.sr,
      stats: {
        ItemStat.focus: 2,
        ItemStat.calm: 4,
        ItemStat.energy: 3,
        ItemStat.charm: 3,
      },
      placeholderColor: Color(0xFFFDD835),
      placeholderIcon: Icons.cruelty_free,
      assetPath: 'assets/images/accessories/acc_golden_duck.png',
    ),
    CostumeItem(
      id: 'acc_royal_crown',
      code: 'ACC-05',
      name: 'Vương miện Chiến thần Nước',
      description: 'Vương miện pha lê cao quý tỏa hào quang lấp lánh giữa văn phòng.',
      category: CostumeCategory.accessory,
      rarity: Rarity.ssr,
      stats: {
        ItemStat.focus: 5,
        ItemStat.calm: 4,
        ItemStat.energy: 5,
        ItemStat.charm: 4,
      },
      placeholderColor: Color(0xFFFF8F00),
      placeholderIcon: Icons.emoji_events,
      assetPath: 'assets/images/accessories/acc_royal_crown.png',
    ),
    CostumeItem(
      id: 'acc_water_bottle',
      code: 'ACC-06',
      name: 'Bình Giữ Nhiệt Mizubi',
      description: 'Bình nước xanh ngọc khắc giọt nước giữ mát suốt 8 tiếng làm việc.',
      category: CostumeCategory.accessory,
      rarity: Rarity.r,
      stats: {
        ItemStat.focus: 2,
        ItemStat.calm: 2,
        ItemStat.energy: 3,
        ItemStat.charm: 1,
      },
      placeholderColor: Color(0xFF2A9D8F),
      placeholderIcon: Icons.water_drop_outlined,
      assetPath: 'assets/images/accessories/acc_water_bottle.png',
    ),
    CostumeItem(
      id: 'acc_cool_shades',
      code: 'ACC-07',
      name: 'Kính Râm Chốt Deadline',
      description: 'Kính râm gọng đồng tròng tím khói tạo thần thái tự tin mọi buổi demo.',
      category: CostumeCategory.accessory,
      rarity: Rarity.sr,
      stats: {
        ItemStat.focus: 3,
        ItemStat.calm: 3,
        ItemStat.energy: 3,
        ItemStat.charm: 3,
      },
      placeholderColor: Color(0xFF5B4B8A),
      placeholderIcon: Icons.dark_mode_outlined,
      assetPath: 'assets/images/accessories/acc_cool_shades.png',
    ),
    CostumeItem(
      id: 'acc_angel_halo',
      code: 'ACC-08',
      name: 'Vầng Hào Quang Thủy Thần',
      description: 'Vầng hào quang hoàng kim lơ lửng trên đầu kèm tinh thể giọt nước phát sáng.',
      category: CostumeCategory.accessory,
      rarity: Rarity.ssr,
      stats: {
        ItemStat.focus: 4,
        ItemStat.calm: 5,
        ItemStat.energy: 5,
        ItemStat.charm: 4,
      },
      placeholderColor: Color(0xFFE7B662),
      placeholderIcon: Icons.brightness_high_rounded,
      assetPath: 'assets/images/accessories/acc_angel_halo.png',
    ),
  ];

  /// Tìm vật phẩm theo ID, trả về vật phẩm đầu tiên nếu không tìm thấy (riêng phụ kiện rỗng trả về noneAccessory)
  static CostumeItem getById(String id) {
    if (id.isEmpty || id == 'acc_none') {
      return noneAccessory;
    }
    return allItems.firstWhere(
      (item) => item.id == id,
      orElse: () => allItems.first,
    );
  }

  /// Lọc danh sách vật phẩm theo danh mục
  static List<CostumeItem> getByCategory(CostumeCategory category) {
    return allItems.where((item) => item.category == category).toList();
  }
}
