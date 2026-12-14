import 'package:material_ui/material_ui.dart';

final key = GlobalKey<NavigatorState>();

final navigation = (
  key: key,
  push: <T extends Object?>(Widget page) async {
    return await key.currentState?.push<T>(
      MaterialPageRoute(builder: (context) => page),
    );
  },
  pushReplacement: <T extends Object?, R extends Object?>(Widget page) async {
    return await key.currentState?.pushReplacement<T, R>(
      MaterialPageRoute(builder: (context) => page),
    );
  },
  pushAndRemoveUntil: <T extends Object?>(Widget page) async {
    return await key.currentState?.pushAndRemoveUntil<T>(
      MaterialPageRoute(builder: (context) => page),
      (route) => false,
    );
  },
  pop: () {
    return key.currentState?.pop();
  },
  popUntil: (RoutePredicate predicate) {
    return key.currentState?.popUntil(predicate);
  },
  pushDialog: <T extends Object?>(Widget dialog) async {
    return await key.currentState?.push<T>(
      MaterialPageRoute(builder: (context) => dialog),
    );
  },
);
