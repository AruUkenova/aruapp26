import 'dart:async';
import 'package:flutter/material.dart';
import 'package:lottie/lottie.dart';

void main() => runApp(const MyApp());

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Beauty Animations',
      theme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xFFB455D4)),
      ),
      home: const OnboardingScreen(),
    );
  }
}

/// Custom route transition: fade + slide
Route<T> fadeSlideRoute<T>(Widget page) {
  return PageRouteBuilder<T>(
    transitionDuration: const Duration(milliseconds: 420),
    reverseTransitionDuration: const Duration(milliseconds: 320),
    pageBuilder: (_, _, _) => page,
    transitionsBuilder: (_, animation, _, child) {
      final fade = CurvedAnimation(parent: animation, curve: Curves.easeOut);
      final slide = Tween<Offset>(
        begin: const Offset(0.06, 0.02),
        end: Offset.zero,
      ).animate(CurvedAnimation(parent: animation, curve: Curves.easeOutCubic));

      return FadeTransition(
        opacity: fade,
        child: SlideTransition(position: slide, child: child),
      );
    },
  );
}

/// ---------------------------
/// ONBOARDING (3 pages) + animated indicators
/// ---------------------------
class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({super.key});

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  final _controller = PageController();
  int _index = 0;

  final _pages = const [
    _OnbPage(
      title: 'Найди свой салон',
      text: 'Список салонов + красивый Hero-переход в детали.',
      icon: Icons.storefront,
    ),
    _OnbPage(
      title: 'Быстрая запись',
      text: 'В деталях: кнопка “Записаться” и success-анимация.',
      icon: Icons.event_available,
    ),
    _OnbPage(
      title: 'Смена контента',
      text: 'AnimatedSwitcher переключает услуги с плавным переходом.',
      icon: Icons.swap_horiz,
    ),
  ];

  @override
  Widget build(BuildContext context) {
    final isLast = _index == _pages.length - 1;

    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: PageView.builder(
                controller: _controller,
                itemCount: _pages.length,
                onPageChanged: (i) => setState(() => _index = i),
                itemBuilder: (_, i) => _pages[i],
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 8, 20, 20),
              child: Row(
                children: [
                  TextButton(
                    onPressed: () => _controller.animateToPage(
                      _pages.length - 1,
                      duration: const Duration(milliseconds: 350),
                      curve: Curves.easeOut,
                    ),
                    child: const Text('Пропустить'),
                  ),
                  const Spacer(),
                  _Indicators(activeIndex: _index, count: _pages.length),
                  const Spacer(),
                  FilledButton(
                    onPressed: () {
                      if (!isLast) {
                        _controller.nextPage(
                          duration: const Duration(milliseconds: 350),
                          curve: Curves.easeOut,
                        );
                      } else {
                        Navigator.of(context).pushReplacement(
                          fadeSlideRoute(const SalonListScreen()),
                        );
                      }
                    },
                    child: Text(isLast ? 'Старт' : 'Далее'),
                  ),
                ],
              ),
            )
          ],
        ),
      ),
    );
  }
}

class _OnbPage extends StatelessWidget {
  final String title;
  final String text;
  final IconData icon;

  const _OnbPage({
    required this.title,
    required this.text,
    required this.icon,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(24),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 520),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(icon, size: 84),
              const SizedBox(height: 18),
              Text(title,
                  textAlign: TextAlign.center,
                  style: Theme.of(context).textTheme.headlineMedium),
              const SizedBox(height: 10),
              Text(text,
                  textAlign: TextAlign.center,
                  style: Theme.of(context).textTheme.bodyLarge),
            ],
          ),
        ),
      ),
    );
  }
}

class _Indicators extends StatelessWidget {
  final int activeIndex;
  final int count;

  const _Indicators({required this.activeIndex, required this.count});

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: List.generate(count, (i) {
        final active = i == activeIndex;
        return AnimatedContainer(
          duration: const Duration(milliseconds: 260),
          curve: Curves.easeOutCubic,
          margin: const EdgeInsets.symmetric(horizontal: 4),
          height: 10,
          width: active ? 28 : 10,
          decoration: BoxDecoration(
            color: active
                ? Theme.of(context).colorScheme.primary
                : Theme.of(context).colorScheme.primary.withValues(alpha: 0.25),
            borderRadius: BorderRadius.circular(999),
          ),
        );
      }),
    );
  }
}

/// ---------------------------
/// DATA: beauty salons
/// ---------------------------
class Salon {
  final String id;
  final String name;
  final String tagline;
  final double rating;
  final Color accent;
  final IconData icon;

  const Salon({
    required this.id,
    required this.name,
    required this.tagline,
    required this.rating,
    required this.accent,
    required this.icon,
  });
}

