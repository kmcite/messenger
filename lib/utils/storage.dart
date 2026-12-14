import 'package:shared_database/shared_database.dart';

const applicantsCollection = 'messenger_applicants';
const messagesCollection = 'messenger_messages';

Future<void> initMessengerStorage() async {
  await SharedDatabase.open();
  await SharedDatabase.ensureCollection(applicantsCollection);
  await SharedDatabase.ensureCollection(messagesCollection);
}