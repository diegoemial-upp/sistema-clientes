
import 'package:material_ui/material_ui.dart';

class CuentaTab extends StatelessWidget {
  const CuentaTab({super.key});

  static const Color navy = Color(0xFF0A1928);
  static const Color red = Color(0xFFE53935);

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(22),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Foto de perfil',
            style: TextStyle(
              fontSize: 17,
              fontWeight: FontWeight.w600,
              color: navy,
            ),
          ),

          const SizedBox(height: 14),

          Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              const CircleAvatar(
                radius: 42,
                backgroundColor: Color(0xFFE8EBEF),
                child: Icon(
                  Icons.person,
                  size: 48,
                  color: Color(0xFF526477),
                ),
              ),

              const SizedBox(width: 16),

              Expanded(
                child: Column(
                  children: [
                    CustomPaint(
                      painter: DashedBorderPainter(),
                      child: Container(
                        width: double.infinity,
                        height: 76,
                        alignment: Alignment.center,
                        child: const Icon(
                          Icons.cloud_upload_outlined,
                          size: 34,
                          color: Color(0xFF526477),
                        ),
                      ),
                    ),

                    const SizedBox(height: 8),

                    SizedBox(
                      width: double.infinity,
                      child: OutlinedButton(
                        onPressed: () {
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(
                              content: Text(
                                'La selección de fotografías estará disponible próximamente.',
                              ),
                            ),
                          );
                        },
                        child: const Text('Guardar foto'),
                      ),
                    ),

                    SizedBox(
                      width: double.infinity,
                      child: OutlinedButton(
                        onPressed: () {
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(
                              content: Text(
                                'La eliminación de fotografías estará disponible próximamente.',
                              ),
                            ),
                          );
                        },
                        child: const Text('Quitar foto'),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),

          const SizedBox(height: 26),

          _buildLabel('Teléfono'),
          _buildField(
            hint: 'Ingresa tu número telefónico',
            keyboardType: TextInputType.phone,
          ),

          const SizedBox(height: 22),

          _buildLabel('Contacto de emergencia'),

          const SizedBox(height: 4),

          const Text(
            'Nombre',
            style: TextStyle(fontSize: 14),
          ),

          const SizedBox(height: 7),

          _buildField(
            hint: 'Nombre del contacto',
          ),

          const SizedBox(height: 14),

          const Text(
            'Teléfono',
            style: TextStyle(fontSize: 14),
          ),

          const SizedBox(height: 7),

          _buildField(
            hint: 'Teléfono de emergencia',
            keyboardType: TextInputType.phone,
          ),
        ],
      ),
    );
  }

  Widget _buildLabel(String label) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 9),
      child: Text(
        label,
        style: const TextStyle(
          fontSize: 15,
          fontWeight: FontWeight.w600,
          color: navy,
        ),
      ),
    );
  }

  Widget _buildField({
    required String hint,
    TextInputType keyboardType = TextInputType.text,
  }) {
    return TextField(
      keyboardType: keyboardType,
      decoration: InputDecoration(
        hintText: hint,
        filled: true,
        fillColor: const Color(0xFFF5F6F8),
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 13,
          vertical: 13,
        ),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(7),
          borderSide: BorderSide.none,
        ),
      ),
    );
  }
}

class DashedBorderPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = const Color(0xFF526477)
      ..strokeWidth = 1.5
      ..style = PaintingStyle.stroke;

    const dashWidth = 6.0;
    const dashSpace = 5.0;

    final path = Path()
      ..addRRect(
        RRect.fromRectAndRadius(
          Rect.fromLTWH(1, 1, size.width - 2, size.height - 2),
          const Radius.circular(8),
        ),
      );

    final metrics = path.computeMetrics();

    for (final metric in metrics) {
      double distance = 0;

      while (distance < metric.length) {
        final length = (distance + dashWidth).clamp(
          0.0,
          metric.length,
        );

        canvas.drawPath(
          metric.extractPath(distance, length),
          paint,
        );

        distance += dashWidth + dashSpace;
      }
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