const salons = <Salon>[
  Salon(
    id: 's1',
    name: 'Blush Studio',
    tagline: 'Макияж • Брови • Укладка',
    rating: 4.9,
    accent: Color(0xFFE84AA5),
    icon: Icons.face_retouching_natural,
  ),
  Salon(
    id: 's2',
    name: 'Glow Skin',
    tagline: 'Уход • Чистка • Пилинги',
    rating: 4.8,
    accent: Color(0xFF2BA7A0),
    icon: Icons.spa,
  ),
  Salon(
    id: 's3',
    name: 'Nail Bloom',
    tagline: 'Маникюр • Дизайн • Педикюр',
    rating: 4.7,
    accent: Color(0xFF7C5CFF),
    icon: Icons.back_hand,
  ),
];

/// ---------------------------
/// SCREEN 1: List + Hero avatar + separate LOADING lottie usage
/// ---------------------------
class SalonListScreen extends StatefulWidget {
  const SalonListScreen({super.key});

  @override
  State<SalonListScreen> createState() => _SalonListScreenState();
}

class _SalonListScreenState extends State<SalonListScreen> {
  bool _showLoading = true;

  @override
  void initState() {
    super.initState();
    // имитируем загрузку списка
    Future<void>.delayed(const Duration(seconds: 2), () {
      if (mounted) setState(() => _showLoading = false);
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Салоны красоты')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          // ✅ отдельное использование loading.json (НЕ вместе с success)
          AnimatedSwitcher(
            duration: const Duration(milliseconds: 300),
            transitionBuilder: (child, anim) => FadeTransition(
              opacity: anim,
              child: SizeTransition(sizeFactor: anim, child: child),
            ),
            child: _showLoading
                ? const _LoadingBanner(key: ValueKey('loading'))
                : const SizedBox.shrink(key: ValueKey('empty')),
          ),

          const SizedBox(height: 12),

          ...salons.map((s) => Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: _SalonCard(
                  salon: s,
                  onTap: () => Navigator.of(context).push(
                    fadeSlideRoute(SalonDetailsScreen(salon: s)),
                  ),
                ),
              )),
        ],
      ),
    );
  }
}

class _LoadingBanner extends StatelessWidget {
  const _LoadingBanner({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(18),
        color: Theme.of(context).colorScheme.primary.withValues(alpha: 0.08),
        border: Border.all(
          color: Theme.of(context).colorScheme.primary.withValues(alpha: 0.18),
        ),
      ),
      child: Row(
        children: [
          SizedBox(
            width: 56,
            height: 56,
            child: Lottie.asset('assets/lottie/loading.json', repeat: true),
          ),
          const SizedBox(width: 12),
          const Expanded(
            child: Text(
              'Ищем лучшие салоны рядом…',
              style: TextStyle(fontWeight: FontWeight.w600),
            ),
          ),
        ],
      ),
    );
  }
}

class _SalonCard extends StatelessWidget {
  final Salon salon;
  final VoidCallback onTap;

  const _SalonCard({required this.salon, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Theme.of(context).colorScheme.surface,
      borderRadius: BorderRadius.circular(18),
      elevation: 1,
      child: InkWell(
        borderRadius: BorderRadius.circular(18),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Row(
            children: [
              Hero(
                tag: 'salon_${salon.id}',
                child: _SalonAvatar(salon: salon, size: 56),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(salon.name,
                        style: Theme.of(context).textTheme.titleMedium),
                    const SizedBox(height: 4),
                    Text(salon.tagline,
                        style: Theme.of(context).textTheme.bodyMedium),
                    const SizedBox(height: 6),
                    Row(
                      children: [
                        const Icon(Icons.star, size: 16),
                        const SizedBox(width: 4),
                        Text('${salon.rating}'),
                      ],
                    )
                  ],
                ),
              ),
              const Icon(Icons.chevron_right),
            ],
          ),
        ),
      ),
    );
  }
}

class _SalonAvatar extends StatelessWidget {
  final Salon salon;
  final double size;

  const _SalonAvatar({required this.salon, required this.size});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: salon.accent.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: salon.accent.withValues(alpha: 0.25)),
      ),
      child: Icon(salon.icon, color: salon.accent),
    );
  }
}

/// ---------------------------
/// SCREEN 2: Details + Hero + smooth appear + AnimatedSwitcher demo
/// + separate SUCCESS lottie usage
/// ---------------------------
class SalonDetailsScreen extends StatefulWidget {
  final Salon salon;

  const SalonDetailsScreen({super.key, required this.salon});

  @override
  State<SalonDetailsScreen> createState() => _SalonDetailsScreenState();
}

class _SalonDetailsScreenState extends State<SalonDetailsScreen> {
  bool _showDetails = false;

  // for AnimatedSwitcher demo
  bool _showMakeup = true;

