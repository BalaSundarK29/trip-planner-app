import 'package:material_ui/material_ui.dart';
import '../../../../core/constants/app_strings.dart';

class NoRouteView extends StatelessWidget {
  const NoRouteView({super.key});

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            Icon(
              Icons.route_outlined,
              size: 42,
              color: Theme.of(context).colorScheme.error,
            ),
            const SizedBox(height: 8),
            const Text(
              AppStrings.noRouteFound,
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700),
            ),
            const SizedBox(height: 4),
            const Text(
              AppStrings.noRouteDescription,
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }
}
