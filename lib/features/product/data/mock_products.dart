import 'package:flutter/material.dart';
import '../../../core/constants/app_colors.dart';
import '../models/product.dart';

/// Dữ liệu danh mục và sản phẩm mẫu (offline) cho giai đoạn dựng giao diện GD 5-8.
class MockProducts {
  MockProducts._();

  static const List<String> categories = [
    'Tất cả',
    'Điện thoại',
    'Laptop',
    'Phụ kiện',
    'Đồng hồ',
    'Âm thanh',
  ];

  static const List<Product> all = [
    Product(
      id: 'sp-01',
      name: 'Smartphone Flagship Pro Max 256GB Titan Tự Nhiên',
      category: 'Điện thoại',
      price: 21990000,
      originalPrice: 28990000,
      rating: 4.8,
      reviewCount: 1200,
      icon: Icons.smartphone_rounded,
      accentColor: AppColors.primary,
      description:
          'Màn hình OLED LTPO 120Hz siêu mượt cho trải nghiệm vuốt chạm tức thì '
          'dưới trời nắng gắt. Vi xử lý tiến trình 3nm tiết kiệm điện năng kết hợp '
          'hệ thống 3 camera 48MP chống rung quang học giúp chụp đêm sắc nét.\n\n'
          'Pin dung lượng lớn hỗ trợ sạc nhanh USB-C PD 45W nạp 50% chỉ trong '
          '25 phút, khung viền Titan chuẩn kháng nước IP68 bền bỉ theo thời gian.',
      slides: [
        ProductVisualSlide(
          label: 'Mặt trước OLED 120Hz',
          icon: Icons.smartphone_rounded,
          tint: AppColors.primary,
          imagePath: 'assets/products/sp01_overview.jpg',
        ),
        ProductVisualSlide(
          label: 'Cụm 3 Camera 48MP',
          icon: Icons.camera_rounded,
          tint: Color(0xFF1D4ED8),
          imagePath: 'assets/products/sp01_camera.jpg',
        ),
        ProductVisualSlide(
          label: 'Sạc nhanh USB-C',
          icon: Icons.battery_charging_full_rounded,
          tint: AppColors.success,
          imagePath: 'assets/products/sp01_usbc.jpg',
          imageFit: BoxFit.cover,
        ),
      ],
    ),
    Product(
      id: 'sp-02',
      name: 'Laptop UltraBook Pro 16 inch Màn Hình 240Hz RTX 4070 SSD 1TB Chính Hãng',
      category: 'Laptop',
      price: 24990000,
      originalPrice: 31490000,
      rating: 4.9,
      reviewCount: 840,
      icon: Icons.laptop_mac_rounded,
      accentColor: Color(0xFF0F766E),
      description:
          'Chiếc laptop hiệu năng cao cân bằng giữa lập trình Flutter, đồ họa 3D '
          'và giải trí di động. Tản nhiệt buồng hơi kép giữ máy mát mẻ khi build dự án.\n\n'
          'Trang bị sẵn RAM DDR5 32GB, SSD NVMe PCIe 4.0 tốc độ cao và đầy đủ '
          'cổng Thunderbolt 4, HDMI 2.1, khe thẻ SD tiện lợi cho công việc hàng ngày.',
      slides: [
        ProductVisualSlide(
          label: 'Thiết kế nhôm nguyên khối',
          icon: Icons.laptop_mac_rounded,
          tint: Color(0xFF0F766E),
          imagePath: 'assets/products/sp02_overview.jpg',
        ),
        ProductVisualSlide(
          label: 'Màn hình IPS 240Hz',
          icon: Icons.desktop_windows_rounded,
          tint: AppColors.primary,
          imagePath: 'assets/products/sp02_screen.jpg',
        ),
        ProductVisualSlide(
          label: 'Bàn phím hành trình sâu',
          icon: Icons.keyboard_rounded,
          tint: AppColors.textSecondary,
          imagePath: 'assets/products/sp02_keyboard.jpg',
          imageFit: BoxFit.cover,
        ),
      ],
    ),
    Product(
      id: 'sp-03',
      name: 'Tai nghe chống ồn Studio ANC',
      category: 'Âm thanh',
      price: 3290000,
      originalPrice: 4190000,
      rating: 4.7,
      reviewCount: 640,
      icon: Icons.headphones_rounded,
      accentColor: Color(0xFF7C3AED),
      description:
          'Công nghệ chống ồn chủ động thích ứng lọc tới 95% tiếng ồn môi trường '
          'giúp tập trung làm việc và học tập. Thời lượng pin lên đến 40 giờ khi '
          'bật ANC, hỗ trợ kết nối đa điểm đồng thời với điện thoại và laptop.',
      slides: [
        ProductVisualSlide(
          label: 'Tai nghe Studio ANC',
          icon: Icons.headphones_rounded,
          tint: Color(0xFF7C3AED),
          imagePath: 'assets/products/sp03_overview.webp',
        ),
        ProductVisualSlide(
          label: 'Đệm tai chống ồn ANC',
          icon: Icons.graphic_eq_rounded,
          tint: AppColors.primary,
          imagePath: 'assets/products/sp03_eartips.webp',
        ),
        ProductVisualSlide(
          label: 'Hộp sạc du lịch gọn nhẹ',
          icon: Icons.work_outline_rounded,
          tint: AppColors.secondary,
          imagePath: 'assets/products/sp03_case.webp',
        ),
      ],
    ),
    Product(
      id: 'sp-04',
      name: 'Đồng hồ thông minh Sport Watch S3',
      category: 'Đồng hồ',
      price: 4890000,
      originalPrice: 5490000,
      rating: 4.6,
      reviewCount: 415,
      icon: Icons.watch_rounded,
      accentColor: AppColors.secondary,
      description:
          'Theo dõi nhịp tim, SpO2, giấc ngủ và GPS băng tần kép chuẩn xác khi chạy bộ. '
          'Mặt kính Sapphire chống trầy xước kết hợp thời lượng pin lên đến 10 ngày sử dụng.',
      slides: [
        ProductVisualSlide(
          label: 'Mặt kính Sapphire',
          icon: Icons.watch_rounded,
          tint: AppColors.secondary,
          imagePath: 'assets/products/sp04_overview.webp',
        ),
        ProductVisualSlide(
          label: 'Theo dõi sức khỏe 24/7',
          icon: Icons.favorite_rounded,
          tint: AppColors.error,
          imagePath: 'assets/products/sp04_health.webp',
        ),
      ],
    ),
    Product(
      id: 'sp-05',
      name: 'Cáp sạc nhanh USB-C 100W bọc dù',
      category: 'Phụ kiện',
      price: 240000,
      originalPrice: 320000,
      rating: 4.9,
      reviewCount: 2300,
      icon: Icons.cable_rounded,
      accentColor: AppColors.success,
      description:
          'Cáp truyền dữ liệu & sạc nhanh công suất 100W tích hợp chip E-Marker bảo vệ pin. '
          'Dây bọc sợi nylon bện mật độ cao chịu uốn gập trên 15.000 lần, dài 1.5m tiện dụng.',
      slides: [
        ProductVisualSlide(
          label: 'Công suất sạc 100W PD',
          icon: Icons.cable_rounded,
          tint: AppColors.success,
        ),
        ProductVisualSlide(
          label: 'Chip E-Marker an toàn',
          icon: Icons.bolt_rounded,
          tint: AppColors.secondary,
        ),
      ],
    ),
    Product(
      id: 'sp-06',
      name: 'Loa Bluetooth Mini BassBoost',
      category: 'Âm thanh',
      price: 890000,
      rating: 4.5,
      reviewCount: 190,
      icon: Icons.speaker_rounded,
      accentColor: Color(0xFF0284C7),
      description:
          'Âm thanh 360 độ sống động trong thân loa nhỏ gọn vừa lòng bàn tay. '
          'Chống nước IPX7 sẵn sàng cho các chuyến dã ngoại ngoài trời cùng thời lượng phát nhạc 14 giờ.',
      slides: [
        ProductVisualSlide(
          label: 'Âm thanh 360 độ',
          icon: Icons.speaker_rounded,
          tint: Color(0xFF0284C7),
        ),
        ProductVisualSlide(
          label: 'Kháng nước chuẩn IPX7',
          icon: Icons.water_drop_rounded,
          tint: AppColors.primary,
        ),
      ],
    ),
    Product(
      id: 'sp-07',
      name: 'Chuột không dây Ergonomic Silent',
      category: 'Phụ kiện',
      price: 450000,
      originalPrice: 590000,
      rating: 4.7,
      reviewCount: 530,
      icon: Icons.mouse_rounded,
      accentColor: Color(0xFF475569),
      description:
          'Thiết kế công thái học ôm tay giúp giảm mỏi cổ tay khi code nhiều giờ liền. '
          'Click siêu êm không gây tiếng ồn, kết nối kép Bluetooth 5.1 và đầu thu USB.',
      slides: [
        ProductVisualSlide(
          label: 'Thiết kế công thái học',
          icon: Icons.mouse_rounded,
          tint: Color(0xFF475569),
        ),
        ProductVisualSlide(
          label: 'Kết nối không dây kép',
          icon: Icons.bluetooth_rounded,
          tint: AppColors.primary,
        ),
      ],
    ),
    Product(
      id: 'sp-08',
      name: 'Điện thoại Compact 5G 128GB',
      category: 'Điện thoại',
      price: 11490000,
      rating: 4.6,
      reviewCount: 310,
      icon: Icons.phone_android_rounded,
      accentColor: Color(0xFF2563EB),
      description:
          'Kích thước màn hình 6.1 inch gọn gàng thao tác thoải mái bằng một tay, '
          'camera chống rung quang học và hỗ trợ 5G tốc độ cao ổn định.',
      slides: [
        ProductVisualSlide(
          label: 'Cầm gọn một tay 6.1"',
          icon: Icons.phone_android_rounded,
          tint: Color(0xFF2563EB),
        ),
        ProductVisualSlide(
          label: 'Camera chụp đêm rõ nét',
          icon: Icons.photo_camera_rounded,
          tint: AppColors.secondary,
        ),
      ],
    ),
  ];
}
