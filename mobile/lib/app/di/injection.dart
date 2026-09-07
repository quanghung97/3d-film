import 'package:get_it/get_it.dart';
import 'package:injectable/injectable.dart';

import 'injection.config.dart';

final GetIt sl = GetIt.instance;

/// Wires every `@injectable`/`@LazySingleton` registration plus the
/// `@module` providers. Call once from `main()` before `runApp`.
@InjectableInit(preferRelativeImports: true)
Future<void> configureDependencies() async => sl.init();
