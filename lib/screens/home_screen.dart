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

  Future<void> guardarContacto() async {
    final nombre = nombreController.text.trim();
    final telefono = telefonoController.text.trim();

    if (nombre.isEmpty || telefono.isEmpty) return;

    if (contactoEditando == null) {
      await repository.insert(
        Contacto(nombre: nombre, telefono: telefono),
      );
    } else {
      await repository.update(
        Contacto(
          id: contactoEditando!.id,
          nombre: nombre,
          telefono: telefono,
        ),
      );
      contactoEditando = null;
    }

    nombreController.clear();
    telefonoController.clear();
    await cargarContactos();
  }

  void editarContacto(Contacto contacto) {
    setState(() {
      contactoEditando = contacto;
      nombreController.text = contacto.nombre;
      telefonoController.text = contacto.telefono;
    });
  }

  Future<void> eliminarContacto(int id) async {
    await repository.delete(id);
    await cargarContactos();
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
              decoration: const InputDecoration(
                labelText: 'Nombre',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: telefonoController,
              keyboardType: TextInputType.phone,
              decoration: const InputDecoration(
                labelText: 'Teléfono',
                border: OutlineInputBorder(),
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
                ]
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
                                  onPressed: () => eliminarContacto(contacto.id!),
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