import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

// ============================================================
//  VitaCare Hospital - Hospital Management (Flutter Web)
//  Doctors : add / edit / delete  + patient count per doctor
//  Patients: register / edit / delete
//  Accounts: sign in / sign up
// ============================================================

const brandName = 'VitaCare';
const brandFull = 'VitaCare Hospital';

// true  => the app opens on the Sign in page
// false => the app opens on the Home page
const startOnLogin = false;

void main() => runApp(const VitaCareApp());

// ---------------- Colors ----------------
class C {
  static const primary = Color(0xFF0A33FF);
  static const primaryDark = Color(0xFF0A22C4);
  static const navy = Color(0xFF22328F);
  static const soft = Color(0xFFE8EDFF);
  static const text = Color(0xFF3A3A3A);
  static const muted = Color(0xFF8E8E8E);
  static const bg = Color(0xFFCDDAFF);
  static const card = Color(0xFFF9F9F9);
  static const danger = Color(0xFFD9534F);
}

// ---------------- Images (put your photos in assets/images/) ----------------
class Img {
  static const nurse = 'assets/images/hero_nurse.jpg';
  static const emergency = 'assets/images/emergency_corridor.jpg';
  static const surgery = 'assets/images/surgery.jpg';
  static const exterior = 'assets/images/hospital_exterior.jpg';
}

// ---------------- Models ----------------
class Doctor {
  int id;
  String name;
  String specialty;
  String phone;
  int experience;
  Doctor({
    required this.id,
    required this.name,
    required this.specialty,
    required this.phone,
    required this.experience,
  });
}

class Patient {
  int id;
  String name;
  int age;
  String gender;
  String phone;
  int? doctorId;
  String notes;
  Patient({
    required this.id,
    required this.name,
    required this.age,
    required this.gender,
    required this.phone,
    required this.doctorId,
    this.notes = '',
  });
}

class Dept {
  final String name;
  final IconData icon;
  const Dept(this.name, this.icon);
}

const departments = <Dept>[
  Dept('Emergency', Icons.emergency_rounded),
  Dept('Pediatrics', Icons.child_care_rounded),
  Dept('Cardiology', Icons.monitor_heart_rounded),
  Dept('Orthopedics', Icons.accessibility_new_rounded),
  Dept('Ophthalmology', Icons.visibility_rounded),
  Dept('Dermatology', Icons.healing_rounded),
];

IconData deptIcon(String name) =>
    departments.firstWhere((d) => d.name == name, orElse: () => departments[0]).icon;

class Svc {
  final String name;
  final String desc;
  final IconData icon;
  final String asset;
  final Alignment align;
  const Svc(this.name, this.desc, this.icon, this.asset, this.align);
}

const services = <Svc>[
  Svc('Emergency Care', 'Round-the-clock emergency response with rapid triage and critical care teams.',
      Icons.emergency_rounded, Img.emergency, Alignment.center),
  Svc('Specialized Surgery', 'Modern operating rooms and experienced surgeons for precise, safe procedures.',
      Icons.local_hospital_rounded, Img.surgery, Alignment.center),
  Svc('Patient Care', 'Compassionate inpatient care with continuous monitoring and dedicated nurses.',
      Icons.favorite_rounded, Img.nurse, Alignment(0.4, -0.4)),
];

// ---------------- Store (in-memory data) ----------------
class Store extends ChangeNotifier {
  final List<Doctor> doctors = [];
  final List<Patient> patients = [];
  int _did = 1, _pid = 1;

  Store() {
    addDoctor(Doctor(id: 0, name: 'Dr. Ahmad Hassan', specialty: 'Orthopedics', phone: '0933111222', experience: 15));
    addDoctor(Doctor(id: 0, name: 'Dr. Layla Mansour', specialty: 'Pediatrics', phone: '0944222333', experience: 9));
    addDoctor(Doctor(id: 0, name: 'Dr. Samer Khalil', specialty: 'Cardiology', phone: '0955333444', experience: 20));
    addDoctor(Doctor(id: 0, name: 'Dr. Rana Issa', specialty: 'Dermatology', phone: '0966444555', experience: 7));
    addDoctor(Doctor(id: 0, name: 'Dr. Karim Nasser', specialty: 'Emergency', phone: '0977555666', experience: 11));

    final names = [
      'Mohammad Ali', 'Sara Youssef', 'Khaled Omar', 'Huda Salem', 'Yasser Hamdan',
      'Rima Fouad', 'Omar Shami', 'Nour Eddin', 'Lina Bakr', 'Tarek Zeidan'
    ];
    for (var i = 0; i < names.length; i++) {
      addPatient(Patient(
        id: 0,
        name: names[i],
        age: 8 + i * 6,
        gender: i.isEven ? 'Male' : 'Female',
        phone: '09${30000000 + i * 1111}',
        doctorId: i < 5 ? doctors[0].id : doctors[(i % 4) + 1].id, // orthopedics doctor has 5 patients
      ));
    }
  }

  void addDoctor(Doctor d) {
    d.id = _did++;
    doctors.add(d);
    notifyListeners();
  }

  void updateDoctor(Doctor d) => notifyListeners();

  void deleteDoctor(int id) {
    doctors.removeWhere((d) => d.id == id);
    for (final p in patients) {
      if (p.doctorId == id) p.doctorId = null;
    }
    notifyListeners();
  }

  void addPatient(Patient p) {
    p.id = _pid++;
    patients.add(p);
    notifyListeners();
  }

  void updatePatient(Patient p) => notifyListeners();

  void deletePatient(int id) {
    patients.removeWhere((p) => p.id == id);
    notifyListeners();
  }

  int patientCount(int doctorId) => patients.where((p) => p.doctorId == doctorId).length;
  int doctorCountIn(String dept) => doctors.where((d) => d.specialty == dept).length;
  Doctor? doctorById(int? id) {
    for (final d in doctors) {
      if (d.id == id) return d;
    }
    return null;
  }
}

final store = Store();

// ---------------- Accounts ----------------
class Auth extends ChangeNotifier {
  // Demo account: admin / 1234 (in-memory only)
  final Map<String, String> users = {'admin': '1234'};
  String? current;

  bool login(String u, String p) {
    final name = u.trim().toLowerCase();
    if (users[name] != null && users[name] == p) {
      current = name;
      notifyListeners();
      return true;
    }
    return false;
  }

  String? register(String u, String p) {
    final name = u.trim().toLowerCase();
    if (users.containsKey(name)) return 'This username is already taken';
    users[name] = p;
    return null;
  }

  void logout() {
    current = null;
    notifyListeners();
  }
}

final auth = Auth();

// ---------------- Navigation ----------------
enum AppPage { home, services, doctors, patients, about, contact, auth }

class _NavEntry {
  final AppPage page;
  final String? dept, service;
  final bool signup;
  const _NavEntry(this.page, this.dept, this.service, this.signup);
}

class Nav extends ChangeNotifier {
  AppPage page = startOnLogin ? AppPage.auth : AppPage.home;
  String? dept;
  String? service;
  bool signup = false;

  // Pages visited before the current one (used by the Back button)
  final List<_NavEntry> _history = [];
  bool get canBack => _history.isNotEmpty;

  // fresh: true  => clear the history (used after sign in / sign out)
  void go(AppPage p, {String? dept, String? service, bool signup = false, bool fresh = false}) {
    if (fresh) {
      _history.clear();
    } else if (!(p == page && dept == this.dept && service == this.service && signup == this.signup)) {
      _history.add(_NavEntry(page, this.dept, this.service, this.signup));
    }
    page = p;
    this.dept = dept;
    this.service = service;
    this.signup = signup;
    notifyListeners();
  }

  void back() {
    if (_history.isEmpty) return;
    final e = _history.removeLast();
    page = e.page;
    dept = e.dept;
    service = e.service;
    signup = e.signup;
    notifyListeners();
  }
}

final nav = Nav();

// ---------------- Theme ----------------
ThemeData appTheme() {
  final base = ThemeData(
    useMaterial3: true,
    colorScheme: ColorScheme.fromSeed(seedColor: C.primary),
    scaffoldBackgroundColor: C.bg,
  );
  return base.copyWith(
    textTheme: GoogleFonts.poppinsTextTheme(base.textTheme).apply(bodyColor: C.text, displayColor: C.text),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: Colors.white,
      border: OutlineInputBorder(borderRadius: BorderRadius.circular(14), borderSide: BorderSide.none),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: BorderSide(color: C.primary.withOpacity(0.15)),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: const BorderSide(color: C.primary, width: 1.6),
      ),
      contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
    ),
  );
}

class VitaCareApp extends StatelessWidget {
  const VitaCareApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: brandFull,
      debugShowCheckedModeBanner: false,
      theme: appTheme(),
      home: const Shell(),
    );
  }
}

// ---------------- Shared widgets ----------------
class GlassCard extends StatelessWidget {
  final Widget child;
  final EdgeInsets padding;
  final double radius;
  final VoidCallback? onTap;
  final Color? border;
  const GlassCard({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(16),
    this.radius = 22,
    this.onTap,
    this.border,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(radius),
        border: Border.all(color: border ?? Colors.transparent, width: 1.6),
        boxShadow: [BoxShadow(color: C.primary.withOpacity(0.08), blurRadius: 22, offset: const Offset(0, 8))],
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(radius),
          onTap: onTap,
          child: Padding(padding: padding, child: child),
        ),
      ),
    );
  }
}

class PrimaryButton extends StatelessWidget {
  final String label;
  final IconData? icon;
  final VoidCallback onPressed;
  const PrimaryButton({super.key, required this.label, required this.onPressed, this.icon});

  @override
  Widget build(BuildContext context) {
    return ElevatedButton.icon(
      onPressed: onPressed,
      icon: Icon(icon ?? Icons.check, size: 20),
      label: Text(label, style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 15)),
      style: ElevatedButton.styleFrom(
        backgroundColor: C.primary,
        foregroundColor: Colors.white,
        elevation: 0,
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 18),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      ),
    );
  }
}

