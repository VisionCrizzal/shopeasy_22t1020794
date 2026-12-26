# Mobile Flutter Workspace — ShopEasy (Giữa kỳ) & Đồ án Cuối kỳ

> **MSSV**: 22T1020794 — Nguyễn Ngọc Vĩ (Lớp K46D)
> **Học phần**: Lập trình ứng dụng cho các thiết bị di động
> **Giảng viên**: Nguyễn Dũng - Khoa CNTT, Trường ĐHKH, Đại học Huế
> **Trạng thái hiện tại**:
> - **ShopEasy (`Shopeasy/`)**: Đã hoàn tất kiểm tra giữa kỳ (**7.5đ**, 2026-12-18) và đóng gói gọn vào thư mục project Flutter độc lập `Shopeasy/` (`flutter analyze` 0 lỗi, `flutter test` **18/18 PASS**).
> - **Đồ án cuối kỳ — SoundRUBY (`soundruby_22t1020794/`, Thi vấn đáp 07/01/2027)**: Đã hoàn thiện **App Nghe Nhạc Offline Hi-Res FLAC** (trọng tâm Android Pixel 7a, kèm chế độ tablet/web rộng trên Mac) cảm hứng BitSpring (`Albums`/`Artists`/`Tracks`/`Playlists`, Search debounce, Sort, Shuffle, `Hi-res only`, Queue kéo thả + `Play Next`, `Add files`, Lyrics đồng bộ `.lrc`, Ambient Glow, `Audio Info`, Light Mode mặc định, bộ chuyển động mượt `motion_widgets.dart`, Media Notification Android 14+ qua `just_audio_background`, xin quyền bộ nhớ + lưu đường dẫn file Android & `shared_preferences`); đã xác minh `flutter analyze` 0 lỗi, `flutter test` **19/19 PASS**, `flutter build web --release` PASS, và đã cài đủ Android NDK `28.2.13676358` + Flutter Android artifacts.
> **Chạy trên**: Ungoogled Chromium (web dev) & Google Pixel (Android arm64-v8a)
> **Cập nhật lần cuối**: 2026-12-27

---

## 📋 Mục lục

