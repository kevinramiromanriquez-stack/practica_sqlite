import 'package:flutter/material.dart';
import 'package:practica_sqlite/models/contacto.dart';
import 'package:practica_sqlite/repository/contacto_repository.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final ContactoRepository repository = ContactoRepository();

  final TextEditingController nombreController = TextEditingController();
  final TextEditingController telefonoController = TextEditingController();

  List<Contacto> contactos = [];
  Contacto? contactoEditando;

  @override
  void initState() {
    super.initState();
    cargarContactos();
  }

  Future<void> cargarContactos() async {
    final data = await repository.getAll();
    setState(() {
      contactos = data;
    });
  }

  String limpiarEspacios(String texto) {
    return texto.trim().replaceAll(RegExp(r'\s+'), ' ');
  }

  String? validarNombre(String nombre) {
    final nombreLimpio = limpiarEspacios(nombre);

    if (nombreLimpio.isEmpty) {
      return 'El nombre es obligatorio';
    }

    if (nombreLimpio.length < 3) {
      return 'El nombre debe tener al menos 3 caracteres';
    }

    if (nombreLimpio.length > 50) {
      return 'El nombre no debe exceder 50 caracteres';
    }

    final regexNombre = RegExp(r'^[a-zA-ZáéíóúÁÉÍÓÚñÑ\s]+$');

    if (!regexNombre.hasMatch(nombreLimpio)) {
      return 'El nombre solo debe contener letras y espacios';
    }

    return null;
  }

  String? validarTelefono(String telefono) {
    final telefonoLimpio = telefono.trim();

    if (telefonoLimpio.isEmpty) {
      return 'El teléfono es obligatorio';
    }

    final regexTelefono = RegExp(r'^[0-9]+$');

    if (!regexTelefono.hasMatch(telefonoLimpio)) {
      return 'El teléfono solo debe contener números';
    }

    if (telefonoLimpio.length != 10) {
      return 'El teléfono debe tener exactamente 10 dígitos';
    }

    return null;
  }

  bool telefonoRepetido(String telefono) {
    final telefonoLimpio = telefono.trim();

    return contactos.any((contacto) {
      final mismoTelefono = contacto.telefono == telefonoLimpio;
      final esOtroContacto = contacto.id != contactoEditando?.id;

      return mismoTelefono && esOtroContacto;
    });
  }

  void mostrarMensaje(String mensaje) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(mensaje),
        duration: const Duration(seconds: 2),
      ),
    );
  }

  Future<void> guardarContacto() async {
    final nombre = limpiarEspacios(nombreController.text);
    final telefono = telefonoController.text.trim();

    final errorNombre = validarNombre(nombre);
    if (errorNombre != null) {
      mostrarMensaje(errorNombre);
      return;
    }

    final errorTelefono = validarTelefono(telefono);
    if (errorTelefono != null) {
      mostrarMensaje(errorTelefono);
      return;
    }

    if (telefonoRepetido(telefono)) {
      mostrarMensaje('Ya existe un contacto con ese teléfono');
      return;
    }

    try {
      if (contactoEditando == null) {
        await repository.insert(
          Contacto(
            nombre: nombre,
            telefono: telefono,
          ),
        );

        mostrarMensaje('Contacto guardado correctamente');
      } else {
        await repository.update(
          Contacto(
            id: contactoEditando!.id,
            nombre: nombre,
            telefono: telefono,
          ),
        );

        mostrarMensaje('Contacto actualizado correctamente');
        contactoEditando = null;
      }

      nombreController.clear();
      telefonoController.clear();

      await cargarContactos();
    } catch (e) {
      mostrarMensaje('Error al guardar el contacto');
    }
  }

  void editarContacto(Contacto contacto) {
    setState(() {
      contactoEditando = contacto;
      nombreController.text = contacto.nombre;
      telefonoController.text = contacto.telefono;
    });
  }

  Future<void> eliminarContacto(int id) async {
    try {
      await repository.delete(id);
      await cargarContactos();

      mostrarMensaje('Contacto eliminado correctamente');
    } catch (e) {
      mostrarMensaje('Error al eliminar el contacto');
    }
  }

  void confirmarEliminacion(Contacto contacto) {
    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text('Confirmar eliminación'),
          content: Text(
            '¿Seguro que deseas eliminar a ${contacto.nombre}?',
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.pop(context);
              },
              child: const Text('Cancelar'),
            ),
            ElevatedButton(
              onPressed: () async {
                Navigator.pop(context);
                await eliminarContacto(contacto.id!);
              },
              child: const Text('Eliminar'),
            ),
          ],
        );
      },
    );
  }

  void cancelarEdicion() {
    setState(() {
      contactoEditando = null;
      nombreController.clear();
      telefonoController.clear();
    });
  }

  @override
  void dispose() {
    nombreController.dispose();
    telefonoController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final bool editando = contactoEditando != null;

    return Scaffold(
      appBar: AppBar(
        title: const Text('CRUD Contactos SQLite'),
        centerTitle: true,
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            TextField(
              controller: nombreController,
              textCapitalization: TextCapitalization.words,
              decoration: const InputDecoration(
                labelText: 'Nombre',
                hintText: 'Ejemplo: Juan Pérez',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 12),

            TextField(
              controller: telefonoController,
              keyboardType: TextInputType.phone,
              maxLength: 10,
              decoration: const InputDecoration(
                labelText: 'Teléfono',
                hintText: 'Ejemplo: 6251234567',
                border: OutlineInputBorder(),
                counterText: '',
              ),
            ),
            const SizedBox(height: 12),

            Row(
              children: [
                Expanded(
                  child: ElevatedButton(
                    onPressed: guardarContacto,
                    child: Text(editando ? 'Actualizar' : 'Guardar'),
                  ),
                ),
                if (editando) ...[
                  const SizedBox(width: 10),
                  Expanded(
                    child: OutlinedButton(
                      onPressed: cancelarEdicion,
                      child: const Text('Cancelar'),
                    ),
                  ),
                ],
              ],
            ),

            const SizedBox(height: 20),

            Expanded(
              child: contactos.isEmpty
                  ? const Center(
                      child: Text('No hay contactos registrados'),
                    )
                  : ListView.builder(
                      itemCount: contactos.length,
                      itemBuilder: (context, index) {
                        final contacto = contactos[index];

                        return Card(
                          child: ListTile(
                            title: Text(contacto.nombre),
                            subtitle: Text(contacto.telefono),
                            trailing: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                IconButton(
                                  icon: const Icon(Icons.edit),
                                  onPressed: () => editarContacto(contacto),
                                ),
                                IconButton(
                                  icon: const Icon(Icons.delete),
                                  onPressed: () =>
                                      confirmarEliminacion(contacto),
                                ),
                              ],
                            ),
                          ),
                        );
                      },
                    ),
            ),
          ],
        ),
      ),
    );
  }
}