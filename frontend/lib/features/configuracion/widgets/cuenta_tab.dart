
import 'dart:io';

import 'package:flutter/services.dart';
import 'package:image_picker/image_picker.dart';
import 'package:material_ui/material_ui.dart';

import '../../../services/configuracion_service.dart';

class CuentaTab extends StatefulWidget {
  const CuentaTab({super.key});

  @override
  State<CuentaTab> createState() => _CuentaTabState();
}

class _CuentaTabState extends State<CuentaTab> {
  final nombreController = TextEditingController();
  final apellidoPaternoController = TextEditingController();
  final apellidoMaternoController = TextEditingController();
  final telefonoController = TextEditingController();
  final senasController = TextEditingController();

  final contactoController = TextEditingController();
  final apellidoPaternoContactoController = TextEditingController();
  final apellidoMaternoContactoController = TextEditingController();
  final emergenciaController = TextEditingController();

  final ImagePicker picker = ImagePicker();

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
      final datos = await Future.wait<String?>([
        ConfiguracionService.obtenerDato('nombre_persona'),
        ConfiguracionService.obtenerDato('apellido_paterno_persona'),
        ConfiguracionService.obtenerDato('apellido_materno_persona'),
        ConfiguracionService.obtenerDato('telefono'),
        ConfiguracionService.obtenerDato('senas_particulares'),
        ConfiguracionService.obtenerDato('foto_persona_path'),
        ConfiguracionService.obtenerDato('contacto_emergencia'),
        ConfiguracionService.obtenerDato('apellido_paterno_emergencia'),
        ConfiguracionService.obtenerDato('apellido_materno_emergencia'),
        ConfiguracionService.obtenerDato('telefono_emergencia'),
      ]);

      if (!mounted) return;

