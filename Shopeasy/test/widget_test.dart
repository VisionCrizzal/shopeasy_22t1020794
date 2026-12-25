import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shopeasy_22t1020794/core/constants/app_colors.dart';
import 'package:shopeasy_22t1020794/core/constants/app_sizes.dart';
import 'package:shopeasy_22t1020794/main.dart';
import 'package:shopeasy_22t1020794/features/auth/models/mock_auth_store.dart';
import 'package:shopeasy_22t1020794/features/auth/screens/forgot_password_screen.dart';
import 'package:shopeasy_22t1020794/features/auth/screens/login_screen.dart';
import 'package:shopeasy_22t1020794/features/auth/screens/register_screen.dart';
import 'package:shopeasy_22t1020794/features/cart/models/cart_store.dart';
import 'package:shopeasy_22t1020794/features/cart/screens/cart_screen.dart';
import 'package:shopeasy_22t1020794/features/counter/screens/counter_screen.dart';
import 'package:shopeasy_22t1020794/features/product/data/mock_products.dart';
import 'package:shopeasy_22t1020794/features/product/screens/product_card_demo_screen.dart';
import 'package:shopeasy_22t1020794/features/product/screens/product_detail_screen.dart';
import 'package:shopeasy_22t1020794/features/product/screens/product_list_screen.dart';
import 'package:shopeasy_22t1020794/features/product/widgets/product_card.dart';
import 'package:shopeasy_22t1020794/features/settings/screens/settings_screen.dart';
import 'package:shopeasy_22t1020794/features/splash/screens/splash_screen.dart';
import 'package:shopeasy_22t1020794/features/home/screens/home_screen.dart';
import 'package:shopeasy_22t1020794/features/home/widgets/home_promo_carousel.dart';

