
import 'package:material_ui/material_ui.dart';

class DireccionTab extends StatelessWidget {
  const DireccionTab({super.key});

  static const Color navy = Color(0xFF0A1928);

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(22),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Tu casa',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w600,
              color: navy,
            ),
          ),

          const SizedBox(height: 26),

          _buildLabel('Privada'),

          TextField(
            decoration: _decoration('Nombre de la privada'),
          ),

          const SizedBox(height: 22),

          _buildLabel('No. de casa'),

          TextField(
            decoration: _decoration('Número de casa'),
          ),

          const SizedBox(height: 22),

          _buildLabel('C.P.'),

          TextField(
            keyboardType: TextInputType.number,
            maxLength: 5,
            decoration: _decoration('Código postal'),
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

  InputDecoration _decoration(String hint) {
    return InputDecoration(
      hintText: hint,
      filled: true,
      fillColor: const Color(0xFFF5F6F8),
      counterText: '',
      contentPadding: const EdgeInsets.symmetric(
        horizontal: 13,
        vertical: 13,
      ),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(7),
        borderSide: BorderSide.none,
      ),
    );
  }
}
