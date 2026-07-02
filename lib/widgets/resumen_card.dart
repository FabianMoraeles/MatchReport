import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

/// Card de resumen mensual de una persona, teñida con su color.
class ResumenCard extends StatelessWidget {
  final String nombre;
  final Color color;
  final double total;
  final bool oscuro;
  final VoidCallback? onTap;

  const ResumenCard({
    super.key,
    required this.nombre,
    required this.color,
    required this.total,
    required this.oscuro,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final fmt = NumberFormat.currency(locale: 'es_GT', symbol: 'Q ');
    return Material(
      color: color.withValues(alpha: oscuro ? 0.14 : 0.08),
      borderRadius: BorderRadius.circular(18),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(18),
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 18, horizontal: 16),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(18),
            border: Border.all(color: color.withValues(alpha: oscuro ? 0.33 : 0.27)),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                    width: 9,
                    height: 9,
                    decoration:
                        BoxDecoration(color: color, shape: BoxShape.circle),
                  ),
                  const SizedBox(width: 7),
                  Expanded(
                    child: Text(nombre,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.bold,
                            color: color)),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              Text(fmt.format(total),
                  style: TextStyle(
                      fontSize: 23,
                      fontWeight: FontWeight.bold,
                      color: color,
                      letterSpacing: -0.5)),
              const SizedBox(height: 3),
              Text('este mes',
                  style: TextStyle(
                      fontSize: 11.5,
                      color: color.withValues(alpha: 0.7))),
            ],
          ),
        ),
      ),
    );
  }
}