Widget fieldIcon(IconData icon) => Padding(
      padding: const EdgeInsetsDirectional.only(start: 8, end: 4),
      child: Container(
        width: 36,
        height: 36,
        decoration: BoxDecoration(color: C.primary.withOpacity(0.1), borderRadius: BorderRadius.circular(12)),
        child: Icon(icon, size: 20, color: C.primary),
      ),
    );

void toast(BuildContext c, String msg) {
  ScaffoldMessenger.of(c).showSnackBar(SnackBar(
    content: Text(msg),
    behavior: SnackBarBehavior.floating,
    backgroundColor: C.navy,
  ));
}

Future<bool> confirm(BuildContext c, String msg) async {
  final r = await showDialog<bool>(
    context: c,
    builder: (_) => AlertDialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(22)),
      title: const Text('Confirm delete'),
      content: Text(msg),
      actions: [
        TextButton(onPressed: () => Navigator.pop(c, false), child: const Text('Cancel')),
        FilledButton(
          style: FilledButton.styleFrom(backgroundColor: C.danger),
          onPressed: () => Navigator.pop(c, true),
          child: const Text('Delete'),
        ),
      ],
    ),
  );
  return r ?? false;
}

class SectionTitle extends StatelessWidget {
  final String text;
  final String? sub;
  const SectionTitle(this.text, {super.key, this.sub});
  @override
  Widget build(BuildContext context) => Column(children: [
        Text(text,
            textAlign: TextAlign.center,
            style: const TextStyle(fontSize: 32, fontWeight: FontWeight.w700, color: C.navy)),
        if (sub != null) ...[
          const SizedBox(height: 6),
          Text(sub!, textAlign: TextAlign.center, style: const TextStyle(color: C.muted, fontSize: 15)),
        ],
      ]);
}

// ---------------- Photos (with graceful fallback) ----------------
class PhotoFill extends StatelessWidget {
  final String asset;
  final IconData icon;
  final Alignment align;
  final BoxFit fit;
  const PhotoFill({super.key, required this.asset, required this.icon, this.align = Alignment.center, this.fit = BoxFit.cover});

  @override
  Widget build(BuildContext context) {
    return Image.asset(
      asset,
      fit: fit,
      alignment: align,
      errorBuilder: (_, __, ___) => Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topRight,
            end: Alignment.bottomLeft,
            colors: [Color(0xFFDCE4FF), Color(0xFF8FA6FF)],
          ),
        ),
        child: Center(child: Icon(icon, size: 56, color: Colors.white.withOpacity(0.95))),
      ),
    );
  }
}

class AiImage extends StatelessWidget {
  final String asset;
  final IconData icon;
  final double height;
  final double radius;
  final Alignment align;
  const AiImage({
    super.key,
    required this.asset,
    required this.icon,
    this.height = 140,
    this.radius = 18,
    this.align = Alignment.center,
  });

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(radius),
      child: SizedBox(
        height: height,
        width: double.infinity,
        child: PhotoFill(asset: asset, icon: icon, align: align),
      ),
    );
  }
}

class PhotoTile extends StatefulWidget {
  final String asset;
  final IconData icon;
  final String caption;
  final double width, height;
  final Alignment align;
  const PhotoTile({
    super.key,
    required this.asset,
    required this.icon,
    required this.caption,
    this.width = 270,
    this.height = 360,
    this.align = Alignment.center,
  });

  @override
  State<PhotoTile> createState() => _PhotoTileState();
}

class _PhotoTileState extends State<PhotoTile> {
  bool hover = false;

  @override
  Widget build(BuildContext context) {
    return MouseRegion(
      cursor: SystemMouseCursors.click,
      onEnter: (_) => setState(() => hover = true),
      onExit: (_) => setState(() => hover = false),
      child: GestureDetector(
        onTap: () => showLightbox(context, widget.asset, widget.icon),
        child: Container(
          width: widget.width,
          height: widget.height,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(28),
            boxShadow: [BoxShadow(color: C.navy.withOpacity(hover ? 0.28 : 0.14), blurRadius: hover ? 30 : 20, offset: const Offset(0, 14))],
          ),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(28),
            child: Stack(fit: StackFit.expand, children: [
              AnimatedScale(
                scale: hover ? 1.07 : 1,
                duration: const Duration(milliseconds: 350),
                curve: Curves.easeOut,
                child: PhotoFill(asset: widget.asset, icon: widget.icon, align: widget.align),
              ),
              DecoratedBox(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [Colors.transparent, C.navy.withOpacity(0.78)],
                    stops: const [0.5, 1],
                  ),
                ),
              ),
              Positioned(
                left: 18,
                right: 18,
                bottom: 18,
                child: Text(widget.caption,
                    style: const TextStyle(color: Colors.white, fontSize: 17, fontWeight: FontWeight.w600)),
              ),
              Positioned(
                top: 14,
                right: 14,
                child: AnimatedOpacity(
                  opacity: hover ? 1 : 0,
                  duration: const Duration(milliseconds: 200),
                  child: Container(
                    padding: const EdgeInsets.all(8),
                    decoration: const BoxDecoration(color: Colors.white, shape: BoxShape.circle),
                    child: const Icon(Icons.open_in_full_rounded, size: 16, color: C.primary),
                  ),
                ),
              ),
            ]),
          ),
        ),
      ),
    );
  }
}

void showLightbox(BuildContext context, String asset, IconData icon) {
  showDialog(
    context: context,
    builder: (ctx) => Dialog(
      backgroundColor: Colors.transparent,
      insetPadding: const EdgeInsets.all(24),
      child: Stack(children: [
        InteractiveViewer(
          child: ClipRRect(
            borderRadius: BorderRadius.circular(26),
            child: PhotoFill(asset: asset, icon: icon, fit: BoxFit.contain),
          ),
        ),
        Positioned(
          top: 8,
          right: 8,
          child: IconButton.filled(
            style: IconButton.styleFrom(backgroundColor: Colors.white, foregroundColor: C.navy),
            onPressed: () => Navigator.pop(ctx),
            icon: const Icon(Icons.close_rounded),
          ),
        ),
      ]),
    ),
  );
}

// ---------------- Decorative capsule ----------------
class Capsule extends StatelessWidget {
  final double w, h, angle;
  final Color a, b;
  const Capsule({super.key, required this.w, required this.h, required this.angle, required this.a, required this.b});

  @override
  Widget build(BuildContext context) {
    return Transform.rotate(
      angle: angle,
      child: Container(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(h / 2),
          boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.12), blurRadius: 24, offset: const Offset(0, 12))],
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(h / 2),
          child: SizedBox(
            width: w,
            height: h,
            child: Row(children: [
              Expanded(child: ColoredBox(color: a)),
              Expanded(child: ColoredBox(color: b)),
            ]),
          ),
        ),
      ),
    );
  }
}

// ============================================================
//  Shell
// ============================================================
// ---------------- Back button ----------------
class BackPill extends StatelessWidget {
  const BackPill({super.key});
  @override
  Widget build(BuildContext context) => Material(
        color: C.soft,
        borderRadius: BorderRadius.circular(30),
        child: InkWell(
          borderRadius: BorderRadius.circular(30),
          onTap: nav.back,
          child: const Padding(
            padding: EdgeInsets.fromLTRB(12, 10, 18, 10),
            child: Row(mainAxisSize: MainAxisSize.min, children: [
              Icon(Icons.arrow_back_rounded, size: 20, color: C.primary),
              SizedBox(width: 6),
              Text('Back', style: TextStyle(color: C.primary, fontWeight: FontWeight.w600)),
            ]),
          ),
        ),
      );
}

class Shell extends StatefulWidget {
  const Shell({super.key});
  @override
  State<Shell> createState() => _ShellState();
}

class _ShellState extends State<Shell> {
  final _sc = ScrollController();
  AppPage? _last;

  @override
  void initState() {
    super.initState();
    nav.addListener(_onNav);
  }

  void _onNav() {
    if (_last != nav.page && _sc.hasClients) _sc.jumpTo(0);
    _last = nav.page;
  }

  @override
  void dispose() {
    nav.removeListener(_onNav);
    _sc.dispose();
    super.dispose();
  }

  Widget _body() {
    switch (nav.page) {
      case AppPage.home:
        return const HomeSection();
      case AppPage.services:
        return const ServicesPage();
      case AppPage.doctors:
        return DoctorsPage(deptFilter: nav.dept);
      case AppPage.patients:
        return auth.current == null ? const NeedLogin() : const PatientsPage();
      case AppPage.about:
        return const AboutPage();
      case AppPage.contact:
        return const ContactPage();
      case AppPage.auth:
        return AuthPage(key: ValueKey(nav.signup), initialSignup: nav.signup);
    }
  }

