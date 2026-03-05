import 'dart:async';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../theme/app_theme.dart';

enum OrderStatus { placed, preparing, onTheWay, delivered }

class OrderTrackingScreen extends StatefulWidget {
  const OrderTrackingScreen({super.key});

  @override
  State<OrderTrackingScreen> createState() => _OrderTrackingScreenState();
}

class _OrderTrackingScreenState extends State<OrderTrackingScreen>
    with TickerProviderStateMixin {
  OrderStatus _status = OrderStatus.placed;
  Timer? _progressTimer;
  int _etaMinutes = 28;
  Timer? _etaTimer;

  late final AnimationController _pulseController;
  late final Animation<double> _pulseAnim;

  final String _orderId =
      '#FD${DateTime.now().millisecondsSinceEpoch % 100000}';

  static const _steps = [
    _TrackingStep(
      icon: Icons.check_circle_outline,
      title: 'Order Placed',
      subtitle: 'Your order has been received',
    ),
    _TrackingStep(
      icon: Icons.restaurant_outlined,
      title: 'Preparing',
      subtitle: 'The restaurant is cooking your food',
    ),
    _TrackingStep(
      icon: Icons.delivery_dining_outlined,
      title: 'On The Way',
      subtitle: 'Your rider is heading to you',
    ),
    _TrackingStep(
      icon: Icons.home_outlined,
      title: 'Delivered',
      subtitle: 'Enjoy your meal!',
    ),
  ];

  @override
  void initState() {
    super.initState();
    _pulseController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 900),
    )..repeat(reverse: true);
    _pulseAnim = Tween<double>(begin: 0.8, end: 1.0).animate(
      CurvedAnimation(parent: _pulseController, curve: Curves.easeInOut),
    );

    // Auto-advance status for demo
    _progressTimer = Timer.periodic(const Duration(seconds: 4), (t) {
      if (!mounted) return;
      setState(() {
        switch (_status) {
          case OrderStatus.placed:
            _status = OrderStatus.preparing;
          case OrderStatus.preparing:
            _status = OrderStatus.onTheWay;
          case OrderStatus.onTheWay:
            _status = OrderStatus.delivered;
            t.cancel();
            _etaTimer?.cancel();
          case OrderStatus.delivered:
            t.cancel();
        }
      });
    });

    // Count down ETA
    _etaTimer = Timer.periodic(const Duration(seconds: 1), (t) {
      if (!mounted) return;
      if (_etaMinutes > 0) {
        setState(() => _etaMinutes--);
      } else {
        t.cancel();
      }
    });
  }

  @override
  void dispose() {
    _progressTimer?.cancel();
    _etaTimer?.cancel();
    _pulseController.dispose();
    super.dispose();
  }

  int get _currentStep => _status.index;

  @override
  Widget build(BuildContext context) {
    final isDelivered = _status == OrderStatus.delivered;

    return Scaffold(
      backgroundColor: AppTheme.surface,
      appBar: AppBar(
        title: Text('Order ${_orderId}'),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => Navigator.popUntil(context, (r) => r.isFirst),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.headset_mic_outlined),
            onPressed: () {},
            tooltip: 'Support',
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          // ETA / Delivered header card
          _ETACard(
            isDelivered: isDelivered,
            eta: _etaMinutes,
            status: _status,
            pulseAnim: _pulseAnim,
          ),
          const SizedBox(height: 16),
          // Map placeholder
          _MapPlaceholder(status: _status),
          const SizedBox(height: 16),
          // Progress stepper
          _ProgressCard(steps: _steps, currentStep: _currentStep),
          const SizedBox(height: 16),
          // Driver info
          if (_status == OrderStatus.onTheWay ||
              _status == OrderStatus.delivered)
            _DriverCard(),
          if (_status == OrderStatus.onTheWay ||
              _status == OrderStatus.delivered)
            const SizedBox(height: 16),
          // Order summary
          _OrderSummaryCard(orderId: _orderId),
          const SizedBox(height: 80),
        ],
      ),
      bottomNavigationBar: isDelivered
          ? Container(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 28),
              decoration: BoxDecoration(
                color: AppTheme.card,
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.08),
                    blurRadius: 16,
                    offset: const Offset(0, -4),
                  ),
                ],
              ),
              child: ElevatedButton(
                onPressed: () => Navigator.popUntil(context, (r) => r.isFirst),
                child: const Text('Order Again'),
              ),
            )
          : null,
    );
  }
}

