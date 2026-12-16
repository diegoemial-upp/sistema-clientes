
import 'package:material_ui/material_ui.dart';
import '../../../services/configuracion_service.dart';

class DireccionTab extends StatefulWidget {
  const DireccionTab({super.key});

  @override
  State<DireccionTab> createState() => _DireccionTabState();
}

class _DireccionTabState extends State<DireccionTab> {
  String privada = '';
  String casa = '';
  String codigoPostal = '';

  bool cargando = true;

  @override
  void initState() {
    super.initState();
    cargarDireccion();
  }

  Future<void> cargarDireccion() async {
    final datos = await Future.wait([
      ConfiguracionService.obtenerDato('privada'),
      ConfiguracionService.obtenerDato('numero_casa'),
      ConfiguracionService.obtenerDato('codigo_postal'),
    ]);

    if (!mounted) return;

    setState(() {
      privada = datos[0] ?? '';
      casa = datos[1] ?? '';
      codigoPostal = datos[2] ?? '';
      cargando = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    if (cargando) {
      return const Center(child: CircularProgressIndicator());
    }

    return SingleChildScrollView(
      padding: const EdgeInsets.all(22),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Tu casa',
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.bold,
              color: Color(0xFF263445),
            ),
          ),

          const SizedBox(height: 25),

          _buildLabel('Privada'),
          _buildField(privada),

          const SizedBox(height: 22),

          _buildLabel('No. de casa'),
          _buildField(casa),

          const SizedBox(height: 22),

          _buildLabel('C.P.'),
          _buildField(codigoPostal),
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

  Widget _buildField(String value) {
    return TextField(
      controller: TextEditingController(text: value),
      readOnly: true,
      decoration: InputDecoration(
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