  @override
  Widget build(BuildContext context) {
    final narrow = MediaQuery.of(context).size.width < 980;
    return Scaffold(
      body: Stack(
        children: [
          const Positioned.fill(child: ColoredBox(color: C.bg)),
          Positioned(
            top: -70,
            right: -60,
            child: Container(
              width: 190,
              height: 190,
              decoration: const BoxDecoration(
                shape: BoxShape.circle,
                gradient: RadialGradient(
                  center: Alignment(-0.3, -0.3),
                  colors: [Color(0xFF3B4CFF), Color(0xFF1B1FA8)],
                ),
              ),
            ),
          ),
          const Positioned(
            top: 160,
            left: -50,
            child: Capsule(w: 190, h: 76, angle: 0.75, a: Colors.white, b: Color(0xFFEDEDED)),
          ),
          const Positioned(
            top: 430,
            right: -14,
            child: Capsule(w: 140, h: 58, angle: -0.7, a: Colors.white, b: Color(0xFF2B3BE0)),
          ),
          SafeArea(
            child: ListenableBuilder(
              listenable: Listenable.merge([nav, store, auth]),
              builder: (context, _) => SingleChildScrollView(
                controller: _sc,
                padding: EdgeInsets.all(narrow ? 10 : 28),
                child: Center(
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 1250),
                    child: Container(
                      padding: EdgeInsets.symmetric(horizontal: narrow ? 18 : 56, vertical: narrow ? 18 : 30),
                      decoration: BoxDecoration(
                        color: C.card,
                        borderRadius: BorderRadius.circular(narrow ? 30 : 56),
                        boxShadow: [BoxShadow(color: C.navy.withOpacity(0.12), blurRadius: 40, offset: const Offset(0, 20))],
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          NavBar(narrow: narrow),
                          if (nav.canBack) ...[
                            const SizedBox(height: 16),
                            const Align(alignment: AlignmentDirectional.centerStart, child: BackPill()),
                            SizedBox(height: narrow ? 14 : 24),
                          ] else
                            SizedBox(height: narrow ? 28 : 56),
                          _body(),
                          const SizedBox(height: 40),
                          const Center(
                            child: Text('© $brandFull. All rights reserved.',
                                style: TextStyle(color: C.muted, fontSize: 12)),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// ============================================================
//  Top navigation bar
// ============================================================
class Logo extends StatelessWidget {
  const Logo({super.key});
  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: () => nav.go(AppPage.home),
      child: Text.rich(
        const TextSpan(children: [
          TextSpan(text: brandName, style: TextStyle(color: C.primary, fontWeight: FontWeight.w700)),
          TextSpan(text: ' Hospital', style: TextStyle(color: C.text, fontWeight: FontWeight.w400)),
        ]),
        style: const TextStyle(fontSize: 24),
      ),
    );
  }
}

class NavBar extends StatelessWidget {
  final bool narrow;
  const NavBar({super.key, required this.narrow});

  Widget _link(String t, AppPage p) {
    final on = nav.page == p;
    return TextButton(
      onPressed: () => nav.go(p),
      child: Text(t,
          style: TextStyle(
            fontSize: 15,
            fontWeight: on ? FontWeight.w600 : FontWeight.w500,
            color: on ? C.primary : C.text,
          )),
    );
  }

  Widget _servicesMenu() {
    final on = nav.page == AppPage.services;
    return PopupMenuButton<String>(
      tooltip: '',
      offset: const Offset(0, 40),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
      onSelected: (s) => nav.go(AppPage.services, service: s == '_all' ? null : s),
      itemBuilder: (_) => [
        const PopupMenuItem(value: '_all', child: Text('All Services')),
        ...services.map((s) => PopupMenuItem(value: s.name, child: Text(s.name))),
      ],
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        child: Row(mainAxisSize: MainAxisSize.min, children: [
          Text('Services',
              style: TextStyle(
                fontSize: 15,
                fontWeight: on ? FontWeight.w600 : FontWeight.w500,
                color: on ? C.primary : C.text,
              )),
          Icon(Icons.keyboard_arrow_down_rounded, size: 20, color: on ? C.primary : C.text),
        ]),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final logged = auth.current != null;

    if (narrow) {
      return Row(children: [
        const Logo(),
        const Spacer(),
        PopupMenuButton<String>(
          icon: const Icon(Icons.menu_rounded, color: C.navy),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
          onSelected: (v) {
            switch (v) {
              case 'home':
                nav.go(AppPage.home);
              case 'services':
                nav.go(AppPage.services);
              case 'doctors':
                nav.go(AppPage.doctors);
              case 'patients':
                nav.go(AppPage.patients);
              case 'about':
                nav.go(AppPage.about);
              case 'contact':
                nav.go(AppPage.contact);
              case 'signin':
                nav.go(AppPage.auth);
              case 'signup':
                nav.go(AppPage.auth, signup: true);
              case 'logout':
                auth.logout();
                nav.go(AppPage.home, fresh: true);
            }
          },
          itemBuilder: (_) => [
            const PopupMenuItem(value: 'home', child: Text('Home')),
            const PopupMenuItem(value: 'services', child: Text('Services')),
            const PopupMenuItem(value: 'doctors', child: Text('Doctors')),
            if (logged) const PopupMenuItem(value: 'patients', child: Text('Patients')),
            const PopupMenuItem(value: 'about', child: Text('About us')),
            const PopupMenuItem(value: 'contact', child: Text('Contact us')),
            const PopupMenuDivider(),
            if (!logged) ...const [
              PopupMenuItem(value: 'signin', child: Text('Sign in')),
              PopupMenuItem(value: 'signup', child: Text('Sign up')),
            ] else
              const PopupMenuItem(value: 'logout', child: Text('Sign out')),
          ],
        ),
      ]);
    }

    return Row(children: [
      const Logo(),
      const SizedBox(width: 44),
      _link('Home', AppPage.home),
      _servicesMenu(),
      _link('Doctors', AppPage.doctors),
      if (logged) _link('Patients', AppPage.patients),
      _link('About us', AppPage.about),
      _link('Contact us', AppPage.contact),
      const Spacer(),
      if (!logged) ...[
        ElevatedButton(
          onPressed: () => nav.go(AppPage.auth),
          style: ElevatedButton.styleFrom(
            backgroundColor: C.primary,
            foregroundColor: Colors.white,
            elevation: 0,
            padding: const EdgeInsets.symmetric(horizontal: 30, vertical: 18),
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
          ),
          child: const Text('Sign in', style: TextStyle(fontWeight: FontWeight.w600)),
        ),
        const SizedBox(width: 12),
        OutlinedButton(
          onPressed: () => nav.go(AppPage.auth, signup: true),
          style: OutlinedButton.styleFrom(
            foregroundColor: C.primary,
            side: const BorderSide(color: C.primary, width: 1.5),
            padding: const EdgeInsets.symmetric(horizontal: 30, vertical: 18),
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
          ),
          child: const Text('Sign up', style: TextStyle(fontWeight: FontWeight.w600)),
        ),
      ] else ...[
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
          decoration: BoxDecoration(color: C.soft, borderRadius: BorderRadius.circular(30)),
          child: Row(mainAxisSize: MainAxisSize.min, children: [
            const Icon(Icons.account_circle_rounded, color: C.primary),
            const SizedBox(width: 6),
            Text(auth.current!, style: const TextStyle(fontWeight: FontWeight.w600, color: C.navy)),
          ]),
        ),
        const SizedBox(width: 12),
        OutlinedButton.icon(
          onPressed: () {
            auth.logout();
            nav.go(AppPage.home, fresh: true);
          },
          icon: const Icon(Icons.logout_rounded, size: 18),
          label: const Text('Sign out', style: TextStyle(fontWeight: FontWeight.w600)),
          style: OutlinedButton.styleFrom(
            foregroundColor: C.danger,
            side: const BorderSide(color: C.danger, width: 1.5),
            padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 18),
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
          ),
        ),
      ],
    ]);
  }
}

// ============================================================
//  Home
// ============================================================
class HomeSection extends StatelessWidget {
  const HomeSection({super.key});

  @override
  Widget build(BuildContext context) {
    final wide = MediaQuery.of(context).size.width >= 980;

    final text = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('We care',
            style: TextStyle(fontSize: wide ? 64 : 42, height: 1.2, fontWeight: FontWeight.w700, color: C.primary)),
        Text('about your health',
            style: TextStyle(fontSize: wide ? 48 : 32, height: 1.25, fontWeight: FontWeight.w600, color: C.text)),
        const SizedBox(height: 22),
        const Text(
          'Good health is the state of mental, physical and social well being and it does not just mean absence of diseases.',
          style: TextStyle(fontSize: 17, height: 1.8, color: C.muted),
        ),
        const SizedBox(height: 36),
        Wrap(spacing: 22, runSpacing: 16, crossAxisAlignment: WrapCrossAlignment.center, children: [
          ElevatedButton(
            onPressed: () => showBookingDialog(context),
            style: ElevatedButton.styleFrom(
              backgroundColor: C.primary,
              foregroundColor: Colors.white,
              elevation: 0,
              padding: const EdgeInsets.symmetric(horizontal: 30, vertical: 22),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
            ),
            child: const Row(mainAxisSize: MainAxisSize.min, children: [
              Text('Book an appointment', style: TextStyle(fontWeight: FontWeight.w500, fontSize: 16)),
              SizedBox(width: 14),
              Icon(Icons.arrow_forward_rounded),
            ]),
          ),
          InkWell(
            borderRadius: BorderRadius.circular(40),
            onTap: () => showVideoDialog(context),
            child: Row(mainAxisSize: MainAxisSize.min, children: [
              Container(
                width: 54,
                height: 54,
                padding: const EdgeInsets.all(5),
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: Colors.white,
                  border: Border.all(color: const Color(0xFFE2E2E2)),
                ),
                child: Container(
                  decoration: const BoxDecoration(shape: BoxShape.circle, color: C.primary),
                  child: const Icon(Icons.play_arrow_rounded, color: Colors.white),
                ),
              ),
              const SizedBox(width: 12),
              const Text('Watch videos', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w500)),
            ]),
          ),
        ]),
        if (auth.current == null) ...[
          const SizedBox(height: 34),
          Wrap(crossAxisAlignment: WrapCrossAlignment.center, children: [
            const Text('Become member of our hospital community? '),
            InkWell(
              onTap: () => nav.go(AppPage.auth, signup: true),
              child: const Text('Sign up', style: TextStyle(color: C.primary, fontWeight: FontWeight.w700)),
            ),
          ]),
        ],
      ],
    );

    return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      const HospitalBanner(),
      SizedBox(height: wide ? 80 : 50),
      if (wide)
        Row(crossAxisAlignment: CrossAxisAlignment.center, children: [
          Expanded(flex: 5, child: text),
          const SizedBox(width: 30),
          const Expanded(flex: 5, child: Center(child: HeroArt())),
        ])
      else ...[
        text,
        const SizedBox(height: 30),
        const Center(child: HeroArt()),
      ],
      const SizedBox(height: 70),
      const _StatsRow(),
      const SizedBox(height: 70),
      const SectionTitle('Our Departments', sub: 'Pick a department to see its doctors'),
      const SizedBox(height: 28),
      Wrap(
        spacing: 18,
        runSpacing: 18,
        alignment: WrapAlignment.center,
        children: departments
            .map((d) => SizedBox(
                  width: 190,
                  child: GlassCard(
                    onTap: () => nav.go(AppPage.doctors, dept: d.name),
                    padding: const EdgeInsets.symmetric(vertical: 24, horizontal: 12),
                    child: Column(children: [
                      Container(
                        width: 64,
                        height: 64,
                        decoration: const BoxDecoration(color: C.soft, shape: BoxShape.circle),
                        child: Icon(d.icon, size: 32, color: C.primary),
                      ),
                      const SizedBox(height: 12),
                      Text(d.name,
                          textAlign: TextAlign.center,
                          style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600, color: C.navy)),
                      const SizedBox(height: 2),
                      Text('${store.doctorCountIn(d.name)} doctors',
                          style: const TextStyle(color: C.muted, fontSize: 13)),
                    ]),
                  ),
                ))
            .toList(),
      ),
      const SizedBox(height: 70),
      const SectionTitle('Our Services', sub: 'Complete care with the highest standards'),
      const SizedBox(height: 28),
      const ServicesGrid(),
      const SizedBox(height: 70),
      const SectionTitle('Inside VitaCare', sub: 'A look at our facilities and care teams'),
      const SizedBox(height: 28),
      Wrap(
        spacing: 18,
        runSpacing: 18,
        alignment: WrapAlignment.center,
        children: const [
          PhotoTile(asset: Img.exterior, icon: Icons.apartment_rounded, caption: 'Modern facilities', height: 400),
          PhotoTile(asset: Img.surgery, icon: Icons.local_hospital_rounded, caption: 'Expert surgeons', height: 340),
          PhotoTile(asset: Img.emergency, icon: Icons.emergency_rounded, caption: '24/7 emergency care', height: 400),
          PhotoTile(
              asset: Img.nurse,
              icon: Icons.favorite_rounded,
              caption: 'Compassionate nursing',
              height: 340,
              align: Alignment(0.4, -0.3)),
        ],
      ),
      const SizedBox(height: 70),
      const SectionTitle('Our Doctors'),
      const SizedBox(height: 28),
      Wrap(
        spacing: 18,
        runSpacing: 18,
        alignment: WrapAlignment.center,
        children: store.doctors
            .take(4)
            .map((d) => SizedBox(width: 270, child: DoctorCard(doctor: d, readOnly: true)))
            .toList(),
      ),
      const SizedBox(height: 24),
      Center(
        child: PrimaryButton(
          label: 'View all doctors',
          icon: Icons.arrow_forward_rounded,
          onPressed: () => nav.go(AppPage.doctors),
        ),
      ),
    ]);
  }
}

// ---------------- First section: hospital photo + big hospital name ----------------
class _BannerChip extends StatelessWidget {
  final IconData icon;
  final String text;
  const _BannerChip(this.icon, this.text);
  @override
  Widget build(BuildContext context) => Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
        decoration: BoxDecoration(color: Colors.white.withOpacity(0.92), borderRadius: BorderRadius.circular(30)),
        child: Row(mainAxisSize: MainAxisSize.min, children: [
          Icon(icon, color: C.primary, size: 18),
          const SizedBox(width: 8),
          Text(text, style: const TextStyle(fontWeight: FontWeight.w600, color: C.navy, fontSize: 13)),
        ]),
      );
}

