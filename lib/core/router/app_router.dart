import 'package:go_router/go_router.dart';

import '../../presentation/pages/home_page.dart';

GoRouter createRouter() => GoRouter(
  routes: [GoRoute(path: '/', builder: (context, state) => const HomePage())],
);
