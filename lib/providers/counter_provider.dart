import 'package:flutter_riverpod/flutter_riverpod.dart';

int returnType(Ref ref){
  return 0;
}

final counterProvider = StateProvider<int>(returnType);