class HospitalBanner extends StatelessWidget {
  const HospitalBanner({super.key});

  @override
  Widget build(BuildContext context) {
    final wide = MediaQuery.of(context).size.width >= 980;
    return ClipRRect(
      borderRadius: BorderRadius.circular(40),
      child: SizedBox(
        height: wide ? 540 : 480,
        child: Stack(fit: StackFit.expand, children: [
          const PhotoFill(asset: Img.exterior, icon: Icons.apartment_rounded, align: Alignment(0, 0.1)),
          DecoratedBox(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.centerLeft,
                end: Alignment.centerRight,
                colors: [C.navy.withOpacity(0.93), C.navy.withOpacity(0.6), Colors.transparent],
                stops: const [0, 0.55, 1],
              ),
            ),
          ),
          Padding(
            padding: EdgeInsets.all(wide ? 56 : 26),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(brandName,
                    style: TextStyle(fontSize: wide ? 110 : 60, height: 1.0, fontWeight: FontWeight.w800, color: Colors.white)),
                Text('Hospital',
                    style: TextStyle(fontSize: wide ? 64 : 38, height: 1.15, fontWeight: FontWeight.w300, color: Colors.white)),
                const SizedBox(height: 16),
                const _BannerChip(Icons.favorite_rounded, 'Your health, our priority'),
                const SizedBox(height: 16),
                ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 470),
                  child: Text('Compassionate, advanced healthcare for you and your family.',
                      style: TextStyle(fontSize: 18, height: 1.6, color: Colors.white70)),
                ),
                const SizedBox(height: 28),
                Wrap(spacing: 14, runSpacing: 12, children: [
                  ElevatedButton(
                    onPressed: () => showBookingDialog(context),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.white,
                      foregroundColor: C.primary,
                      elevation: 0,
                      padding: const EdgeInsets.symmetric(horizontal: 26, vertical: 20),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                    ),
                    child: const Row(mainAxisSize: MainAxisSize.min, children: [
                      Text('Book an appointment', style: TextStyle(fontWeight: FontWeight.w600, fontSize: 15)),
                      SizedBox(width: 10),
                      Icon(Icons.arrow_forward_rounded, size: 20),
                    ]),
                  ),
                  OutlinedButton.icon(
                    onPressed: () => showVideoDialog(context),
                    icon: const Icon(Icons.play_circle_fill_rounded),
                    label: const Text('Watch videos', style: TextStyle(fontWeight: FontWeight.w600, fontSize: 15)),
                    style: OutlinedButton.styleFrom(
                      foregroundColor: Colors.white,
                      side: const BorderSide(color: Colors.white, width: 1.5),
                      padding: const EdgeInsets.symmetric(horizontal: 26, vertical: 20),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                    ),
                  ),
                ]),
              ],
            ),
          ),
          if (wide)
          Positioned(
            right: 24,
            bottom: 24,
            child: Wrap(spacing: 10, runSpacing: 10, alignment: WrapAlignment.end, children: [
              const _BannerChip(Icons.access_time_filled_rounded, '24/7 Emergency'),
              _BannerChip(Icons.medical_services_rounded, '${store.doctors.length} specialist doctors'),
            ]),
          ),
        ]),
      ),
    );
  }
}

class _StatsRow extends StatelessWidget {
  const _StatsRow();
  @override
  Widget build(BuildContext context) {
    final items = <(IconData, String, String)>[
      (Icons.medical_services_rounded, '${store.doctors.length}', 'Specialist doctors'),
      (Icons.groups_rounded, '${store.patients.length}', 'Registered patients'),
      (Icons.apartment_rounded, '${departments.length}', 'Medical departments'),
    ];
    return Wrap(
      spacing: 18,
      runSpacing: 18,
      alignment: WrapAlignment.center,
      children: items
          .map((e) => SizedBox(
                width: 270,
                child: GlassCard(
                  child: Row(children: [
                    Container(
                      width: 52,
                      height: 52,
                      decoration: BoxDecoration(color: C.soft, borderRadius: BorderRadius.circular(16)),
                      child: Icon(e.$1, color: C.primary),
                    ),
                    const SizedBox(width: 14),
                    Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                      Text(e.$2, style: const TextStyle(fontSize: 26, fontWeight: FontWeight.w700, color: C.navy)),
                      Text(e.$3, style: const TextStyle(color: C.muted, fontSize: 13)),
                    ]),
                  ]),
                ),
              ))
          .toList(),
    );
  }
}

// ---------------- Hero art: photo in a blue circle + floating cards ----------------
class HeroArt extends StatelessWidget {
  final bool cards;
  const HeroArt({super.key, this.cards = true});

  @override
  Widget build(BuildContext context) {
    return FittedBox(
      fit: BoxFit.scaleDown,
      child: SizedBox(
        width: 480,
        height: 490,
        child: Stack(
          children: [
            // grey ring
            Positioned(
              left: 60,
              top: 50,
              child: Container(
                width: 410,
                height: 410,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  border: Border.all(color: const Color(0xFFECECEC), width: 22),
                ),
              ),
            ),
            // blue circle accent behind
            Positioned(
              left: 130,
              top: 110,
              child: Container(
                width: 330,
                height: 330,
                decoration: const BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [Color(0xFF3B5BFF), C.primary],
                  ),
                ),
              ),
            ),
            // photo circle
            Positioned(
              left: 100,
              top: 80,
              child: Container(
                width: 340,
                height: 340,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  border: Border.all(color: Colors.white, width: 8),
                  boxShadow: [BoxShadow(color: C.primary.withOpacity(0.3), blurRadius: 30, offset: const Offset(0, 16))],
                ),
                child: ClipOval(
                  child: Image.asset(
                    Img.nurse,
                    fit: BoxFit.cover,
                    alignment: const Alignment(0.45, -0.35),
                    errorBuilder: (_, __, ___) => Container(
                      decoration: const BoxDecoration(
                        gradient: LinearGradient(
                          begin: Alignment.topCenter,
                          end: Alignment.bottomCenter,
                          colors: [Color(0xFF1F45FF), C.primary],
                        ),
                      ),
                      child: const CustomPaint(painter: _PeoplePainter()),
                    ),
                  ),
                ),
              ),
            ),
            if (cards) ...[
              Positioned(
                left: 0,
                top: 95,
                child: _FloatCard(
                  icon: Icons.search_rounded,
                  title: 'Well Qualified doctors',
                  sub: 'Treat with care',
                  onTap: () => nav.go(AppPage.doctors),
                ),
              ),
              Positioned(
                left: -6,
                top: 260,
                child: _FloatCard(
                  icon: Icons.assignment_rounded,
                  title: 'Book an appointment',
                  sub: 'Online appointment',
                  onTap: () => showBookingDialog(context),
                ),
              ),
              Positioned(
                right: 10,
                bottom: 14,
                child: InkWell(
                  borderRadius: BorderRadius.circular(30),
                  onTap: () => nav.go(AppPage.contact),
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 14),
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(30),
                      gradient: const LinearGradient(colors: [Color(0xFF6F82FF), C.primary]),
                      boxShadow: [BoxShadow(color: C.primary.withOpacity(0.3), blurRadius: 18, offset: const Offset(0, 8))],
                    ),
                    child: const Row(mainAxisSize: MainAxisSize.min, children: [
                      Text('Contact no', style: TextStyle(color: Colors.white, fontWeight: FontWeight.w500)),
                      SizedBox(width: 8),
                      Icon(Icons.phone_rounded, color: Colors.white, size: 18),
                    ]),
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _FloatCard extends StatelessWidget {
  final IconData icon;
  final String title, sub;
  final VoidCallback onTap;
  const _FloatCard({required this.icon, required this.title, required this.sub, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.white,
      elevation: 8,
      shadowColor: Colors.black26,
      borderRadius: BorderRadius.circular(18),
      child: InkWell(
        borderRadius: BorderRadius.circular(18),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 14),
          child: Row(mainAxisSize: MainAxisSize.min, children: [
            Icon(icon, color: C.primary, size: 30),
            const SizedBox(width: 12),
            Column(crossAxisAlignment: CrossAxisAlignment.start, mainAxisSize: MainAxisSize.min, children: [
              Text(title, style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 14)),
              Text(sub, style: const TextStyle(color: C.muted, fontSize: 12)),
            ]),
          ]),
        ),
      ),
    );
  }
}

