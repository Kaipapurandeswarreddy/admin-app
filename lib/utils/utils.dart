import 'dart:developer' as developer;

export 'confirmation.dart';
export 'requests.dart';

void safePrint(dynamic content) {
  developer.log(content.toString());
}
