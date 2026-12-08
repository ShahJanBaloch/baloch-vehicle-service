import 'package:flutter/material.dart';

class AuthPageLayout extends StatelessWidget {
  const AuthPageLayout({
    super.key,
    required this.eyebrow,
    required this.heading,
    required this.subtitle,
    required this.child,
  });

  final String eyebrow;
  final String heading;
  final String subtitle;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF5F7FA),
      body: SafeArea(
        child: LayoutBuilder(
          builder: (context, constraints) {
            if (constraints.maxWidth >= 900) {
              return Row(
                children: [
                  const Expanded(flex: 5, child: _BrandPanel()),
                  Expanded(
                    flex: 6,
                    child: Center(
                      child: ConstrainedBox(
                        constraints: const BoxConstraints(maxWidth: 480),
                        child: SingleChildScrollView(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 48,
                            vertical: 40,
                          ),
                          child: _AuthFormPanel(
                            eyebrow: eyebrow,
                            heading: heading,
                            subtitle: subtitle,
                            child: child,
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              );
            }

            return SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(24, 28, 24, 36),
              child: Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 480),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      const _CompactBrand(),
                      const SizedBox(height: 32),
                      _AuthFormPanel(
                        eyebrow: eyebrow,
                        heading: heading,
                        subtitle: subtitle,
                        child: child,
                      ),
                    ],
                  ),
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}

class _BrandPanel extends StatelessWidget {
  const _BrandPanel();

  static const _navy = Color(0xFF142B45);
  static const _teal = Color(0xFF13A89E);

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    return Container(
      color: _navy,
      child: Stack(
        clipBehavior: Clip.hardEdge,
        children: [
          Positioned(
            right: -100,
            top: -100,
            child: Container(
              width: 380,
              height: 380,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(color: Colors.white.withValues(alpha: .08)),
              ),
            ),
          ),
          Positioned(
            right: -40,
            bottom: -180,
            child: Container(
              width: 480,
              height: 480,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(color: Colors.white.withValues(alpha: .06)),
              ),
            ),
          ),
          Positioned.fill(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(48),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const _BrandLockup(inverse: true),
                  const SizedBox(height: 52),
                  Container(
                    width: 68,
                    height: 4,
                    decoration: BoxDecoration(
                      color: _teal,
                      borderRadius: BorderRadius.circular(4),
                    ),
                  ),
                  const SizedBox(height: 24),
                  Text(
                    'Vehicle care,\nmade simple.',
                    style: textTheme.displaySmall?.copyWith(
                      color: Colors.white,
                      fontWeight: FontWeight.w700,
                      height: 1.12,
                    ),
                  ),
                  const SizedBox(height: 18),
                  Text(
                    'Book trusted service, manage your vehicles, and keep every visit on track.',
                    style: textTheme.bodyLarge?.copyWith(
                      color: Colors.white.withValues(alpha: .72),
                      height: 1.65,
                    ),
                  ),
                  const SizedBox(height: 36),
                  const _VehicleIllustration(),
                  const SizedBox(height: 44),
                  Row(
                    children: [
                      const Icon(
                        Icons.verified_outlined,
                        color: _teal,
                        size: 19,
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Text(
                          'Reliable service. Clear updates. One place.',
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: textTheme.bodySmall?.copyWith(
                            color: Colors.white.withValues(alpha: .68),
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _AuthFormPanel extends StatelessWidget {
  const _AuthFormPanel({
    required this.eyebrow,
    required this.heading,
    required this.subtitle,
    required this.child,
  });

  final String eyebrow;
  final String heading;
  final String subtitle;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          eyebrow.toUpperCase(),
          style: textTheme.labelMedium?.copyWith(
            color: const Color(0xFF13A89E),
            letterSpacing: 1.5,
            fontWeight: FontWeight.w700,
          ),
        ),
        const SizedBox(height: 12),
        Text(
          heading,
          style: textTheme.headlineMedium?.copyWith(
            color: const Color(0xFF142B45),
            fontWeight: FontWeight.w700,
            letterSpacing: -0.8,
          ),
        ),
        const SizedBox(height: 8),
        Text(
          subtitle,
          style: textTheme.bodyMedium?.copyWith(
            color: const Color(0xFF718096),
            height: 1.55,
          ),
        ),
        const SizedBox(height: 30),
        child,
      ],
    );
  }
}

class _CompactBrand extends StatelessWidget {
  const _CompactBrand();

  @override
  Widget build(BuildContext context) {
    return const _BrandLockup(inverse: false);
  }
}

class _BrandLockup extends StatelessWidget {
  const _BrandLockup({required this.inverse});

  final bool inverse;

  @override
  Widget build(BuildContext context) {
    final foreground = inverse ? Colors.white : const Color(0xFF142B45);
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 44,
          height: 44,
          decoration: BoxDecoration(
            color: inverse
                ? Colors.white.withValues(alpha: .10)
                : const Color(0xFFE7F4F3),
            borderRadius: BorderRadius.circular(13),
          ),
          child: const Icon(
            Icons.car_repair_rounded,
            color: Color(0xFF13A89E),
            size: 26,
          ),
        ),
        const SizedBox(width: 12),
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'BALOCH VEHICLE',
              style: Theme.of(context).textTheme.labelLarge?.copyWith(
                    color: foreground,
                    fontWeight: FontWeight.w800,
                    letterSpacing: 1.2,
                  ),
            ),
            const SizedBox(height: 2),
            Text(
              'SERVICE & CARE',
              style: Theme.of(context).textTheme.labelSmall?.copyWith(
                    color: inverse
                        ? Colors.white.withValues(alpha: .60)
                        : const Color(0xFF718096),
                    letterSpacing: 1.5,
                  ),
            ),
          ],
        ),
      ],
    );
  }
}

class _VehicleIllustration extends StatelessWidget {
  const _VehicleIllustration();

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final compact = constraints.maxWidth < 420;
        return Container(
          height: compact ? 148 : 180,
          padding: EdgeInsets.symmetric(
            horizontal: compact ? 12 : 28,
            vertical: 20,
          ),
          decoration: BoxDecoration(
            color: Colors.white.withValues(alpha: .06),
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: Colors.white.withValues(alpha: .10)),
          ),
          child: compact
              ? const Row(
                  children: [
                    Icon(
                      Icons.directions_car_filled_rounded,
                      color: Colors.white,
                      size: 62,
                    ),
                    SizedBox(width: 8),
                    Expanded(child: _FeatureList(compact: true)),
                  ],
                )
              : const Row(
                  children: [
                    Expanded(
                      child: Stack(
                        alignment: Alignment.center,
                        children: [
                          _VehicleCircle(),
                          Icon(
                            Icons.directions_car_filled_rounded,
                            color: Colors.white,
                            size: 104,
                          ),
                          Positioned(
                            right: 12,
                            top: 16,
                            child: _BuildBadge(),
                          ),
                        ],
                      ),
                    ),
                    SizedBox(width: 20),
                    _FeatureList(),
                  ],
                ),
        );
      },
    );
  }
}

