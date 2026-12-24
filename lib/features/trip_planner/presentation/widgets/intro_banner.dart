import 'package:material_ui/material_ui.dart';

class IntroBanner extends StatelessWidget {
  const IntroBanner({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(20),
        gradient: const LinearGradient(
          colors: [Color(0xFF172554), Color(0xFF2563EB)],
        ),
      ),
      child: LayoutBuilder(
        builder: (context, constraints) {
          return const Row(
            children: [
              Expanded(child: BannerText()),
              SizedBox(width: 16),
              Icon(Icons.flight_takeoff, size: 35, color: Colors.white),
            ],
          );
        },
      ),
    );
  }
}

class BannerText extends StatelessWidget {
  const BannerText({super.key});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Discover your next journey',
          style: Theme.of(context).textTheme.titleLarge?.copyWith(
            color: Colors.white,
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 8),
        Text(
          'Find the cheapest route and explore destinations.',
          style: Theme.of(
            context,
          ).textTheme.bodyMedium?.copyWith(color: Colors.white70),
        ),
      ],
    );
  }
}
