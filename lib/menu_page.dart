import 'package:flutter/material.dart';
import 'bai_tap_1/bai_tap_1_page.dart';
import 'bai_tap_2/bai_tap_2_page.dart';
import 'bai_tap_2_1/bai_tap_2_1_page.dart';
import 'core/widgets/color_palette_page.dart';
import 'features/auth/screens/forgot_password_screen.dart';
import 'features/auth/screens/login_screen.dart';
import 'features/auth/screens/register_screen.dart';
import 'features/cart/screens/cart_screen.dart';
import 'features/counter/screens/counter_screen.dart';
import 'features/product/data/mock_products.dart';
import 'features/product/screens/product_card_demo_screen.dart';
import 'features/product/screens/product_detail_screen.dart';
import 'features/product/screens/product_list_screen.dart';
import 'features/settings/screens/settings_screen.dart';
import 'features/splash/screens/splash_screen.dart';

class MenuPage extends StatelessWidget {
  const MenuPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Ứng Dụng Di Động - Flutter'),
        centerTitle: true,
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          // Thẻ thông tin sinh viên
          Card(
            elevation: 2,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
            child: const Padding(
              padding: EdgeInsets.all(16),
              child: Row(
                children: [
                  CircleAvatar(
                    radius: 28,
                    child: Icon(Icons.person, size: 32),
                  ),
                  SizedBox(width: 16),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Nguyễn Ngọc Vĩ',
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      SizedBox(height: 4),
                      Text(
                        'MSSV: 22T1020794 • Lớp: K46D',
                        style: TextStyle(color: Colors.grey),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 20),

          // KHU VỰC DỰ ÁN XUYÊN SUỐT: SHOPEASY
          const Row(
            children: [
              Icon(Icons.stars_rounded, color: Colors.amber, size: 22),
              SizedBox(width: 6),
              Text(
                'DỰ ÁN XUYÊN SUỐT HỌC PHẦN (60%)',
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.bold,
                  letterSpacing: 0.5,
                  color: Colors.indigo,
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),

          Card(
            elevation: 3,
            color: Colors.indigo.shade50,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(14),
              side: BorderSide(color: Colors.indigo.shade200, width: 1.5),
            ),
            child: ListTile(
              contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
              leading: const CircleAvatar(
                radius: 24,
                backgroundColor: Colors.indigo,
                child: Icon(Icons.shopping_bag_rounded, color: Colors.white, size: 26),
              ),
              title: const Text(
                'ShopEasy - E-Commerce App',
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 16,
                  color: Colors.indigo,
                ),
              ),
              subtitle: const Text(
                'Ứng dụng thương mại điện tử hoàn chỉnh theo lộ trình 10 chương',
                style: TextStyle(fontSize: 12),
              ),
              trailing: const Icon(Icons.arrow_forward_ios_rounded, size: 18, color: Colors.indigo),
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => const SplashScreen()),
                );
              },
            ),
          ),

          const SizedBox(height: 24),

          // KHU VỰC BÀI TẬP THỰC HÀNH TRÊN LỚP
          const Text(
            'Bài tập thực hành trên lớp (Labs):',
            style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 12),

          // GD 1: Màn hình Đăng nhập (Slide 5)
          _buildExerciseCard(
            context,
            icon: Icons.login_rounded,
            title: 'GD 1: Màn hình Đăng nhập (Login)',
            subtitle: 'Logo tròn, TextField Email/Mật khẩu ẩn hiện, Quên mật khẩu, Tiếp tục với Google (Slide 5)',
            color: Colors.indigo,
            destination: const LoginScreen(),
          ),

          const SizedBox(height: 12),

          // GD 2: Màn hình Đăng ký (Slide 6)
          _buildExerciseCard(
            context,
            icon: Icons.person_add_alt_1_rounded,
            title: 'GD 2: Màn hình Đăng ký (Register)',
            subtitle: 'Form + GlobalKey<FormState>, 4 TextFormField có Validator tiếng Việt, Checkbox điều khoản (Slide 6)',
            color: Colors.green,
            destination: const RegisterScreen(),
          ),

          const SizedBox(height: 12),

          // Màn hình Quên mật khẩu (Forgot Password)
          _buildExerciseCard(
            context,
            icon: Icons.lock_reset_rounded,
            title: 'Màn hình Quên mật khẩu (Forgot Password)',
            subtitle: 'Nhập Email khôi phục mật khẩu có kiểm tra định dạng & thông báo trạng thái',
            color: Colors.deepOrange,
            destination: const ForgotPasswordScreen(),
          ),

          const SizedBox(height: 12),

          // GD 4: Màn hình Cài đặt (Slide 8)
          _buildExerciseCard(
            context,
            icon: Icons.settings_rounded,
            title: 'GD 4: Màn hình Cài đặt (Settings)',
            subtitle: '2 nhóm TÀI KHOẢN (SwitchListTile) & ỨNG DỤNG (BottomSheet), Đăng xuất AlertDialog (Slide 8)',
            color: Colors.blueGrey,
            destination: const SettingsScreen(),
          ),

          const SizedBox(height: 12),

          // GD 5: Thẻ sản phẩm (Slide 9)
          _buildExerciseCard(
            context,
            icon: Icons.credit_card_rounded,
            title: 'GD 5: Thẻ sản phẩm (ProductCard)',
            subtitle: 'Card clipBehavior, badge giảm giá, tim yêu thích, 5 sao, giá gốc gạch ngang & nút giỏ (Slide 9)',
            color: Colors.deepPurple,
            destination: const ProductCardDemoScreen(),
          ),

          const SizedBox(height: 12),

          // GD 6: Danh sách sản phẩm (Slide 11)
          _buildExerciseCard(
            context,
            icon: Icons.storefront_rounded,
            title: 'GD 6: Màn hình Danh sách sản phẩm',
            subtitle: 'Tìm kiếm live, FilterChip danh mục, GridView 2+ cột tái dùng ProductCard, Badge & NavigationBar 3 mục (Slide 11)',
            color: Colors.blueAccent,
            destination: const ProductListScreen(),
          ),

          const SizedBox(height: 12),

          // GD 7: Chi tiết sản phẩm (Slide 12)
          _buildExerciseCard(
            context,
            icon: Icons.inventory_2_rounded,
            title: 'GD 7: Màn hình Chi tiết sản phẩm',
            subtitle: 'SliverAppBar co giãn, PageView nhiều ảnh + dot indicator, mô tả Xem thêm & bottom bar cố định (Slide 12)',
            color: Colors.amber.shade800,
            destination: ProductDetailScreen(product: MockProducts.all.first),
          ),

          const SizedBox(height: 12),

          // GD 8: Giỏ hàng (Slide 13)
          _buildExerciseCard(
            context,
            icon: Icons.shopping_cart_rounded,
            title: 'GD 8: Màn hình Giỏ hàng (Cart)',
            subtitle: 'Bộ chọn số lượng về 0 tự xóa, Dismissible hoàn tác SnackBar, freeship từ 500k & giỏ trống (Slide 13)',
            color: Colors.pink,
            destination: const CartScreen(),
          ),

          const SizedBox(height: 12),

          // Thực hành 20 (Chương 3)
          _buildExerciseCard(
            context,
            icon: Icons.palette_rounded,
            title: 'TH 20: Bảng màu riêng cho ShopEasy',
            subtitle: 'Khai báo AppColors & hiển thị Wrap ô màu 80x80 (Slide 60)',
            color: Colors.teal,
            destination: const ColorPalettePage(),
          ),

          const SizedBox(height: 12),

          // BTVN Chương 3 - Bài 2: Counter App nâng cấp (Slide 70)
          _buildExerciseCard(
            context,
            icon: Icons.exposure_plus_1_rounded,
            title: 'BTVN Chương 3 (Bài 2): Counter App Nâng Cao',
            subtitle: 'Tách core/ & features/, nút Giảm không âm, Reset & Animate màu chữ (Slide 70)',
            color: Colors.orange,
            destination: const CounterScreen(),
          ),

          const SizedBox(height: 12),

          // Bài tập 1
          _buildExerciseCard(
            context,
            icon: Icons.dashboard_customize_rounded,
            title: 'Bài tập 1: Bố cục Layout (Oeschinen Lake)',
            subtitle: 'Thực hành Row, Column, Container & Image',
            color: Colors.blue,
            destination: const BaiTap1Page(),
          ),

          const SizedBox(height: 12),

          // Bài tập 2
          _buildExerciseCard(
            context,
            icon: Icons.view_carousel_rounded,
            title: 'Bài tập 2: Complicated Image Slider Demo',
            subtitle: 'Trượt album ảnh wallpaper với carousel slider',
            color: Colors.purple,
            destination: const BaiTap2Page(),
          ),

          const SizedBox(height: 12),

          // Bài tập 2.1
          _buildExerciseCard(
            context,
            icon: Icons.linear_scale_rounded,
            title: 'Bài tập 2.1: Custom Indicator Demo',
            subtitle: 'Điều khiển di chuyển chấm đỏ với nút Lùi/Tới',
            color: Colors.redAccent,
            destination: const BaiTap21Page(),
          ),
        ],
      ),
    );
  }

  Widget _buildExerciseCard(
    BuildContext context, {
    required IconData icon,
    required String title,
    required String subtitle,
    required Color color,
    required Widget destination,
  }) {
    return Card(
      elevation: 1,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
      ),
      child: ListTile(
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        leading: CircleAvatar(
          backgroundColor: color.withValues(alpha: 0.15),
          child: Icon(icon, color: color),
        ),
        title: Text(
          title,
          style: const TextStyle(fontWeight: FontWeight.bold),
        ),
        subtitle: Text(subtitle),
        trailing: const Icon(Icons.arrow_forward_ios_rounded, size: 16),
        onTap: () {
          Navigator.push(
            context,
            MaterialPageRoute(builder: (_) => destination),
          );
        },
      ),
    );
  }
}
