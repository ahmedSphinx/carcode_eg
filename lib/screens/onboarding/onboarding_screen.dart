// Onboarding Screen with 3 swipeable slides, Lottie animations, and Arabic-first design.
// Stores completion in SharedPreferences via SettingsRepository.

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:lottie/lottie.dart';
import 'package:go_router/go_router.dart';

import '../../blocs/app/app_bloc.dart';

class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({super.key});

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  final PageController _pageController = PageController();
  int _currentPage = 0;

  final List<OnboardingSlide> _slides = const [
    OnboardingSlide(
      titleAr: 'أدخل رقم الهيكل VIN',
      titleEn: 'Enter VIN Number',
      subtitleAr:
          'اكتب رقم الهيكل المكون من 17 حرفًا للحصول على معلومات السيارة',
      subtitleEn: 'Enter the 17-character VIN to get vehicle information',
      lottieAsset: 'assets/lottie/Car.json',
    ),
    OnboardingSlide(
      titleAr: 'امسح بالكاميرا',
      titleEn: 'Scan with Camera',
      subtitleAr: 'استخدم الماسح الضوئي لاستخراج VIN بدقة من لوحة السيارة',
      subtitleEn:
          'Use the scanner to extract VIN accurately from vehicle plate',
      lottieAsset: 'assets/lottie/scan.json',
    ),
    OnboardingSlide(
      titleAr: 'احفظ كملف PDF',
      titleEn: 'Save as PDF',
      subtitleAr: 'صدّر النتائج وشاركها بسهولة مع الآخرين',
      subtitleEn: 'Export results and share them easily with others',
      lottieAsset: 'assets/lottie/analysis.json',
    ),
  ];

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  void _onPageChanged(int page) {
    setState(() {
      _currentPage = page;
    });
  }

  void _nextPage() {
    if (_currentPage < _slides.length - 1) {
      _pageController.nextPage(
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeInOut,
      );
    } else {
      _completeOnboarding();
    }
  }

  void _skipOnboarding() {
    _completeOnboarding();
  }

  void _completeOnboarding() {
    // Mark onboarding as completed via AppBloc
    context.read<AppBloc>().add(const AppSetOnboardingSeen(true));

    // Navigate to login
    context.go('/login');
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isArabic = Localizations.localeOf(context).languageCode == 'ar';

    return Scaffold(
      backgroundColor: theme.colorScheme.background,
      body: SafeArea(
        child: Column(
          children: [
            // Skip button
            Padding(
              padding: const EdgeInsets.all(16.0),
              child: Align(
                alignment: isArabic ? Alignment.topLeft : Alignment.topRight,
                child: TextButton(
                  onPressed: _skipOnboarding,
                  child: Text(
                    isArabic ? 'تخطي' : 'Skip',
                    style: TextStyle(
                      color: theme.colorScheme.primary,
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ),
            ),

            // PageView with slides
            Expanded(
              child: PageView.builder(
                controller: _pageController,
                onPageChanged: _onPageChanged,
                itemCount: _slides.length,
                itemBuilder: (context, index) {
                  return _OnboardingSlideWidget(
                    slide: _slides[index],
                    isArabic: isArabic,
                  );
                },
              ),
            ),

            // Page indicators
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 24.0),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: List.generate(
                  _slides.length,
                  (index) => _PageIndicator(isActive: index == _currentPage),
                ),
              ),
            ),

            // Next/Get Started button
            Padding(
              padding: const EdgeInsets.all(24.0),
              child: SizedBox(
                width: double.infinity,
                height: 56,
                child: FilledButton(
                  onPressed: _nextPage,
                  style: FilledButton.styleFrom(
                    backgroundColor: theme.colorScheme.primary,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16),
                    ),
                  ),
                  child: Text(
                    _currentPage == _slides.length - 1
                        ? (isArabic ? 'بدء الاستخدام' : 'Get Started')
                        : (isArabic ? 'التالي' : 'Next'),
                    style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class OnboardingSlide {
  final String titleAr;
  final String titleEn;
  final String subtitleAr;
  final String subtitleEn;
  final String lottieAsset;

  const OnboardingSlide({
    required this.titleAr,
    required this.titleEn,
    required this.subtitleAr,
    required this.subtitleEn,
    required this.lottieAsset,
  });
}

class _OnboardingSlideWidget extends StatelessWidget {
  final OnboardingSlide slide;
  final bool isArabic;

  const _OnboardingSlideWidget({required this.slide, required this.isArabic});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 32.0),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          // Lottie animation
          SizedBox(
            height: 250,
            child: Lottie.asset(
              slide.lottieAsset,
              fit: BoxFit.contain,
              errorBuilder: (context, error, stackTrace) {
                // Fallback to icon if Lottie fails
                return Icon(
                  Icons.directions_car,
                  size: 120,
                  color: theme.colorScheme.primary,
                );
              },
            ),
          ),

          const SizedBox(height: 48),

          // Title
          Text(
            isArabic ? slide.titleAr : slide.titleEn,
            textAlign: TextAlign.center,
            style: theme.textTheme.headlineMedium?.copyWith(
              fontWeight: FontWeight.w700,
              color: theme.colorScheme.onBackground,
            ),
          ),

          const SizedBox(height: 16),

          // Subtitle
          Text(
            isArabic ? slide.subtitleAr : slide.subtitleEn,
            textAlign: TextAlign.center,
            style: theme.textTheme.bodyLarge?.copyWith(
              color: theme.colorScheme.onBackground.withValues(alpha: 0.7),
              height: 1.5,
            ),
          ),
        ],
      ),
    );
  }
}

class _PageIndicator extends StatelessWidget {
  final bool isActive;

  const _PageIndicator({required this.isActive});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return AnimatedContainer(
      duration: const Duration(milliseconds: 300),
      margin: const EdgeInsets.symmetric(horizontal: 4.0),
      height: 8,
      width: isActive ? 24 : 8,
      decoration: BoxDecoration(
        color: isActive
            ? theme.colorScheme.primary
            : theme.colorScheme.onBackground.withValues(alpha: 0.3),
        borderRadius: BorderRadius.circular(4),
      ),
    );
  }
}
