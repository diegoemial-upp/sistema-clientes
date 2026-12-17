
import 'dart:typed_data';

import 'package:material_ui/material_ui.dart';
import 'package:image_picker/image_picker.dart';

import '../../../services/configuracion_service.dart';

class AgresorTab extends StatefulWidget {
  const AgresorTab({super.key});

  @override
  State<AgresorTab> createState() => _AgresorTabState();
}

class _AgresorTabState extends State<AgresorTab> {
  final nombreController = TextEditingController();
  final antecedentesController = TextEditingController();

  final ImagePicker imagePicker = ImagePicker();

  final List<String> relaciones = [
    'Familiar',
    'Pareja',
    'Hijo/a',
    'Otro',
  ];

  String? relacionSeleccionada;

  Uint8List? fotoBytes;
  String fotoPath = '';

  bool cargando = true;
  bool guardando = false;

  @override
  void initState() {
    super.initState();
    cargarDatos();
  }

  Future<void> cargarDatos() async {
    try {
      final datos = await Future.wait([
        ConfiguracionService.obtenerDato('nombre_agresor'),
        ConfiguracionService.obtenerDato('relacion_agresor'),
        ConfiguracionService.obtenerDato('antecedentes_agresor'),
        ConfiguracionService.obtenerDato('foto_agresor_path'),
      ]);

      if (!mounted) return;

      setState(() {
        nombreController.text = datos[0] ?? '';

        final relacionGuardada = datos[1];

        relacionSeleccionada =
            relaciones.contains(relacionGuardada)
                ? relacionGuardada
                : null;

        antecedentesController.text = datos[2] ?? '';
        fotoPath = datos[3] ?? '';

        cargando = false;
      });
    } catch (_) {
      if (!mounted) return;

      setState(() {
        cargando = false;
      });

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

      final bytes = await imagen.readAsBytes();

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

  Future<void> guardarCambios() async {
    final nombre = nombreController.text.trim();

    if (nombre.isEmpty) {
      mostrarMensaje('El nombre del agresor es obligatorio.');
      return;
    }

    if (relacionSeleccionada == null) {
      mostrarMensaje('Selecciona la relación con la persona.');
      return;
    }

    setState(() {
      guardando = true;
    });

    try {
      await ConfiguracionService.actualizarDato(
        clave: 'nombre_agresor',
        valor: nombre,
      );

      await ConfiguracionService.actualizarDato(
        clave: 'relacion_agresor',
        valor: relacionSeleccionada!,
      );

      await ConfiguracionService.actualizarDato(
        clave: 'antecedentes_agresor',
        valor: antecedentesController.text.trim(),
      );

      await ConfiguracionService.actualizarDato(
        clave: 'foto_agresor_path',
        valor: fotoPath,
      );

      mostrarMensaje('Los datos se actualizaron correctamente.');
    } catch (_) {
      mostrarMensaje('No se pudieron guardar los cambios.');
    } finally {
      if (mounted) {
        setState(() {
          guardando = false;
        });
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
    antecedentesController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (cargando) {
      return const Center(
        child: CircularProgressIndicator(),
      );
    }

    return SingleChildScrollView(
      padding: const EdgeInsets.all(22),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildLabel('Nombre completo *'),
          TextField(
            controller: nombreController,
            decoration: _decoration('Nombre y apellidos'),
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
                border: Border.all(
                  color: const Color(0xFFE1E5E9),
                ),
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
                          style: TextStyle(
                            color: Color(0xFF526477),
                          ),
                        ),
                      ],
                    ),
            ),
          ),

          const SizedBox(height: 8),

          Align(
            alignment: Alignment.centerRight,
            child: TextButton.icon(
              onPressed: seleccionarFoto,
              icon: const Icon(Icons.photo_library_outlined),
              label: const Text('Cambiar fotografía'),
            ),
          ),

          const SizedBox(height: 14),

          _buildLabel('Relación con la persona *'),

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
              setState(() {
                relacionSeleccionada = valor;
              });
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
                  ? const CircularProgressIndicator(
                      color: Colors.white,
                    )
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