// Fallback drawing (shown only if hero_nurse.jpg is missing)
class _PeoplePainter extends CustomPainter {
  const _PeoplePainter();

  @override
  void paint(Canvas c, Size s) {
    final w = s.width, h = s.height;
    c.clipRect(Offset.zero & s);
    final hair = Paint()..color = const Color(0xFF1E1A1A);

    final skinB = Paint()..color = const Color(0xFF8A5A3C);
    c.drawRRect(
      RRect.fromRectAndRadius(Rect.fromLTWH(w * .50, h * .55, w * .40, h * .70), Radius.circular(w * .12)),
      Paint()..color = const Color(0xFF3F6FB5),
    );
    c.drawRect(Rect.fromLTWH(w * .66, h * .47, w * .09, h * .10), skinB);
    final headB = Offset(w * .705, h * .42);
    c.drawCircle(headB, w * .085, skinB);
    c.drawArc(Rect.fromCircle(center: headB, radius: w * .09), math.pi, math.pi, true, hair);
    c.drawCircle(Offset(w * .705, h * .335), w * .034, hair);

    final skinA = Paint()..color = const Color(0xFFF0C8A0);
    c.drawRRect(
      RRect.fromRectAndRadius(Rect.fromLTWH(w * .16, h * .57, w * .42, h * .70), Radius.circular(w * .10)),
      Paint()..color = const Color(0xFFF5F7FF),
    );
    c.drawPath(
      Path()
        ..moveTo(w * .31, h * .57)
        ..lineTo(w * .43, h * .57)
        ..lineTo(w * .37, h * .73)
        ..close(),
      Paint()..color = const Color(0xFF2BB3A3),
    );
    c.drawRect(Rect.fromLTWH(w * .33, h * .49, w * .08, h * .09), skinA);
    final headA = Offset(w * .37, h * .435);
    c.drawCircle(headA, w * .082, skinA);
    c.drawArc(Rect.fromCircle(center: headA, radius: w * .088), math.pi * 1.02, math.pi * .96, true, hair);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

// ---------------- Booking dialog ----------------
Future<void> showBookingDialog(BuildContext context, {String? dept}) async {
  if (store.doctors.isEmpty) {
    toast(context, 'No doctors available right now');
    return;
  }
  String? d = dept;
  int? docId;
  DateTime? date;
  final nameC = TextEditingController();
  final phoneC = TextEditingController();
  final key = GlobalKey<FormState>();

  await showDialog(
    context: context,
    builder: (ctx) => StatefulBuilder(builder: (ctx, setS) {
      final list = store.doctors.where((x) => d == null || x.specialty == d).toList();
      if (docId != null && !list.any((x) => x.id == docId)) docId = null;
      return AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
        title: const Text('Book an appointment'),
        content: SizedBox(
          width: 400,
          child: Form(
            key: key,
            child: SingleChildScrollView(
              child: Column(mainAxisSize: MainAxisSize.min, children: [
                DropdownButtonFormField<String?>(
                  value: d,
                  isExpanded: true,
                  decoration: InputDecoration(labelText: 'Department', prefixIcon: fieldIcon(Icons.apartment_rounded)),
                  items: [
                    const DropdownMenuItem<String?>(value: null, child: Text('All departments')),
                    ...departments.map((x) => DropdownMenuItem<String?>(value: x.name, child: Text(x.name))),
                  ],
                  onChanged: (v) => setS(() => d = v),
                ),
                const SizedBox(height: 12),
                DropdownButtonFormField<int>(
                  value: docId,
                  isExpanded: true,
                  decoration: InputDecoration(labelText: 'Doctor', prefixIcon: fieldIcon(Icons.medical_services_rounded)),
                  items: list.map((x) => DropdownMenuItem(value: x.id, child: Text('${x.name} - ${x.specialty}'))).toList(),
                  onChanged: (v) => setS(() => docId = v),
                  validator: (v) => v == null ? 'Select a doctor' : null,
                ),
                const SizedBox(height: 12),
                InkWell(
                  borderRadius: BorderRadius.circular(14),
                  onTap: () async {
                    final x = await showDatePicker(
                      context: ctx,
                      firstDate: DateTime.now(),
                      lastDate: DateTime.now().add(const Duration(days: 365)),
                      initialDate: DateTime.now(),
                    );
                    if (x != null) setS(() => date = x);
                  },
                  child: InputDecorator(
                    decoration: InputDecoration(labelText: 'Date', prefixIcon: fieldIcon(Icons.event_rounded)),
                    child: Text(
                      date == null ? 'Pick a date' : '${date!.year}/${date!.month}/${date!.day}',
                      style: TextStyle(color: date == null ? C.muted : C.text),
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: nameC,
                  decoration: InputDecoration(labelText: 'Patient name', prefixIcon: fieldIcon(Icons.person_rounded)),
                  validator: (v) => (v == null || v.trim().isEmpty) ? 'Required' : null,
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: phoneC,
                  keyboardType: TextInputType.phone,
                  decoration: InputDecoration(labelText: 'Phone number', prefixIcon: fieldIcon(Icons.phone_rounded)),
                  validator: (v) => (v == null || v.trim().isEmpty) ? 'Required' : null,
                ),
              ]),
            ),
          ),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Cancel')),
          FilledButton(
            style: FilledButton.styleFrom(backgroundColor: C.primary),
            onPressed: () {
              if (!key.currentState!.validate()) return;
              if (date == null) {
                toast(context, 'Please pick an appointment date');
                return;
              }
              store.addPatient(Patient(
                id: 0,
                name: nameC.text.trim(),
                age: 0,
                gender: 'Male',
                phone: phoneC.text.trim(),
                doctorId: docId,
                notes: 'Appointment: ${date!.year}/${date!.month}/${date!.day}',
              ));
              Navigator.pop(ctx);
              toast(context, 'Appointment booked with ${store.doctorById(docId)?.name ?? ''}');
            },
            child: const Text('Confirm booking'),
          ),
        ],
      );
    }),
  );
}

void showVideoDialog(BuildContext context) {
  showDialog(
    context: context,
    builder: (ctx) => AlertDialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
      title: const Text('Hospital tour'),
      content: SizedBox(
        width: 460,
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(18),
            child: SizedBox(
              height: 240,
              width: double.infinity,
              child: Stack(fit: StackFit.expand, children: [
                const PhotoFill(asset: Img.exterior, icon: Icons.apartment_rounded),
                Container(color: C.navy.withOpacity(0.35)),
                const Center(child: Icon(Icons.play_circle_fill_rounded, size: 76, color: Colors.white)),
              ]),
            ),
          ),
          const SizedBox(height: 12),
          const Text('Your introduction video goes here (connect it with the video_player package or a YouTube link).',
              style: TextStyle(color: C.muted)),
        ]),
      ),
      actions: [TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Close'))],
    ),
  );
}

// ============================================================
//  Services
// ============================================================
class ServicesGrid extends StatelessWidget {
  const ServicesGrid({super.key});
  @override
  Widget build(BuildContext context) {
    return Wrap(
      spacing: 20,
      runSpacing: 20,
      alignment: WrapAlignment.center,
      children: services
          .map((s) => SizedBox(
                width: 340,
                child: GlassCard(
                  radius: 28,
                  border: nav.service == s.name ? C.primary : null,
                  onTap: () => nav.go(AppPage.services, service: s.name),
                  child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    AiImage(asset: s.asset, icon: s.icon, height: 200, radius: 20, align: s.align),
                    const SizedBox(height: 16),
                    Row(children: [
                      Container(
                        width: 38,
                        height: 38,
                        decoration: BoxDecoration(color: C.soft, borderRadius: BorderRadius.circular(12)),
                        child: Icon(s.icon, color: C.primary, size: 20),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Text(s.name,
                            style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w600, color: C.navy)),
                      ),
                    ]),
                    const SizedBox(height: 8),
                    Text(s.desc, style: const TextStyle(color: C.muted, fontSize: 13.5, height: 1.6)),
                  ]),
                ),
              ))
          .toList(),
    );
  }
}

class ServicesPage extends StatelessWidget {
  const ServicesPage({super.key});
  @override
  Widget build(BuildContext context) {
    return Column(children: [
      const SectionTitle('Our Medical Services', sub: 'Complete care with the highest standards'),
      const SizedBox(height: 32),
      const ServicesGrid(),
      const SizedBox(height: 50),
      PrimaryButton(
          label: 'Book an appointment', icon: Icons.event_available_rounded, onPressed: () => showBookingDialog(context)),
    ]);
  }
}

