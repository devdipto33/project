import 'package:get/get.dart';
import 'app_routes.dart';
import '../../features/todo/view/home_screen.dart';
import '../../features/todo/view/add_edit_todo_screen.dart';
import '../../features/todo/view/settings_screen.dart';

class AppPages {
  static const initial = AppRoutes.home;

  static final routes = [
    GetPage(
      name: AppRoutes.home,
      page: () => const HomeScreen(),
      transition: Transition.fadeIn,
    ),
    GetPage(
      name: AppRoutes.addEditTodo,
      page: () => const AddEditTodoScreen(),
      transition: Transition.rightToLeft,
    ),
    GetPage(
      name: AppRoutes.settings,
      page: () => const SettingsScreen(),
      transition: Transition.rightToLeft,
    ),
  ];
}
