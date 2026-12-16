
import 'package:material_ui/material_ui.dart';
import '../../../services/configuracion_service.dart';

class CuentaTab extends StatefulWidget {
  const CuentaTab({super.key});

  @override
  State<CuentaTab> createState() => _CuentaTabState();
}

class _CuentaTabState extends State<CuentaTab> {
  final telefonoController = TextEditingController();
  final contactoController = TextEditingController();
  final emergenciaController = TextEditingController();

  bool cargando = true;
  bool guardando = false;

  @override
  void initState() {
    super.initState();
    cargarDatos();
  }

  Future<void> cargarDatos() async {
    final telefono =
        await ConfiguracionService.obtenerDato('telefono');
    final contacto =
        await ConfiguracionService.obtenerDato('contacto_emergencia');
    final emergencia =
        await ConfiguracionService.obtenerDato('telefono_emergencia');

    if (!mounted) return;

    setState(() {
      telefonoController.text = telefono ?? '';
      contactoController.text = contacto ?? '';
      emergenciaController.text = emergencia ?? '';
      cargando = false;
    });
  }

  Future<void> guardarCambios() async {
    final telefono = telefonoController.text.trim();
    final contacto = contactoController.text.trim();
    final emergencia = emergenciaController.text.trim();

    if (telefono.isEmpty) {
      mostrarMensaje('El teléfono es obligatorio.');
      return;
    }

    if ((contacto.isEmpty && emergencia.isNotEmpty) ||
        (contacto.isNotEmpty && emergencia.isEmpty)) {
      mostrarMensaje(
        'Completa ambos campos del contacto de emergencia o déjalos vacíos.',
      );
      return;
    }

    setState(() => guardando = true);

    try {
      await ConfiguracionService.actualizarDato(
        clave: 'telefono',
        valor: telefono,
      );

      await ConfiguracionService.actualizarDato(
        clave: 'contacto_emergencia',
        valor: contacto,
      );

      await ConfiguracionService.actualizarDato(
        clave: 'telefono_emergencia',
        valor: emergencia,
      );

      mostrarMensaje('Los datos se actualizaron correctamente.');
    } catch (_) {
      mostrarMensaje('No se pudieron guardar los cambios.');
    } finally {
      if (mounted) {
        setState(() => guardando = false);
      }
    }
  }

  void mostrarMensaje(String mensaje) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(mensaje)),
    );
  }

  @override
  void dispose() {
    telefonoController.dispose();
    contactoController.dispose();
    emergenciaController.dispose();
    super.dispose();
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
          Center(
            child: Column(
              children: [
                const CircleAvatar(
                  radius: 48,
                  backgroundColor: Color(0xFFE8EBEF),
                  child: Icon(
                    Icons.person,
                    size: 55,
                    color: Color(0xFF526477),
                  ),
                ),
                const SizedBox(height: 10),
                TextButton(
                  onPressed: () {
                    mostrarMensaje(
                      'La selección de fotografía estará disponible próximamente.',
                    );
                  },
                  child: const Text('Cambiar fotografía'),
                ),
              ],
            ),
          ),

          const SizedBox(height: 25),

          _buildLabel('Teléfono'),
          _buildField(
            telefonoController,
            'Ingresa tu número telefónico',
            keyboard: TextInputType.phone,
          ),

          const SizedBox(height: 22),

          _buildLabel('Contacto de emergencia (opcional)'),
          _buildField(
            contactoController,
            'Nombre del contacto',
          ),

          const SizedBox(height: 14),

          _buildField(
            emergenciaController,
            'Teléfono de emergencia',
            keyboard: TextInputType.phone,
          ),

          const SizedBox(height: 28),

          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              onPressed: guardando ? null : guardarCambios,
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFFE53935),
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(vertical: 15),
              ),
              child: guardando
                  ? const CircularProgressIndicator(color: Colors.white)
                  : const Text('Guardar cambios'),
            ),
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

  Widget _buildField(
    TextEditingController controller,
    String hint, {
    TextInputType keyboard = TextInputType.text,
  }) {
    return TextField(
      controller: controller,
      keyboardType: keyboard,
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