// ============================================================
//  About
// ============================================================
class AboutPage extends StatelessWidget {
  const AboutPage({super.key});
  @override
  Widget build(BuildContext context) {
    final wide = MediaQuery.of(context).size.width >= 980;
    final text = Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      const Text('About us', style: TextStyle(fontSize: 40, fontWeight: FontWeight.w700, color: C.primary)),
      const SizedBox(height: 14),
      const Text(
        '$brandFull is a modern hospital delivering complete healthcare for you and your family, with specialist doctors, advanced equipment and an environment that puts your comfort and safety first.',
        style: TextStyle(fontSize: 17, height: 1.9, color: C.muted),
      ),
      const SizedBox(height: 24),
      ...const [
        (Icons.verified_rounded, 'Highly qualified medical staff'),
        (Icons.biotech_rounded, 'Advanced diagnostic and treatment equipment'),
        (Icons.access_time_filled_rounded, 'Emergency service around the clock'),
        (Icons.favorite_rounded, 'Compassionate, detail-oriented care'),
      ].map((e) => Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: Row(children: [
              Container(
                width: 38,
                height: 38,
                decoration: BoxDecoration(color: C.soft, borderRadius: BorderRadius.circular(12)),
                child: Icon(e.$1, color: C.primary, size: 20),
              ),
              const SizedBox(width: 12),
              Expanded(child: Text(e.$2, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w500))),
            ]),
          )),
    ]);
    final img = Stack(children: [
      const AiImage(asset: Img.exterior, icon: Icons.apartment_rounded, height: 440, radius: 36, align: Alignment(-0.2, 0)),
      Positioned(
        left: 18,
        bottom: 18,
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 12),
          decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(18)),
          child: const Row(mainAxisSize: MainAxisSize.min, children: [
            Icon(Icons.access_time_filled_rounded, color: C.primary),
            SizedBox(width: 10),
            Text('Emergency open 24/7', style: TextStyle(fontWeight: FontWeight.w600, color: C.navy)),
          ]),
        ),
      ),
    ]);
    return Column(children: [
      if (wide)
        Row(crossAxisAlignment: CrossAxisAlignment.center, children: [
          Expanded(flex: 5, child: text),
          const SizedBox(width: 40),
          Expanded(flex: 5, child: img),
        ])
      else ...[text, const SizedBox(height: 24), img],
      const SizedBox(height: 50),
      const _StatsRow(),
    ]);
  }
}

// ============================================================
//  Contact
// ============================================================
class ContactPage extends StatefulWidget {
  const ContactPage({super.key});
  @override
  State<ContactPage> createState() => _ContactPageState();
}

class _ContactPageState extends State<ContactPage> {
  final _key = GlobalKey<FormState>();
  final _n = TextEditingController();
  final _p = TextEditingController();
  final _m = TextEditingController();

  @override
  void dispose() {
    _n.dispose();
    _p.dispose();
    _m.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final wide = MediaQuery.of(context).size.width >= 980;
    final info = Column(children: const [
      _InfoTile(Icons.phone_rounded, 'Phone', '+963 11 000 0000'),
      SizedBox(height: 14),
      _InfoTile(Icons.email_rounded, 'Email', 'info@vitacare-hospital.com'),
      SizedBox(height: 14),
      _InfoTile(Icons.location_on_rounded, 'Address', 'Damascus, Syria'),
      SizedBox(height: 14),
      _InfoTile(Icons.access_time_filled_rounded, 'Working hours', 'Emergency open 24/7'),
    ]);
    final form = GlassCard(
      radius: 28,
      padding: const EdgeInsets.all(26),
      child: Form(
        key: _key,
        child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          const Text('Send us a message', style: TextStyle(fontSize: 22, fontWeight: FontWeight.w600, color: C.navy)),
          const SizedBox(height: 18),
          TextFormField(
            controller: _n,
            decoration: InputDecoration(labelText: 'Name', prefixIcon: fieldIcon(Icons.person_rounded)),
            validator: (v) => (v == null || v.trim().isEmpty) ? 'Required' : null,
          ),
          const SizedBox(height: 12),
          TextFormField(
            controller: _p,
            keyboardType: TextInputType.phone,
            decoration: InputDecoration(labelText: 'Phone number', prefixIcon: fieldIcon(Icons.phone_rounded)),
            validator: (v) => (v == null || v.trim().isEmpty) ? 'Required' : null,
          ),
          const SizedBox(height: 12),
          TextFormField(
            controller: _m,
            maxLines: 4,
            decoration: const InputDecoration(labelText: 'Your message'),
            validator: (v) => (v == null || v.trim().isEmpty) ? 'Required' : null,
          ),
          const SizedBox(height: 18),
          PrimaryButton(
            label: 'Send message',
            icon: Icons.send_rounded,
            onPressed: () {
              if (!_key.currentState!.validate()) return;
              _n.clear();
              _p.clear();
              _m.clear();
              toast(context, 'Message sent. We will contact you soon.');
            },
          ),
        ]),
      ),
    );
    return Column(children: [
      const SectionTitle('Contact us', sub: 'We are happy to hear from you anytime'),
      const SizedBox(height: 32),
      if (wide)
        Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Expanded(flex: 4, child: info),
          const SizedBox(width: 28),
          Expanded(flex: 6, child: form),
        ])
      else ...[info, const SizedBox(height: 20), form],
    ]);
  }
}

class _InfoTile extends StatelessWidget {
  final IconData icon;
  final String title, value;
  const _InfoTile(this.icon, this.title, this.value);
  @override
  Widget build(BuildContext context) => GlassCard(
        child: Row(children: [
          Container(
            width: 48,
            height: 48,
            decoration: BoxDecoration(color: C.soft, borderRadius: BorderRadius.circular(14)),
            child: Icon(icon, color: C.primary),
          ),
          const SizedBox(width: 14),
          Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(title, style: const TextStyle(color: C.muted, fontSize: 13)),
            Text(value, style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 15)),
          ]),
        ]),
      );
}

// ============================================================
//  Sign in / Sign up
// ============================================================
class AuthPage extends StatefulWidget {
  final bool initialSignup;
  const AuthPage({super.key, this.initialSignup = false});
  @override
  State<AuthPage> createState() => _AuthPageState();
}

class _AuthPageState extends State<AuthPage> {
  final _key = GlobalKey<FormState>();
  final _userC = TextEditingController();
  final _passC = TextEditingController();
  final _pass2C = TextEditingController();
  late bool signup = widget.initialSignup;
  bool hide = true;
  bool hide2 = true;
  String? error;

  @override
  void dispose() {
    _userC.dispose();
    _passC.dispose();
    _pass2C.dispose();
    super.dispose();
  }

  void _switchMode(bool toSignup) {
    setState(() {
      signup = toSignup;
      error = null;
      _passC.clear();
      _pass2C.clear();
      hide = true;
      hide2 = true;
    });
  }

  void _submit() {
    setState(() => error = null);
    if (!_key.currentState!.validate()) return;
    if (signup) {
      final err = auth.register(_userC.text, _passC.text);
      if (err != null) {
        setState(() => error = err);
        return;
      }
      toast(context, 'Account created. Please sign in.');
      _switchMode(false);
    } else {
      if (!auth.login(_userC.text, _passC.text)) {
        setState(() => error = 'Incorrect username or password');
        return;
      }
      nav.go(AppPage.home, fresh: true);
    }
  }

  @override
  Widget build(BuildContext context) {
    final wide = MediaQuery.of(context).size.width >= 980;

    final form = Form(
      key: _key,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const Text(brandFull, style: TextStyle(fontSize: 15, fontWeight: FontWeight.w600, color: C.muted)),
          const SizedBox(height: 6),
          Text(signup ? 'Create account' : 'Sign in',
              style: const TextStyle(fontSize: 34, fontWeight: FontWeight.w700, color: C.primary)),
          const SizedBox(height: 6),
          Text(signup ? 'Enter your details to create your account' : 'Welcome back, please sign in to continue',
              style: const TextStyle(color: C.muted, fontSize: 15)),
          const SizedBox(height: 26),
          TextFormField(
            controller: _userC,
            textInputAction: TextInputAction.next,
            decoration: InputDecoration(labelText: 'Username', prefixIcon: fieldIcon(Icons.person_rounded)),
            validator: (v) {
              final t = (v ?? '').trim();
              if (t.isEmpty) return 'Enter your username';
              if (signup && t.length < 3) return 'At least 3 characters';
              return null;
            },
          ),
          const SizedBox(height: 14),
          TextFormField(
            controller: _passC,
            obscureText: hide,
            textInputAction: signup ? TextInputAction.next : TextInputAction.done,
            onFieldSubmitted: (_) {
              if (!signup) _submit();
            },
            decoration: InputDecoration(
              labelText: 'Password',
              prefixIcon: fieldIcon(Icons.lock_rounded),
              suffixIcon: IconButton(
                tooltip: hide ? 'Show' : 'Hide',
                icon: Icon(hide ? Icons.visibility_off_rounded : Icons.visibility_rounded, color: C.primary),
                onPressed: () => setState(() => hide = !hide),
              ),
            ),
            validator: (v) {
              if ((v ?? '').isEmpty) return 'Enter your password';
              if (signup && v!.length < 4) return 'At least 4 characters';
              return null;
            },
          ),
          if (signup) ...[
            const SizedBox(height: 14),
            TextFormField(
              controller: _pass2C,
              obscureText: hide2,
              onFieldSubmitted: (_) => _submit(),
              decoration: InputDecoration(
                labelText: 'Confirm password',
                prefixIcon: fieldIcon(Icons.verified_user_rounded),
                suffixIcon: IconButton(
                  icon: Icon(hide2 ? Icons.visibility_off_rounded : Icons.visibility_rounded, color: C.primary),
                  onPressed: () => setState(() => hide2 = !hide2),
                ),
              ),
              validator: (v) => v != _passC.text ? 'Passwords do not match' : null,
            ),
          ],
          if (error != null) ...[
            const SizedBox(height: 14),
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(color: C.danger.withOpacity(0.1), borderRadius: BorderRadius.circular(12)),
              child: Row(children: [
                const Icon(Icons.error_outline, color: C.danger, size: 20),
                const SizedBox(width: 8),
                Expanded(child: Text(error!, style: const TextStyle(color: C.danger))),
              ]),
            ),
          ],
          const SizedBox(height: 22),
          SizedBox(
            height: 54,
            child: ElevatedButton(
              onPressed: _submit,
              style: ElevatedButton.styleFrom(
                backgroundColor: C.primary,
                foregroundColor: Colors.white,
                elevation: 0,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              ),
              child: Text(signup ? 'Create account' : 'Sign in',
                  style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600)),
            ),
          ),
          const SizedBox(height: 16),
          const Row(children: [
            Expanded(child: Divider()),
            Padding(padding: EdgeInsets.symmetric(horizontal: 12), child: Text('or', style: TextStyle(color: C.muted))),
            Expanded(child: Divider()),
          ]),
          const SizedBox(height: 16),
          SizedBox(
            height: 54,
            child: OutlinedButton.icon(
              onPressed: () => _switchMode(!signup),
              icon: Icon(signup ? Icons.login_rounded : Icons.person_add_alt_1_rounded),
              label: Text(signup ? 'I already have an account' : 'Create a new account',
                  style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w600)),
              style: OutlinedButton.styleFrom(
                foregroundColor: C.primary,
                side: const BorderSide(color: C.primary, width: 1.5),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              ),
            ),
          ),
          if (!signup) ...[
            const SizedBox(height: 10),
            TextButton(
              onPressed: () {
                _userC.text = 'admin';
                _passC.text = '1234';
                setState(() => error = null);
              },
              child: const Text('Fill demo account (admin / 1234)', style: TextStyle(fontSize: 12.5)),
            ),
          ],
        ],
      ),
    );

    final card = GlassCard(radius: 30, padding: EdgeInsets.all(wide ? 38 : 22), child: form);

    if (!wide) return Center(child: ConstrainedBox(constraints: const BoxConstraints(maxWidth: 460), child: card));

    return Row(crossAxisAlignment: CrossAxisAlignment.center, children: [
      Expanded(flex: 5, child: card),
      const SizedBox(width: 30),
      const Expanded(flex: 5, child: AuthPanel()),
    ]);
  }
}

