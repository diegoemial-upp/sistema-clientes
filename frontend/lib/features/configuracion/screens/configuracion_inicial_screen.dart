import 'package:flutter/services.dart';
import 'package:image_picker/image_picker.dart';
import 'package:material_ui/material_ui.dart';

import '../../clientes/screens/clientes_screen.dart';
import '../../../services/configuracion_service.dart';

class ConfiguracionInicialScreen extends StatefulWidget {
  const ConfiguracionInicialScreen({super.key});

  @override
  State<ConfiguracionInicialScreen> createState() =>
      _ConfiguracionInicialScreenState();
}

class _ConfiguracionInicialScreenState
    extends State<ConfiguracionInicialScreen> {
  static const Color navy = Color(0xFF0A1928);
  static const Color red = Color(0xFFE53935);

  // Datos del usuario.
  final nombrePersonaController = TextEditingController();
  final apellidoPaternoPersonaController = TextEditingController();
  final apellidoMaternoPersonaController = TextEditingController();
  final telefonoController = TextEditingController();
  final senasController = TextEditingController();

  // Contacto de emergencia.
  final nombreContactoController = TextEditingController();
  final apellidoPaternoContactoController = TextEditingController();
  final apellidoMaternoContactoController = TextEditingController();
  final telefonoEmergenciaController = TextEditingController();

  // Domicilio.
  final privadaController = TextEditingController();
  final casaController = TextEditingController();
  final codigoPostalController = TextEditingController();

  // Agresor.
  final nombreAgresorController = TextEditingController();
  final apellidoPaternoAgresorController = TextEditingController();
  final apellidoMaternoAgresorController = TextEditingController();
  final antecedentesController = TextEditingController();

  final ImagePicker _imagePicker = ImagePicker();

  String? relacionSeleccionada;

  String fotoPersonaPath = '';
  Uint8List? fotoPersonaBytes;

  String fotoAgresorPath = '';
  Uint8List? fotoAgresorBytes;

  int selectedSection = 0;
  bool isSaving = false;

  // Permite omitir la sección del agresor.
  bool omitirAgresor = false;

  final List<String> relaciones = [
    'Familiar',
    'Pareja',
    'Hijo/a',
    'Vecino/a',
    'Conocido/a',
    'Desconocido/a',
    'Otro',
  ];

  @override
  void dispose() {
    nombrePersonaController.dispose();
    apellidoPaternoPersonaController.dispose();
    apellidoMaternoPersonaController.dispose();
    telefonoController.dispose();
    senasController.dispose();

    nombreContactoController.dispose();
    apellidoPaternoContactoController.dispose();
    apellidoMaternoContactoController.dispose();
    telefonoEmergenciaController.dispose();

    privadaController.dispose();
    casaController.dispose();
    codigoPostalController.dispose();

    nombreAgresorController.dispose();
    apellidoPaternoAgresorController.dispose();
    apellidoMaternoAgresorController.dispose();
    antecedentesController.dispose();

    super.dispose();
  }

  // SELECCIÓN DE FOTOGRAFÍAS

  Future<void> seleccionarFotoPersona() async {
    try {
      final XFile? imagen = await _imagePicker.pickImage(
        source: ImageSource.gallery,
        maxWidth: 1200,
        maxHeight: 1200,
        imageQuality: 85,
      );

      if (imagen == null) return;

      final bytes = await imagen.readAsBytes();

      if (!mounted) return;

      setState(() {
        fotoPersonaPath = imagen.path;
        fotoPersonaBytes = bytes;
      });
    } catch (_) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('No se pudo seleccionar la fotografía.'),
        ),
      );
    }
  }

  Future<void> seleccionarFotoAgresor() async {
    try {
      final XFile? imagen = await _imagePicker.pickImage(
        source: ImageSource.gallery,
        maxWidth: 1200,
        maxHeight: 1200,
        imageQuality: 85,
      );

      if (imagen == null) return;

      final bytes = await imagen.readAsBytes();

      if (!mounted) return;

      setState(() {
        fotoAgresorPath = imagen.path;
        fotoAgresorBytes = bytes;
      });
    } catch (_) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('No se pudo seleccionar la fotografía.'),
        ),
      );
    }
  }

  // INTERFAZ PRINCIPAL

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: navy,
        foregroundColor: Colors.white,
        elevation: 0,
        automaticallyImplyLeading: false,
        title: const Text(
          'Configuración inicial',
          style: TextStyle(
            fontSize: 19,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
      body: Column(
        children: [
          Container(
            width: double.infinity,
            color: navy,
            padding: const EdgeInsets.symmetric(
              horizontal: 20,
              vertical: 16,
            ),
            child: Text(
              ['Cuenta', 'Dirección', 'Agresor'][selectedSection],
              style: const TextStyle(
                color: Colors.white,
                fontSize: 17,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
          Expanded(
            child: IndexedStack(
              index: selectedSection,
              children: [
                _buildCuenta(),
                _buildDireccion(),
                _buildAgresor(),
              ],
            ),
          ),
          _buildNavigation(),
        ],
      ),
    );
  }

  // CUENTA

  Widget _buildCuenta() {
    return _section(
      'Datos de la persona',
      [
        _label('Nombre *'),
        _field(
          nombrePersonaController,
          'Ingresa tu nombre',
        ),

        _label('Apellido paterno *'),
        _field(
          apellidoPaternoPersonaController,
          'Ingresa tu apellido paterno',
        ),

        _label('Apellido materno *'),
        _field(
          apellidoMaternoPersonaController,
          'Ingresa tu apellido materno',
        ),

        _label('Fotografía de perfil (opcional)'),
        _photoPicker(
          bytes: fotoPersonaBytes,
          onSelect: seleccionarFotoPersona,
          onRemove: () {
            setState(() {
              fotoPersonaBytes = null;
              fotoPersonaPath = '';
            });
          },
          emptyText: 'Toca para seleccionar tu fotografía',
        ),

        _label('Teléfono *'),
        _field(
          telefonoController,
          'Ingresa tu número telefónico',
          soloNumeros: true,
          maxLength: 10,
        ),

        _label('Señas particulares (opcional)'),
        TextField(
          controller: senasController,
          maxLines: 3,
          decoration: _decoration(
            'Ej. tatuajes, lunares, cicatrices u otras características...',
          ),
        ),

        const SizedBox(height: 12),

        const Divider(),

        Row(
          children: [
            const Expanded(
              child: Text(
                'Contacto de emergencia (opcional)',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  color: navy,
                ),
              ),
            ),
            IconButton(
              tooltip: '¿Para qué sirve?',
              onPressed: _mostrarAyudaContacto,
              icon: const Icon(
                Icons.help_outline,
                color: Color(0xFF526477),
              ),
            ),
          ],
        ),

        _label('Nombre'),
        _field(
          nombreContactoController,
          'Nombre del contacto',
        ),

        _label('Apellido paterno'),
        _field(
          apellidoPaternoContactoController,
          'Apellido paterno',
        ),

        _label('Apellido materno'),
        _field(
          apellidoMaternoContactoController,
          'Apellido materno',
        ),

        _label('Teléfono de emergencia'),
        _field(
          telefonoEmergenciaController,
          'Teléfono del contacto',
          soloNumeros: true,
          maxLength: 10,
        ),
      ],
    );
  }

  void _mostrarAyudaContacto() {
    showDialog<void>(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text('Contacto de emergencia'),
          content: const Text(
            'Esta persona podrá ser contactada si necesitas ayuda '
            'durante una situación de emergencia. Procura registrar '
            'a alguien de confianza que pueda responder rápidamente.',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Entendido'),
            ),
          ],
        );
      },
    );
  }

  // DIRECCIÓN

  Widget _buildDireccion() {
    return _section(
      'Datos del domicilio',
      [
        _label('Privada *'),
        _field(
          privadaController,
          'Nombre de la privada',
        ),

        _label('Número de casa *'),
        _field(
          casaController,
          'Ej. 12 o 12-A',
          permitirLetrasYNumeros: true,
        ),

        _label('Código postal *'),
        _field(
          codigoPostalController,
          'Código postal',
          soloNumeros: true,
          maxLength: 5,
        ),
      ],
    );
  }

  // AGRESOR

  Widget _buildAgresor() {
    return _section(
      'Datos del agresor',
      [
        const Text(
          'Si cuentas con información sobre el agresor, puedes registrarla. '
          'Todos los campos son opcionales.',
          style: TextStyle(
            color: Color(0xFF526477),
            height: 1.5,
          ),
        ),
        const SizedBox(height: 18),
        if (!omitirAgresor) ...[
          _label('Nombre'),
          _field(nombreAgresorController, 'Nombre del agresor'),
          _label('Apellido paterno'),
          _field(apellidoPaternoAgresorController, 'Apellido paterno'),
          _label('Apellido materno'),
          _field(apellidoMaternoAgresorController, 'Apellido materno'),
          _label('Fotografía (opcional)'),
          _photoPicker(
            bytes: fotoAgresorBytes,
            onSelect: seleccionarFotoAgresor,
            onRemove: () {
              setState(() {
                fotoAgresorBytes = null;
                fotoAgresorPath = '';
              });
            },
            emptyText: 'Toca para seleccionar una fotografía',
          ),
          _label('Relación con la persona (opcional)'),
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
          _label('Antecedentes de agresiones (opcional)'),
          TextField(
            controller: antecedentesController,
            maxLines: 4,
            decoration: _decoration(
              'Describe agresiones previas, si las ha habido...',
            ),
          ),
          const SizedBox(height: 24),
          SizedBox(
            width: double.infinity,
            child: OutlinedButton.icon(
              onPressed: () {
                setState(() {
                  omitirAgresor = true;
                  _limpiarDatosAgresor();
                });
              },
              icon: const Icon(Icons.skip_next),
              label: const Text('Omitir esta sección'),
            ),
          ),
        ] else ...[
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: const Color(0xFFF5F6F8),
              borderRadius: BorderRadius.circular(10),
            ),
            child: const Text(
              'Has decidido no registrar información del agresor. '
              'Podrás agregarla posteriormente desde configuración.',
              style: TextStyle(
                color: Color(0xFF526477),
                height: 1.5,
              ),
            ),
          ),
          const SizedBox(height: 16),
          SizedBox(
            width: double.infinity,
            child: OutlinedButton.icon(
              onPressed: () {
                setState(() {
                  omitirAgresor = false;
                });
              },
              icon: const Icon(Icons.edit_outlined),
              label: const Text('Registrar información'),
            ),
          ),
        ],
      ],
    );
  }

  void _limpiarDatosAgresor() {
    nombreAgresorController.clear();
    apellidoPaternoAgresorController.clear();
    apellidoMaternoAgresorController.clear();
    antecedentesController.clear();
    relacionSeleccionada = null;
    fotoAgresorPath = '';
    fotoAgresorBytes = null;
  }

  // COMPONENTE PARA FOTOGRAFÍAS

  Widget _photoPicker({
    required Uint8List? bytes,
    required VoidCallback onSelect,
    required VoidCallback onRemove,
    required String emptyText,
  }) {
    return Column(
      children: [
        InkWell(
          onTap: onSelect,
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
            child: bytes == null
                ? Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const Icon(
                        Icons.add_a_photo_outlined,
                        size: 38,
                        color: Color(0xFF526477),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        emptyText,
                        style: const TextStyle(
                          color: Color(0xFF526477),
                        ),
                      ),
                    ],
                  )
                : ClipRRect(
                    borderRadius: BorderRadius.circular(12),
                    child: Image.memory(
                      bytes,
                      fit: BoxFit.contain,
                    ),
                  ),
          ),
        ),
        Row(
          mainAxisAlignment: MainAxisAlignment.end,
          children: [
            TextButton.icon(
              onPressed: onSelect,
              icon: const Icon(Icons.photo_library_outlined),
              label: Text(
                bytes == null
                    ? 'Seleccionar fotografía'
                    : 'Cambiar fotografía',
              ),
            ),
            if (bytes != null)
              TextButton(
                onPressed: onRemove,
                child: const Text(
                  'Quitar',
                  style: TextStyle(color: Colors.red),
                ),
              ),
          ],
        ),
      ],
    );
  }

  // COMPONENTES GENERALES

  Widget _section(String title, List<Widget> children) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(22),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: const TextStyle(
              fontSize: 19,
              fontWeight: FontWeight.bold,
              color: navy,
            ),
          ),
          const SizedBox(height: 22),
          ...children,
        ],
      ),
    );
  }

  Widget _label(String text) {
    return Padding(
      padding: const EdgeInsets.only(
        top: 17,
        bottom: 8,
      ),
      child: Text(
        text,
        style: const TextStyle(
          fontSize: 14,
          fontWeight: FontWeight.w600,
          color: navy,
        ),
      ),
    );
  }

  Widget _field(
    TextEditingController controller,
    String hint, {
    bool soloNumeros = false,
    bool permitirLetrasYNumeros = false,
    int? maxLength,
  }) {
    final List<TextInputFormatter> formatters = [];

    if (soloNumeros) {
      formatters.add(
        FilteringTextInputFormatter.digitsOnly,
      );
    } else if (permitirLetrasYNumeros) {
      formatters.add(
        FilteringTextInputFormatter.allow(
          RegExp(r'[a-zA-Z0-9áéíóúÁÉÍÓÚñÑ-]'),
        ),
      );
    }

    if (maxLength != null) {
      formatters.add(
        LengthLimitingTextInputFormatter(maxLength),
      );
    }

    return TextFormField(
      controller: controller,
      keyboardType: soloNumeros
          ? TextInputType.number
          : TextInputType.text,
      inputFormatters: formatters,
      maxLength: maxLength,
      decoration: _decoration(hint),
    );
  }

  InputDecoration _decoration(String hint) {
    return InputDecoration(
      hintText: hint,
      filled: true,
      fillColor: const Color(0xFFF5F6F8),
      counterText: '',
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

  // NAVEGACIÓN

  Widget _buildNavigation() {
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          children: [
            if (selectedSection > 0)
              Expanded(
                child: OutlinedButton(
                  onPressed: isSaving
                      ? null
                      : () {
                          setState(() {
                            selectedSection--;
                          });
                        },
                  child: const Text('Anterior'),
                ),
              ),
            if (selectedSection > 0)
              const SizedBox(width: 12),
            Expanded(
              child: ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: red,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(
                    vertical: 15,
                  ),
                ),
                onPressed: isSaving ? null : _continue,
                child: isSaving
                    ? const SizedBox(
                        width: 20,
                        height: 20,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          color: Colors.white,
                        ),
                      )
                    : Text(
                        selectedSection == 2
                            ? 'Guardar y continuar'
                            : 'Siguiente',
                      ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // VALIDACIÓN Y GUARDADO

  Future<void> _continue() async {
    String? error;

    if (selectedSection == 0) {
      final nombre = nombrePersonaController.text.trim();
      final apellidoPaterno =
          apellidoPaternoPersonaController.text.trim();
      final apellidoMaterno =
          apellidoMaternoPersonaController.text.trim();
      final telefono = telefonoController.text.trim();

      final nombreContacto =
          nombreContactoController.text.trim();
      final apellidoPaternoContacto =
          apellidoPaternoContactoController.text.trim();
      final apellidoMaternoContacto =
          apellidoMaternoContactoController.text.trim();
      final telefonoEmergencia =
          telefonoEmergenciaController.text.trim();

      if (nombre.isEmpty) {
        error = 'Ingresa tu nombre.';
      } else if (apellidoPaterno.isEmpty) {
        error = 'Ingresa tu apellido paterno.';
      } else if (apellidoMaterno.isEmpty) {
        error = 'Ingresa tu apellido materno.';
      } else if (telefono.length != 10) {
        error = 'El teléfono debe tener exactamente 10 dígitos.';
      } else {
        final contactoTieneDatos =
            nombreContacto.isNotEmpty ||
            apellidoPaternoContacto.isNotEmpty ||
            apellidoMaternoContacto.isNotEmpty ||
            telefonoEmergencia.isNotEmpty;

        if (contactoTieneDatos) {
          if (nombreContacto.isEmpty ||
              apellidoPaternoContacto.isEmpty ||
              apellidoMaternoContacto.isEmpty ||
              telefonoEmergencia.isEmpty) {
            error =
                'Completa todos los datos del contacto de emergencia o déjalos vacíos.';
          } else if (telefonoEmergencia.length != 10) {
            error =
                'El teléfono de emergencia debe tener 10 dígitos.';
          }
        }
      }
    }

    if (selectedSection == 1) {
      if (privadaController.text.trim().isEmpty) {
        error = 'Ingresa el nombre de la privada.';
      } else if (casaController.text.trim().isEmpty) {
        error = 'Ingresa el número de casa.';
      } else if (!RegExp(r'^\d{5}$').hasMatch(
        codigoPostalController.text.trim(),
      )) {
        error = 'El código postal debe tener exactamente 5 dígitos.';
      }
    }

    if (error != null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(error)),
      );
      return;
    }

    if (selectedSection < 2) {
      setState(() {
        selectedSection++;
      });
      return;
    }

    setState(() {
      isSaving = true;
    });

    try {
      await ConfiguracionService.guardarConfiguracion(
        nombrePersona: nombrePersonaController.text.trim(),
        apellidoPaternoPersona:
            apellidoPaternoPersonaController.text.trim(),
        apellidoMaternoPersona:
            apellidoMaternoPersonaController.text.trim(),
        fotoPersonaPath: fotoPersonaPath,
        telefono: telefonoController.text.trim(),
        senasParticulares: senasController.text.trim(),

        contactoEmergencia:
            nombreContactoController.text.trim(),
        apellidoPaternoEmergencia:
            apellidoPaternoContactoController.text.trim(),
        apellidoMaternoEmergencia:
            apellidoMaternoContactoController.text.trim(),
        telefonoEmergencia:
            telefonoEmergenciaController.text.trim(),

        privada: privadaController.text.trim(),
        numeroCasa: casaController.text.trim(),
        codigoPostal: codigoPostalController.text.trim(),

        nombreAgresor:
            nombreAgresorController.text.trim(),
        apellidoPaternoAgresor:
            apellidoPaternoAgresorController.text.trim(),
        apellidoMaternoAgresor:
            apellidoMaternoAgresorController.text.trim(),
        relacionAgresor: relacionSeleccionada ?? '',
        antecedentesAgresor:
            antecedentesController.text.trim(),
        fotoAgresorPath: fotoAgresorPath,
        agresorIdentificado: !omitirAgresor &&
            (nombreAgresorController.text.trim().isNotEmpty ||
                apellidoPaternoAgresorController.text.trim().isNotEmpty ||
                apellidoMaternoAgresorController.text.trim().isNotEmpty ||
                relacionSeleccionada != null ||
                antecedentesController.text.trim().isNotEmpty ||
                fotoAgresorPath.isNotEmpty),
      );

      if (!mounted) return;

      Navigator.of(context).pushReplacement(
        MaterialPageRoute(
          builder: (_) => ClientesScreen(
            nombrePrivada: privadaController.text.trim(),
            nombrePersona: nombrePersonaController.text.trim(),
          ),
        ),
      );
    } catch (_) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'No se pudo guardar la configuración. Intenta nuevamente.',
          ),
        ),
      );
    } finally {
      if (mounted) {
        setState(() {
          isSaving = false;
        });
      }
    }
  }
}
