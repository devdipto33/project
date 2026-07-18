import 'package:get/get.dart';
import '../../features/todo/controller/todo_controller.dart';
import '../../features/todo/controller/settings_controller.dart';
import '../../data/repositories/hive_service.dart';
import '../services/notification_service.dart';

class InitialBinding extends Bindings {
  @override
  void dependencies() {
    // Notifications
    NotificationService.init();
    NotificationService.requestPermission();

    // Controllers (HiveService and SettingsController already registered in main)
    final hiveService = Get.find<HiveService>();
    Get.put(TodoController(hiveService: hiveService));
  }
}