class _ETACard extends StatelessWidget {
  final bool isDelivered;
  final int eta;
  final OrderStatus status;
  final Animation<double> pulseAnim;

  const _ETACard({
    required this.isDelivered,
    required this.eta,
    required this.status,
    required this.pulseAnim,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: isDelivered
              ? [const Color(0xFF4CAF50), const Color(0xFF81C784)]
              : [AppTheme.primary, const Color(0xFFFF8E53)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: (isDelivered ? AppTheme.success : AppTheme.primary)
                .withOpacity(0.3),
            blurRadius: 20,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  isDelivered ? '🎉 Delivered!' : 'Estimated Arrival',
                  style: GoogleFonts.poppins(
                    fontSize: 13,
                    color: Colors.white.withOpacity(0.85),
                  ),
                ),
                const SizedBox(height: 4),
                if (!isDelivered) ...[
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Text(
                        '$eta',
                        style: GoogleFonts.poppins(
                          fontSize: 44,
                          fontWeight: FontWeight.w800,
                          color: Colors.white,
                          height: 1,
                        ),
                      ),
                      Padding(
                        padding: const EdgeInsets.only(bottom: 6, left: 4),
                        child: Text(
                          'min',
                          style: GoogleFonts.poppins(
                            fontSize: 18,
                            color: Colors.white.withOpacity(0.85),
                          ),
                        ),
                      ),
                    ],
                  ),
                ] else ...[
                  Text(
                    'Your food has arrived!',
                    style: GoogleFonts.poppins(
                      fontSize: 20,
                      fontWeight: FontWeight.w700,
                      color: Colors.white,
                    ),
                  ),
                ],
                const SizedBox(height: 4),
                Text(
                  _statusMessage(status),
                  style: GoogleFonts.poppins(
                    fontSize: 12,
                    color: Colors.white.withOpacity(0.8),
                  ),
                ),
              ],
            ),
          ),
          if (!isDelivered)
            ScaleTransition(
              scale: pulseAnim,
              child: Container(
                width: 72,
                height: 72,
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.2),
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  Icons.delivery_dining,
                  color: Colors.white,
                  size: 40,
                ),
              ),
            )
          else
            const Text('🏠', style: TextStyle(fontSize: 60)),
        ],
      ),
    );
  }

  String _statusMessage(OrderStatus s) {
    switch (s) {
      case OrderStatus.placed:
        return 'Waiting for restaurant to confirm';
      case OrderStatus.preparing:
        return 'Restaurant is preparing your food';
      case OrderStatus.onTheWay:
        return 'Rider is on the way to you';
      case OrderStatus.delivered:
        return 'Bon appétit!';
    }
  }
}

class _MapPlaceholder extends StatelessWidget {
  final OrderStatus status;
  const _MapPlaceholder({required this.status});

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 180,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(16),
        color: const Color(0xFFE8F5E9),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 10,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(16),
        child: Stack(
          children: [
            // Grid lines simulating a map
            CustomPaint(
              size: const Size(double.infinity, 180),
              painter: _MapGridPainter(),
            ),
            // Route line
            CustomPaint(
              size: const Size(double.infinity, 180),
              painter: _RoutePainter(status: status),
            ),
            // Restaurant pin
            const Positioned(
              left: 60,
              top: 50,
              child: _MapPin(emoji: '🍔', label: 'Restaurant'),
            ),
            // Home pin
            const Positioned(
              right: 55,
              bottom: 45,
              child: _MapPin(emoji: '🏠', label: 'Your Home'),
            ),
            // Rider dot (animated position)
            if (status == OrderStatus.onTheWay)
              Positioned(
                left: MediaQuery.of(context).size.width * 0.40,
                top: 70,
                child: Container(
                  width: 28,
                  height: 28,
                  decoration: BoxDecoration(
                    color: AppTheme.primary,
                    shape: BoxShape.circle,
                    border: Border.all(color: Colors.white, width: 2),
                    boxShadow: [
                      BoxShadow(
                        color: AppTheme.primary.withOpacity(0.4),
                        blurRadius: 8,
                        spreadRadius: 2,
                      ),
                    ],
                  ),
                  child: const Center(
                    child: Text('🛵', style: TextStyle(fontSize: 14)),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _MapGridPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = const Color(0xFFCEE8D0)
      ..strokeWidth = 1;

    for (double x = 0; x < size.width; x += 40) {
      canvas.drawLine(Offset(x, 0), Offset(x, size.height), paint);
    }
    for (double y = 0; y < size.height; y += 40) {
      canvas.drawLine(Offset(0, y), Offset(size.width, y), paint);
    }
  }

  @override
  bool shouldRepaint(_) => false;
}

class _RoutePainter extends CustomPainter {
  final OrderStatus status;
  const _RoutePainter({required this.status});

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = AppTheme.primary.withOpacity(0.6)
      ..strokeWidth = 3
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round;

    final path = Path()
      ..moveTo(80, 70)
      ..cubicTo(
        size.width * 0.3,
        60,
        size.width * 0.6,
        size.height - 60,
        size.width - 75,
        size.height - 65,
      );

    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(_) => false;
}

class _MapPin extends StatelessWidget {
  final String emoji;
  final String label;

  const _MapPin({required this.emoji, required this.label});

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 36,
          height: 36,
          decoration: BoxDecoration(
            color: Colors.white,
            shape: BoxShape.circle,
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.15),
                blurRadius: 6,
                offset: const Offset(0, 2),
              ),
            ],
          ),
          child: Center(
            child: Text(emoji, style: const TextStyle(fontSize: 18)),
          ),
        ),
        Container(
          margin: const EdgeInsets.only(top: 2),
          padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 2),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(4),
            boxShadow: [
              BoxShadow(color: Colors.black.withOpacity(0.1), blurRadius: 4),
            ],
          ),
          child: Text(
            label,
            style: GoogleFonts.poppins(
              fontSize: 9,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
      ],
    );
  }
}