- [Tổng quan dự án](#-tổng-quan-dự-án)
- [Lộ trình xây dựng](#-lộ-trình-xây-dựng)
- [Tiến độ hiện tại](#-tiến-độ-hiện-tại)
- [Cấu trúc dự án](#-cấu-trúc-dự-án)
- [Quy tắc cho AI Assistant](#-quy-tắc-cho-ai-assistant)
- [Lỗi đã gặp và cách xử lý](#-lỗi-đã-gặp-và-cách-xử-lý)
- [Code giữ nguyên - KHÔNG ĐƯỢC THAY ĐỔI](#-code-giữ-nguyên---không-được-thay-đổi)
- [Yêu cầu đã thực hiện](#-yêu-cầu-đã-thực-hiện)
- [Cách tiếp cận debugging](#-cách-tiếp-cận-debugging)
- [Hướng dẫn mở rộng](#-hướng-dẫn-mở-rộng)
- [Ghi chú kỹ thuật](#-ghi-chú-kỹ-thuật)

---

## 🎯 Tổng quan dự án

**ShopEasy** là ứng dụng thương mại điện tử được xây dựng xuyên suốt **10 chương thực hành** (Chương 3 → Chương 12), thay vì các ví dụ rời rạc. Đây là **một ứng dụng duy nhất** được phát triển tích lũy qua từng chương.

### Tính năng sản phẩm cuối

| # | Tính năng | Trạng thái |
|---|-----------|------------|
| 1 | Trang chủ, danh mục, tìm kiếm sản phẩm | ⏳ Đã dựng xong UI (GD 5 ProductCard, GD 6 Danh sách + tìm kiếm & FilterChip); chờ nối API |
| 2 | Chi tiết sản phẩm và đánh giá | ⏳ Đã dựng xong UI (GD 7 SliverAppBar, PageView & mô tả mở rộng); chờ nối API |
| 3 | Giỏ hàng, danh sách yêu thích | ⏳ Đã dựng xong UI + state cục bộ (`CartStore` GD 8, `FavoriteStore`); chờ lưu SQLite / API |
| 4 | Đăng nhập bằng email và Google | ⏳ Đã dựng xong UI (GD 1, GD 2, Quên MK + TK Admin ảo); chờ nối API / Firebase |
| 5 | Lịch sử đơn hàng, thông báo đẩy | ⬜ Chưa bắt đầu |
| 6 | Quét mã QR sản phẩm | ⬜ Chưa bắt đầu |

### Đánh giá kết quả học tập

| Thành phần | Trọng số | Hình thức |
|------------|----------|-----------|
| Chuyên cần và thái độ | 10% | Điểm danh, thảo luận trên lớp |
| Bài tập thực hành theo chương | 10% | Nộp bài qua GitHub sau mỗi chương |
| Kiểm tra giữa kỳ | 20% | Thực hành trên máy, Chương 1 đến 7 |
| **Đồ án cuối kỳ** | **60%** | **Ứng dụng Flutter hoàn chỉnh, bảo vệ trước hội đồng** |

> **⚠️ Mẹo quan trọng**: Đồ án nên là phiên bản mở rộng của ShopEasy hoặc ứng dụng tự đề xuất, được giảng viên duyệt trước tuần thứ 8.

---

## 🗺️ Lộ trình xây dựng

### Bản đồ nội dung

| Phần | Chương | Nội dung cốt lõi |
|------|--------|-------------------|
| **I. Nền tảng** | 1, 2 | Tổng quan thị trường và công nghệ di động; ngôn ngữ Dart |
| **II. Cơ bản Flutter** | 3, 4, 5 | Môi trường phát triển; hệ thống Widget; mô hình Layout |
| **III. Trạng thái và điều hướng** | 6, 7 | setState, Provider, Riverpod, BLoC; Navigator và GoRouter |
| **IV. Dữ liệu và mạng** | 8, 9 | REST API, Dio, Repository; SharedPreferences, SQLite, Hive |
| **V. Nâng cao** | 10, 11 | Firebase Auth, Firestore, FCM; camera, GPS, animation |
| **VI. Kiểm thử và phát hành** | 12 | Unit, Widget, Integration test; CI/CD; phát hành lên store |

### Chi tiết từng chương

| Chương | Tính năng được thêm vào | Dependencies dự kiến |
|--------|------------------------|----------------------|
| 3 | Tạo project, cấu trúc thư mục, splash screen, ThemeData | `flutter` (core) |
| 4 | ProductCard, màn hình Home, màn hình chi tiết sản phẩm | — |
| 5 | Bố cục responsive, grid nhiều cột, thanh tìm kiếm | — |
| 6 | Giỏ hàng và danh sách yêu thích với quản lý trạng thái | `provider` hoặc `riverpod` |
| 7 | AppShell với NavigationBar, GoRouter, deep linking | `go_router` |
| 8 | Tài sản phẩm từ REST API, infinite scroll, xử lý lỗi mạng | `dio`, `json_annotation` |
| 9 | Lưu giỏ hàng cục bộ, lịch sử xem gần đây với SQLite | `sqflite`, `shared_preferences` |
| 10 | Đăng nhập Firebase, đồng bộ dữ liệu Firestore thời gian thực | `firebase_auth`, `cloud_firestore` |
| 11 | Quét QR, ảnh Hero, skeleton loading, animation đơn hàng | `mobile_scanner`, `shimmer` |
| 12 | Bộ kiểm thử đầy đủ, pipeline CI/CD, đóng gói phát hành | `integration_test`, `flutter_test` |

---

## 📊 Tiến độ hiện tại

### Chương 3 - Khởi tạo dự án ✅ Hoàn thành

- [x] Tạo Flutter project (`shopeasy_22t1020794`)
- [x] Cấu trúc thư mục theo chuẩn Feature-First (`core/`, `features/` - Slide 57, 58)
- [x] Khai báo màu sắc dùng chung (`AppColors` - Slide 59)
- [x] Thực hành TH 20: Bảng màu riêng cho ShopEasy `_OMau` với `Wrap` (Slide 60)
- [x] Khai báo kích thước chuẩn `AppSizes` (Slide 61)
- [x] `ThemeData` tùy chỉnh (`AppTheme.lightTheme` - Slide 62)
- [x] Màn hình Splash Screen có animation Fade + Slide & auto navigate (Slide 63-65, 70)
- [x] BTVN Chương 3 - Bài 2: Tái cấu trúc Counter App (`CounterScreen`, nút Giảm không âm `>= 0`, Reset, `AnimatedDefaultTextStyle` đổi màu chữ - Slide 70)
- [x] Xóa template code mặc định

### Chương 4 & 5 - Hệ thống Widget, Layout & Thực hành dựng giao diện ⏳ Đang thực hiện

- [x] **GD 1 · Màn hình Đăng nhập** (`LoginScreen` - Slide 5): Logo tròn màu chủ đạo, 2 `TextField` Email/Mật khẩu (có nút ẩn/hiện), liên kết `"Quên mật khẩu?"`, nút `"Đăng nhập"` bo góc 8, `Divider` `"hoặc"`, nút `"Tiếp tục với Google"`, nút chuyển sang `"Đăng ký tài khoản mới"`, bọc trong `SingleChildScrollView`.
- [x] **Tài khoản Admin ảo (`MockAuthStore`)**: Hỗ trợ đăng nhập nhanh bằng `admin@shopeasy.vn` / `12345678` (hoặc gõ tắt `admin` / `admin`) + thẻ chạm điền nhanh trên `LoginScreen` và lưu tài khoản mới tạo từ `RegisterScreen`.
- [x] **GD 2 · Màn hình Đăng ký** (`RegisterScreen` - Slide 6): `AppBar` `"Tạo tài khoản"` có nút quay lại, `Form` với `GlobalKey<FormState>`, 4 `TextFormField` (Họ tên, Email, Mật khẩu >= 8 ký tự, Nhập lại mật khẩu trùng khớp) hiện lỗi tiếng Việt, `Checkbox` đồng ý điều khoản (chưa tích thì vô hiệu hóa nút Đăng ký), liên kết cuối màn hình dẫn về trang đăng nhập.
- [x] **Màn hình Quên mật khẩu** (`ForgotPasswordScreen`): Liên kết trực tiếp từ nút `"Quên mật khẩu?"` trên GD 1, kiểm tra định dạng Email và hiển thị thông báo gửi liên kết khôi phục.
- [x] **GD 4 · Màn hình Cài đặt** (`SettingsScreen` - Slide 8): 2 nhóm cài đặt có tiêu đề chữ in hoa nhỏ màu xám (`TÀI KHOẢN` với 3 `SwitchListTile` lưu trong `State`; `ỨNG DỤNG` với 3 `ListTile` mở `showModalBottomSheet`), `Divider` ngăn cách không kẻ ở mục cuối mỗi nhóm, nút `"Đăng xuất"` viền đỏ mở `AlertDialog` trả về đúng kết quả `false` khi chọn Hủy.
- [x] **GD 5 · Thẻ sản phẩm (`ProductCard` - Slide 9)**: Ảnh bo góc (`Card` `clipBehavior`), badge giảm giá góc trên trái, nút yêu thích tròn góc trên phải, tên tối đa 2 dòng cân đều bố cục, hàng 5 sao + điểm + lượt đánh giá, giá cam đậm + giá gốc gạch ngang, `FilledButton` `"Thêm vào giỏ"`.
- [x] **GD 6 · Màn hình Danh sách sản phẩm (`ProductListScreen` - Slide 11)**: `AppBar` có tìm kiếm + giỏ hàng `Badge`, ô tìm kiếm bo tròn lọc trực tiếp, `FilterChip` danh mục cuộn ngang lọc đồng thời với từ khóa, `GridView.builder` responsive tái dùng `ProductCard`, và `NavigationBar` 3 mục (`Sản phẩm`, `Yêu thích`, `Tài khoản`).
- [x] **GD 7 · Màn hình Chi tiết sản phẩm (`ProductDetailScreen` - Slide 12)**: `CustomScrollView` + `SliverAppBar` thu gọn mượt, `PageView` vuốt ngang nhiều ảnh + chấm indicator, nút Back & Yêu thích nền trắng mờ nổi trên ảnh, mô tả `"Xem thêm"`/`"Thu gọn"`, thanh hành động cố định dưới đáy (`SafeArea`).
- [x] **GD 8 · Màn hình Giỏ hàng (`CartScreen` - Slide 13)**: `ListView.builder` + `Dismissible` vuốt xóa kèm `SnackBar` `"Hoàn tác"`, bộ chọn `- 1 +` về `0` tự xóa, bảng tính tiền tự cập nhật miễn phí vận chuyển đơn từ `500.000 ₫`, trạng thái giỏ trống `EmptyStateWidget` có nút `"Tiếp tục mua sắm"`.
- [ ] **GD 3 · Thẻ cá nhân**: Giảng viên chưa yêu cầu làm.
- [ ] **Kết nối dữ liệu API & Firebase**: Giảng viên thông báo chỉ gắn dữ liệu với API / Firebase sau khi dựng xong toàn bộ phần giao diện.

### Chương 6 → 12: ⬜ Chưa bắt đầu

---

## 📁 Cấu trúc dự án

### Cấu trúc hiện tại (Workspace đa project: `Shopeasy/` lưu trữ giữa kỳ + Dự án cuối kỳ độc lập)

Từ phiên **2026-12-25**, toàn bộ mã nguồn và cấu hình Flutter của **ShopEasy + Bài tập Labs** đã được gom gọn vào thư mục con độc lập `Shopeasy/` ở gốc repository để sẵn sàng tạo project Flutter riêng cho **Đồ án cuối kỳ (App Nghe Nhạc Offline)** nằm song song bên cạnh:

```
shopeasy_22t1020794/                  ← Repository gốc (Workspace)
├── .gitignore                        ← Bỏ qua build/, .dart_tool/ cho mọi sub-project
├── .vscode/
│   ├── launch.json                   ← Chạy thẳng SoundRUBY trên Ungoogled Chromium (--web-port=5050)
│   └── settings.json                 ← dart.env: CHROME_EXECUTABLE
├── CLAUDE.md                         ← Tài liệu quy chuẩn & lịch sử workspace
│
├── Shopeasy/                         ← [ĐÃ LƯU TRỮ - GIỮA KỲ 7.5đ] Project Flutter độc lập
│   ├── pubspec.yaml                  ← carousel_slider ^5.1.2, assets/wallpaper/, assets/products/
│   ├── analysis_options.yaml         ← flutter_lints
│   ├── android/, ios/, web/, macos/, linux/, windows/
│   ├── assets/
│   │   ├── products/                 ← 11 ảnh sản phẩm thật (sp01–sp04)
│   │   └── wallpaper/                ← Ảnh wallpaper cho Bài tập 2 & HomePromoCarousel
│   ├── lib/
│   │   ├── main.dart                 ← Khởi chạy app, hỗ trợ kéo chuột web
│   │   ├── menu_page.dart            ← Hub Menu trung tâm (thông tin SV + điều hướng)
│   │   ├── core/                     ← constants/, theme/, utils/, widgets/ (ResponsiveCenter, EmptyState...)
│   │   ├── features/                 ← splash/, counter/, home/, auth/, settings/, product/, cart/
│   │   ├── bai_tap_1/                ← [BÀI TẬP 1] Oeschinen Lake
│   │   ├── bai_tap_2/                ← [BÀI TẬP 2] Complicated Image Slider Demo
│   │   └── bai_tap_2_1/              ← [BÀI TẬP 2.1] Custom Indicator Demo
│   └── test/
│       └── widget_test.dart          ← 18 widget tests PASS 100%
│
└── soundruby_22t1020794/             ← [ĐỒ ÁN CUỐI KỲ - SoundRUBY] App Nghe Nhạc Offline Hi-Res độc lập
    ├── pubspec.yaml                  ← just_audio, just_audio_background, permission_handler, file_picker, audio_metadata_reader, shared_preferences, web
    ├── assets/
    │   ├── audio/                    ← ruby_midnight_demo.flac (24-bit/48 kHz) & ruby_midnight_demo.lrc
    │   └── covers/                   ← ruby_midnight_cover.png
    ├── lib/                          ← core/, models/, data/, services/, controllers/, screens/, widgets/
    ├── test/widget_test.dart         ← 19 unit + widget tests PASS 100%
    └── DEFENSE_CHEATSHEET.md         ← Bản đồ tra nhanh Chức năng -> File -> Hàm cho buổi vấn đáp 07/01/2027
```

### Cấu trúc chi tiết module ShopEasy (`lib/shopeasy/` - Khi hoàn thiện 10 chương)

```
lib/shopeasy/
├── shopeasy_app.dart             ← Config riêng cho ShopEasy (ThemeData, routes)
├── config/
│   ├── theme.dart                ← ColorScheme, typography
│   └── constants.dart            ← URL API, key
├── models/
│   ├── product.dart
│   ├── cart_item.dart
│   └── user.dart
├── screens/
│   ├── splash/
│   ├── home/
│   ├── product_detail/
│   ├── cart/
│   └── auth/
├── widgets/
│   ├── product_card.dart
│   └── search_bar.dart
└── services/
    ├── api_service.dart
    └── auth_service.dart
```

---

## 🤖 Quy tắc cho AI Assistant

### Quy tắc BẮT BUỘC

1. **LUÔN đọc file CLAUDE.md này** trước khi bắt đầu bất kỳ công việc nào trên dự án.
2. **KHÔNG bao giờ viết lại code đã ổn định** (xem mục "Code giữ nguyên").
3. **KHÔNG thêm dependencies** mà chương hiện tại chưa yêu cầu.
4. **Kiểm tra lỗi trước khi commit** bằng `flutter analyze`.
5. **Chạy app trên Chrome/Edge** (`flutter run -d chrome`) — KHÔNG dùng Android emulator để tiết kiệm tài nguyên máy.
6. **Cập nhật file CLAUDE.md** sau mỗi phiên làm việc với:
   - Các thay đổi đã thực hiện
   - Lỗi mới gặp phải
   - Tiến độ cập nhật
6. **Tuân thủ lộ trình chương**: Không nhảy chương. Mỗi chương xây dựng trên nền tảng của chương trước.
7. **Sử dụng Dart SDK ^3.13.2** - Không sử dụng API deprecated hoặc quá mới.

### Quy tắc code style

- Sử dụng `const` constructors khi có thể
- Sử dụng `.withValues(alpha: ...)` thay vì `.withOpacity(...)` để tránh cảnh báo deprecated
- Đặt tên file theo convention: `snake_case.dart`
- Đặt tên class theo convention: `PascalCase`
- Widget nên tách thành file riêng khi > 50 dòng
- Comment bằng tiếng Việt cho logic phức tạp
- Sử dụng `flutter_lints` rules
- Không in toàn bộ khối code dài ra cửa sổ chat (chỉ tóm tắt thay đổi và gắn link file)

### Bộ Skills & Plugins hỗ trợ phát triển (Đã kích hoạt)

AI Assistant ưu tiên vận dụng các bộ quy chuẩn kỹ năng (Skills) đã được cài đặt trên máy (`~/.gemini/config/skills/` liên kết từ `~/.agents/skills/`):

| Skill / Plugin | Nguồn | Mục đích áp dụng trong dự án ShopEasy |
|----------------|-------|---------------------------------------|
| **`flutter-expert`** | `agentic-awesome-skills` (v20.0.0) | Kiến trúc Flutter 3.x+, Dart 3, tối ưu hóa hiệu năng render, quản lý state (Provider/Riverpod) và đa nền tảng. |
| **`mobile-design`** | `agentic-awesome-skills` (v20.0.0) | Thiết kế chuẩn **Mobile-First & Touch-First**: vùng chạm ngón tay (min 48px), hệ thống màu sắc, typography và điều hướng di động (tránh bê nguyên tư duy web/desktop lên mobile). |
| **`ui-states`** | `agentic-awesome-skills` (v20.0.0) | Thiết kế đầy đủ các trạng thái giao diện thực tế: *Loading (Skeleton/Shimmer)*, *Empty (Giỏ hàng trống)*, *No Results (Không tìm thấy SP)*, *Error/Offline (Mất kết nối)*. |
| **`git-pushing`** | `agentic-awesome-skills` (v20.0.0) | Tự động hóa quy trình Git (`stage` → `commit` theo chuẩn Conventional Commits → `push`) kèm script `smart_commit.sh`. |
| **`animation-vocabulary`** | `agentic-awesome-skills` (v20.5.0) | Từ điển tra cứu ngược các thuật ngữ kỹ thuật chuyển động UI (Stagger, Hero transition, Spring physics, Orchestration). |
| **`find-animation-opportunities`** | `agentic-awesome-skills` (v20.5.0) | Đánh giá & đề xuất 5-7 vị trí đắt giá nhất nên thêm animation trong app theo triết lý "You Don't Need Animations", loại bỏ motion rác. |
| **Plugin `flutter`** | Official Google Plugin (20 skills) | Hỗ trợ phân tích tĩnh, sửa lỗi layout overflow, responsive layout, JSON serialization, `go_router`, unit/widget test. |
| **Plugin `firebase`** | Official Google Plugin (10 skills) | Hỗ trợ tích hợp Firebase Auth, Cloud Firestore, và viết Security Rules ở Chương 10. |

### Quy tắc Hot Reload/Restart

- **Hot Reload**: Khi thay đổi UI widgets, `build` methods
- **Hot Restart**: Khi thay đổi `initState`, `main()`, global/static state
- **KHÔNG trigger**: Khi chỉ thay đổi comments, test files, files ngoài `lib/`

---

## 🐛 Lỗi đã gặp và cách xử lý

### Lỗi #001 - Template code lỗi cú pháp

- **Mô tả**: File `main.dart` mặc định chứa cú pháp không hợp lệ
- **Vị trí**: `lib/main.dart` dòng 31, 105
- **Chi tiết**:
  - Dòng 31: `ColorScheme: .fromSeed(seedColor: Colors.deepPurple)` → thiếu `ColorScheme` trước `.fromSeed`
  - Dòng 105: `mainAxisAlignment: .center` → thiếu `MainAxisAlignment` trước `.center`
- **Cách sửa**: Thêm tên class đầy đủ:
  ```dart
  // Dòng 31 - SỬA:
  colorScheme: ColorScheme.fromSeed(seedColor: Colors.deepPurple),
  
  // Dòng 105 - SỬA:
  mainAxisAlignment: MainAxisAlignment.center,
  ```
- **Trạng thái**: ✅ Đã xử lý triệt để trong `main.dart` mới.
- **Nguyên nhân gốc**: Code template mặc định viết theo cú pháp Dart ngắn chưa tương thích.

### Lỗi #002 - Flutter không nhận diện Ungoogled Chromium từ macOS GUI/IDE

- **Mô tả**: Khi người dùng chạy lệnh trong Terminal thì nhận diện được Chromium, nhưng trong danh sách thiết bị của VS Code / Antigravity IDE (Device Picker) thì không thấy `Chrome (web)` mà chỉ thấy `macOS (desktop)`.
- **Nguyên nhân gốc**: 
  1. Các ứng dụng macOS mở từ Dock/Finder không tự nạp biến môi trường từ `~/.zshrc`.
  2. Flutter SDK trên macOS mặc định tìm binary Google Chrome tại đường dẫn cứng: `/Applications/Google Chrome.app/Contents/MacOS/Google Chrome`.
- **Cách sửa**:
  1. Tạo symlink trỏ từ `/Applications/Google Chrome.app` sang `/Applications/Chromium.app`.
  2. Tạo symlink trong `Contents/MacOS/Google Chrome` trỏ sang `Chromium`.
  3. Thêm cấu hình `"dart.env": { "CHROME_EXECUTABLE": "/Applications/Chromium.app/Contents/MacOS/Chromium" }` trong `.vscode/settings.json` và `.vscode/launch.json`.
- **Trạng thái**: ✅ Đã sửa hoàn toàn, `flutter devices` và IDE tự động nhận diện `Chromium`.

### Lỗi #003 - Top-level executable code trong Dart

- **Mô tả**: Khi gõ bài tập hoặc code theo bài giảng, đặt các lệnh thực thi (`print`, vòng lặp `for`, điều kiện `if`) trực tiếp ở phạm vi ngoài cùng của file dẫn đến lỗi biên dịch đỏ gạch dưới.
- **Nguyên nhân gốc**: Trong ngôn ngữ Dart, ở top-level chỉ được phép khai báo (class, hàm, biến). Mọi câu lệnh thực thi phải nằm bên trong một hàm (như `main()` hoặc method trong class).
- **Cách sửa**: Bọc toàn bộ các lệnh thực thi vào trong `void main() { ... }` hoặc phương thức tương ứng.
- **Trạng thái**: ✅ Đã sửa và ghi nhớ.

---

## 🔒 Code giữ nguyên - KHÔNG ĐƯỢC THAY ĐỔI

> **⚠️ CẢNH BÁO**: Các file và cấu hình dưới đây đã được thiết lập đúng.
> AI KHÔNG ĐƯỢC viết lại, xóa, hoặc thay đổi trừ khi user YÊU CẦU TRỰC TIẾP.

### Cấu hình dự án

| File | Lý do giữ nguyên | Ghi chú |
|------|-------------------|---------|
| `pubspec.yaml` (metadata) | Tên project, SDK version đã chuẩn | Chỉ thêm dependencies khi chương yêu cầu |
| `analysis_options.yaml` | Đã cấu hình đúng với exclude paths | Có thể thêm rules, KHÔNG xóa rules |
| `.gitignore` | Cấu hình chuẩn Flutter | Không thay đổi |
| `android/`, `ios/` configs | Platform configs | Chỉ thay đổi khi thêm plugin native |

### Code đã ổn định (đã chuyển vào `Shopeasy/`)

```
Thư mục gốc của ShopEasy hiện là Shopeasy/:

Chương 3 (khi hoàn thành):
  - [x] Shopeasy/lib/core/constants/app_colors.dart (Slide Trang 59)
  - [x] Shopeasy/lib/core/constants/app_strings.dart
  - [x] Shopeasy/lib/core/constants/app_sizes.dart (Slide Trang 61)
  - [x] Shopeasy/lib/core/theme/app_theme.dart (Slide Trang 62)
  - [x] Shopeasy/lib/core/widgets/color_palette_page.dart (Slide Trang 60 - TH 20)
  - [x] Shopeasy/lib/core/widgets/responsive_center.dart
  - [x] Shopeasy/lib/features/splash/screens/splash_screen.dart (Slide Trang 63-65, 70)
  - [x] Shopeasy/lib/features/counter/screens/counter_screen.dart (Slide Trang 70 - BTVN Bài 2)

Chương 4 & 5 (Thực hành dựng giao diện & Widget + Hoàn thiện giữa kỳ):
  - [x] Shopeasy/lib/features/home/widgets/home_promo_carousel.dart
  - [x] Shopeasy/lib/features/auth/models/mock_auth_store.dart (TK Admin ảo: admin@shopeasy.vn / 12345678)
  - [x] Shopeasy/lib/features/auth/screens/login_screen.dart (Slide 5 - GD 1: Màn hình Đăng nhập)
  - [x] Shopeasy/lib/features/auth/screens/register_screen.dart (Slide 6 - GD 2: Màn hình Đăng ký)
  - [x] Shopeasy/lib/features/auth/screens/forgot_password_screen.dart (Màn hình Quên mật khẩu)
  - [x] Shopeasy/lib/features/settings/screens/settings_screen.dart (Slide 8 - GD 4: Màn hình Cài đặt)
  - [x] Shopeasy/lib/core/utils/currency_formatter.dart & cart_feedback.dart
  - [x] Shopeasy/lib/core/widgets/empty_state_widget.dart & cart_badge_button.dart
  - [x] Shopeasy/lib/features/product/models/product.dart & favorite_store.dart & data/mock_products.dart (ảnh thật sp01–sp04)
  - [x] Shopeasy/lib/features/product/widgets/product_card.dart (Slide 9 - GD 5), product_visual.dart, responsive_product_grid.dart & product_catalog_view.dart
  - [x] Shopeasy/lib/features/product/screens/product_list_screen.dart (Slide 11 - GD 6) & product_detail_screen.dart (Slide 12 - GD 7) & product_card_demo_screen.dart
  - [x] Shopeasy/lib/features/cart/models/cart_item.dart & cart_store.dart
  - [x] Shopeasy/lib/features/cart/widgets/cart_item_tile.dart & cart_summary_bar.dart & screens/cart_screen.dart (Slide 13 - GD 8)
```

---

## 📝 Yêu cầu đã thực hiện

### Phiên làm việc #1 - 2026-09-11

| # | Yêu cầu | Kết quả | Ghi chú |
|---|---------|---------|---------|
| 1 | Tạo file CLAUDE.md cho dự án | ✅ Hoàn thành | File này |

<!--
### Phiên làm việc #N - [NGÀY]
| # | Yêu cầu | Kết quả | Ghi chú |
|---|---------|---------|---------|
| 1 | ... | ... | ... |
-->

---

## 🔍 Cách tiếp cận debugging

### Quy trình debugging chuẩn

```mermaid
flowchart TD
    A[Phát hiện lỗi] --> B{Loại lỗi?}
    B -->|Compile Error| C[Đọc error message]
    B -->|Runtime Error| D[Kiểm tra stack trace]
    B -->|UI/Layout| E[Widget Inspector]
    B -->|Logic| F[Print / Debug breakpoint]
    
    C --> G[Xác định file & dòng lỗi]
    D --> G
    E --> G
    F --> G
    
    G --> H[Kiểm tra CLAUDE.md - Lỗi đã biết?]
    H -->|Có| I[Áp dụng fix đã biết]
    H -->|Không| J[Phân tích & sửa lỗi]
    
    I --> K[Verify fix]
    J --> K
    
    K --> L[Cập nhật CLAUDE.md]
    L --> M[Hot Reload / Restart]
```

### Công cụ debugging

| Công cụ | Khi nào dùng | Command/Action |
|---------|-------------|----------------|
| `flutter analyze` | Kiểm tra static errors | `flutter analyze` |
| `flutter test` | Chạy unit/widget tests | `flutter test` |
| Dart MCP `get_runtime_errors` | Lấy runtime errors | MCP tool |
| Dart MCP `hot_reload` | Reload sau khi sửa UI | MCP tool |
| Dart MCP `hot_restart` | Restart sau khi sửa logic | MCP tool |
| Widget Inspector | Debug layout issues | MCP `widget_inspector` |
| `dart fix --apply` | Auto-fix lint issues | Terminal |

### Chiến lược thêm tính năng mới

1. **Đọc CLAUDE.md** → Xác nhận chương hiện tại, dependencies cho phép
2. **Tạo/cập nhật model** nếu cần dữ liệu mới
3. **Tạo service/repository** nếu cần logic mới
4. **Tạo/cập nhật widget** cho UI
5. **Tạo/cập nhật screen** để kết hợp widgets
6. **Cập nhật routes** nếu thêm screen mới
7. **Chạy `flutter analyze`** → Sửa lỗi
8. **Test** → Đảm bảo không break tính năng cũ
9. **Cập nhật CLAUDE.md** → Ghi nhận thay đổi

---

## 🚀 Hướng dẫn mở rộng

### Thêm section mới vào CLAUDE.md

Khi cần thêm thông tin mới, sử dụng template:

```markdown
## [Emoji] [Tên Section]

### [Sub-section nếu cần]

Nội dung...
```

### Checklist khi kết thúc mỗi phiên làm việc

- [ ] Cập nhật "Tiến độ hiện tại" 
- [ ] Thêm lỗi mới vào "Lỗi đã gặp"
- [ ] Cập nhật "Code giữ nguyên" nếu có file mới ổn định
- [ ] Thêm yêu cầu vào "Yêu cầu đã thực hiện"
- [ ] Cập nhật "Trạng thái hiện tại" ở đầu file
- [ ] Cập nhật "Cập nhật lần cuối" ở đầu file

### Quy ước đánh dấu trạng thái

| Icon | Ý nghĩa |
|------|---------|
| ⬜ | Chưa bắt đầu |
| ⏳ | Đang thực hiện |
| ✅ | Hoàn thành |
| ⚠️ | Có vấn đề / Cần xem lại |
| ❌ | Thất bại / Bị loại bỏ |
| 🔒 | Đã khóa - không thay đổi |

---

## 📎 Ghi chú kỹ thuật

### Môi trường phát triển

| Thông tin | Giá trị |
|-----------|---------|
| Flutter SDK | 3.47.2 (channel stable) |
| Dart SDK | ^3.13.2 (DevTools 2.60.0) |
| OS phát triển | macOS |
| IDE | VS Code (với Antigravity add-on) |
| **Thiết bị chạy (Dev)** | **Ungoogled Chromium / Chrome (web)** — tối ưu tài nguyên phát triển |
| **Thiết bị chạy (Demo/Thi)** | **Google Pixel (Android 64-bit arm64-v8a)** — kiểm tra giữa kỳ & đồ án cuối kỳ |
| Android Toolchain | Android SDK 36.0.0, Build-Tools 36.0.0, NDK 28.2.13676358, OpenJDK 25, Gradle 9.3.1 |
| State Management (dự kiến) | Provider / Riverpod (Chương 6) |
| Routing (dự kiến) | GoRouter (Chương 7) |
| HTTP Client (dự kiến) | Dio (Chương 8) |
| Local DB (dự kiến) | SQLite (Chương 9) |
| Backend (dự kiến) | Firebase (Chương 10) |

### Lệnh chạy và đóng gói ứng dụng (trong thư mục `Shopeasy/`)

```bash
# Chuyển vào project ShopEasy trước khi chạy các lệnh Flutter
cd Shopeasy

# 1. Chạy trên Chrome/Chromium (MẶC ĐỊNH - phát triển hàng ngày)
flutter run -d chrome

# 2. Chạy live trực tiếp trên Google Pixel (USB Debugging, hỗ trợ Hot Reload 'r' / Hot Restart 'R')
flutter run -d <pixel-device-id>

# 3. Build APK tối ưu nhất cho Google Pixel (Kiến trúc ARM 64-bit arm64-v8a, ~18-25MB)
flutter build apk --split-per-abi --release

# 4. Cài đặt file APK trực tiếp vào Google Pixel bằng 1 dòng lệnh qua ADB
adb install -r build/app/outputs/flutter-apk/app-arm64-v8a-release.apk

# 5. Build Universal APK (Đa kiến trúc CPU, dùng nộp bài qua LMS/Google Classroom)
flutter build apk --release

# 6. Kiểm tra danh sách thiết bị kết nối & kiểm thử
flutter devices
flutter analyze && flutter test
```

> **⚠️ Lưu ý web platform**: Một số tính năng native (camera, QR scan ở Chương 11) sẽ cần
> plugin hỗ trợ web hoặc fallback UI. Sẽ xử lý khi đến chương tương ứng.

### Dependencies hiện tại

```yaml
dependencies:
  flutter: sdk
  cupertino_icons: ^1.0.8
  carousel_slider: ^5.1.2 # Dùng cho Bài tập 2 (Image slider demo)

dev_dependencies:
  flutter_test: sdk
  flutter_lints: ^6.0.0
```

### Dependencies theo lộ trình (KHÔNG thêm trước thời điểm)

| Chương | Package | Phiên bản (xác nhận khi thêm) |
|--------|---------|-------------------------------|
| 6 | `provider` hoặc `flutter_riverpod` | TBD |
| 7 | `go_router` | TBD |
| 8 | `dio`, `json_annotation`, `json_serializable` | TBD |
| 9 | `sqflite`, `shared_preferences`, `path` | TBD |
| 10 | `firebase_core`, `firebase_auth`, `cloud_firestore`, `google_sign_in` | TBD |
| 11 | `mobile_scanner`, `shimmer` | TBD |
| 12 | `integration_test` | TBD |

### Kế hoạch tích hợp Google Firebase cho nút "Tiếp tục với Google" (GD 1 - `LoginScreen`)

> **Trạng thái**: ⏳ Đang ở giai đoạn dựng giao diện (theo chỉ đạo của giảng viên: *dựng xong toàn bộ giao diện trước, gắn API/Firebase sau*). Hiện tại đăng nhập qua `MockAuthStore` với tài khoản Admin ảo (`admin@shopeasy.vn` / `12345678` hoặc `admin` / `admin`).

Khi chuyển sang giai đoạn kết nối dữ liệu thực tế / Firebase (Chương 10 hoặc khi giảng viên yêu cầu), nút **"Tiếp tục với Google"** trên [`Shopeasy/lib/features/auth/screens/login_screen.dart`](Shopeasy/lib/features/auth/screens/login_screen.dart) cùng luồng Đăng nhập / Đăng ký / Quên mật khẩu sẽ được nối với **Google Firebase Authentication** theo lộ trình:

1. **Khởi tạo & Cấu hình Firebase Project (`flutterfire configure`)**:
   - Thêm dependencies: `firebase_core`, `firebase_auth`, `google_sign_in`.
   - Chạy `flutterfire configure` tạo file `lib/firebase_options.dart` và `android/app/google-services.json` cho package `com.example.shopeasy_22t1020794`.
   - Khai báo chứng chỉ **SHA-1 & SHA-256** (của debug keystore trên Mac và release keystore) lên Firebase Console để OAuth Google hoạt động trên cả **Web (Ungoogled Chromium)** và máy thật **Google Pixel (`arm64-v8a`)**.
2. **Kích hoạt Sign-in Providers trên Firebase Console**:
   - **Google Sign-In Provider**: Kết nối với nút `"Tiếp tục với Google"` trên GD 1 (`LoginScreen`):
     - Trên Web: sử dụng `FirebaseAuth.instance.signInWithPopup(GoogleAuthProvider())`.
     - Trên Android (Google Pixel): sử dụng `GoogleSignIn().signIn()` lấy `GoogleSignInAuthentication` (`accessToken`, `idToken`) → `GoogleAuthProvider.credential(...)` → `FirebaseAuth.instance.signInWithCredential(...)`.
   - **Email/Password Provider**:
     - `LoginScreen` (GD 1): `signInWithEmailAndPassword(email, password)`.
     - `RegisterScreen` (GD 2): `createUserWithEmailAndPassword(email, password)` + `updateDisplayName(fullName)`.
     - `ForgotPasswordScreen`: `sendPasswordResetEmail(email: email)`.
     - `SettingsScreen` (GD 4): Nút `"Đăng xuất"` gọi `FirebaseAuth.instance.signOut()` và `GoogleSignIn().signOut()`.
3. **Chế độ Hybrid Fallback (`MockAuthStore` + `FirebaseAuth`)**:
   - Giữ lại tài khoản Admin ảo (`admin@shopeasy.vn` / `12345678`) trong `AuthService` làm fallback an toàn để khi chấm bài ở phòng máy không có Internet hoặc lỗi mạng vẫn đăng nhập demo được 100%.

---

## 📜 Lịch sử cuộc trò chuyện

### Session 1 - 2026-09-11 13:46

**Bối cảnh**: Bắt đầu dự án ShopEasy, user cung cấp 4 ảnh chụp từ PDF giới thiệu học phần.
**Yêu cầu**: Tạo file CLAUDE.md lưu thông tin dự án, lỗi, code giữ nguyên, yêu cầu trước đó.
**Kết quả**: Tạo CLAUDE.md toàn diện.

### Session 2 - 2026-10-09 14:15

**Bối cảnh**: Buổi học thực hành trên lớp: Bố cục Layout Flutter.
**Yêu cầu**: 
1. Code 2 file `main.dart` và `home_page.dart` theo ảnh bài giảng chiếu trên tivi.
2. Chèn ảnh Unsplash vào `home_page.dart`.
3. Hoàn thiện Bài tập 1: Layout hồ Oeschinen (Oeschinen Lake Campground) thay thế bằng ảnh thuyền buồm và thông tin sinh viên Nguyễn Ngọc Vĩ (22T1020794, K46D).
**Kết quả**: Hoàn thành chính xác giao diện theo mẫu bài giảng Flutter Layout Tutorial.

### Session 3 - 2026-10-11 17:22

**Bối cảnh**: User gỡ Edge và cài đặt Ungoogled Chromium trên macOS, gặp vấn đề IDE không nhận diện Chromium trong Device Picker.
**Yêu cầu**: Cấu hình để IDE và Flutter tự động chạy Ungoogled Chromium khi nhấn Run/Debug.
**Kết quả**: Tạo symlink chuẩn hệ thống macOS, cấu hình `.vscode/launch.json` và `.vscode/settings.json`.

### Session 4 - 2026-10-16 14:00

**Bối cảnh**: Làm Bài tập 2 (Complicated Image Slider Demo) và tái cấu trúc dự án để duy trì không gian đồ án ShopEasy xuyên suốt.
**Yêu cầu**:
1. Thiết lập trang Menu trung tâm (Hub) để điều hướng các bài tập và đồ án lớn.
2. Di chuyển Bài tập 1 vào `lib/bai_tap_1/`.
3. Code Bài tập 2 trong `lib/bai_tap_2/` bằng `carousel_slider`, tận dụng kho ảnh `/Users/crydamoure/Downloads/wallpaper`.
4. Tạo không gian riêng biệt cho dự án xuyên suốt ShopEasy tại `lib/shopeasy/` để phát triển song song với các bài tập thực hành.
5. Cập nhật và đồng bộ toàn bộ file `CLAUDE.md`.
**Kết quả**: Kiến trúc đa module hoạt động mượt mà, phân tích tĩnh `analyze_files` 0 lỗi.

### Session 5 - 2026-10-19 14:25

**Bối cảnh**: Tiếp tục bài giảng Chương 3 của thầy Nguyễn Dũng (Slide 57, 58, 59) và sửa cảnh báo `.withOpacity()`.
**Yêu cầu**:
1. Thay thế `.withOpacity(...)` sang `.withValues(alpha: ...)` để tắt hẳn cảnh báo Quick Fix khi mở IDE.
2. Tổ chức lại cấu trúc thư mục cho ShopEasy theo chuẩn **Feature-First** (`lib/core/` và `lib/features/` - Slide 57, 58) trong khi giữ nguyên các bài tập thực hành (`bai_tap_1`, `bai_tap_2`, `bai_tap_2_1`).
3. Cập nhật bảng màu chuẩn `AppColors` theo đúng mã màu trên Slide 59.
**Kết quả**: Hoàn thành cấu trúc `core/` + `features/` chuẩn slide, đồng bộ `AppColors` và `AppTheme`, đạt 0 lỗi.

### Session 6 - 2026-10-25 15:22

**Bối cảnh**: Chuyển sang sử dụng Antigravity add-on trên VS Code và nâng cấp bộ kỹ năng AI từ `sickn33/agentic-awesome-skills` (v20.0.0).
**Yêu cầu**:
1. Kiểm tra lại skill `flutter-expert` đã cài trước đó và cập nhật lên phiên bản mới nhất.
2. Bổ sung 2 skills mới (`mobile-design` và `ui-states`) và liên kết vào `~/.gemini/config/skills/` để kích hoạt trên VS Code.
3. Cập nhật danh sách các skills vào `CLAUDE.md`.
**Kết quả**: Đã kích hoạt thành công 3 skills (`flutter-expert`, `mobile-design`, `ui-states`) cùng 2 bộ Official Plugins (`flutter`, `firebase`) và cập nhật đầy đủ vào tài liệu `CLAUDE.md`.

### Session 7 - 2026-10-30 17:20

**Bối cảnh**: Hoàn thiện toàn bộ Chương 3 theo slide bài giảng `chuong-03-flutter-va-moi-truong.pdf` (Slide 60–70) và rà soát toàn diện với Flutter 3.47.2 / Dart 3.13.2 cùng bộ 3 skills (`flutter-expert`, `mobile-design`, `ui-states`).
**Yêu cầu**:
1. Hoàn thành các hạng mục còn lại của Chương 3 (`AppSizes` Slide 61, `AppTheme` Slide 62, `SplashScreen` Slide 63–65 & Bài 3 Nâng cao Slide 70, `TH 20` Bảng màu `_OMau` với `Wrap` Slide 60).
2. Kiểm tra lại toàn bộ dự án sau khi cập nhật Flutter/Dart và sửa các điểm thiếu sót từ phiên trước.
**Kết quả**:
- Áp dụng thực tế `AppTheme.lightTheme` cho toàn bộ nhánh ShopEasy (`SplashScreen`, `HomeScreen`).
- Nâng cấp `SplashScreen` lên đúng chuỗi animation **3 giai đoạn có `Interval`** (Giai đoạn 1: Logo Fade + Scale; Giai đoạn 2: Tên app & Slogan Slide + Fade; Giai đoạn 3: Loading indicator Fade) theo đúng Bài 3 Nâng cao (Slide 70).
- Tối ưu `HomeScreen` theo chuẩn `flutter-expert` (chuyển helper methods thành `const StatelessWidget`), `mobile-design` (dùng đúng bảng màu `AppColors.secondary` `#F97316` cho giá sản phẩm, `AppColors.success`/`error` cho trạng thái kho), và `ui-states` (thêm trạng thái Empty/Placeholder cho các tab dưới đáy).
- Viết lại `test/widget_test.dart` để kiểm thử tự động `MenuPage` → `SplashScreen` → `HomeScreen`, đạt `flutter analyze` 0 lỗi và `flutter test` PASS 100%.

### Session 8 - 2026-11-05 10:55

**Bối cảnh**: 
- Lớp học bị hoãn 3 buổi nên tiến độ hiện tại vẫn đang ở Chương 3, chuẩn bị học tiếp vào ngày mai (2026-11-06).
- Trong khi đó, các lớp khác đã gần hoàn thành Chương 4 (tập trung phát triển ShopEasy) và chuẩn bị kiểm tra giữa kỳ vào tuần tới.
- Giảng viên không chia sẻ slide Chương 4 ra ngoài, do đó yêu cầu chiến lược khi học Chương 4 là phải **chủ động chụp ảnh liên tục toàn bộ slide bài giảng trên lớp**.
- Chuẩn bị kế hoạch build APK chạy trực tiếp trên điện thoại thật **Google Pixel** phục vụ thi giữa kỳ và bảo vệ đồ án hết môn.

**Yêu cầu & Thực hiện**:
1. Cấu hình hoàn tất **Android Toolchain** trên macOS: Cài đặt `Android SDK Platform 36.0.0` và `build-tools 36.0.0` cho Flutter 3.47.2, xác thực đạt tích xanh `[✓] Android toolchain` trong `flutter doctor`.
2. Lập kế hoạch đóng gói APK tối ưu:
   - Ưu tiên lệnh `flutter build apk --split-per-abi --release` cho chip Google Pixel (`arm64-v8a`) giúp giảm dung lượng từ ~55MB xuống ~18–25MB, tối ưu tốc độ và tần số quét 120Hz/90Hz.
   - Sử dụng lệnh `adb install -r build/app/outputs/flutter-apk/app-arm64-v8a-release.apk` để cài đè trực tiếp mà không cần copy trung gian.
   - Lệnh `flutter build apk --release` (Universal) dành riêng cho nộp file lên hệ thống LMS.
3. Giữ vững cấu trúc Hub `MenuPage` như một "Super-App" tích hợp cả 4 bài thực hành rời rạc (Bài 1, Bài 2, Bài 2.1, Bảng màu TH 20) và Đồ án lớn ShopEasy để giảng viên dễ dàng chấm thi trực tiếp trên màn hình điện thoại mà không cần đổi file `main.dart`.
4. Bổ sung 2 kỹ năng mới `animation-vocabulary` và `find-animation-opportunities` từ bản `sickn33/agentic-awesome-skills@v20.5.0` phục vụ tư duy chuyển động UI cho Chương 4 trở đi.
5. Cập nhật và lưu lại toàn bộ kế hoạch vào `CLAUDE.md` và `agentmemory`.

### Session 9 - 2026-11-06 15:25

**Bối cảnh**:
- Buổi học thực hành trực tiếp trên lớp sau 3 buổi nghỉ. Giảng viên yêu cầu thực hành dựng bộ giao diện xác thực & cài đặt (GD 1: Đăng nhập, GD 2: Đăng ký, Quên mật khẩu, GD 4: Cài đặt; riêng GD 3: Thẻ cá nhân giảng viên chưa yêu cầu làm).
- Giảng viên thông báo rõ: **Giai đoạn hiện tại tập trung hoàn thiện giao diện trước, dữ liệu sẽ gắn với API/Firebase sau khi dựng xong giao diện**.

**Yêu cầu & Thực hiện**:
1. Hoàn thiện nốt **BTVN Chương 3 - Bài 2 (`CounterScreen`)** tại `lib/features/counter/screens/counter_screen.dart` (tách `core/` & `features/`, nút Giảm giới hạn không âm `>= 0`, nút Reset, và `AnimatedDefaultTextStyle` đổi màu chữ theo `AppColors` - Slide 70).
2. Thực hiện **GD 1 · Màn hình Đăng nhập (`LoginScreen` - Slide 5)** tại `lib/features/auth/screens/login_screen.dart`:
   - Logo tròn màu chủ đạo + tên app + dòng giới thiệu ngắn.
   - 2 ô `TextField` Email & Mật khẩu (có nút mắt ẩn/hiện ký tự).
   - Liên kết `"Quên mật khẩu?"` căn phải dẫn trực tiếp sang `ForgotPasswordScreen`.
   - Nút `"Đăng nhập"` chiếm hết chiều ngang, bo góc 8.
   - Đường kẻ `Divider` có chữ `"hoặc"` ở giữa + nút viền `"Tiếp tục với Google"` + nút `"Đăng ký tài khoản mới"` dẫn sang `RegisterScreen`, bọc trong `SingleChildScrollView`.
3. Tạo **Tài khoản Admin ảo (`MockAuthStore`)** tại `lib/features/auth/models/mock_auth_store.dart` (`admin@shopeasy.vn` / `12345678` và gõ tắt `admin` / `admin`) kèm thẻ chạm điền nhanh trên `LoginScreen` để thuận tiện đăng nhập và nộp bài, đồng thời cho phép đăng nhập bằng tài khoản vừa đăng ký từ `RegisterScreen`.
4. Thực hiện **GD 2 · Màn hình Đăng ký (`RegisterScreen` - Slide 6)** tại `lib/features/auth/screens/register_screen.dart`:
   - `AppBar` `"Tạo tài khoản"` có nút quay lại, `Form` với `GlobalKey<FormState>`, 4 `TextFormField` có `validator` báo lỗi tiếng Việt (Họ tên không rỗng, Email đúng định dạng, Mật khẩu >= 8 ký tự, Nhập lại mật khẩu trùng khớp).
   - `Checkbox` đồng ý điều khoản (chưa tích thì vô hiệu hóa nút Đăng ký) và dòng chữ cuối màn hình dẫn về trang đăng nhập.
5. Thực hiện **Màn hình Quên mật khẩu (`ForgotPasswordScreen`)** tại `lib/features/auth/screens/forgot_password_screen.dart` kết nối từ nút `"Quên mật khẩu?"` trên GD 1.
6. Thực hiện **GD 4 · Màn hình Cài đặt (`SettingsScreen` - Slide 8)** tại `lib/features/settings/screens/settings_screen.dart`:
   - 2 nhóm cài đặt có tiêu đề chữ in hoa nhỏ màu xám (`TÀI KHOẢN` dùng `SwitchListTile` lưu trong `State`; `ỨNG DỤNG` dùng `ListTile` mở `showModalBottomSheet` chọn giá trị).
   - Đường kẻ mảnh `Divider` ngăn cách giữa các mục (không kẻ ở mục cuối mỗi nhóm), nút `"Đăng xuất"` viền đỏ mở `AlertDialog` xác nhận trả về đúng `false` khi bấm Hủy.
7. Lập kế hoạch tích hợp **Google Firebase Authentication** cho nút `"Tiếp tục với Google"` trên GD 1 vào `CLAUDE.md`, viết đủ 6 kịch bản widget test trong `test/widget_test.dart` (`flutter analyze` 0 lỗi, `flutter test` 6/6 PASS), và commit & push lên GitHub.

### Session 10 - 2026-11-13 13:55

**Bối cảnh**: Giảng viên gửi tài liệu PDF thực hành đầy đủ `thuc-hanh-giao-dien.pdf` (25 trang); yêu cầu triển khai bộ giao diện **Danh sách sản phẩm (`GD 6` kèm `GD 5`), Chi tiết sản phẩm (`GD 7`), và Giỏ hàng (`GD 8`)**.
**Yêu cầu & Thực hiện**:
1. Quét toàn bộ 25 trang PDF qua `local-ocr` (`--vision-only`) và bóc chi tiết các trang mẫu (`3, 9, 11, 12, 13`), lập kế hoạch chi tiết trước khi cài đặt.
2. Xây dựng tầng dùng chung trong `core/`: `CurrencyFormatter`, `cart_feedback.dart`, `EmptyStateWidget`, `CartBadgeButton`, và `ProductDimens` + `MockProducts` + `FavoriteStore` + `CartStore` dùng Flutter core `ChangeNotifier` (tuân thủ không thêm dependencies Chương 6+).
3. Triển khai **GD 5 (`ProductCard`)**, **GD 6 (`ProductListScreen` + `ProductCatalogView` + `ResponsiveProductGrid`)**, **GD 7 (`ProductDetailScreen`)**, và **GD 8 (`CartScreen` + `CartItemTile` + `CartSummaryBar`)** với mọi `build()` <= 60 dòng và đầy đủ UI states (rỗng, không có kết quả, tiêu đề/mô tả dài, hoàn tác).
4. Kết nối cả 4 thẻ bài tập mới lên `MenuPage` và tích hợp liền mạch vào `HomeScreen` (`Badge` giỏ hàng, tab `Danh mục`, tab `Yêu thích`, tab `Cá nhân`).
5. Bổ sung 4 nhóm widget test chuyên sâu trong `test/widget_test.dart` (bao gồm kiểm tra không tràn trên khung dọc `360x640` và ngang `800x400`): đạt `flutter analyze` 0 lỗi và `flutter test` **10/10 PASS**.

### Session 11 - 2026-11-13 14:35

**Bối cảnh**: Gộp toàn bộ luồng giao diện `GD 1`–`GD 8` vào thẳng ứng dụng **ShopEasy (`HomeScreen`)** để vận hành thống nhất, dọn các thẻ `GD` rời trên `MenuPage` (chưa xóa thư mục `GD` riêng) và chọn luồng vào thẳng `HomeScreen` rồi đăng nhập khi cần.
**Yêu cầu & Thực hiện**:
1. Dọn `lib/menu_page.dart`: chỉ xóa 8 thẻ dẫn trực tiếp vào từng màn hình `GD` (`GD 1`, `GD 2`, `Quên mật khẩu`, `GD 4`, `GD 5`, `GD 6`, `GD 7`, `GD 8`) và import thừa; giữ nguyên toàn bộ mã nguồn các màn hình `GD` trong `lib/features/`, giữ thẻ `ShopEasy - E-Commerce App` và các bài thực hành Chương 1–3 (`TH 20`, `Counter`, `Bài tập 1`, `Bài tập 2`, `Bài tập 2.1`).
2. Thêm trạng thái phiên đăng nhập nhẹ `MockAuthStore.currentAccount` (`ValueNotifier<MockAccount?>`) cùng `logout()`; cập nhật `LoginScreen` (`popOnSuccess`, `appBarTitle`), `RegisterScreen` (`popLoginOnSuccess`) và `SettingsScreen` (`popLoginOnSuccess`) để khi gọi từ `HomeScreen` sẽ quay về đúng màn hình chính thay vì chồng thêm `HomeScreen` mới.
3. Nâng cấp `HomeScreen`: thay lưới `_PreviewProductCard` bằng `ResponsiveProductGrid` dùng `ProductCard` (`GD 5`), đồng bộ danh mục nổi bật (`Điện thoại`, `Laptop`, `Phụ kiện`, `Đồng hồ`, `Âm thanh`) nhảy sang tab `Danh mục` (`ProductCatalogView` `GD 6`) lọc sẵn qua `ValueNotifier<String>`, và cập nhật `ShopAccountView` hiển thị trạng thái Khách / Tài khoản đang đăng nhập kèm nút Đăng nhập, Đăng ký, Đổi tài khoản và Đăng xuất.
4. Bổ sung widget test cho `MenuPage` đã dọn và luồng tích hợp `HomeScreen` (bấm danh mục nhảy sang tab lọc sẵn, mở `ProductDetailScreen`, đăng nhập Admin từ tab `Cá nhân` quay lại `HomeScreen` hiển thị `Nguyễn Ngọc Vĩ (Admin)` và đăng xuất), đạt `flutter analyze` 0 lỗi và `flutter test` PASS 100%.

### Session 12 - 2026-12-18

**Bối cảnh**: Hoàn thiện các hạng mục nhẹ trước buổi kiểm tra giữa kỳ trên lớp (buổi học cuối trong lịch học phần).
**Yêu cầu & Thực hiện**:
1. Ẩn banner chào mừng ở Trang chủ ShopEasy, thêm `HomePromoCarousel` (`carousel_slider`) trượt ảnh khuyến mãi nhảy thẳng sang danh mục lọc tương ứng.
2. Bổ sung `ResponsiveCenter` (`maxCompactWidth = 720`, `maxContentWidth = 1120`, `heightFactor: 1.0`) chống kéo giãn giao diện khi mở rộng trên trình duyệt Web/màn hình lớn; sửa an toàn điều hướng nút `"Xem giỏ"` trong `cart_feedback.dart`.
3. Gắn ảnh thật cho 4 sản phẩm `sp-01` (3 ảnh), `sp-02` (3 ảnh), `sp-03` (3 ảnh), `sp-04` (2 ảnh) vào `assets/products/`, nâng cấp `ProductVisual` hỗ trợ `imagePath`/`imageFit` kèm fallback vector.
4. Viết bổ sung test nâng tổng số lên **18/18 widget tests PASS**, `flutter analyze` 0 lỗi; hoàn tất kiểm tra giữa kỳ đạt **7.5/10đ**.

### Session 13 - 2026-12-25

**Bối cảnh**: Chuyển trọng tâm sang **Đồ án cuối kỳ** (ngày thi **07/01/2027**, học phần không học API) với đề tài **SoundRUBY — App Nghe Nhạc Offline Hi-Res FLAC** lấy cảm hứng giao diện từ [BitSpring](https://github.com/crash2bash/bitspring).
**Yêu cầu & Thực hiện**:
1. Tách riêng toàn bộ project Flutter cũ vào thư mục độc lập `Shopeasy/` ở gốc repo, cập nhật `.gitignore`, `.vscode/launch.json`, `CLAUDE.md`, xác minh 18/18 tests PASS và push lên GitHub (`ce53c05`).
2. Khởi tạo và xây dựng hoàn chỉnh project độc lập `soundruby_22t1020794/` (**SoundRUBY**) với 1 bài demo thật **FLAC 24-bit / 48 kHz** (`assets/audio/ruby_midnight_demo.flac`) kèm lời đồng bộ `.lrc` và bìa album (`assets/covers/ruby_midnight_cover.png`).
3. Triển khai đủ bộ tính năng: 4 categories (`Albums`, `Artists`, `Tracks`, `Playlists`), chi tiết bộ sưu tập đồng bộ ngay trong `Library` (`CollectionDetailView`), `Search`, `Sort`, `Shuffle`, `Hi-res only`, lọc Tim, `Queue` kéo thả (`ReorderableListView`) + `Play Next` / `Add to Queue` + `Add files` (`file_picker` đọc tối đa 6 MB header/tag/cover FLAC thuần Dart), xin quyền bộ nhớ Android (`READ_MEDIA_AUDIO` / `READ_EXTERNAL_STORAGE`) + lưu đường dẫn file đã import qua `SharedPreferences` (`loadSongsByPaths`, không copy cache), Media Notification & phát nền Android 14+ (`just_audio_background`), `WebHtml5AudioEngine` riêng trên Chrome Web khắc phục lỗi cache của `just_audio_web`, Lyrics `.lrc` đồng bộ (`Scrollable.ensureVisible`), nền ánh sáng động `Ambient Glow`, `Audio Info`, phím tắt Web/Mac, lưu cục bộ & nhớ bài nghe dở.
4. Tinh chỉnh UX & tối ưu hiệu năng thực tế trên kho 44 bài FLAC Hi-Res: đặt Light Mode làm mặc định, bỏ Hẹn giờ & thanh Volume, tự ẩn logo `SoundRUBY` khi vào `Now Playing`, mở rộng khung Lyrics tự động trên Mobile, chuẩn hóa `showSoundRubySnackBar` (`persist: false` tự ẩn 3–4s + tự đẩy lên trên `MiniPlayerBar`), tách tiến độ phát sang `positionListenable` (`ValueNotifier`), thêm `cacheWidth`/`cacheHeight` + gộp chung `coverBytes` trùng album và cache bộ lọc trong `LibraryStore`, ghim `--web-port=5050` trong `.vscode/launch.json`.
5. Cài đặt xong Android NDK `28.2.13676358` vào `/usr/local/share/android-commandlinetools` sẵn sàng build APK cho Pixel 7a; cập nhật `soundruby_22t1020794/DEFENSE_CHEATSHEET.md`, xác minh `flutter analyze` (0 lỗi), `flutter test` (**17/17 PASS**), và `flutter build web --release` (PASS).

### Session 14 - 2026-12-27

**Bối cảnh**: Tối ưu sâu hiệu năng cho điện thoại Android (Pixel 7a) & Web và hoàn thiện hệ thống chuyển động tiết chế (*purposeful motion* theo `find-animation-opportunities`).
**Yêu cầu & Thực hiện**:
1. **Tối ưu hiệu năng 6 điểm**: Tách `ValueNotifier` riêng cho `themeModeListenable`, `ambientColorListenable`, `isImportingListenable`, `favoritesVersionListenable` + tách `ListenableBuilder` theo từng vùng & bọc `RepaintBoundary` trong `AppShell`; thêm `FlacHeaderParser.findMetadataEndOffset()` dừng đọc stream ngay cuối metadata FLAC + nạp song song theo lô 4 file trong `LocalFileImportService`; cache màu `Ambient Glow` theo `identityHashCode(coverBytes)`; cố định `itemExtent` + `cacheExtent` trên danh sách bài hát; debounce 120 ms ô Search và khóa `ImageCache` 80 MB trong `main.dart`.
2. **Hoàn thiện 5 chuyển động có mục đích (`lib/core/widgets/motion_widgets.dart`)**: (1) Crossfade + Scale in `240ms` khi bật/tắt Lyrics trên Mobile, (2) Direction-aware slide + fade `220ms` khi vào/thoát `CollectionDetailView`, (3) Crossfade bìa album `220ms` & morph nút Play/Pause `160ms`, (4) Slide + Fade đối xứng mép đáy cho `MiniPlayerBar` (`AnimatedMiniPlayerSlot`), (5) Phản hồi bấm `PressableScale` `120ms` & nhịp nảy nhẹ `AnimatedFavoriteIconButton` — tất cả chỉ dùng `transform`/`opacity` và tự rút gọn khi bật `disableAnimations`.
3. Xác minh `flutter analyze` (0 lỗi), `flutter test` (**19/19 PASS**), và `flutter build web --release` (PASS).

---

> 💡 **Lưu ý cho AI**: File này là nguồn truth duy nhất cho toàn bộ workspace (gồm `Shopeasy/` đã hoàn thành giữa kỳ và đồ án cuối kỳ App Nghe Nhạc Offline sắp triển khai).
> Đọc kỹ trước khi làm bất cứ điều gì. Cập nhật sau mỗi phiên làm việc.
> Khi không chắc chắn, HỎI user thay vì đoán.
