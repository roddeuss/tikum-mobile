import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../../core/theme/app_colors.dart';

class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({super.key});

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  final _controller = PageController();
  int _page = 0;

  Future<void> _done() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('onboarding_seen', true);
    if (mounted) context.go('/home');
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: PageView(
                controller: _controller,
                onPageChanged: (i) => setState(() => _page = i),
                children: const [
                  _Slide(icon: Icons.place_outlined, title: 'Temukan Aktivitas', subtitle: 'Jelajahi titik kumpul di sekitarmu. Hiking, futsal, ngopi, nobar — semuanya ada!', color: AppColors.primary),
                  _Slide(icon: Icons.groups_outlined, title: 'Gabung & Kumpul', subtitle: 'Join grup yang kamu suka. Kenalan sama teman baru yang punya hobi yang sama.', color: AppColors.secondary),
                  _Slide(icon: Icons.chat_outlined, title: 'Chat & Koordinasi', subtitle: 'Chat realtime dengan anggota grup. Koordinasi titik kumpul, waktu, dan kebutuhan bareng-bareng.', color: AppColors.primary),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 24, 20, 32),
              child: Row(
                children: [
                  Row(
                    children: List.generate(3, (i) => Container(
                      margin: const EdgeInsets.only(right: 8),
                      width: _page == i ? 24 : 8,
                      height: 8,
                      decoration: BoxDecoration(
                        color: _page == i ? AppColors.primary : AppColors.border,
                        borderRadius: BorderRadius.circular(4),
                      ),
                    )),
                  ),
                  const Spacer(),
                  _page < 2
                      ? TextButton(onPressed: _done, child: Text('Lewati', style: GoogleFonts.plusJakartaSans(fontSize: 14, fontWeight: FontWeight.w600, color: AppColors.textSecondary)))
                      : FilledButton(onPressed: _done, child: const Text('Mulai')),
                  const SizedBox(width: 8),
                  if (_page < 2)
                    FilledButton(
                      onPressed: () => _controller.nextPage(duration: const Duration(milliseconds: 300), curve: Curves.easeInOut),
                      child: const Text('Lanjut'),
                    ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }
}

class _Slide extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;
  final Color color;

  const _Slide({required this.icon, required this.title, required this.subtitle, required this.color});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 32),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            width: 120,
            height: 120,
            decoration: BoxDecoration(color: color.withAlpha(20), borderRadius: BorderRadius.circular(32)),
            child: Icon(icon, size: 56, color: color),
          ),
          const SizedBox(height: 40),
          Text(title, style: GoogleFonts.plusJakartaSans(fontSize: 26, fontWeight: FontWeight.w700, color: AppColors.textPrimary, letterSpacing: -0.02), textAlign: TextAlign.center),
          const SizedBox(height: 16),
          Text(subtitle, style: GoogleFonts.plusJakartaSans(fontSize: 16, fontWeight: FontWeight.w400, color: AppColors.textSecondary, height: 1.6), textAlign: TextAlign.center),
        ],
      ),
    );
  }
}

