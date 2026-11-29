import 'package:flutter/material.dart';
import 'package:fitness_local_first/ui/design.dart';
import 'package:fitness_local_first/ui/destination_card.dart';

class HealthOverviewScreen extends StatelessWidget {
  const HealthOverviewScreen({super.key});
  @override
  Widget build(BuildContext context) => AppFrame(
    index: 0,
    title: 'Salud',
    child: ListView(
      padding: const EdgeInsets.all(20),
      children: [
        Text(
          'Conoce tu ritmo.',
          style: Theme.of(context).textTheme.headlineLarge
              ?.copyWith(fontWeight: FontWeight.w800),
        ),
        const SizedBox(height: 10),
        const Text(
          'Tu descanso, tus medidas y los datos que decides importar.',
          style: TextStyle(color: muted),
        ),
        const SizedBox(height: 18),
        const DestinationCard(
          title: 'Sueño',
          subtitle: 'Registrar noches y consultar el histórico',
          icon: Icons.bedtime_outlined,
          route: '/sleep',
        ),
        const DestinationCard(
          title: 'Peso y medidas',
          subtitle: 'Pesajes y cintura por fecha',
          icon: Icons.monitor_weight_outlined,
          route: '/body',
        ),
        const DestinationCard(
          key: Key('open-health'),
          title: 'Samsung Health',
          subtitle: 'Importar datos con Health Connect',
          icon: Icons.favorite_outline,
          route: '/health/import',
        ),
      ],
    ),
  );
}