class _ProgressCard extends StatelessWidget {
  final List<_TrackingStep> steps;
  final int currentStep;

  const _ProgressCard({required this.steps, required this.currentStep});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppTheme.card,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 10,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(
                Icons.track_changes_outlined,
                color: AppTheme.primary,
                size: 18,
              ),
              const SizedBox(width: 8),
              Text(
                'Order Progress',
                style: GoogleFonts.poppins(
                  fontSize: 14,
                  fontWeight: FontWeight.w700,
                  color: AppTheme.textPrimary,
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          ...List.generate(steps.length, (i) {
            final isCompleted = i <= currentStep;
            final isActive = i == currentStep;
            final isLast = i == steps.length - 1;
            return _StepRow(
              step: steps[i],
              isCompleted: isCompleted,
              isActive: isActive,
              isLast: isLast,
              index: i,
            );
          }),
        ],
      ),
    );
  }
}

class _StepRow extends StatelessWidget {
  final _TrackingStep step;
  final bool isCompleted;
  final bool isActive;
  final bool isLast;
  final int index;

  const _StepRow({
    required this.step,
    required this.isCompleted,
    required this.isActive,
    required this.isLast,
    required this.index,
  });

  @override
  Widget build(BuildContext context) {
    final Color circleColor = isCompleted ? AppTheme.primary : AppTheme.divider;

    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Timeline column
        SizedBox(
          width: 36,
          child: Column(
            children: [
              AnimatedContainer(
                duration: const Duration(milliseconds: 500),
                width: 32,
                height: 32,
                decoration: BoxDecoration(
                  color: isCompleted
                      ? AppTheme.primary.withOpacity(0.15)
                      : const Color(0xFFF5F5F5),
                  shape: BoxShape.circle,
                  border: Border.all(
                    color: circleColor,
                    width: isActive ? 2.5 : 1.5,
                  ),
                ),
                child: Icon(
                  isCompleted && !isActive ? Icons.check : step.icon,
                  size: 16,
                  color: isCompleted
                      ? AppTheme.primary
                      : AppTheme.textSecondary,
                ),
              ),
              if (!isLast)
                AnimatedContainer(
                  duration: const Duration(milliseconds: 500),
                  width: 2,
                  height: 32,
                  color: isCompleted && index < 3
                      ? AppTheme.primary.withOpacity(0.4)
                      : AppTheme.divider,
                  margin: const EdgeInsets.symmetric(vertical: 4),
                ),
            ],
          ),
        ),
        const SizedBox(width: 12),
        // Text
        Expanded(
          child: Padding(
            padding: const EdgeInsets.only(top: 6, bottom: 36),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  step.title,
                  style: GoogleFonts.poppins(
                    fontSize: 13,
                    fontWeight: isActive ? FontWeight.w700 : FontWeight.w500,
                    color: isCompleted
                        ? AppTheme.textPrimary
                        : AppTheme.textSecondary,
                  ),
                ),
                if (isActive || isCompleted)
                  Text(
                    step.subtitle,
                    style: GoogleFonts.poppins(
                      fontSize: 11,
                      color: AppTheme.textSecondary,
                    ),
                  ),
              ],
            ),
          ),
        ),
        if (isActive)
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
            decoration: BoxDecoration(
              color: AppTheme.primary.withOpacity(0.1),
              borderRadius: BorderRadius.circular(20),
            ),
            child: Text(
              'Active',
              style: GoogleFonts.poppins(
                fontSize: 10,
                fontWeight: FontWeight.w600,
                color: AppTheme.primary,
              ),
            ),
          ),
      ],
    );
  }
}

