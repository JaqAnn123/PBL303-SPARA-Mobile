import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:spara_mobile/models/facility_model.dart';
import 'package:spara_mobile/pages/booking_form_page.dart';
import 'package:spara_mobile/pages/bottom_nav_pages.dart';
import 'package:spara_mobile/pages/dasbor.dart';
import 'package:spara_mobile/pages/facility_detail_page.dart';
import 'package:spara_mobile/pages/login.dart';
import 'package:spara_mobile/pages/onboarding.dart';
import 'package:spara_mobile/pages/register.dart';
import 'package:spara_mobile/pages/splash_page.dart';
import 'package:spara_mobile/services/api_client.dart';
import 'package:spara_mobile/services/notification_center.dart';
import 'package:spara_mobile/services/session.dart';
import 'package:spara_mobile/theme/app_icons.dart';
import 'package:spara_mobile/theme/app_theme.dart';
import 'package:spara_mobile/widgets/spara_logo.dart';

import 'support/mock_api.dart';

void main() {
  setUp(() async {
    await setUpTestApi();
  });

  tearDown(tearDownTestApi);

  testWidgets('login requires both fields before opening the dashboard', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(const MaterialApp(home: LoginPage()));

    await tester.tap(find.widgetWithText(ElevatedButton, 'Masuk ke Akun'));
    await tester.pumpAndSettle();

    expect(find.text('Isi data terlebih dahulu!'), findsNWidgets(2));
    expect(find.text('Mau pinjam apa hari ini?'), findsNothing);
  });

  testWidgets('unknown-user login error appears below the ID field', (
    WidgetTester tester,
  ) async {
    const message =
        'Pengguna tidak ditemukan. Periksa kembali Nomor Induk Anda.';
    ApiClient.instance.httpClient = MockClient((_) async {
      return http.Response(
        jsonEncode({'message': message}),
        401,
        headers: const {'content-type': 'application/json'},
      );
    });

    await tester.pumpWidget(const MaterialApp(home: LoginPage()));
    await tester.enterText(find.byType(TextFormField).at(0), '19900001');
    await tester.enterText(find.byType(TextFormField).at(1), 'password');
    await tester.tap(find.widgetWithText(ElevatedButton, 'Masuk ke Akun'));
    await tester.pumpAndSettle();

    expect(
      find.descendant(
        of: find.byType(TextFormField).first,
        matching: find.text(message),
      ),
      findsOneWidget,
    );
    expect(find.byKey(const ValueKey('login-error-banner')), findsNothing);
  });

  testWidgets('wrong-password login error appears below the password field', (
    WidgetTester tester,
  ) async {
    const message = 'Kata sandi salah. Silakan coba lagi.';
    ApiClient.instance.httpClient = MockClient((_) async {
      return http.Response(
        jsonEncode({'message': message}),
        401,
        headers: const {'content-type': 'application/json'},
      );
    });

    await tester.pumpWidget(const MaterialApp(home: LoginPage()));
    await tester.enterText(find.byType(TextFormField).at(0), '19900001');
    await tester.enterText(find.byType(TextFormField).at(1), 'wrong');
    await tester.tap(find.widgetWithText(ElevatedButton, 'Masuk ke Akun'));
    await tester.pumpAndSettle();

    expect(
      find.descendant(
        of: find.byType(TextFormField).last,
        matching: find.text(message),
      ),
      findsOneWidget,
    );
    expect(find.byKey(const ValueKey('login-error-banner')), findsNothing);
  });

  testWidgets('registration requires all first-page fields before continuing', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(const MaterialApp(home: RegisterPage()));

    await tester.tap(find.text('Berikutnya'));
    await tester.pumpAndSettle();

    expect(find.text('Halaman 1 dari 2'), findsOneWidget);
    expect(find.text('Isi data terlebih dahulu!'), findsNWidgets(5));
  });

  testWidgets(
    'registration requires all second-page fields before submitting',
    (WidgetTester tester) async {
      await tester.pumpWidget(const MaterialApp(home: RegisterPage()));

      await tester.enterText(find.byType(TextFormField).at(0), 'Nama Tes');
      await tester.enterText(
        find.byType(TextFormField).at(1),
        'tes@example.com',
      );
      await tester.enterText(find.byType(TextFormField).at(2), '08123456789');

      final departmentDropdown = find
          .byType(DropdownButtonFormField<String>)
          .first;
      await tester.ensureVisible(departmentDropdown);
      await tester.tap(departmentDropdown);
      await tester.pumpAndSettle();
      await tester.tap(find.text('Teknik Informatika').last);
      await tester.pumpAndSettle();

      final programDropdown = find.byType(DropdownButtonFormField<String>).last;
      await tester.ensureVisible(programDropdown);
      await tester.tap(programDropdown);
      await tester.pumpAndSettle();
      await tester.tap(find.text('D3 Teknik Informatika').last);
      await tester.pumpAndSettle();

      await tester.tap(find.text('Berikutnya'));
      await tester.pumpAndSettle();
      expect(find.text('Halaman 2 dari 2'), findsOneWidget);
      expect(
        find.text('Are you sure the information has been entered correctly?'),
        findsNothing,
      );

      await tester.tap(find.text('Daftar akun'));
      await tester.pumpAndSettle();

      expect(find.text('Isi data terlebih dahulu!'), findsNWidgets(3));
      expect(find.text('Halaman 2 dari 2'), findsOneWidget);
      expect(find.text('Masuk ke Akun'), findsNothing);
    },
  );

  testWidgets('registration asks for confirmation before opening login', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(const MaterialApp(home: RegisterPage()));

    await tester.enterText(find.byType(TextFormField).at(0), 'Nama Tes');
    await tester.enterText(find.byType(TextFormField).at(1), 'tes@example.com');
    await tester.enterText(find.byType(TextFormField).at(2), '08123456789');

    final departmentDropdown = find
        .byType(DropdownButtonFormField<String>)
        .first;
    await tester.ensureVisible(departmentDropdown);
    await tester.tap(departmentDropdown);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Teknik Informatika').last);
    await tester.pumpAndSettle();

    final programDropdown = find.byType(DropdownButtonFormField<String>).last;
    await tester.ensureVisible(programDropdown);
    await tester.tap(programDropdown);
    await tester.pumpAndSettle();
    await tester.tap(find.text('D3 Teknik Informatika').last);
    await tester.pumpAndSettle();

    await tester.tap(find.text('Berikutnya'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextFormField).at(0), '123456789');
    await tester.enterText(find.byType(TextFormField).at(1), 'secret123');
    await tester.enterText(find.byType(TextFormField).at(2), 'secret123');

    await tester.tap(find.text('Daftar akun'));
    await tester.pumpAndSettle();
    expect(
      find.text('Apakah anda yakin data yang dimasukkan sudah benar?'),
      findsOneWidget,
    );
    expect(find.text('Masuk ke Akun'), findsNothing);

    await tester.tap(find.text('Periksa Kembali'));
    await tester.pumpAndSettle();
    expect(find.text('Halaman 2 dari 2'), findsOneWidget);
    expect(
      find.text('Apakah anda yakin data yang dimasukkan sudah benar?'),
      findsNothing,
    );

    await tester.tap(find.text('Daftar akun'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Ya, benar'));
    await tester.pumpAndSettle();
    expect(find.text('Selamat datang kembali!'), findsOneWidget);
  });

  testWidgets('bottom navigation opens the matching page for each tab', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(const MaterialApp(home: DasborPage()));
    await tester.pumpAndSettle();

    final bottomNav = find.byType(BottomNavigationBar);
    expect(tester.widget<BottomNavigationBar>(bottomNav).currentIndex, 0);
    expect(find.text('Informasi Peminjaman Saya'), findsOneWidget);

    await tester.tap(find.text('Pencarian'));
    await tester.pumpAndSettle();
    expect(tester.widget<BottomNavigationBar>(bottomNav).currentIndex, 1);
    expect(find.text('Hasil Pencarian'), findsOneWidget);

    await tester.enterText(find.byType(TextField), 'Proyektor');
    await tester.pumpAndSettle();
    expect(find.textContaining('Proyektor Epson 4K'), findsOneWidget);

    await tester.tap(find.text('Riwayat'));
    await tester.pumpAndSettle();
    expect(tester.widget<BottomNavigationBar>(bottomNav).currentIndex, 2);
    expect(find.text('Riwayat Peminjaman'), findsOneWidget);

    await tester.tap(find.text('Profil'));
    await tester.pumpAndSettle();
    expect(tester.widget<BottomNavigationBar>(bottomNav).currentIndex, 3);
    expect(find.text('Rajiv Tajusa David'), findsOneWidget);

    await tester.tap(find.text('Dasbor'));
    await tester.pumpAndSettle();
    expect(tester.widget<BottomNavigationBar>(bottomNav).currentIndex, 0);
    expect(find.text('Informasi Peminjaman Saya'), findsOneWidget);
  });

  testWidgets('search result opens the facility detail page and loan form', (
    WidgetTester tester,
  ) async {
    tester.view.physicalSize = const Size(800, 1000);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(const MaterialApp(home: DasborPage()));
    await tester.tap(find.text('Pencarian'));
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const ValueKey('search-facility-AL01')));
    await tester.pumpAndSettle();

    expect(find.text('Detail Fasilitas'), findsOneWidget);
    expect(find.text('Kode AL01'), findsOneWidget);
    expect(
      find.text(
        'Pengajuan peminjaman akan dikirim ke admin/PIC untuk ditinjau '
        'sebelum disetujui.',
      ),
      findsOneWidget,
    );

    await tester.tap(find.byKey(const ValueKey('facility-detail-borrow')));
    await tester.pumpAndSettle();

    expect(find.text('Detail Pengajuan'), findsOneWidget);
    expect(find.text('Nama Kegiatan'), findsOneWidget);
    expect(find.text('Penanggung Jawab'), findsOneWidget);
    expect(find.text('Keterangan'), findsOneWidget);

    await tester.pageBack();
    await tester.pumpAndSettle();
    expect(find.text('Detail Fasilitas'), findsOneWidget);
  });

  testWidgets('loan request is confirmed, submitted and returns to dashboard', (
    WidgetTester tester,
  ) async {
    tester.view.physicalSize = const Size(800, 1100);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    Future<void> tapKey(Key key) async {
      await tester.ensureVisible(find.byKey(key));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(key));
      await tester.pumpAndSettle();
    }

    await tester.pumpWidget(const MaterialApp(home: DasborPage()));
    await tester.tap(find.text('Pencarian'));
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const ValueKey('search-facility-RG-101')));
    await tester.pumpAndSettle();
    await tapKey(const ValueKey('facility-detail-borrow'));

    await tester.enterText(
      find.byKey(const ValueKey('booking-name')),
      'Rapat Himpunan',
    );

    await tapKey(const ValueKey('booking-pj'));
    await tester.tap(find.text('Budi Santoso'));
    await tester.pumpAndSettle();

    await tapKey(const ValueKey('booking-date'));
    await tester.tap(find.text('OK'));
    await tester.pumpAndSettle();

    await tapKey(const ValueKey('booking-start-time'));
    await tester.tap(find.text('OK'));
    await tester.pumpAndSettle();

    await tapKey(const ValueKey('booking-end-time'));
    await tester.tap(find.text('OK'));
    await tester.pumpAndSettle();

    await tapKey(const ValueKey('booking-submit'));

    expect(find.text('Konfirmasi Pengajuan'), findsOneWidget);
    expect(find.text('Rapat Himpunan'), findsWidgets);

    await tester.tap(find.byKey(const ValueKey('booking-confirm')));
    await tester.pumpAndSettle();

    expect(find.text('Pengajuan berhasil diajukan!'), findsOneWidget);

    await tester.tap(find.byKey(const ValueKey('booking-success-back')));
    await tester.pumpAndSettle();

    expect(
      tester
          .widget<BottomNavigationBar>(find.byType(BottomNavigationBar))
          .currentIndex,
      0,
    );
    expect(
      find.text('Pengajuan Workspace Virtual Reality berhasil dikirim.'),
      findsOneWidget,
    );
    expect(find.text('Rapat Himpunan'), findsOneWidget);
    expect(
      find.descendant(
        of: find.byKey(const ValueKey('stat-in-progress')),
        matching: find.text('4'),
      ),
      findsOneWidget,
    );
  });

  testWidgets('back from a secondary tab returns to the dashboard', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(const MaterialApp(home: DasborPage()));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Riwayat'));
    await tester.pumpAndSettle();
    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();

    expect(
      tester
          .widget<BottomNavigationBar>(find.byType(BottomNavigationBar))
          .currentIndex,
      0,
    );
    expect(find.text('Informasi Peminjaman Saya'), findsOneWidget);
  });

  testWidgets(
    'recommendation pagination has working previous and next buttons',
    (WidgetTester tester) async {
      await tester.pumpWidget(const MaterialApp(home: DasborPage()));
      await tester.pumpAndSettle();

      const selectedPageColor = Colors.white;

      final scrollable = find.descendant(
        of: find.byType(RefreshIndicator),
        matching: find.byType(Scrollable),
      );

      Future<Color> pageColor(int page) async {
        final finder = find.byKey(ValueKey('recommendation-page-$page'));
        await tester.scrollUntilVisible(finder, 300, scrollable: scrollable);
        await tester.pumpAndSettle();
        final pageButton = tester.widget<AnimatedContainer>(finder);
        return (pageButton.decoration! as BoxDecoration).color!;
      }

      Future<void> tapControl(Key key) async {
        final finder = find.byKey(key);
        await tester.scrollUntilVisible(finder, 300, scrollable: scrollable);
        await tester.pumpAndSettle();
        await tester.tap(finder);
        await tester.pumpAndSettle();
      }

      expect(await pageColor(1), selectedPageColor);
      await tapControl(const ValueKey('recommendation-page-2'));
      expect(await pageColor(2), selectedPageColor);

      await tapControl(const ValueKey('recommendation-previous'));
      expect(await pageColor(1), selectedPageColor);

      await tapControl(const ValueKey('recommendation-next'));
      expect(await pageColor(2), selectedPageColor);
    },
  );

  testWidgets('dashboard layout fits a narrow mobile viewport', (
    WidgetTester tester,
  ) async {
    tester.view.physicalSize = const Size(240, 1080);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(const MaterialApp(home: DasborPage()));
    await tester.pumpAndSettle();

    expect(find.text('Informasi Peminjaman Saya'), findsOneWidget);
    expect(tester.takeException(), isNull);

    final scrollView = find.descendant(
      of: find.byType(RefreshIndicator),
      matching: find.byType(CustomScrollView),
    );
    expect(scrollView, findsOneWidget);

    final loanCardHeading = find.text('Informasi Peminjaman Saya');
    final loanCardTopBeforeScroll = tester.getTopLeft(loanCardHeading).dy;
    await tester.drag(scrollView, const Offset(0, -240));
    await tester.pumpAndSettle();
    expect(
      tester.getTopLeft(loanCardHeading).dy,
      lessThan(loanCardTopBeforeScroll),
    );

    final scrollable = find.descendant(
      of: find.byType(RefreshIndicator),
      matching: find.byType(Scrollable),
    );
    await tester.scrollUntilVisible(
      find.text('Rekomendasi Kilat'),
      300,
      scrollable: scrollable,
    );
    await tester.pumpAndSettle();
    expect(find.text('Rekomendasi Kilat'), findsOneWidget);
    expect(find.text('Workspace Virtual Reality'), findsWidgets);

    final recommendationRect = tester.getRect(
      find.byKey(const ValueKey('recommendation-panel')),
    );
    expect(recommendationRect.left, greaterThanOrEqualTo(0));
    expect(recommendationRect.right, lessThanOrEqualTo(240));

    await tester.scrollUntilVisible(
      find.byKey(const ValueKey('recommendation-next')),
      300,
      scrollable: scrollable,
    );
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('recommendation-next')));
    await tester.pumpAndSettle();
    await tester.ensureVisible(
      find.byKey(const ValueKey('recommendation-previous')),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('recommendation-previous')));
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
  });

  testWidgets('facility detail and loan form fit a compact phone width', (
    WidgetTester tester,
  ) async {
    tester.view.physicalSize = const Size(320, 720);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(const MaterialApp(home: DasborPage()));
    await tester.tap(find.text('Pencarian'));
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const ValueKey('search-facility-RG-101')));
    await tester.pumpAndSettle();
    expect(find.text('Detail Fasilitas'), findsOneWidget);
    expect(tester.takeException(), isNull);

    await tester.tap(find.byKey(const ValueKey('facility-detail-borrow')));
    await tester.pumpAndSettle();
    expect(find.text('Detail Pengajuan'), findsOneWidget);
    expect(find.byType(Switch), findsNothing);
    expect(tester.takeException(), isNull);
  });

  testWidgets('booking form allows earlier end time across different days', (
    WidgetTester tester,
  ) async {
    tester.view.physicalSize = const Size(800, 1200);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(
      const MaterialApp(
        home: BookingFormPage(
          facility: Facility(
            id: 'RG-101',
            dbId: 1,
            name: 'Ruang Rapat',
            category: 'RG-101',
            imagePath: 'lib/assets/images/facility/room1.jpg',
            capacity: '30 Orang',
            building: 'Gedung Utama',
            floor: 'Lantai 1',
            type: 'Ruangan',
            pic: 'Budi Santoso',
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.byType(Switch), findsNothing);
    expect(find.text('Tanggal Mulai & Selesai'), findsOneWidget);

    await tester.tap(find.byKey(const ValueKey('booking-date')));
    await tester.pumpAndSettle();
    final now = DateTime.now();
    final todayDay = '${now.day}';
    final tomorrow = now.add(const Duration(days: 1));
    final tomorrowDay = '${tomorrow.day}';
    await tester.tap(find.text(todayDay).first);
    await tester.pumpAndSettle();
    final tomorrowFinder = tomorrow.month == now.month
        ? find.text(tomorrowDay).first
        : find.text(tomorrowDay).at(1);
    await tester.tap(tomorrowFinder);
    await tester.pumpAndSettle();
    await tester.tap(find.text('OK'));
    await tester.pumpAndSettle();

    expect(find.text('2 Hari'), findsOneWidget);
    expect(
      find.textContaining('jam selesai boleh lebih awal dari jam mulai'),
      findsOneWidget,
    );

    await tester.tap(find.byKey(const ValueKey('booking-start-time')));
    await tester.pumpAndSettle();
    await tester.tap(find.text('OK'));
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const ValueKey('booking-end-time')));
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Switch to text input mode'));
    await tester.pumpAndSettle();
    final timeInputs = find.descendant(
      of: find.byType(Dialog),
      matching: find.byType(TextFormField),
    );
    await tester.enterText(timeInputs.at(0), '07');
    await tester.enterText(timeInputs.at(1), '00');
    await tester.tap(find.text('OK'));
    await tester.pumpAndSettle();

    await tester.enterText(
      find.byKey(const ValueKey('booking-name')),
      'Kegiatan Lintas Hari',
    );
    await tester.tap(find.byKey(const ValueKey('booking-pj')));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Budi Santoso'));
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const ValueKey('booking-submit')));
    await tester.pumpAndSettle();

    expect(find.text('Konfirmasi Pengajuan'), findsOneWidget);
    expect(find.text('08:00 - 07:00'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('facility detail keeps info labels and values in their columns', (
    WidgetTester tester,
  ) async {
    tester.view.physicalSize = const Size(360, 800);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(const MaterialApp(home: DasborPage()));
    await tester.tap(find.text('Pencarian'));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('search-facility-RG-101')));
    await tester.pumpAndSettle();

    final infoCard = find.byKey(const ValueKey('facility-info-card'));
    expect(infoCard, findsOneWidget);

    double leftOf(String text) => tester
        .getTopLeft(find.descendant(of: infoCard, matching: find.text(text)))
        .dx;

    const labels = [
      'Gedung',
      'Lantai',
      'Kapasitas',
      'Kategori',
      'Penanggung Jawab',
      'Status',
      'Deskripsi',
    ];
    const values = [
      'Gedung A',
      'Lantai 2',
      '30 Orang',
      'Ruangan',
      'Andi Wijaya',
      'Tersedia',
    ];

    final labelColumns = labels.map(leftOf).toSet();
    final valueColumns = values.map(leftOf).toSet();

    expect(labelColumns, hasLength(1));
    expect(valueColumns, hasLength(1));
    expect(valueColumns.single, greaterThan(labelColumns.single));
    expect(tester.takeException(), isNull);
  });

  testWidgets('facility detail photo opens in zoomable full-screen viewer', (
    WidgetTester tester,
  ) async {
    tester.view.physicalSize = const Size(360, 640);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(
      MaterialApp(
        home: FacilityDetailPage(
          facility: const Facility(
            id: 'AL01',
            dbId: 101,
            name: 'Auditorium Utama',
            category: 'AL01',
            imagePath: 'lib/assets/images/facility/room1.jpg',
            capacity: '30 Orang',
            building: 'Gedung A',
            floor: 'Lantai 2',
            type: 'Ruangan',
            pic: 'Andi Wijaya',
            facilities: ['AC', 'Proyektor', 'Sound System'],
            description: 'Ruang utama untuk kegiatan akademik dan seminar.',
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const ValueKey('facility-photo-zoom')));
    await tester.pumpAndSettle();

    expect(
      find.byKey(const ValueKey('facility-photo-interactive-viewer')),
      findsOneWidget,
    );

    await tester.tap(find.byKey(const ValueKey('facility-photo-close')));
    await tester.pumpAndSettle();

    expect(
      find.byKey(const ValueKey('facility-photo-interactive-viewer')),
      findsNothing,
    );
    expect(tester.takeException(), isNull);
  });

  testWidgets(
    'notification bell shows backend notifications and clears unread',
    (WidgetTester tester) async {
      await tester.pumpWidget(const MaterialApp(home: DasborPage()));
      await tester.pumpAndSettle();

      final badge = find.byKey(const ValueKey('dashboard-notification-badge'));
      expect(badge, findsOneWidget);
      expect(tester.widget<Badge>(badge).isLabelVisible, isTrue);
      expect(
        find.descendant(of: badge, matching: find.text('2')),
        findsOneWidget,
      );

      await tester.tap(find.byKey(const ValueKey('dashboard-notifications')));
      await tester.pumpAndSettle();

      expect(find.text('Notifikasi'), findsOneWidget);
      expect(find.text('Peminjaman Disetujui'), findsOneWidget);
      expect(find.text('Persetujuan Diproses'), findsOneWidget);
      expect(find.text('Peminjaman Ditolak'), findsOneWidget);
      expect(find.text('Tandai semua dibaca'), findsOneWidget);

      await tester.tap(find.byKey(const ValueKey('notification-item-21')));
      await tester.pumpAndSettle();

      expect(testNotifications.first['read_at'], isNotNull);
      expect(
        find.descendant(of: badge, matching: find.text('1')),
        findsOneWidget,
      );

      await tester.tap(
        find.byKey(const ValueKey('notifications-mark-all-read')),
      );
      await tester.pumpAndSettle();

      expect(tester.widget<Badge>(badge).isLabelVisible, isFalse);
      expect(find.text('Tandai semua dibaca'), findsNothing);
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets('polling adds new backend notifications to the badge', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(const MaterialApp(home: DasborPage()));
    await tester.pumpAndSettle();

    final badge = find.byKey(const ValueKey('dashboard-notification-badge'));
    expect(
      find.descendant(of: badge, matching: find.text('2')),
      findsOneWidget,
    );

    testNotifications.insert(0, {
      'id': 30,
      'id_number': '2021101001',
      'type': 'pending',
      'title': 'Peminjaman Baru',
      'message': 'Tripod Kamera diajukan dan menunggu persetujuan.',
      'loan_id': 12,
      'read_at': null,
      'created_at': '2026-10-30T12:30:00.000000Z',
    });

    await tester.pump(
      NotificationCenter.pollInterval + const Duration(seconds: 1),
    );
    await tester.pumpAndSettle();

    expect(
      find.descendant(of: badge, matching: find.text('3')),
      findsOneWidget,
    );
    expect(tester.takeException(), isNull);
  });

  testWidgets('dashboard displays live loan stats, recent activity, and supports cancelling', (
    WidgetTester tester,
  ) async {
    tester.view.physicalSize = const Size(400, 1100);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(const MaterialApp(home: DasborPage()));
    await tester.pumpAndSettle();

    expect(
      find.descendant(
        of: find.byKey(const ValueKey('stat-in-progress')),
        matching: find.text('3'),
      ),
      findsOneWidget,
    );
    expect(
      find.descendant(
        of: find.byKey(const ValueKey('stat-completed')),
        matching: find.text('2'),
      ),
      findsOneWidget,
    );

    expect(find.text('Kamera Sony A6400'), findsWidgets);
    expect(find.text('Sesi foto dokumentasi'), findsOneWidget);

    final year = DateTime.now().year;
    await tester.tap(
      find.byKey(ValueKey('dashboard-activity-REQ-$year-011')),
    );
    await tester.pumpAndSettle();

    expect(find.text('Alur Persetujuan'), findsOneWidget);
    await tester.tap(
      find.byKey(ValueKey('dashboard-cancel-REQ-$year-011')),
    );
    await tester.pumpAndSettle();

    expect(find.text('Batalkan pengajuan?'), findsOneWidget);
    await tester.tap(find.text('Ya, batalkan'));
    await tester.pumpAndSettle();

    expect(find.text('Pengajuan REQ-$year-011 dibatalkan.'), findsOneWidget);
    expect(
      find.descendant(
        of: find.byKey(const ValueKey('stat-in-progress')),
        matching: find.text('2'),
      ),
      findsOneWidget,
    );
    expect(tester.takeException(), isNull);
  });

  testWidgets('login shows descriptive failure reason when credentials fail', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(const MaterialApp(home: LoginPage()));

    await tester.enterText(find.byType(TextFormField).at(0), '2021101001');
    await tester.enterText(find.byType(TextFormField).at(1), 'salah123');
    await tester.tap(find.widgetWithText(ElevatedButton, 'Masuk ke Akun'));
    await tester.pumpAndSettle();

    expect(find.byKey(const ValueKey('login-error-banner')), findsOneWidget);
    expect(find.text('Gagal Masuk'), findsOneWidget);
    expect(
      find.textContaining('Nomor Induk atau kata sandi salah'),
      findsOneWidget,
    );
  });

  testWidgets(
    'login shows field-specific errors for unknown user and wrong password',
    (WidgetTester tester) async {
      ApiClient.instance.httpClient = MockClient((request) async {
        if (request.url.path.endsWith('/login')) {
          final body = jsonDecode(request.body) as Map<String, dynamic>;
          if (body['id_number'] == '9999999999') {
            return http.Response(
              jsonEncode({
                'message': 'Nomor induk tidak ditemukan.',
                'errors': {
                  'id_number': ['Nomor induk tidak ditemukan.'],
                },
              }),
              401,
              headers: {'content-type': 'application/json'},
            );
          }
          return http.Response(
            jsonEncode({
              'message': 'Kata sandi salah.',
              'errors': {
                'password': ['Kata sandi salah.'],
              },
            }),
            401,
            headers: {'content-type': 'application/json'},
          );
        }
        return http.Response('{}', 404);
      });

      await tester.pumpWidget(const MaterialApp(home: LoginPage()));

      await tester.enterText(find.byType(TextFormField).at(0), '9999999999');
      await tester.enterText(find.byType(TextFormField).at(1), 'secret123');
      await tester.tap(find.widgetWithText(ElevatedButton, 'Masuk ke Akun'));
      await tester.pumpAndSettle();

      expect(find.text('Nomor induk tidak ditemukan.'), findsOneWidget);
      expect(find.byKey(const ValueKey('login-error-banner')), findsNothing);

      await tester.enterText(find.byType(TextFormField).at(0), '2021101001');
      await tester.enterText(find.byType(TextFormField).at(1), 'wrongpass');
      await tester.tap(find.widgetWithText(ElevatedButton, 'Masuk ke Akun'));
      await tester.pumpAndSettle();

      expect(find.text('Kata sandi salah.'), findsOneWidget);
      expect(find.byKey(const ValueKey('login-error-banner')), findsNothing);
    },
  );

  testWidgets('dashboard displays consistent icons on loan stats and activity cards', (
    WidgetTester tester,
  ) async {
    tester.view.physicalSize = const Size(400, 1100);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(const MaterialApp(home: DasborPage()));
    await tester.pumpAndSettle();

    expect(
      find.descendant(
        of: find.byKey(const ValueKey('stat-in-progress')),
        matching: find.byIcon(AppIcons.statusPending),
      ),
      findsOneWidget,
    );
    expect(
      find.descendant(
        of: find.byKey(const ValueKey('stat-completed')),
        matching: find.byIcon(AppIcons.statusCompleted),
      ),
      findsOneWidget,
    );
    final year = DateTime.now().year;
    expect(
      find.descendant(
        of: find.byKey(ValueKey('dashboard-activity-REQ-$year-011')),
        matching: find.byIcon(AppIcons.equipment),
      ),
      findsOneWidget,
    );
    expect(
      find.descendant(
        of: find.byKey(ValueKey('dashboard-activity-REQ-$year-010')),
        matching: find.byIcon(AppIcons.room),
      ),
      findsOneWidget,
    );
  });

  testWidgets('search and history headers expose profile menu with login switch and sign out', (
    WidgetTester tester,
  ) async {
    tester.view.physicalSize = const Size(400, 1000);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(const MaterialApp(home: DasborPage()));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Pencarian'));
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('header-profile-menu')), findsWidgets);

    await tester.tap(find.text('Riwayat'));
    await tester.pumpAndSettle();
    expect(find.text('Riwayat Peminjaman'), findsOneWidget);

    await tester.tap(find.byKey(const ValueKey('header-profile-menu')).last);
    await tester.pumpAndSettle();

    expect(find.text('Lihat Profil'), findsOneWidget);
    expect(find.text('Keluar (Sign Out)'), findsOneWidget);

    await tester.tap(find.text('Keluar (Sign Out)'));
    await tester.pumpAndSettle();
    expect(find.text('Keluar dari akun?'), findsOneWidget);
    await tester.tap(find.text('Ya, keluar'));
    await tester.pumpAndSettle();
    expect(find.text('Selamat datang kembali!'), findsOneWidget);
  });

  test('ApiClient tries USB localhost first and falls back to emulator host', () async {
    final visitedHosts = <String>[];
    ApiClient.instance.resetForTesting();
    ApiClient.instance.httpClient = MockClient((request) async {
      visitedHosts.add(request.url.host);
      if (request.url.host == '127.0.0.1') {
        throw http.ClientException('Connection refused', request.url);
      }
      return http.Response(jsonEncode({'ok': true}), 200);
    });

    final res = await ApiClient.instance.get('/public-stats');
    expect(res, {'ok': true});
    expect(visitedHosts, ['127.0.0.1', '10.0.2.2']);
    expect(ApiClient.baseUrl, 'http://10.0.2.2:8000/api/');
  });

  testWidgets('login and register render enlarged logo and gedung background cleanly', (
    WidgetTester tester,
  ) async {
    bool hasAsset(Image img, String assetName) {
      var provider = img.image;
      if (provider is ResizeImage) {
        provider = provider.imageProvider;
      }
      return provider is AssetImage && provider.assetName == assetName;
    }

    tester.view.physicalSize = const Size(360, 640);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(MaterialApp(theme: AppTheme.light(), home: const LoginPage()));
    await tester.pumpAndSettle();

    expect(find.text('SPARA • Politeknik Negeri Batam'), findsNothing);
    expect(find.text('Akses Peminjaman Kampus'), findsNothing);
    expect(
      tester
          .widgetList<Image>(find.byType(Image))
          .where((img) => hasAsset(img, 'lib/assets/images/gedung.jpg')),
      isNotEmpty,
    );
    final loginLogos = tester
        .widgetList<SparaLogo>(find.byType(SparaLogo))
        .toList();
    expect(loginLogos, isNotEmpty);
    expect(
      loginLogos.first.assetPath,
      'lib/assets/images/logo_new/logo_samping_terang.svg',
    );
    expect(loginLogos.first.size, inInclusiveRange(40, 54));
    expect(find.byType(SvgPicture), findsOneWidget);
    expect(tester.takeException(), isNull);

    await tester.pumpWidget(MaterialApp(theme: AppTheme.light(), home: const RegisterPage()));
    await tester.pumpAndSettle();

    expect(find.text('SPARA • Politeknik Negeri Batam'), findsNothing);
    expect(
      tester
          .widgetList<Image>(find.byType(Image))
          .where((img) => hasAsset(img, 'lib/assets/images/gedung.jpg')),
      isNotEmpty,
    );
    final registerLogos = tester
        .widgetList<SparaLogo>(find.byType(SparaLogo))
        .toList();
    expect(registerLogos, isNotEmpty);
    expect(
      registerLogos.first.assetPath,
      'lib/assets/images/logo_new/logo_samping_terang.svg',
    );
    expect(find.byType(SvgPicture), findsOneWidget);
    expect(tester.takeException(), isNull);

    await tester.pumpWidget(MaterialApp(theme: AppTheme.light(), home: const OnboardingPage()));
    await tester.pumpAndSettle();
    final onboardingLogos = tester
        .widgetList<SparaLogo>(find.byType(SparaLogo))
        .map((logo) => logo.assetPath)
        .toList();
    expect(onboardingLogos, [
      'lib/assets/images/logo_new/logo_samping_gelap.svg',
      'lib/assets/images/logo_new/logo_samping_terang.svg',
    ]);
    expect(find.byType(SvgPicture), findsNWidgets(2));
    expect(tester.takeException(), isNull);
  });

  test('AppTheme enforces Poppins font across text roles', () {
    final theme = AppTheme.light();
    expect(theme.textTheme.bodyMedium?.fontFamily, contains('Poppins'));
    expect(theme.textTheme.titleLarge?.fontFamily, contains('Poppins'));
    expect(theme.textTheme.labelLarge?.fontFamily, contains('Poppins'));
    expect(theme.primaryTextTheme.bodyMedium?.fontFamily, contains('Poppins'));
    expect(theme.dialogTheme.titleTextStyle?.fontFamily, contains('Poppins'));
    expect(theme.snackBarTheme.contentTextStyle?.fontFamily, contains('Poppins'));
  });

  test('ApiClient triggers onUnauthorized only for authenticated 401 responses', () async {
    var unauthorizedCalls = 0;
    ApiClient.instance.resetForTesting();
    ApiClient.instance.onUnauthorized = () => unauthorizedCalls++;
    ApiClient.instance.httpClient = MockClient((request) async {
      return http.Response(jsonEncode({'message': 'Unauthorized'}), 401);
    });

    // Unauthenticated login 401 should NOT trigger global session clear.
    await expectLater(
      ApiClient.instance.post('/login', {'id_number': '1', 'password': 'x'}),
      throwsA(isA<ApiException>()),
    );
    expect(unauthorizedCalls, 0);

    // Authenticated 401 should trigger onUnauthorized.
    ApiClient.instance.setToken('expired-jwt-token');
    await expectLater(
      ApiClient.instance.get('/me'),
      throwsA(isA<ApiException>()),
    );
    expect(unauthorizedCalls, 1);
  });

  testWidgets('splash page shows logo_bawah_terang and routes by install/session state', (
    WidgetTester tester,
  ) async {
    // 1. Fresh install -> OnboardingPage
    SharedPreferences.setMockInitialValues({});
    Session.instance.resetForTesting();

    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light(),
        home: const SplashPage(duration: Duration(milliseconds: 50)),
      ),
    );
    expect(find.byKey(const ValueKey('splash-logo')), findsOneWidget);

    await tester.pump(const Duration(milliseconds: 100));
    await tester.pumpAndSettle();
    expect(find.byType(OnboardingPage), findsOneWidget);

    // Completing/skipping onboarding marks it as seen -> goes to LoginPage.
    await tester.tap(find.text('Lewati'));
    await tester.pumpAndSettle();
    expect(find.byType(LoginPage), findsOneWidget);
    expect(Session.instance.hasSeenOnboarding, isTrue);

    // 2. Re-launch after onboarding (not logged in) -> LoginPage directly.
    Session.instance.resetForTesting();
    await tester.pumpWidget(
      MaterialApp(
        key: const ValueKey('splash-app-2'),
        theme: AppTheme.light(),
        home: const SplashPage(duration: Duration(milliseconds: 50)),
      ),
    );
    await tester.pump(const Duration(milliseconds: 100));
    await tester.pumpAndSettle();
    expect(find.byType(LoginPage), findsOneWidget);

    // 3. Re-launch with active session -> DasborPage directly (and stays after logout -> LoginPage).
    await setUpTestApi();
    await tester.pumpWidget(
      MaterialApp(
        key: const ValueKey('splash-app-3'),
        theme: AppTheme.light(),
        home: const SplashPage(duration: Duration(milliseconds: 50)),
      ),
    );
    await tester.pump(const Duration(milliseconds: 100));
    await tester.pumpAndSettle();
    expect(find.byType(DasborPage), findsOneWidget);

    await Session.instance.clear();
    expect(Session.instance.hasSeenOnboarding, isTrue);
    expect(tester.takeException(), isNull);
  });

  testWidgets('dashboard recommendation switch filters all, rooms, and equipment', (
    WidgetTester tester,
  ) async {
    tester.view.physicalSize = const Size(400, 1200);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(const MaterialApp(home: DasborPage()));
    await tester.pumpAndSettle();

    expect(
      find.byKey(const ValueKey('recommendation-filter-semua')),
      findsNothing,
    );
    expect(
      find.byKey(const ValueKey('recommendation-filter-ruangan')),
      findsOneWidget,
    );
    expect(
      find.byKey(const ValueKey('recommendation-filter-alat')),
      findsOneWidget,
    );

    // Default shows all available facilities (4 rooms + 4 equipment = 8 items).
    expect(find.textContaining('8 fasilitas'), findsOneWidget);

    final scrollable = find.descendant(
      of: find.byType(RefreshIndicator),
      matching: find.byType(Scrollable),
    );
    await tester.scrollUntilVisible(
      find.byKey(const ValueKey('recommendation-filter-ruangan')),
      300,
      scrollable: scrollable,
    );
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('recommendation-filter-ruangan')));
    await tester.pumpAndSettle();
    expect(find.textContaining('4 fasilitas'), findsOneWidget);

    // Tapping the active filter again clears it back to all facilities.
    await tester.tap(find.byKey(const ValueKey('recommendation-filter-ruangan')));
    await tester.pumpAndSettle();
    expect(find.textContaining('8 fasilitas'), findsOneWidget);

    await tester.tap(find.byKey(const ValueKey('recommendation-filter-alat')));
    await tester.pumpAndSettle();
    expect(find.textContaining('4 fasilitas'), findsOneWidget);
    expect(find.text('Proyektor Epson 4K'), findsOneWidget);

    await tester.tap(find.byKey(const ValueKey('recommendation-filter-alat')));
    await tester.pumpAndSettle();
    expect(find.textContaining('8 fasilitas'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('search filter shows room subfilters only when Ruangan is selected', (
    WidgetTester tester,
  ) async {
    tester.view.physicalSize = const Size(430, 932);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(
      MaterialApp(
        home: FacilitySearchPage(onFacilitySelected: (_) async {}),
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const ValueKey('open-search-filter')));
    await tester.pumpAndSettle();

    expect(find.text('Kategori'), findsOneWidget);
    expect(find.text('Status'), findsNothing);
    expect(find.text('Gedung'), findsNothing);

    await tester.tap(find.text('Ruangan').last);
    await tester.pumpAndSettle();

    expect(find.text('Gedung'), findsOneWidget);
    expect(find.text('Lantai'), findsOneWidget);
    expect(find.text('Fasilitas Utama Ruangan'), findsOneWidget);

    await tester.tap(find.text('Peralatan').last);
    await tester.pumpAndSettle();

    expect(find.text('Gedung'), findsNothing);
    expect(find.text('Lantai'), findsNothing);
    expect(find.text('Fasilitas Utama Ruangan'), findsNothing);

    await tester.tap(find.text('Terapkan filter'));
    await tester.pumpAndSettle();

    expect(find.text('Proyektor Epson 4K'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
