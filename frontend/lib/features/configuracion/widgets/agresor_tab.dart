
import 'package:material_ui/material_ui.dart';

class AgresorTab extends StatelessWidget {
  const AgresorTab({super.key});

  static const Color navy = Color(0xFF0A1928);

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(22),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Datos del agresor',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w600,
              color: navy,
            ),
          ),

          const SizedBox(height: 25),

          _buildLabel('Nombre completo'),

          _buildField(
            hint: 'Nombre y apellidos',
          ),

          const SizedBox(height: 22),

          _buildLabel('Fotografía (opcional)'),

          Row(
            children: [
              Container(
                width: 85,
                height: 85,
                decoration: BoxDecoration(
                  color: const Color(0xFFE8EBEF),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: const Icon(
                  Icons.person,
                  size: 48,
                  color: Color(0xFF526477),
                ),
              ),

              const SizedBox(width: 15),

              Expanded(
                child: OutlinedButton.icon(
                  onPressed: () {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text(
                          'La selección de fotografías estará disponible próximamente.',
                        ),
                      ),
                    );
                  },
                  icon: const Icon(Icons.image_outlined),
                  label: const Text('Agregar fotografía'),
                ),
              ),
            ],
          ),

          const SizedBox(height: 22),

          _buildLabel('Relación con la persona'),

          _buildField(
            hint: 'Ej. conocido, expareja, familiar...',
          ),

          const SizedBox(height: 22),

          _buildLabel('Antecedentes de agresiones'),

          TextField(
            maxLines: 5,
            decoration: InputDecoration(
              hintText:
                  'Describe agresiones previas, si las ha habido...',
              filled: true,
              fillColor: const Color(0xFFF5F6F8),
              alignLabelWithHint: true,
              contentPadding: const EdgeInsets.all(15),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(9),
                borderSide: BorderSide.none,
              ),
            ),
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
  }) {
    return TextField(
      decoration: InputDecoration(
        hintText: hint,
        filled: true,
        fillColor: const Color(0xFFF5F6F8),
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 15,
          vertical: 15,
        ),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(9),
          borderSide: BorderSide.none,
        ),
      ),
    );
  }
}
