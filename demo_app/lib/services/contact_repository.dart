import '../models/contact.dart';

abstract interface class ContactRepository {
  Future<List<Contact>> getAll({String query = ''});

  Future<Contact> create(Contact contact);

  Future<Contact> update(Contact contact);

  Future<void> delete(int id);
}
