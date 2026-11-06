import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shopeasy_22t1020794/main.dart';
import 'package:shopeasy_22t1020794/features/auth/screens/forgot_password_screen.dart';
import 'package:shopeasy_22t1020794/features/auth/screens/login_screen.dart';
import 'package:shopeasy_22t1020794/features/auth/screens/register_screen.dart';
import 'package:shopeasy_22t1020794/features/counter/screens/counter_screen.dart';
import 'package:shopeasy_22t1020794/features/settings/screens/settings_screen.dart';
import 'package:shopeasy_22t1020794/features/splash/screens/splash_screen.dart';
import 'package:shopeasy_22t1020794/features/home/screens/home_screen.dart';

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
}