class AuthPanel extends StatelessWidget {
  const AuthPanel({super.key});
  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(36),
      child: SizedBox(
        height: 620,
        child: Stack(fit: StackFit.expand, children: [
          const PhotoFill(asset: Img.exterior, icon: Icons.apartment_rounded, align: Alignment(-0.1, 0.2)),
          DecoratedBox(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [Colors.transparent, C.navy.withOpacity(0.92)],
                stops: const [0.35, 1],
              ),
            ),
          ),
          Positioned(
            left: 34,
            right: 34,
            bottom: 38,
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, mainAxisSize: MainAxisSize.min, children: [
              const Text(brandName,
                  style: TextStyle(fontSize: 70, height: 1.0, fontWeight: FontWeight.w700, color: Colors.white)),
              const Text('Hospital',
                  style: TextStyle(fontSize: 40, height: 1.15, fontWeight: FontWeight.w300, color: Colors.white)),
              const SizedBox(height: 12),
              const Text('Sign in to manage doctors, patients and appointments.',
                  style: TextStyle(fontSize: 16, height: 1.6, color: Colors.white70)),
            ]),
          ),
        ]),
      ),
    );
  }
}

class NeedLogin extends StatelessWidget {
  const NeedLogin({super.key});
  @override
  Widget build(BuildContext context) {
    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 440),
        child: GlassCard(
          padding: const EdgeInsets.all(30),
          child: Column(mainAxisSize: MainAxisSize.min, children: [
            Container(
              width: 70,
              height: 70,
              decoration: const BoxDecoration(color: C.soft, shape: BoxShape.circle),
              child: const Icon(Icons.lock_rounded, color: C.primary, size: 34),
            ),
            const SizedBox(height: 16),
            const Text('Staff only', style: TextStyle(fontSize: 20, fontWeight: FontWeight.w700, color: C.navy)),
            const SizedBox(height: 8),
            const Text('Sign in to manage patients.', style: TextStyle(color: C.muted)),
            const SizedBox(height: 20),
            PrimaryButton(label: 'Sign in', icon: Icons.login_rounded, onPressed: () => nav.go(AppPage.auth)),
          ]),
        ),
      ),
    );
  }
}

// ============================================================
//  Doctor card (with patient count)
// ============================================================
class DoctorCard extends StatelessWidget {
  final Doctor doctor;
  final bool readOnly;
  const DoctorCard({super.key, required this.doctor, this.readOnly = false});

  @override
  Widget build(BuildContext context) {
    final count = store.patientCount(doctor.id);
    final canManage = !readOnly && auth.current != null;
    return GlassCard(
      radius: 26,
      onTap: auth.current == null ? null : () => showDoctorPatients(context, doctor),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(children: [
            CircleAvatar(
              radius: 28,
              backgroundColor: C.soft,
              child: Icon(deptIcon(doctor.specialty), color: C.primary, size: 28),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text(doctor.name,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600, color: C.navy)),
                Text(doctor.specialty, style: const TextStyle(color: C.muted, fontSize: 13)),
              ]),
            ),
          ]),
          const SizedBox(height: 14),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 9),
            decoration: BoxDecoration(color: C.soft, borderRadius: BorderRadius.circular(14)),
            child: Row(children: [
              const Icon(Icons.groups_rounded, size: 20, color: C.primary),
              const SizedBox(width: 8),
              Text('Patients: $count', style: const TextStyle(fontWeight: FontWeight.w600, color: C.primary)),
            ]),
          ),
          const SizedBox(height: 10),
          Row(children: [
            const Icon(Icons.phone_rounded, size: 16, color: C.muted),
            const SizedBox(width: 6),
            Text(doctor.phone, style: const TextStyle(color: C.muted, fontSize: 13)),
            const Spacer(),
            Text('${doctor.experience} yrs experience', style: const TextStyle(color: C.muted, fontSize: 12)),
          ]),
          if (canManage) ...[
            const Divider(height: 22),
            Row(mainAxisAlignment: MainAxisAlignment.end, children: [
              TextButton.icon(
                onPressed: () => showDoctorForm(context, doctor: doctor),
                icon: const Icon(Icons.edit_rounded, size: 18),
                label: const Text('Edit'),
              ),
              TextButton.icon(
                style: TextButton.styleFrom(foregroundColor: C.danger),
                onPressed: () async {
                  final msg = count > 0
                      ? '${doctor.name} has $count patients. They will be unassigned. Continue?'
                      : 'Delete ${doctor.name}?';
                  if (await confirm(context, msg)) {
                    store.deleteDoctor(doctor.id);
                    if (context.mounted) toast(context, 'Doctor deleted');
                  }
                },
                icon: const Icon(Icons.delete_rounded, size: 18),
                label: const Text('Delete'),
              ),
            ]),
          ],
        ],
      ),
    );
  }
}

void showDoctorPatients(BuildContext context, Doctor d) {
  final list = store.patients.where((p) => p.doctorId == d.id).toList();
  showDialog(
    context: context,
    builder: (ctx) => AlertDialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
      title: Text('${d.name}\'s patients (${list.length})'),
      content: SizedBox(
        width: 380,
        child: list.isEmpty
            ? const Text('This doctor has no patients yet.')
            : ListView(
                shrinkWrap: true,
                children: list
                    .map((p) => ListTile(
                          leading: const CircleAvatar(backgroundColor: C.soft, child: Icon(Icons.person_rounded, color: C.primary)),
                          title: Text(p.name),
                          subtitle: Text('${p.phone}${p.age > 0 ? ' • ${p.age} yrs' : ''}'),
                        ))
                    .toList(),
              ),
      ),
      actions: [TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Close'))],
    ),
  );
}

// ---------------- Add / edit doctor ----------------
Future<void> showDoctorForm(BuildContext context, {Doctor? doctor}) async {
  final editing = doctor != null;
  final nameC = TextEditingController(text: doctor?.name ?? '');
  final phoneC = TextEditingController(text: doctor?.phone ?? '');
  final expC = TextEditingController(text: doctor?.experience.toString() ?? '');
  String specialty = doctor?.specialty ?? departments.first.name;
  final key = GlobalKey<FormState>();

  await showDialog(
    context: context,
    builder: (ctx) => StatefulBuilder(
      builder: (ctx, setS) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
        title: Text(editing ? 'Edit doctor' : 'Add new doctor'),
        content: SizedBox(
          width: 380,
          child: Form(
            key: key,
            child: SingleChildScrollView(
              child: Column(mainAxisSize: MainAxisSize.min, children: [
                TextFormField(
                  controller: nameC,
                  decoration: InputDecoration(labelText: 'Doctor name', prefixIcon: fieldIcon(Icons.person_rounded)),
                  validator: (v) => (v == null || v.trim().isEmpty) ? 'Required' : null,
                ),
                const SizedBox(height: 12),
                DropdownButtonFormField<String>(
                  value: specialty,
                  decoration: InputDecoration(labelText: 'Specialty', prefixIcon: fieldIcon(Icons.medical_services_rounded)),
                  items: departments.map((d) => DropdownMenuItem(value: d.name, child: Text(d.name))).toList(),
                  onChanged: (v) => setS(() => specialty = v!),
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: phoneC,
                  keyboardType: TextInputType.phone,
                  decoration: InputDecoration(labelText: 'Phone number', prefixIcon: fieldIcon(Icons.phone_rounded)),
                  validator: (v) => (v == null || v.trim().isEmpty) ? 'Required' : null,
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: expC,
                  keyboardType: TextInputType.number,
                  decoration: InputDecoration(labelText: 'Years of experience', prefixIcon: fieldIcon(Icons.workspace_premium_rounded)),
                  validator: (v) => int.tryParse(v ?? '') == null ? 'Enter a valid number' : null,
                ),
              ]),
            ),
          ),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Cancel')),
          FilledButton(
            style: FilledButton.styleFrom(backgroundColor: C.primary),
            onPressed: () {
              if (!key.currentState!.validate()) return;
              if (editing) {
                doctor.name = nameC.text.trim();
                doctor.specialty = specialty;
                doctor.phone = phoneC.text.trim();
                doctor.experience = int.parse(expC.text);
                store.updateDoctor(doctor);
              } else {
                store.addDoctor(Doctor(
                  id: 0,
                  name: nameC.text.trim(),
                  specialty: specialty,
                  phone: phoneC.text.trim(),
                  experience: int.parse(expC.text),
                ));
              }
              Navigator.pop(ctx);
              toast(context, editing ? 'Doctor updated' : 'Doctor added');
            },
            child: Text(editing ? 'Save' : 'Add'),
          ),
        ],
      ),
    ),
  );
}

