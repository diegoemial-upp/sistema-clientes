import 'dart:typed_data';

import 'package:image_picker/image_picker.dart';
import 'package:material_ui/material_ui.dart';

import '../../../services/configuracion_service.dart';

class AgresorTab extends StatefulWidget {
  const AgresorTab({super.key});

  @override
  State<AgresorTab> createState() => _AgresorTabState();
}

class _AgresorTabState extends State<AgresorTab> {
  final TextEditingController nombreController = TextEditingController();
  final TextEditingController apellidoPaternoController =
      TextEditingController();
  final TextEditingController apellidoMaternoController =
      TextEditingController();
  final TextEditingController antecedentesController =
      TextEditingController();

  final ImagePicker imagePicker = ImagePicker();

  final List<String> relaciones = [
    'Familiar',
    'Pareja',
    'Hijo/a',
    'Vecino/a',
    'Conocido/a',
    'Desconocido/a',
    'Otro',
  ];

  String? relacionSeleccionada;
  Uint8List? fotoBytes;
  String fotoPath = '';

  bool omitirAgresor = false;
  bool cargando = true;
  bool guardando = false;

  @override
  void initState() {
    super.initState();
    cargarDatos();
  }

  Future<void> cargarDatos() async {
    try {
      final datos = await Future.wait<String?>([
        ConfiguracionService.obtenerDato('agresor_identificado'),
        ConfiguracionService.obtenerDato('nombre_agresor'),
        ConfiguracionService.obtenerDato('apellido_paterno_agresor'),
        ConfiguracionService.obtenerDato('apellido_materno_agresor'),
        ConfiguracionService.obtenerDato('relacion_agresor'),
        ConfiguracionService.obtenerDato('antecedentes_agresor'),
        ConfiguracionService.obtenerDato('foto_agresor_path'),
      ]);

      if (!mounted) return;

      final identificado = datos[0] == 'true';

      setState(() {
        nombreController.text = datos[1] ?? '';
        apellidoPaternoController.text = datos[2] ?? '';
        apellidoMaternoController.text = datos[3] ?? '';

        final relacionGuardada = datos[4];
        relacionSeleccionada = relaciones.contains(relacionGuardada)
            ? relacionGuardada
            : null;

        antecedentesController.text = datos[5] ?? '';
        fotoPath = datos[6] ?? '';
        omitirAgresor = !identificado;
        cargando = false;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() => cargando = false);
      mostrarMensaje('No se pudieron cargar los datos.');
    }
  }

  Future<void> seleccionarFoto() async {
    try {
      final XFile? imagen = await imagePicker.pickImage(
        source: ImageSource.gallery,
        maxWidth: 1200,
        maxHeight: 1200,
        imageQuality: 85,
      );

      if (imagen == null) return;

      final Uint8List bytes = await imagen.readAsBytes();
      if (!mounted) return;

      setState(() {
        fotoBytes = bytes;
        fotoPath = imagen.path;
      });
    } catch (_) {
      if (!mounted) return;
      mostrarMensaje('No se pudo seleccionar la fotografía.');
    }
  }

  void omitirSeccion() {
    setState(() {
      omitirAgresor = true;
      nombreController.clear();
      apellidoPaternoController.clear();
      apellidoMaternoController.clear();
      antecedentesController.clear();
      relacionSeleccionada = null;
      fotoBytes = null;
      fotoPath = '';
    });
  }

  void registrarInformacion() {
    setState(() {
      omitirAgresor = false;
    });
  }

  Future<void> guardarCambios() async {
    if (guardando) return;

    final nombre = omitirAgresor ? '' : nombreController.text.trim();
    final apellidoPaterno =
        omitirAgresor ? '' : apellidoPaternoController.text.trim();
    final apellidoMaterno =
        omitirAgresor ? '' : apellidoMaternoController.text.trim();
    final relacion =
        omitirAgresor ? '' : (relacionSeleccionada ?? '');
    final antecedentes =
        omitirAgresor ? '' : antecedentesController.text.trim();
    final fotografia = omitirAgresor ? '' : fotoPath;

    final tieneInformacion = nombre.isNotEmpty ||
        apellidoPaterno.isNotEmpty ||
        apellidoMaterno.isNotEmpty ||
        relacion.isNotEmpty ||
        antecedentes.isNotEmpty ||
        fotografia.isNotEmpty;

    setState(() => guardando = true);

    try {
      await ConfiguracionService.actualizarAgresor(
        identificado: tieneInformacion,
        nombre: nombre,
        apellidoPaterno: apellidoPaterno,
        apellidoMaterno: apellidoMaterno,
        relacion: relacion,
        antecedentes: antecedentes,
        fotoPath: fotografia,
      );

      if (!mounted) return;

      setState(() {
        omitirAgresor = !tieneInformacion;
      });

      mostrarMensaje(
        tieneInformacion
            ? 'Los datos se actualizaron correctamente.'
            : 'Se guardó la sección sin información del agresor.',
      );
    } catch (e) {
      if (!mounted) return;
      mostrarMensaje('No se pudieron guardar los cambios: $e');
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
    apellidoPaternoController.dispose();
    apellidoMaternoController.dispose();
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
          const Text(
            'Información del agresor',
            style: TextStyle(
              fontSize: 17,
              fontWeight: FontWeight.w600,
              color: Color(0xFF263445),
            ),
          ),
          const SizedBox(height: 8),
          const Text(
            'Puedes registrar la información que conozcas. '
            'Todos los campos son opcionales.',
            style: TextStyle(
              color: Color(0xFF526477),
              height: 1.5,
            ),
          ),
          const SizedBox(height: 24),
          if (omitirAgresor)
            _buildSeccionOmitida()
          else
            _buildFormulario(),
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
                  ? const SizedBox(
                      width: 20,
                      height: 20,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        color: Colors.white,
                      ),
                    )
                  : const Text('Guardar cambios'),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildFormulario() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildLabel('Nombre'),
        TextField(
          controller: nombreController,
          decoration: _decoration('Nombre'),
        ),
        const SizedBox(height: 20),
        _buildLabel('Apellido paterno'),
        TextField(
          controller: apellidoPaternoController,
          decoration: _decoration('Apellido paterno'),
        ),
        const SizedBox(height: 20),
        _buildLabel('Apellido materno'),
        TextField(
          controller: apellidoMaternoController,
          decoration: _decoration('Apellido materno'),
        ),
        const SizedBox(height: 22),
        _buildLabel('Fotografía (opcional)'),
        InkWell(
          onTap: seleccionarFoto,
          borderRadius: BorderRadius.circular(12),
          child: Container(
            width: double.infinity,
            height: 155,
            decoration: BoxDecoration(
              color: const Color(0xFFF5F6F8),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: const Color(0xFFE1E5E9)),
            ),
            child: fotoBytes != null
                ? ClipRRect(
                    borderRadius: BorderRadius.circular(12),
                    child: Image.memory(
                      fotoBytes!,
                      fit: BoxFit.contain,
                    ),
                  )
                : const Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(
                        Icons.add_a_photo_outlined,
                        size: 42,
                        color: Color(0xFF526477),
                      ),
                      SizedBox(height: 10),
                      Text(
                        'Toca para seleccionar una fotografía',
                        style: TextStyle(color: Color(0xFF526477)),
                      ),
                    ],
                  ),
          ),
        ),
        const SizedBox(height: 8),
        Align(
          alignment: Alignment.centerRight,
          child: Wrap(
            alignment: WrapAlignment.end,
            children: [
              TextButton.icon(
                onPressed: seleccionarFoto,
                icon: const Icon(Icons.photo_library_outlined),
                label: Text(
                  fotoPath.isEmpty
                      ? 'Seleccionar fotografía'
                      : 'Cambiar fotografía',
                ),
              ),
              if (fotoPath.isNotEmpty)
                TextButton(
                  onPressed: () {
                    setState(() {
                      fotoBytes = null;
                      fotoPath = '';
                    });
                  },
                  child: const Text('Quitar'),
                ),
            ],
          ),
        ),
        const SizedBox(height: 14),
        _buildLabel('Relación con la persona'),
        DropdownButtonFormField<String>(
          initialValue: relacionSeleccionada,
          isExpanded: true,
          decoration: _decoration('Selecciona una relación'),
          items: relaciones.map((relacion) {
            return DropdownMenuItem<String>(
              value: relacion,
              child: Text(relacion),
            );
          }).toList(),
          onChanged: (valor) {
            setState(() => relacionSeleccionada = valor);
          },
        ),
        const SizedBox(height: 22),
        _buildLabel('Antecedentes de agresiones (opcional)'),
        TextField(
          controller: antecedentesController,
          maxLines: 5,
          decoration: _decoration(
            'Describe agresiones previas, si las ha habido...',
          ),
        ),
        const SizedBox(height: 22),
        SizedBox(
          width: double.infinity,
          child: OutlinedButton.icon(
            onPressed: omitirSeccion,
            icon: const Icon(Icons.skip_next),
            label: const Text('Omitir esta sección'),
          ),
        ),
      ],
    );
  }

  Widget _buildSeccionOmitida() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: const Color(0xFFF5F6F8),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: const Color(0xFFE1E5E9)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Icon(
            Icons.info_outline,
            size: 30,
            color: Color(0xFF526477),
          ),
          const SizedBox(height: 12),
          const Text(
            'No se ha registrado información del agresor.',
            style: TextStyle(
              fontWeight: FontWeight.w600,
              color: Color(0xFF263445),
            ),
          ),
          const SizedBox(height: 8),
          const Text(
            'Puedes agregar información posteriormente '
            'si cuentas con ella.',
            style: TextStyle(
              color: Color(0xFF526477),
              height: 1.5,
            ),
          ),
          const SizedBox(height: 16),
          OutlinedButton.icon(
            onPressed: registrarInformacion,
            icon: const Icon(Icons.edit_outlined),
            label: const Text('Registrar información'),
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
