import 'package:practica_sqlite/database/database_helper.dart';
import 'package:practica_sqlite/models/contacto.dart';

class ContactoRepository {
  Future<int> insert(Contacto contacto) async {
    final db = await DatabaseHelper.database;
    return await db.insert('contactos', contacto.toMap());
  }

  Future<List<Contacto>> getAll() async {
    final db = await DatabaseHelper.database;
    final List<Map<String, dynamic>> maps = await db.query('contactos');
    return maps.map((e) => Contacto.fromMap(e)).toList();
  }

  Future<int> update(Contacto contacto) async {
    final db = await DatabaseHelper.database;
    return await db.update(
      'contactos',
      contacto.toMap(),
      where: 'id = ?',
      whereArgs: [contacto.id],
    );
  }

  Future<int> delete(int id) async {
    final db = await DatabaseHelper.database;
    return await db.delete(
      'contactos',
      where: 'id = ?',
      whereArgs: [id],
    );
  }
}