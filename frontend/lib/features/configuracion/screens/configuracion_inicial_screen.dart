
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

  final telefonoController = TextEditingController();
  final contactoController = TextEditingController();
  final telefonoEmergenciaController = TextEditingController();

  final privadaController = TextEditingController();
  final casaController = TextEditingController();
  final codigoPostalController = TextEditingController();

  final agresorController = TextEditingController();
  final relacionController = TextEditingController();
  final antecedentesController = TextEditingController();

  int selectedSection = 0;
  bool isSaving = false;

  @override
  void dispose() {
    telefonoController.dispose();
    contactoController.dispose();
    telefonoEmergenciaController.dispose();
    privadaController.dispose();
    casaController.dispose();
    codigoPostalController.dispose();
    agresorController.dispose();
    relacionController.dispose();
    antecedentesController.dispose();
    super.dispose();
  }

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
            color: navy,
            child: Row(
              children: [
                _buildTab('Cuenta', 0),
                _buildTab('Dirección', 1),
                _buildTab('Agresor', 2),
              ],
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

  // PESTAÑAS

  Widget _buildTab(String title, int index) {
    final selected = selectedSection == index;

    return Expanded(
      child: InkWell(
        onTap: () {
          setState(() {
            selectedSection = index;
          });
        },
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 15),
          decoration: BoxDecoration(
            border: Border(
              bottom: BorderSide(
                color: selected ? red : Colors.transparent,
                width: 3,
              ),
            ),
          ),
          child: Text(
            title,
            textAlign: TextAlign.center,
            style: TextStyle(
              color: Colors.white,
              fontSize: 14,
              fontWeight:
                  selected ? FontWeight.bold : FontWeight.normal,
            ),
          ),
        ),
      ),
    );
  }

  // CUENTA

  Widget _buildCuenta() {
    return _section(
      'Datos de cuenta',
      [
        _label('Teléfono *'),
        _field(
          telefonoController,
          'Ingresa tu número telefónico',
          keyboard: TextInputType.phone,
          required: true,
        ),

        _label('Contacto de emergencia (opcional)'),
        _field(
          contactoController,
          'Nombre del contacto',
        ),

        _label('Teléfono de emergencia'),
        _field(
          telefonoEmergenciaController,
          'Teléfono del contacto',
          keyboard: TextInputType.phone,
        ),
      ],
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
          required: true,
        ),

        _label('Número de casa *'),
        _field(
          casaController,
          'Número de casa',
          required: true,
        ),

        _label('Código postal *'),
        _field(
          codigoPostalController,
          'Código postal',
          keyboard: TextInputType.number,
          maxLength: 5,
          required: true,
        ),
      ],
    );
  }

  // AGRESOR

  Widget _buildAgresor() {
    return _section(
      'Datos del agresor',
      [
        _label('Nombre completo *'),
        _field(
          agresorController,
          'Nombre y apellidos',
          required: true,
        ),

        _label('Fotografía (opcional)'),

        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            color: const Color(0xFFF5F6F8),
            borderRadius: BorderRadius.circular(9),
          ),
          child: const Column(
            children: [
              Icon(
                Icons.person_outline,
                size: 45,
                color: Color(0xFF526477),
              ),
              SizedBox(height: 6),
              Text(
                'Fotografía no seleccionada',
                style: TextStyle(
                  color: Color(0xFF526477),
                ),
              ),
            ],
          ),
        ),

        _label('Relación con la persona *'),
        _field(
          relacionController,
          'Ej. conocido, expareja, familiar...',
          required: true,
        ),

        _label('Antecedentes de agresiones (opcional)'),

        TextField(
          controller: antecedentesController,
          maxLines: 4,
          decoration: _decoration(
            'Describe agresiones previas, si las ha habido...',
          ),
        ),
      ],
    );
  }

  // COMPONENTES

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
      padding: const EdgeInsets.only(top: 17, bottom: 8),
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
    TextInputType keyboard = TextInputType.text,
    int? maxLength,
    bool required = false,
  }) {
    return TextFormField(
      controller: controller,
      keyboardType: keyboard,
      maxLength: maxLength,
      validator: required
          ? (value) {
              if (value == null || value.trim().isEmpty) {
                return 'Este campo es obligatorio';
              }
              return null;
            }
          : null,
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
                  padding: const EdgeInsets.symmetric(vertical: 15),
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
      final telefono = telefonoController.text.trim();
      final contacto = contactoController.text.trim();
      final telefonoEmergencia =
          telefonoEmergenciaController.text.trim();

      if (telefono.isEmpty) {
        error = 'Ingresa tu número telefónico.';
      } else if (contacto.isNotEmpty &&
          telefonoEmergencia.isEmpty) {
        error = 'Ingresa el teléfono del contacto de emergencia.';
      } else if (contacto.isEmpty &&
          telefonoEmergencia.isNotEmpty) {
        error = 'Ingresa el nombre del contacto de emergencia.';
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
        error = 'El código postal debe tener 5 dígitos.';
      }
    }

    if (selectedSection == 2) {
      if (agresorController.text.trim().isEmpty) {
        error = 'Ingresa el nombre completo del agresor.';
      } else if (relacionController.text.trim().isEmpty) {
        error = 'Ingresa la relación con la persona.';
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
        telefono: telefonoController.text.trim(),
        contactoEmergencia: contactoController.text.trim(),
        telefonoEmergencia:
            telefonoEmergenciaController.text.trim(),
        privada: privadaController.text.trim(),
        numeroCasa: casaController.text.trim(),
        codigoPostal: codigoPostalController.text.trim(),
        nombreAgresor: agresorController.text.trim(),
        relacionAgresor: relacionController.text.trim(),
        antecedentesAgresor:
            antecedentesController.text.trim(),
      );

      if (!mounted) return;

      Navigator.of(context).pushReplacement(
        MaterialPageRoute(
          builder: (_) => ClientesScreen(
            nombrePrivada: privadaController.text.trim(),
          ),
        ),
      );
    } catch (e) {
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
