
import 'package:material_ui/material_ui.dart';

class DireccionTab extends StatelessWidget {
  const DireccionTab({super.key});

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(22),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Información del domicilio',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: Color(0xFF263445),
            ),
          ),

          const SizedBox(height: 25),

          _buildLabel('Tipo de domicilio'),

          DropdownButtonFormField<String>(
            decoration: _decoration('Selecciona una opción'),
            items: const [
              DropdownMenuItem(
                value: 'Casa',
                child: Text('Casa'),
              ),
              DropdownMenuItem(
                value: 'Departamento',
                child: Text('Departamento'),
              ),
              DropdownMenuItem(
                value: 'Otro',
                child: Text('Otro'),
              ),
            ],
            onChanged: (value) {},
          ),

          const SizedBox(height: 22),

          _buildLabel('Número de casa'),

          TextField(
            decoration: _decoration('Ingresa el número'),
          ),

          const SizedBox(height: 22),

          _buildLabel('Código postal'),

          TextField(
            keyboardType: TextInputType.number,
            maxLength: 5,
            decoration: _decoration('Ingresa tu código postal'),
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

  InputDecoration _decoration(String hint) {
    return InputDecoration(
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
    );
  }
}