      setState(() {
        nombreController.text = datos[0] ?? '';
        apellidoPaternoController.text = datos[1] ?? '';
        apellidoMaternoController.text = datos[2] ?? '';
        telefonoController.text = datos[3] ?? '';
        senasController.text = datos[4] ?? '';
        fotoPath = datos[5] ?? '';
        contactoController.text = datos[6] ?? '';
        apellidoPaternoContactoController.text = datos[7] ?? '';
        apellidoMaternoContactoController.text = datos[8] ?? '';
        emergenciaController.text = datos[9] ?? '';
        cargando = false;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() => cargando = false);
      mostrarMensaje('No se pudieron cargar los datos.');
    }
  }

  Future<void> seleccionarFotografia() async {
    try {
      final XFile? imagen = await picker.pickImage(
        source: ImageSource.gallery,
        imageQuality: 85,
        maxWidth: 1200,
      );

      if (imagen == null || !mounted) return;

      setState(() => fotoPath = imagen.path);
    } catch (_) {
      mostrarMensaje('No se pudo seleccionar la fotografía.');
    }
  }

  void quitarFotografia() {
    setState(() => fotoPath = '');
  }

  Future<void> guardarCambios() async {
    final nombre = nombreController.text.trim();
    final apellidoPaterno = apellidoPaternoController.text.trim();
    final apellidoMaterno = apellidoMaternoController.text.trim();
    final telefono = telefonoController.text.trim();

    final contacto = contactoController.text.trim();
    final apellidoPaternoContacto =
        apellidoPaternoContactoController.text.trim();
    final apellidoMaternoContacto =
        apellidoMaternoContactoController.text.trim();
    final emergencia = emergenciaController.text.trim();

    if (nombre.isEmpty ||
        apellidoPaterno.isEmpty ||
        apellidoMaterno.isEmpty) {
      mostrarMensaje('Completa tu nombre y tus dos apellidos.');
      return;
    }

    if (telefono.length != 10) {
      mostrarMensaje('El teléfono debe tener 10 dígitos.');
      return;
    }

    final contactoIniciado = contacto.isNotEmpty ||
        apellidoPaternoContacto.isNotEmpty ||
        apellidoMaternoContacto.isNotEmpty ||
        emergencia.isNotEmpty;

    if (contactoIniciado) {
      if (contacto.isEmpty ||
          apellidoPaternoContacto.isEmpty ||
          apellidoMaternoContacto.isEmpty ||
          emergencia.isEmpty) {
        mostrarMensaje(
          'Completa todos los datos del contacto de emergencia o deja todos los campos vacíos.',
        );
        return;
      }

      if (emergencia.length != 10) {
        mostrarMensaje(
          'El teléfono de emergencia debe tener 10 dígitos.',
        );
        return;
      }
    }

    setState(() => guardando = true);

    try {
      await ConfiguracionService.actualizarCuenta(
        nombre: nombre,
        apellidoPaterno: apellidoPaterno,
        apellidoMaterno: apellidoMaterno,
        telefono: telefono,
        senasParticulares: senasController.text.trim(),
        fotoPath: fotoPath,
        nombreEmergencia: contacto,
        apellidoPaternoEmergencia: apellidoPaternoContacto,
        apellidoMaternoEmergencia: apellidoMaternoContacto,
        telefonoEmergencia: emergencia,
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
    if (!mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(mensaje)),
    );
  }

  @override
  void dispose() {
    nombreController.dispose();
    apellidoPaternoController.dispose();
    apellidoMaternoController.dispose();
    telefonoController.dispose();
    senasController.dispose();
    contactoController.dispose();
    apellidoPaternoContactoController.dispose();
    apellidoMaternoContactoController.dispose();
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
                CircleAvatar(
                  radius: 48,
                  backgroundColor: const Color(0xFFE8EBEF),
                  backgroundImage: fotoPath.isNotEmpty
                      ? FileImage(File(fotoPath))
                      : null,
                  child: fotoPath.isEmpty
                      ? const Icon(
                          Icons.person,
                          size: 55,
                          color: Color(0xFF526477),
                        )
                      : null,
                ),
                const SizedBox(height: 10),
                TextButton(
                  onPressed: seleccionarFotografia,
                  child: Text(
                    fotoPath.isEmpty
                        ? 'Agregar fotografía'
                        : 'Cambiar fotografía',
                  ),
                ),
                if (fotoPath.isNotEmpty)
                  TextButton(
                    onPressed: quitarFotografia,
                    child: const Text('Quitar fotografía'),
                  ),
              ],
            ),
          ),

          const SizedBox(height: 25),

          _buildLabel('Nombre *'),
          _buildField(nombreController, 'Ingresa tu nombre'),

          const SizedBox(height: 16),
          _buildLabel('Apellido paterno *'),
          _buildField(
            apellidoPaternoController,
            'Ingresa tu apellido paterno',
          ),

          const SizedBox(height: 16),
          _buildLabel('Apellido materno *'),
          _buildField(
            apellidoMaternoController,
            'Ingresa tu apellido materno',
          ),

          const SizedBox(height: 16),
          _buildLabel('Teléfono *'),
          _buildField(
            telefonoController,
            'Ingresa tu número telefónico',
            soloNumeros: true,
          ),

          const SizedBox(height: 16),
          _buildLabel('Señas particulares (opcional)'),
          _buildField(
            senasController,
            'Describe señas particulares',
            maxLines: 3,
          ),

          const SizedBox(height: 28),
          const Divider(),
          const SizedBox(height: 18),

          _buildLabel('Contacto de emergencia (opcional)'),
          _buildField(contactoController, 'Nombre'),

          const SizedBox(height: 12),
          _buildField(
            apellidoPaternoContactoController,
            'Apellido paterno',
          ),

          const SizedBox(height: 12),
          _buildField(
            apellidoMaternoContactoController,
            'Apellido materno',
          ),

          const SizedBox(height: 12),
          _buildField(
            emergenciaController,
            'Teléfono de emergencia',
            soloNumeros: true,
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

  Widget _buildField(
    TextEditingController controller,
    String hint, {
    bool soloNumeros = false,
    int maxLines = 1,
  }) {
    return TextField(
      controller: controller,
      maxLines: maxLines,
      keyboardType: soloNumeros
          ? TextInputType.number
          : (maxLines > 1
              ? TextInputType.multiline
              : TextInputType.text),
      inputFormatters: soloNumeros
          ? [
              FilteringTextInputFormatter.digitsOnly,
              LengthLimitingTextInputFormatter(10),
            ]
          : [],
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