class _DriverCard extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppTheme.card,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 10,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(
                Icons.delivery_dining_outlined,
                color: AppTheme.primary,
                size: 18,
              ),
              const SizedBox(width: 8),
              Text(
                'Your Rider',
                style: GoogleFonts.poppins(
                  fontSize: 14,
                  fontWeight: FontWeight.w700,
                  color: AppTheme.textPrimary,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Container(
                width: 48,
                height: 48,
                decoration: BoxDecoration(
                  color: AppTheme.primary.withOpacity(0.15),
                  shape: BoxShape.circle,
                ),
                child: const Center(
                  child: Text('👨‍✈️', style: TextStyle(fontSize: 26)),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Ahmad Faris',
                      style: GoogleFonts.poppins(
                        fontWeight: FontWeight.w600,
                        fontSize: 14,
                        color: AppTheme.textPrimary,
                      ),
                    ),
                    Row(
                      children: [
                        const Icon(
                          Icons.star_rounded,
                          color: AppTheme.star,
                          size: 13,
                        ),
                        const SizedBox(width: 3),
                        Text(
                          '4.9 · Honda Wave',
                          style: GoogleFonts.poppins(
                            fontSize: 11,
                            color: AppTheme.textSecondary,
                          ),
                        ),
                      ],
                    ),
                    Text(
                      'WYA 5523',
                      style: GoogleFonts.poppins(
                        fontSize: 11,
                        color: AppTheme.textSecondary,
                      ),
                    ),
                  ],
                ),
              ),
              Row(
                children: [
                  _ActionButton(icon: Icons.message_outlined, onTap: () {}),
                  const SizedBox(width: 8),
                  _ActionButton(icon: Icons.phone_outlined, onTap: () {}),
                ],
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _ActionButton extends StatelessWidget {
  final IconData icon;
  final VoidCallback onTap;

  const _ActionButton({required this.icon, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 38,
        height: 38,
        decoration: BoxDecoration(
          color: AppTheme.primary.withOpacity(0.1),
          borderRadius: BorderRadius.circular(10),
        ),
        child: Icon(icon, color: AppTheme.primary, size: 18),
      ),
    );
  }
}

class _OrderSummaryCard extends StatelessWidget {
  final String orderId;
  const _OrderSummaryCard({required this.orderId});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppTheme.card,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 10,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(
                Icons.receipt_outlined,
                color: AppTheme.primary,
                size: 18,
              ),
              const SizedBox(width: 8),
              Text(
                'Order Details',
                style: GoogleFonts.poppins(
                  fontSize: 14,
                  fontWeight: FontWeight.w700,
                  color: AppTheme.textPrimary,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          _DetailRow(label: 'Order ID', value: orderId),
          _DetailRow(
            label: 'Order Time',
            value: TimeOfDay.now().format(context),
          ),
          _DetailRow(label: 'Payment', value: 'Visa •••• 4242'),
          _DetailRow(label: 'Delivery To', value: '123 Main Street, KL'),
        ],
      ),
    );
  }
}

class _DetailRow extends StatelessWidget {
  final String label;
  final String value;

  const _DetailRow({required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 5),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: GoogleFonts.poppins(
              fontSize: 12,
              color: AppTheme.textSecondary,
            ),
          ),
          Text(
            value,
            style: GoogleFonts.poppins(
              fontSize: 12,
              fontWeight: FontWeight.w600,
              color: AppTheme.textPrimary,
            ),
          ),
        ],
      ),
    );
  }
}

class _TrackingStep {
  final IconData icon;
  final String title;
  final String subtitle;

  const _TrackingStep({
    required this.icon,
    required this.title,
    required this.subtitle,
  });
}