  // ✅ отдельное использование success.json (показываем после записи)
  bool _showSuccess = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      setState(() => _showDetails = true);
    });
  }

  Future<void> _book() async {
    setState(() => _showSuccess = true);
    await Future<void>.delayed(const Duration(milliseconds: 1400));
    if (mounted) setState(() => _showSuccess = false);
  }

  @override
  Widget build(BuildContext context) {
    final s = widget.salon;

    return Scaffold(
      appBar: AppBar(title: Text(s.name)),
      body: Stack(
        children: [
          ListView(
            padding: const EdgeInsets.all(16),
            children: [
              Row(
                children: [
                  Hero(
                    tag: 'salon_${s.id}',
                    child: _SalonAvatar(salon: s, size: 92),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Text(
                      s.tagline,
                      style: Theme.of(context).textTheme.titleLarge,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 18),

              // smooth appear block
              AnimatedOpacity(
                opacity: _showDetails ? 1 : 0,
                duration: const Duration(milliseconds: 420),
                curve: Curves.easeOut,
                child: AnimatedSlide(
                  offset: _showDetails ? Offset.zero : const Offset(0, 0.06),
                  duration: const Duration(milliseconds: 420),
                  curve: Curves.easeOutCubic,
                  child: _DetailsCard(salon: s),
                ),
              ),

              const SizedBox(height: 16),

              Text('Услуги',
                  style: Theme.of(context).textTheme.titleMedium),
              const SizedBox(height: 10),

              Row(
                children: [
                  Expanded(
                    child: FilledButton.tonal(
                      onPressed: () => setState(() => _showMakeup = true),
                      child: const Text('Бьюти'),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: FilledButton.tonal(
                      onPressed: () => setState(() => _showMakeup = false),
                      child: const Text('Уход'),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),

              // ✅ AnimatedSwitcher (разные карточки)
              AnimatedSwitcher(
                duration: const Duration(milliseconds: 380),
                switchInCurve: Curves.easeOutCubic,
                switchOutCurve: Curves.easeInCubic,
                transitionBuilder: (child, anim) {
                  // fade + scale
                  return FadeTransition(
                    opacity: anim,
                    child: ScaleTransition(
                      scale: Tween<double>(begin: 0.96, end: 1.0).animate(anim),
                      child: child,
                    ),
                  );
                },
                child: _showMakeup
                    ? _ServicePanel(
                        key: const ValueKey('beauty'),
                        title: 'Брови + макияж',
                        text: 'Форма бровей, ламинирование, дневной/вечерний макияж.',
                        accent: s.accent,
                        icon: Icons.brush,
                      )
                    : _ServicePanel(
                        key: const ValueKey('care'),
                        title: 'Уход за кожей',
                        text: 'Чистка, маски, массаж лица, базовый уход.',
                        accent: s.accent,
                        icon: Icons.spa,
                      ),
              ),

              const SizedBox(height: 18),

              FilledButton(
                onPressed: _book,
                child: const Text('Записаться'),
              ),
            ],
          ),

          // ✅ отдельное использование success.json (НЕ вместе с loading)
          if (_showSuccess) const _SuccessToast(),
        ],
      ),
    );
  }
}

class _DetailsCard extends StatelessWidget {
  final Salon salon;
  const _DetailsCard({required this.salon});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(18),
        color: salon.accent.withValues(alpha: 0.08),
        border: Border.all(color: salon.accent.withValues(alpha: 0.18)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Детали',
              style: Theme.of(context).textTheme.titleMedium),
          const SizedBox(height: 8),
          const Text(
            'Этот блок появляется с fade + slide после открытия экрана.\n'
            'Hero-анимация соединяет аватар в списке и на экране деталей.',
          ),
          const SizedBox(height: 10),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: const [
              _MiniChip(text: 'Hero'),
              _MiniChip(text: 'AnimatedOpacity'),
              _MiniChip(text: 'AnimatedSlide'),
              _MiniChip(text: 'PageRouteBuilder'),
              _MiniChip(text: 'AnimatedSwitcher'),
              _MiniChip(text: 'Lottie'),
            ],
          )
        ],
      ),
    );
  }
}

class _MiniChip extends StatelessWidget {
  final String text;
  const _MiniChip({required this.text});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surface,
        borderRadius: BorderRadius.circular(999),
        border: Border.all(color: Theme.of(context).colorScheme.outlineVariant),
      ),
      child: Text(text),
    );
  }
}

class _ServicePanel extends StatelessWidget {
  final String title;
  final String text;
  final Color accent;
  final IconData icon;

  const _ServicePanel({
    super.key,
    required this.title,
    required this.text,
    required this.accent,
    required this.icon,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      key: key,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(18),
        color: accent.withValues(alpha: 0.10),
        border: Border.all(color: accent.withValues(alpha: 0.22)),
      ),
      child: Row(
        children: [
          Icon(icon, color: accent),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: Theme.of(context).textTheme.titleMedium),
                const SizedBox(height: 4),
                Text(text),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// ✅ success.json used here only
class _SuccessToast extends StatelessWidget {
  const _SuccessToast();

  @override
  Widget build(BuildContext context) {
    return Positioned(
      left: 16,
      right: 16,
      bottom: 16,
      child: Material(
        elevation: 8,
        borderRadius: BorderRadius.circular(18),
        child: Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(18),
            color: Theme.of(context).colorScheme.surface,
          ),
          child: Row(
            children: [
              SizedBox(
                width: 54,
                height: 54,
                child: Lottie.asset('assets/lottie/success.json', repeat: false),
              ),
              const SizedBox(width: 10),
              const Expanded(
                child: Text(
                  'Запись подтверждена! До встречи 💖',
                  style: TextStyle(fontWeight: FontWeight.w600),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
