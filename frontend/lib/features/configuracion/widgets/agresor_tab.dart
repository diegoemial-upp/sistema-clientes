
import 'package:material_ui/material_ui.dart';
import '../../../services/configuracion_service.dart';

class AgresorTab extends StatefulWidget {
  const AgresorTab({super.key});

  @override
  State<AgresorTab> createState() => _AgresorTabState();
}

class _AgresorTabState extends State<AgresorTab> {
  final nombreController = TextEditingController();
  final relacionController = TextEditingController();
  final antecedentesController = TextEditingController();

  bool cargando = true;
  bool guardando = false;

  @override
  void initState() {
    super.initState();
    cargarDatos();
  }

  Future<void> cargarDatos() async {
    final datos = await Future.wait([
      ConfiguracionService.obtenerDato('nombre_agresor'),
      ConfiguracionService.obtenerDato('relacion_agresor'),
      ConfiguracionService.obtenerDato('antecedentes_agresor'),
    ]);

    if (!mounted) return;

    setState(() {
      nombreController.text = datos[0] ?? '';
      relacionController.text = datos[1] ?? '';
      antecedentesController.text = datos[2] ?? '';
      cargando = false;
    });
  }

  Future<void> guardarCambios() async {
    if (nombreController.text.trim().isEmpty ||
        relacionController.text.trim().isEmpty) {
      mostrarMensaje('Completa el nombre y la relación.');
      return;
    }

    setState(() => guardando = true);

    try {
      await ConfiguracionService.actualizarDato(
        clave: 'nombre_agresor',
        valor: nombreController.text.trim(),
      );

      await ConfiguracionService.actualizarDato(
        clave: 'relacion_agresor',
        valor: relacionController.text.trim(),
      );

      await ConfiguracionService.actualizarDato(
        clave: 'antecedentes_agresor',
        valor: antecedentesController.text.trim(),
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
    nombreController.dispose();
    relacionController.dispose();
    antecedentesController.dispose();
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
          _buildLabel('Nombre completo'),
          _buildField(
            nombreController,
            'Nombre y apellidos',
          ),

          const SizedBox(height: 22),

          _buildLabel('Fotografía (opcional)'),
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

          const SizedBox(height: 22),

          _buildLabel('Relación con la persona'),
          _buildField(
            relacionController,
            'Ej. conocido, expareja, familiar...',
          ),

          const SizedBox(height: 22),

          _buildLabel('Antecedentes de agresiones'),
          TextField(
            controller: antecedentesController,
            maxLines: 5,
            decoration: _decoration(
              'Describe agresiones previas, si las ha habido...',
            ),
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
    String hint,
  ) {
    return TextField(
      controller: controller,
      decoration: _decoration(hint),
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