class _VehicleCircle extends StatelessWidget {
  const _VehicleCircle();

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 150,
      height: 110,
      decoration: BoxDecoration(
        color: const Color(0xFF294968).withValues(alpha: .55),
        shape: BoxShape.circle,
      ),
    );
  }
}

class _BuildBadge extends StatelessWidget {
  const _BuildBadge();

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(10),
      decoration: const BoxDecoration(
        color: _BrandPanel._teal,
        shape: BoxShape.circle,
      ),
      child: const Icon(
        Icons.build_rounded,
        size: 18,
        color: Colors.white,
      ),
    );
  }
}

class _FeatureList extends StatelessWidget {
  const _FeatureList({this.compact = false});

  final bool compact;

  @override
  Widget build(BuildContext context) {
    final spacing = compact ? 8.0 : 14.0;
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        _FeatureLine(label: 'Service bookings', compact: compact),
        SizedBox(height: spacing),
        _FeatureLine(label: 'Vehicle records', compact: compact),
        SizedBox(height: spacing),
        _FeatureLine(label: 'Live status updates', compact: compact),
      ],
    );
  }
}

class _FeatureLine extends StatelessWidget {
  const _FeatureLine({required this.label, this.compact = false});

  final String label;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Icon(
          Icons.check_circle,
          color: const Color(0xFF13A89E),
          size: compact ? 14 : 16,
        ),
        SizedBox(width: compact ? 6 : 8),
        Flexible(
          child: Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: (compact
                    ? Theme.of(context).textTheme.labelSmall
                    : Theme.of(context).textTheme.bodySmall)
                ?.copyWith(
              color: Colors.white.withValues(alpha: .76),
            ),
          ),
        ),
      ],
    );
  }
}
