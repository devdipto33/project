import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import '../controller/settings_controller.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = Get.find<SettingsController>();
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final primary = Theme.of(context).colorScheme.primary;

    return Scaffold(
      backgroundColor: isDark ? const Color(0xFF121212) : const Color(0xFFF8F9FE),
      appBar: AppBar(
        leading: IconButton(
          onPressed: () => Get.back(),
          icon: Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: isDark ? const Color(0xFF2A2A2A) : Colors.white,
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(
              Icons.arrow_back_ios_new_rounded,
              size: 18,
              color: isDark ? Colors.white : const Color(0xFF2D3142),
            ),
          ),
        ),
        title: Text(
          'Settings',
          style: GoogleFonts.poppins(
            fontWeight: FontWeight.w700,
            color: isDark ? Colors.white : const Color(0xFF2D3142),
          ),
        ),
      ),
      body: SingleChildScrollView(
        physics: const BouncingScrollPhysics(),
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Appearance
            _buildSectionTitle(context, 'Appearance'),
            const SizedBox(height: 12),
            _buildSettingsCard(
              context: context,
              children: [
                Obx(() => _buildSwitchTile(
                      context: context,
                      icon: Icons.dark_mode_rounded,
                      title: 'Dark Mode',
                      subtitle: 'Switch between light and dark theme',
                      value: controller.isDarkMode,
                      onChanged: (_) => controller.toggleDarkMode(),
                    )),
              ],
            ),
            const SizedBox(height: 24),

            // Task Management
            _buildSectionTitle(context, 'Task Management'),
            const SizedBox(height: 12),
            _buildSettingsCard(
              context: context,
              children: [
                _buildActionTile(
                  context: context,
                  icon: Icons.delete_sweep_rounded,
                  title: 'Clear Completed Tasks',
                  subtitle: 'Remove all completed tasks',
                  onTap: () => _showClearDialog(context, controller),
                  iconColor: const Color(0xFFFF6B6B),
                ),
              ],
            ),
            const SizedBox(height: 24),

            // Notifications
            _buildSectionTitle(context, 'Notifications'),
            const SizedBox(height: 12),
            _buildSettingsCard(
              context: context,
              children: [
                Obx(() => _buildSwitchTile(
                      context: context,
                      icon: Icons.notifications_rounded,
                      title: 'Task Reminders',
                      subtitle: 'Get notified when tasks are due',
                      value: controller.notificationsEnabled,
                      onChanged: (_) => controller.toggleNotifications(),
                    )),
              ],
            ),
            const SizedBox(height: 24),

            // Data
            _buildSectionTitle(context, 'Data'),
            const SizedBox(height: 12),
            _buildSettingsCard(
              context: context,
              children: [
                _buildActionTile(
                  context: context,
                  icon: Icons.backup_rounded,
                  title: 'Backup Data',
                  subtitle: 'Create a backup of your tasks',
                  onTap: () => controller.backupDatabase(),
                  iconColor: primary,
                ),
                const Divider(height: 1, indent: 56),
                _buildActionTile(
                  context: context,
                  icon: Icons.restore_rounded,
                  title: 'Restore Data',
                  subtitle: 'Restore tasks from backup',
                  onTap: () => controller.restoreDatabase(),
                  iconColor: const Color(0xFF4ECDC4),
                ),
              ],
            ),
            const SizedBox(height: 24),

            // About
            _buildSectionTitle(context, 'About'),
            const SizedBox(height: 12),
            _buildSettingsCard(
              context: context,
              children: [
                _buildInfoTile(
                  context: context,
                  icon: Icons.info_outline_rounded,
                  title: 'TaskFlow',
                  subtitle: 'Version 1.0.0',
                ),
                const Divider(height: 1, indent: 56),
                _buildInfoTile(
                  context: context,
                  icon: Icons.flutter_dash,
                  title: 'Built with',
                  subtitle: 'Flutter & GetX',
                ),
              ],
            ),
            const SizedBox(height: 40),
          ],
        ),
      ),
    );
  }

  Widget _buildSectionTitle(BuildContext context, String title) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Text(
      title,
      style: GoogleFonts.poppins(
        fontSize: 14,
        fontWeight: FontWeight.w600,
        color: isDark ? Colors.grey[400] : Colors.grey[600],
      ),
    );
  }

  Widget _buildSettingsCard({
    required BuildContext context,
    required List<Widget> children,
  }) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Container(
      decoration: BoxDecoration(
        color: isDark ? const Color(0xFF2A2A2A) : Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.03),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(children: children),
    );
  }

  Widget _buildSwitchTile({
    required BuildContext context,
    required IconData icon,
    required String title,
    required String subtitle,
    required bool value,
    required ValueChanged<bool> onChanged,
  }) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final primary = Theme.of(context).colorScheme.primary;
    return ListTile(
      leading: Container(
        padding: const EdgeInsets.all(8),
        decoration: BoxDecoration(
          color: primary.withValues(alpha: 0.1),
          borderRadius: BorderRadius.circular(10),
        ),
        child: Icon(icon, color: primary, size: 20),
      ),
      title: Text(
        title,
        style: GoogleFonts.poppins(
          fontSize: 15,
          fontWeight: FontWeight.w500,
          color: isDark ? Colors.white : const Color(0xFF2D3142),
        ),
      ),
      subtitle: Text(
        subtitle,
        style: GoogleFonts.poppins(
          fontSize: 12,
          color: isDark ? Colors.grey[500] : Colors.grey[500],
        ),
      ),
      trailing: Switch.adaptive(
        value: value,
        onChanged: onChanged,
        activeTrackColor: primary,
      ),
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
    );
  }

  Widget _buildActionTile({
    required BuildContext context,
    required IconData icon,
    required String title,
    required String subtitle,
    required VoidCallback onTap,
    required Color iconColor,
  }) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return ListTile(
      leading: Container(
        padding: const EdgeInsets.all(8),
        decoration: BoxDecoration(
          color: iconColor.withValues(alpha: 0.1),
          borderRadius: BorderRadius.circular(10),
        ),
        child: Icon(icon, color: iconColor, size: 20),
      ),
      title: Text(
        title,
        style: GoogleFonts.poppins(
          fontSize: 15,
          fontWeight: FontWeight.w500,
          color: isDark ? Colors.white : const Color(0xFF2D3142),
        ),
      ),
      subtitle: Text(
        subtitle,
        style: GoogleFonts.poppins(
          fontSize: 12,
          color: isDark ? Colors.grey[500] : Colors.grey[500],
        ),
      ),
      trailing: Icon(
        Icons.chevron_right_rounded,
        color: isDark ? Colors.grey[500] : Colors.grey[400],
      ),
      onTap: onTap,
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
    );
  }

  Widget _buildInfoTile({
    required BuildContext context,
    required IconData icon,
    required String title,
    required String subtitle,
  }) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final primary = Theme.of(context).colorScheme.primary;
    return ListTile(
      leading: Container(
        padding: const EdgeInsets.all(8),
        decoration: BoxDecoration(
          color: primary.withValues(alpha: 0.1),
          borderRadius: BorderRadius.circular(10),
        ),
        child: Icon(icon, color: primary, size: 20),
      ),
      title: Text(
        title,
        style: GoogleFonts.poppins(
          fontSize: 15,
          fontWeight: FontWeight.w500,
          color: isDark ? Colors.white : const Color(0xFF2D3142),
        ),
      ),
      subtitle: Text(
        subtitle,
        style: GoogleFonts.poppins(
          fontSize: 12,
          color: isDark ? Colors.grey[500] : Colors.grey[500],
        ),
      ),
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
    );
  }

  void _showClearDialog(BuildContext context, SettingsController controller) {
    Get.defaultDialog(
      title: 'Clear Completed',
      middleText: 'This will permanently remove all completed tasks.',
      textConfirm: 'Clear',
      textCancel: 'Cancel',
      confirmTextColor: Colors.white,
      buttonColor: const Color(0xFFFF6B6B),
      onConfirm: () {
        controller.clearCompletedTasks();
        Get.back();
      },
    );
  }
}