// ============================================================
//  Doctors page
// ============================================================
class DoctorsPage extends StatefulWidget {
  final String? deptFilter;
  const DoctorsPage({super.key, this.deptFilter});
  @override
  State<DoctorsPage> createState() => _DoctorsPageState();
}

class _DoctorsPageState extends State<DoctorsPage> {
  String q = '';

  @override
  Widget build(BuildContext context) {
    final logged = auth.current != null;
    final list = store.doctors.where((d) {
      final okDept = widget.deptFilter == null || d.specialty == widget.deptFilter;
      final okQ = q.isEmpty || d.name.toLowerCase().contains(q.toLowerCase()) || d.specialty.toLowerCase().contains(q.toLowerCase());
      return okDept && okQ;
    }).toList();

    return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      Wrap(
        spacing: 12,
        runSpacing: 12,
        crossAxisAlignment: WrapCrossAlignment.center,
        children: [
          const Text('Doctors & Specialties',
              style: TextStyle(fontSize: 30, fontWeight: FontWeight.w700, color: C.navy)),
          if (widget.deptFilter != null)
            InputChip(
              label: Text('Department: ${widget.deptFilter}'),
              onDeleted: () => nav.go(AppPage.doctors),
            ),
          SizedBox(
            width: 270,
            child: TextField(
              onChanged: (v) => setState(() => q = v.trim()),
              decoration: InputDecoration(hintText: 'Search doctor or specialty', prefixIcon: fieldIcon(Icons.search_rounded)),
            ),
          ),
          if (logged)
            PrimaryButton(label: 'Add Doctor', icon: Icons.person_add_alt_1_rounded, onPressed: () => showDoctorForm(context)),
        ],
      ),
      if (!logged) ...[
        const SizedBox(height: 14),
        Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(color: C.soft, borderRadius: BorderRadius.circular(14)),
          child: Row(children: [
            const Icon(Icons.info_outline_rounded, color: C.primary),
            const SizedBox(width: 8),
            const Expanded(child: Text('Sign in to add, edit or delete doctors.')),
            TextButton(onPressed: () => nav.go(AppPage.auth), child: const Text('Sign in')),
          ]),
        ),
      ],
      const SizedBox(height: 24),
      if (list.isEmpty)
        const Padding(
          padding: EdgeInsets.all(40),
          child: Center(child: Text('No matching doctors.', style: TextStyle(color: C.muted))),
        )
      else
        Wrap(
          spacing: 18,
          runSpacing: 18,
          children: list.map((d) => SizedBox(width: 330, child: DoctorCard(doctor: d))).toList(),
        ),
    ]);
  }
}

// ============================================================
//  Patients page
// ============================================================
class PatientsPage extends StatefulWidget {
  const PatientsPage({super.key});
  @override
  State<PatientsPage> createState() => _PatientsPageState();
}

class _PatientsPageState extends State<PatientsPage> {
  String q = '';

  @override
  Widget build(BuildContext context) {
    final list = store.patients
        .where((p) => q.isEmpty || p.name.toLowerCase().contains(q.toLowerCase()) || p.phone.contains(q))
        .toList();

    return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      Wrap(
        spacing: 12,
        runSpacing: 12,
        crossAxisAlignment: WrapCrossAlignment.center,
        children: [
          Text('Patients (${store.patients.length})',
              style: const TextStyle(fontSize: 30, fontWeight: FontWeight.w700, color: C.navy)),
          SizedBox(
            width: 270,
            child: TextField(
              onChanged: (v) => setState(() => q = v.trim()),
              decoration: InputDecoration(hintText: 'Search by name or phone', prefixIcon: fieldIcon(Icons.search_rounded)),
            ),
          ),
          PrimaryButton(
            label: 'Register New Patient',
            icon: Icons.person_add_alt_1_rounded,
            onPressed: () {
              if (store.doctors.isEmpty) {
                toast(context, 'Add a doctor first');
                return;
              }
              showPatientForm(context);
            },
          ),
        ],
      ),
      const SizedBox(height: 24),
      if (list.isEmpty)
        const Padding(
          padding: EdgeInsets.all(40),
          child: Center(child: Text('No patients found.', style: TextStyle(color: C.muted))),
        )
      else
        ...list.map((p) {
          final doc = store.doctorById(p.doctorId);
          return Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: GlassCard(
              radius: 22,
              child: Wrap(
                crossAxisAlignment: WrapCrossAlignment.center,
                spacing: 16,
                runSpacing: 8,
                children: [
                  CircleAvatar(
                    backgroundColor: C.soft,
                    child: Icon(p.gender == 'Female' ? Icons.woman_rounded : Icons.man_rounded, color: C.primary),
                  ),
                  SizedBox(
                    width: 190,
                    child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                      Text(p.name, style: const TextStyle(fontWeight: FontWeight.w600, color: C.navy)),
                      Text('${p.gender}${p.age > 0 ? ' • ${p.age} yrs' : ''}',
                          style: const TextStyle(color: C.muted, fontSize: 12.5)),
                    ]),
                  ),
                  SizedBox(width: 130, child: Text(p.phone, style: const TextStyle(color: C.muted))),
                  SizedBox(
                    width: 240,
                    child: Text(
                      doc == null ? 'No doctor assigned' : '${doc.name} (${doc.specialty})',
                      style: TextStyle(fontWeight: FontWeight.w600, color: doc == null ? C.danger : C.primary),
                    ),
                  ),
                  Row(mainAxisSize: MainAxisSize.min, children: [
                    IconButton(
                      tooltip: 'Edit',
                      onPressed: () => showPatientForm(context, patient: p),
                      icon: const Icon(Icons.edit_rounded, color: C.primary),
                    ),
                    IconButton(
                      tooltip: 'Delete',
                      onPressed: () async {
                        if (await confirm(context, 'Delete patient ${p.name}?')) {
                          store.deletePatient(p.id);
                          if (context.mounted) toast(context, 'Patient deleted');
                        }
                      },
                      icon: const Icon(Icons.delete_rounded, color: C.danger),
                    ),
                  ]),
                ],
              ),
            ),
          );
        }),
    ]);
  }
}

// ---------------- Register / edit patient ----------------
Future<void> showPatientForm(BuildContext context, {Patient? patient}) async {
  final editing = patient != null;
  final nameC = TextEditingController(text: patient?.name ?? '');
  final ageC = TextEditingController(text: patient == null || patient.age == 0 ? '' : patient.age.toString());
  final phoneC = TextEditingController(text: patient?.phone ?? '');
  final notesC = TextEditingController(text: patient?.notes ?? '');
  String gender = patient?.gender ?? 'Male';
  int? doctorId = patient?.doctorId ?? (store.doctors.isNotEmpty ? store.doctors.first.id : null);
  if (doctorId != null && store.doctorById(doctorId) == null) doctorId = null;
  final key = GlobalKey<FormState>();

  await showDialog(
    context: context,
    builder: (ctx) => StatefulBuilder(
      builder: (ctx, setS) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
        title: Text(editing ? 'Edit patient' : 'Register new patient'),
        content: SizedBox(
          width: 400,
          child: Form(
            key: key,
            child: SingleChildScrollView(
              child: Column(mainAxisSize: MainAxisSize.min, children: [
                TextFormField(
                  controller: nameC,
                  decoration: InputDecoration(labelText: 'Patient name', prefixIcon: fieldIcon(Icons.person_rounded)),
                  validator: (v) => (v == null || v.trim().isEmpty) ? 'Required' : null,
                ),
                const SizedBox(height: 12),
                Row(children: [
                  Expanded(
                    child: TextFormField(
                      controller: ageC,
                      keyboardType: TextInputType.number,
                      decoration: const InputDecoration(labelText: 'Age'),
                      validator: (v) {
                        final n = int.tryParse(v ?? '');
                        return (n == null || n < 0 || n > 120) ? 'Invalid age' : null;
                      },
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: DropdownButtonFormField<String>(
                      value: gender,
                      decoration: const InputDecoration(labelText: 'Gender'),
                      items: const [
                        DropdownMenuItem(value: 'Male', child: Text('Male')),
                        DropdownMenuItem(value: 'Female', child: Text('Female')),
                      ],
                      onChanged: (v) => setS(() => gender = v!),
                    ),
                  ),
                ]),
                const SizedBox(height: 12),
                TextFormField(
                  controller: phoneC,
                  keyboardType: TextInputType.phone,
                  decoration: InputDecoration(labelText: 'Phone number', prefixIcon: fieldIcon(Icons.phone_rounded)),
                  validator: (v) => (v == null || v.trim().isEmpty) ? 'Required' : null,
                ),
                const SizedBox(height: 12),
                DropdownButtonFormField<int>(
                  value: doctorId,
                  isExpanded: true,
                  decoration: InputDecoration(labelText: 'Attending doctor', prefixIcon: fieldIcon(Icons.medical_services_rounded)),
                  items: store.doctors
                      .map((d) => DropdownMenuItem(value: d.id, child: Text('${d.name} - ${d.specialty}')))
                      .toList(),
                  onChanged: (v) => setS(() => doctorId = v),
                  validator: (v) => v == null ? 'Select a doctor' : null,
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: notesC,
                  maxLines: 2,
                  decoration: const InputDecoration(labelText: 'Notes (optional)'),
                ),
              ]),
            ),
          ),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Cancel')),
          FilledButton(
            style: FilledButton.styleFrom(backgroundColor: C.primary),
            onPressed: () {
              if (!key.currentState!.validate()) return;
              if (editing) {
                patient.name = nameC.text.trim();
                patient.age = int.parse(ageC.text);
                patient.gender = gender;
                patient.phone = phoneC.text.trim();
                patient.doctorId = doctorId;
                patient.notes = notesC.text.trim();
                store.updatePatient(patient);
              } else {
                store.addPatient(Patient(
                  id: 0,
                  name: nameC.text.trim(),
                  age: int.parse(ageC.text),
                  gender: gender,
                  phone: phoneC.text.trim(),
                  doctorId: doctorId,
                  notes: notesC.text.trim(),
                ));
              }
              Navigator.pop(ctx);
              toast(context, editing ? 'Patient updated' : 'Patient registered');
            },
            child: Text(editing ? 'Save' : 'Register'),
          ),
        ],
      ),
    ),
  );
}
