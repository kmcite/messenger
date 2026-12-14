import 'package:messenger/models/applicant.dart';
import 'package:messenger/utils/storage.dart';
import 'package:shared_database/shared_database.dart';

class ApplicantsRepository {
  Future<void> ensureReady() async {
    await SharedDatabase.open();
    await SharedDatabase.ensureCollection(applicantsCollection);
  }

  Future<List<Applicant>> getAll() async {
    await ensureReady();
    final records = await SharedDatabase.getAll(applicantsCollection);
    return records.map(_fromRecord).toList();
  }

  Future<Applicant?> byEmail(String email) async {
    final applicants = await getAll();
    for (final applicant in applicants) {
      if (applicant.email == email) return applicant;
    }
    return null;
  }

  Future<Applicant?> byId(int id) async {
    final applicants = await getAll();
    for (final applicant in applicants) {
      if (applicant.id == id) return applicant;
    }
    return null;
  }

  Future<void> add(Applicant applicant) async {
    await ensureReady();
    if (applicant.id == 0) {
      applicant.id = await _nextLocalId();
    }
    applicant.storageId = await SharedDatabase.put(
      applicantsCollection,
      applicant.toJson(),
      id: applicant.storageId,
    );
  }

  Future<bool> remove(Applicant applicant) async {
    if (applicant.storageId == null) return false;
    await SharedDatabase.removeById(applicantsCollection, applicant.storageId!);
    return true;
  }

  Future<void> upsert(Applicant applicant) async {
    await ensureReady();
    if (applicant.id == 0) {
      applicant.id = await _nextLocalId();
    }
    applicant.storageId = await SharedDatabase.put(
      applicantsCollection,
      applicant.toJson(),
      id: applicant.storageId,
    );
  }

  Future<int> _nextLocalId() async {
    final applicants = await getAll();
    if (applicants.isEmpty) return 1;
    return applicants.map((a) => a.id).reduce((a, b) => a > b ? a : b) + 1;
  }

  Applicant _fromRecord(SharedRecord record) {
    final applicant = Applicant.fromJson(record.data);
    applicant.storageId = record.id;
    return applicant;
  }
}