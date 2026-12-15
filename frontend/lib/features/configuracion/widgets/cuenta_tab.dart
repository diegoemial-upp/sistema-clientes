
import 'package:material_ui/material_ui.dart';

class CuentaTab extends StatelessWidget {
  const CuentaTab({super.key});

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(22),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Foto de perfil
          Center(
            child: Column(
              children: [
                CircleAvatar(
                  radius: 48,
                  backgroundColor: const Color(0xFFE8EBEF),
                  child: const Icon(
                    Icons.person,
                    size: 55,
                    color: Color(0xFF526477),
                  ),
                ),
                const SizedBox(height: 10),
                TextButton(
                  onPressed: () {
                    // Selección de fotografía pendiente.
                  },
                  child: const Text('Cambiar fotografía'),
                ),
              ],
            ),
          ),

          const SizedBox(height: 25),

          _buildLabel('Teléfono'),
          _buildField(
            hint: 'Ingresa tu número telefónico',
            keyboardType: TextInputType.phone,
          ),

          const SizedBox(height: 22),

          _buildLabel('Contacto de emergencia'),
          _buildField(
            hint: 'Nombre del contacto',
          ),

          const SizedBox(height: 14),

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
      padding: const EdgeInsets.only(bottom: 8),
      child: Text(
        label,
        style: const TextStyle(
          fontSize: 15,
          fontWeight: FontWeight.w600,
          color: Color(0xFF263445),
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