void main() {
  testWidgets('MenuPage hiển thị thông tin sinh viên và điều hướng vào ShopEasy',
      (WidgetTester tester) async {
    await tester.pumpWidget(const MyApp());

    // Kiểm tra thông tin sinh viên trên MenuPage
    expect(find.text('Nguyễn Ngọc Vĩ'), findsOneWidget);
    expect(find.text('MSSV: 22T1020794 • Lớp: K46D'), findsOneWidget);
    expect(find.text('ShopEasy - E-Commerce App'), findsOneWidget);

    // Nhấn vào thẻ ShopEasy để mở SplashScreen
    await tester.tap(find.text('ShopEasy - E-Commerce App'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500));

    expect(find.byType(SplashScreen), findsOneWidget);

    // Đợi timer 2.2 giây trên SplashScreen chuyển sang HomeScreen
    await tester.pump(const Duration(milliseconds: 2000));
    await tester.pumpAndSettle();

    expect(find.byType(HomeScreen), findsOneWidget);
    expect(find.text('Danh mục nổi bật'), findsOneWidget);
  });

  testWidgets('CounterScreen hỗ trợ Tăng, Giảm giới hạn không âm và Reset',
      (WidgetTester tester) async {
    await tester.pumpWidget(const MaterialApp(home: CounterScreen()));

    expect(find.text('0'), findsOneWidget);

    // Tăng lên 2
    await tester.tap(find.text('Tăng'));
    await tester.pump();
    await tester.tap(find.text('Tăng'));
    await tester.pump();
    expect(find.text('2'), findsOneWidget);

    // Giảm xuống 1
    await tester.tap(find.text('Giảm'));
    await tester.pump();
    expect(find.text('1'), findsOneWidget);

    // Reset về 0
    await tester.tap(find.text('Reset'));
    await tester.pump();
    expect(find.text('0'), findsOneWidget);
  });

  testWidgets('LoginScreen hiển thị đầy đủ 5 thành phần theo Slide 5',
      (WidgetTester tester) async {
    await tester.pumpWidget(const MaterialApp(home: LoginScreen()));

    expect(find.text('ShopEasy'), findsOneWidget);
    expect(find.byType(TextField), findsNWidgets(2));
    expect(find.text('Quên mật khẩu?'), findsOneWidget);
    expect(find.text('Đăng nhập'), findsOneWidget);
    expect(find.text('hoặc'), findsOneWidget);
    expect(find.text('Tiếp tục với Google'), findsOneWidget);
  });

  testWidgets('RegisterScreen kiểm tra Checkbox điều khoản và Validator tiếng Việt theo Slide 6',
      (WidgetTester tester) async {
    await tester.pumpWidget(const MaterialApp(home: RegisterScreen()));

    expect(find.text('Tạo tài khoản'), findsOneWidget);
    expect(find.byType(TextFormField), findsNWidgets(4));

    // Ban đầu chưa tích Checkbox -> nút Đăng ký bị vô hiệu hóa
    final ElevatedButton buttonBefore =
        tester.widget(find.byType(ElevatedButton));
    expect(buttonBefore.onPressed, isNull);

    // Tích Checkbox đồng ý điều khoản
    await tester.tap(find.byType(Checkbox));
    await tester.pump();

    final ElevatedButton buttonAfter =
        tester.widget(find.byType(ElevatedButton));
    expect(buttonAfter.onPressed, isNotNull);

    // Bấm Đăng ký khi dữ liệu rỗng -> hiện thông báo lỗi tiếng Việt
    await tester.tap(find.text('Đăng ký'));
    await tester.pump();

    expect(find.text('Vui lòng nhập họ và tên'), findsOneWidget);
    expect(find.text('Vui lòng nhập địa chỉ email'), findsOneWidget);
    expect(find.text('Vui lòng nhập mật khẩu'), findsOneWidget);
    expect(find.text('Vui lòng nhập lại mật khẩu'), findsOneWidget);
  });

  testWidgets('SettingsScreen kiểm tra SwitchListTile, BottomSheet và AlertDialog Hủy theo Slide 8',
      (WidgetTester tester) async {
    await tester.pumpWidget(const MaterialApp(home: SettingsScreen()));

    expect(find.text('TÀI KHOẢN'), findsOneWidget);
    expect(find.text('ỨNG DỤNG'), findsOneWidget);
    expect(find.byType(SwitchListTile), findsNWidgets(3));

    // Gạt công tắc Chế độ tối -> trạng thái đổi ngay
    await tester.tap(find.text('Chế độ tối'));
    await tester.pump();
    final SwitchListTile darkModeTile = tester.widget(
      find.widgetWithText(SwitchListTile, 'Chế độ tối'),
    );
    expect(darkModeTile.value, isTrue);

    // Chạm nút Đăng xuất -> hiện AlertDialog -> chọn Hủy trả về false
    await tester.tap(find.text('Đăng xuất'));
    await tester.pumpAndSettle();
    expect(find.text('Xác nhận đăng xuất'), findsOneWidget);

    await tester.tap(find.text('Hủy'));
    await tester.pumpAndSettle();
    expect(find.text('Đã hủy thao tác đăng xuất'), findsOneWidget);
    expect(find.byType(SettingsScreen), findsOneWidget);
  });

  testWidgets('LoginScreen chuyển sang ForgotPasswordScreen và đăng nhập được bằng TK Admin ảo',
      (WidgetTester tester) async {
    await tester.pumpWidget(const MaterialApp(home: LoginScreen()));

    // Bấm Quên mật khẩu? -> chuyển sang ForgotPasswordScreen
    await tester.tap(find.text('Quên mật khẩu?'));
    await tester.pumpAndSettle();
    expect(find.byType(ForgotPasswordScreen), findsOneWidget);
    expect(find.text('Khôi phục mật khẩu'), findsOneWidget);

    // Quay lại LoginScreen
    await tester.tap(find.text('Quay lại Đăng nhập'));
    await tester.pumpAndSettle();
    expect(find.byType(LoginScreen), findsOneWidget);

    // Chạm thẻ điền nhanh TK Admin rồi bấm Đăng nhập
    await tester.tap(
      find.text('TK Admin: admin@shopeasy.vn | MK: 12345678 (Chạm để điền)'),
    );
    await tester.pump();
    await tester.tap(find.text('Đăng nhập'));
    await tester.pumpAndSettle();

    expect(find.byType(HomeScreen), findsOneWidget);
  });

  testWidgets('GD 5: ProductCard hiển thị badge giảm giá, giá cam in đậm, giá gốc gạch ngang và tim',
      (WidgetTester tester) async {
    CartStore.instance.resetDemoItems();
    await tester.pumpWidget(const MaterialApp(home: ProductCardDemoScreen()));

    expect(find.byType(ProductCard), findsWidgets);
    expect(find.byType(Image), findsAtLeastNWidgets(1));
    expect(find.text('-24%'), findsOneWidget);
    expect(find.text('21.990.000 ₫'), findsOneWidget);
    expect(find.text('28.990.000 ₫'), findsOneWidget);

    final Text originalPriceWidget = tester.widget(find.text('28.990.000 ₫'));
    expect(originalPriceWidget.style?.decoration, TextDecoration.lineThrough);

    final Text currentPriceWidget = tester.widget(find.text('21.990.000 ₫'));
    expect(currentPriceWidget.style?.color, AppColors.secondary);
    expect(currentPriceWidget.style?.fontWeight, FontWeight.bold);
  });

  testWidgets('GD 6: ProductListScreen lọc đồng thời chip + tìm kiếm, cập nhật Badge và không tràn ngang/dọc',
      (WidgetTester tester) async {
    CartStore.instance.resetDemoItems();
    addTearDown(() {
      tester.view.resetPhysicalSize();
      tester.view.resetDevicePixelRatio();
    });

    // Kiểm tra màn hình điện thoại dọc (360x640)
    tester.view.devicePixelRatio = 1.0;
    tester.view.physicalSize = const Size(360, 640);
    await tester.pumpWidget(const MaterialApp(home: ProductListScreen()));

    expect(find.byType(Badge), findsOneWidget);
    expect(find.byType(NavigationBar), findsOneWidget);
    expect(find.byType(NavigationDestination), findsNWidgets(3));

    // Chọn danh mục Laptop (cuộn ngang chip bar nếu cần) và nhập từ khóa tìm kiếm đồng thời
    final Finder laptopChip = find.widgetWithText(FilterChip, 'Laptop');
    await tester.ensureVisible(laptopChip);
    await tester.pumpAndSettle();
    await tester.tap(laptopChip);
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField), 'UltraBook');
    await tester.pumpAndSettle();

    expect(
      find.text('Laptop UltraBook Pro 16 inch Màn Hình 240Hz RTX 4070 SSD 1TB Chính Hãng'),
      findsOneWidget,
    );

    // Đổi sang danh mục Điện thoại trong khi vẫn giữ từ khóa UltraBook -> phải không ra kết quả
    final Finder phoneChip = find.widgetWithText(FilterChip, 'Điện thoại');
    await tester.ensureVisible(phoneChip);
    await tester.pumpAndSettle();
    await tester.tap(phoneChip);
    await tester.pumpAndSettle();
    expect(find.text('Không tìm thấy sản phẩm'), findsOneWidget);

    await tester.tap(find.text('Xóa bộ lọc'));
    await tester.pumpAndSettle();

    // Bấm "Thêm vào giỏ" đầu tiên -> Badge giỏ hàng tăng từ 3 lên 4
    await tester.tap(find.text('Thêm vào giỏ').first);
    await tester.pump();
    expect(CartStore.instance.totalQuantity, 4);

    // Kiểm tra xoay ngang màn hình (800x400) không tràn khung
    tester.view.physicalSize = const Size(800, 400);
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
  });

  testWidgets('GD 7: ProductDetailScreen vuốt ảnh, mở rộng Xem thêm và Mua ngay sang CartScreen',
      (WidgetTester tester) async {
    CartStore.instance.clear();
    await tester.pumpWidget(
      MaterialApp(home: ProductDetailScreen(product: MockProducts.all.first)),
    );

    expect(find.byType(CustomScrollView), findsOneWidget);
    expect(find.byType(SliverAppBar), findsOneWidget);
    expect(find.byType(PageView), findsOneWidget);
    expect(find.text('Mặt trước OLED 120Hz'), findsOneWidget);
    expect(
      find.image(const AssetImage('assets/products/sp01_overview.jpg')),
      findsOneWidget,
    );

    // Vuốt ngang PageView sang slide thứ 2 và thứ 3
    await tester.fling(find.byType(PageView), const Offset(-500, 0), 1000);
    await tester.pumpAndSettle();
    expect(find.text('Cụm 3 Camera 48MP'), findsOneWidget);
    expect(
      find.image(const AssetImage('assets/products/sp01_camera.jpg')),
      findsOneWidget,
    );

    await tester.fling(find.byType(PageView), const Offset(-500, 0), 1000);
    await tester.pumpAndSettle();
    expect(find.text('Sạc nhanh USB-C'), findsOneWidget);
    expect(
      find.image(const AssetImage('assets/products/sp01_usbc.jpg')),
      findsOneWidget,
    );

    // Cuộn SliverAppBar xuống và bấm Xem thêm để mở rộng mô tả dài
    await tester.drag(find.byType(CustomScrollView), const Offset(0, -250));
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.text('Xem thêm'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Xem thêm'));
    await tester.pumpAndSettle();
    expect(find.text('Thu gọn'), findsOneWidget);

    // Bấm Mua ngay -> thêm vào giỏ và mở CartScreen
    await tester.tap(find.text('Mua ngay'));
    await tester.pumpAndSettle();
    expect(find.byType(CartScreen), findsOneWidget);
    expect(find.text('Giỏ hàng (1)'), findsOneWidget);
  });

  testWidgets('GD 8: CartScreen tính freeship 500k, tăng giảm về 0, vuốt xóa hoàn tác và giỏ rỗng',
      (WidgetTester tester) async {
    CartStore.instance.clear();
    // Thêm sp-05 giá 240.000 ₫ (< 500.000 ₫ -> phí ship 30.000 ₫)
    CartStore.instance.addProduct(MockProducts.all[4]);

    await tester.pumpWidget(const MaterialApp(home: CartScreen()));

    expect(find.text('Giỏ hàng (1)'), findsOneWidget);
    expect(find.text('30.000 ₫'), findsOneWidget);
    expect(find.text('270.000 ₫'), findsOneWidget);

    // Tăng lên 3 cái (720.000 ₫ >= 500.000 ₫ -> Miễn phí vận chuyển)
    await tester.tap(find.byIcon(Icons.add_rounded));
    await tester.pump();
    await tester.tap(find.byIcon(Icons.add_rounded));
    await tester.pump();

    expect(find.text('Giỏ hàng (3)'), findsOneWidget);
    expect(find.text('Miễn phí'), findsOneWidget);
    expect(find.text('720.000 ₫'), findsNWidgets(2));

    // Vuốt sang trái xóa sản phẩm -> bấm Hoàn tác trên SnackBar
    await tester.drag(find.byType(Dismissible), const Offset(-500, 0));
    await tester.pumpAndSettle();
    expect(find.text('Giỏ hàng đang trống'), findsOneWidget);

    await tester.tap(find.text('Hoàn tác'));
    await tester.pumpAndSettle();
    expect(find.text('Giỏ hàng (3)'), findsOneWidget);

    // Giảm số lượng về 0 để xóa khỏi giỏ -> hiện màn hình trống có nút Tiếp tục mua sắm
    await tester.tap(find.byIcon(Icons.remove_rounded));
    await tester.pump();
    await tester.tap(find.byIcon(Icons.remove_rounded));
    await tester.pump();
    await tester.tap(find.byIcon(Icons.remove_rounded));
    await tester.pumpAndSettle();

    expect(find.text('Giỏ hàng đang trống'), findsOneWidget);
    expect(find.text('Tiếp tục mua sắm'), findsOneWidget);
  });

  testWidgets(
      'MenuPage giữ ShopEasy và bài tập Chương 1-3, đã ẩn các thẻ GD 1-8',
      (WidgetTester tester) async {
    await tester.pumpWidget(const MyApp());

    expect(find.text('ShopEasy - E-Commerce App'), findsOneWidget);
    expect(find.text('TH 20: Bảng màu riêng cho ShopEasy'), findsOneWidget);

    const List<String> hiddenGdTitles = [
      'GD 1: Màn hình Đăng nhập (Login)',
      'GD 2: Màn hình Đăng ký (Register)',
      'Màn hình Quên mật khẩu (Forgot Password)',
      'GD 4: Màn hình Cài đặt (Settings)',
      'GD 5: Thẻ sản phẩm (ProductCard)',
      'GD 6: Màn hình Danh sách sản phẩm',
      'GD 7: Màn hình Chi tiết sản phẩm',
      'GD 8: Màn hình Giỏ hàng (Cart)',
    ];
    for (final String title in hiddenGdTitles) {
      expect(find.text(title), findsNothing);
    }
  });

  testWidgets(
      'HomeScreen lọc danh mục từ Trang chủ và đăng nhập quay về từ tab Cá nhân',
      (WidgetTester tester) async {
    MockAuthStore.logout();
    CartStore.instance.clear();
    addTearDown(() {
      MockAuthStore.logout();
      CartStore.instance.clear();
    });

    await tester.pumpWidget(const MaterialApp(home: HomeScreen()));

    // Trang chủ ẩn banner chào mừng và dùng ProductCard thật (GD 5)
    expect(find.text('Chào mừng đến với ShopEasy'), findsNothing);
    expect(find.byType(ProductCard), findsAtLeastNWidgets(4));

    // Chạm danh mục Laptop ở Trang chủ -> chuyển sang tab Danh mục và lọc sẵn Laptop
    await tester.tap(find.text('Laptop'));
    await tester.pumpAndSettle();

    final IndexedStack stackAfterCategory =
        tester.widget<IndexedStack>(find.byType(IndexedStack));
    expect(stackAfterCategory.index, 1);
    final FilterChip laptopChip =
        tester.widget<FilterChip>(find.widgetWithText(FilterChip, 'Laptop'));
    expect(laptopChip.selected, isTrue);

    // Chuyển sang tab Cá nhân -> trạng thái Khách -> mở LoginScreen và đăng nhập Admin
    await tester.tap(find.text('Cá nhân'));
    await tester.pumpAndSettle();

    expect(find.text('Khách mua sắm'), findsOneWidget);
    await tester.tap(find.widgetWithText(ElevatedButton, 'Đăng nhập'));
    await tester.pumpAndSettle();

    expect(find.byType(LoginScreen), findsOneWidget);
    await tester.tap(
      find.text('TK Admin: admin@shopeasy.vn | MK: 12345678 (Chạm để điền)'),
    );
    await tester.pump();
    await tester.tap(find.widgetWithText(ElevatedButton, 'Đăng nhập'));
    await tester.pumpAndSettle();

    // Quay về đúng HomeScreen ban đầu và hiển thị tài khoản Admin vừa đăng nhập
    expect(find.byType(LoginScreen), findsNothing);
    expect(find.byType(HomeScreen), findsOneWidget);
    expect(find.text('Nguyễn Ngọc Vĩ (Admin)'), findsOneWidget);

    // Đăng xuất trực tiếp trên tab Cá nhân -> trở về trạng thái Khách
    await tester.ensureVisible(find.text('Đăng xuất'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Đăng xuất'));
    await tester.pumpAndSettle();
    expect(find.text('Khách mua sắm'), findsOneWidget);
  });

  testWidgets(
      'HomePromoCarousel hiển thị trên Trang chủ và nhấn slide lọc đúng danh mục',
      (WidgetTester tester) async {
    await tester.pumpWidget(const MaterialApp(home: HomeScreen()));

    expect(find.byType(HomePromoCarousel), findsOneWidget);
    expect(find.text('FLASH SALE -24%'), findsWidgets);

    await tester.tap(find.text('FLASH SALE -24%').first);
    await tester.pumpAndSettle();

    final IndexedStack stack =
        tester.widget<IndexedStack>(find.byType(IndexedStack));
    expect(stack.index, 1);
    final FilterChip laptopChip =
        tester.widget<FilterChip>(find.widgetWithText(FilterChip, 'Laptop'));
    expect(laptopChip.selected, isTrue);
  });

  testWidgets(
      'ResponsiveCenter giữ nội dung không kéo giãn quá maxWidth trên màn hình rộng',
      (WidgetTester tester) async {
    addTearDown(() {
      tester.view.resetPhysicalSize();
      tester.view.resetDevicePixelRatio();
    });
    tester.view.devicePixelRatio = 1.0;
    tester.view.physicalSize = const Size(1440, 900);

    await tester.pumpWidget(const MaterialApp(home: HomeScreen()));
    expect(
      tester.getSize(find.byType(IndexedStack)).width,
      lessThanOrEqualTo(AppSizes.maxContentWidth),
    );
    expect(tester.takeException(), isNull);

    await tester.pumpWidget(const MaterialApp(home: SettingsScreen()));
    expect(
      tester.getSize(find.byType(ListView)).width,
      lessThanOrEqualTo(AppSizes.maxCompactWidth),
    );
    expect(tester.takeException(), isNull);
  });

  testWidgets(
      'SnackBar Xem giỏ vẫn mở được CartScreen an toàn sau khi Back khỏi chi tiết sản phẩm',
      (WidgetTester tester) async {
    CartStore.instance.clear();
    addTearDown(CartStore.instance.clear);

    await tester.pumpWidget(
      MaterialApp(
        home: Builder(
          builder: (BuildContext context) => Scaffold(
            body: Center(
              child: ElevatedButton(
                onPressed: () => Navigator.of(context).push(
                  MaterialPageRoute<void>(
                    builder: (_) =>
                        ProductDetailScreen(product: MockProducts.all.first),
                  ),
                ),
                child: const Text('Mở chi tiết'),
              ),
            ),
          ),
        ),
      ),
    );

    await tester.tap(find.text('Mở chi tiết'));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Thêm vào giỏ'));
    await tester.pump();

    await tester.tap(find.byTooltip('Quay lại'));
    await tester.pumpAndSettle();
    expect(find.byType(ProductDetailScreen), findsNothing);

    await tester.tap(find.text('Xem giỏ'));
    await tester.pumpAndSettle();

    expect(find.byType(CartScreen), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets(
      'Laptop UltraBook Pro (sp-02) hiển thị đủ 3 ảnh thật trong bộ sưu tập chi tiết',
      (WidgetTester tester) async {
    await tester.pumpWidget(
      MaterialApp(home: ProductDetailScreen(product: MockProducts.all[1])),
    );

    expect(find.text('Thiết kế nhôm nguyên khối'), findsOneWidget);
    expect(
      find.image(const AssetImage('assets/products/sp02_overview.jpg')),
      findsOneWidget,
    );

    await tester.fling(find.byType(PageView), const Offset(-500, 0), 1000);
    await tester.pumpAndSettle();
    expect(find.text('Màn hình IPS 240Hz'), findsOneWidget);
    expect(
      find.image(const AssetImage('assets/products/sp02_screen.jpg')),
      findsOneWidget,
    );

    await tester.fling(find.byType(PageView), const Offset(-500, 0), 1000);
    await tester.pumpAndSettle();
    expect(find.text('Bàn phím hành trình sâu'), findsOneWidget);
    expect(
      find.image(const AssetImage('assets/products/sp02_keyboard.jpg')),
      findsOneWidget,
    );
  });

  testWidgets(
      'Tai nghe Studio ANC (sp-03) hiển thị đủ 3 ảnh thật trong bộ sưu tập chi tiết',
      (WidgetTester tester) async {
    await tester.pumpWidget(
      MaterialApp(home: ProductDetailScreen(product: MockProducts.all[2])),
    );

    expect(find.text('Tai nghe Studio ANC'), findsOneWidget);
    expect(
      find.image(const AssetImage('assets/products/sp03_overview.webp')),
      findsOneWidget,
    );

    await tester.fling(find.byType(PageView), const Offset(-500, 0), 1000);
    await tester.pumpAndSettle();
    expect(find.text('Đệm tai chống ồn ANC'), findsOneWidget);
    expect(
      find.image(const AssetImage('assets/products/sp03_eartips.webp')),
      findsOneWidget,
    );

    await tester.fling(find.byType(PageView), const Offset(-500, 0), 1000);
    await tester.pumpAndSettle();
    expect(find.text('Hộp sạc du lịch gọn nhẹ'), findsOneWidget);
    expect(
      find.image(const AssetImage('assets/products/sp03_case.webp')),
      findsOneWidget,
    );
  });

  testWidgets(
      'Đồng hồ thông minh Sport Watch S3 (sp-04) hiển thị đủ 2 ảnh thật trong bộ sưu tập chi tiết',
      (WidgetTester tester) async {
    await tester.pumpWidget(
      MaterialApp(home: ProductDetailScreen(product: MockProducts.all[3])),
    );

    expect(find.text('Mặt kính Sapphire'), findsOneWidget);
    expect(
      find.image(const AssetImage('assets/products/sp04_overview.webp')),
      findsOneWidget,
    );

    await tester.fling(find.byType(PageView), const Offset(-500, 0), 1000);
    await tester.pumpAndSettle();
    expect(find.text('Theo dõi sức khỏe 24/7'), findsOneWidget);
    expect(
      find.image(const AssetImage('assets/products/sp04_health.webp')),
      findsOneWidget,
    );
  });
}
