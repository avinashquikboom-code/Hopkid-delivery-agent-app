import 'package:geolocator/geolocator.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/constants/app_constants.dart';
import '../../../core/constants/app_icons.dart';
import '../../../core/theme/app_typography.dart';
import '../../../core/widgets/feedback.dart';
import '../../../core/widgets/hopkid_app_bar.dart';
import '../../../core/widgets/layout.dart';
import '../../../core/widgets/ui_kit.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  Future<void> _openPermissions(BuildContext context) async {
    var opened = false;
    try {
      opened = await Geolocator.openAppSettings();
    } catch (_) {
      // Not supported on this platform.
    }
    if (!opened && context.mounted) {
      showMessage(context, 'Open your device settings to manage permissions.');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: const HopkidAppBar(title: 'Settings'),
      body: PageBody(
        children: [
          const SectionTitle('Preferences'),
          MenuGroup(
            children: [
              MenuTile(
                icon: AppIcons.mapPin,
                title: 'App Permissions',
                subtitle: 'Location and camera access',
                onTap: () => _openPermissions(context),
              ),
              MenuTile(
                icon: AppIcons.notification,
                title: 'Notifications',
                subtitle: 'View your recent alerts',
                onTap: () => context.push('/notifications'),
              ),
            ],
          ),
          const SizedBox(height: 18),
          const SectionTitle('About'),
          MenuGroup(
            children: [
              MenuTile(
                icon: AppIcons.support,
                title: 'Help & Support',
                onTap: () => context.push('/profile/support'),
              ),
              MenuTile(
                icon: AppIcons.info,
                title: 'Open Source Licences',
                onTap: () => showLicensePage(
                  context: context,
                  applicationName:
                      '${AppConstants.appName} ${AppConstants.partnerTitle}',
                ),
              ),
            ],
          ),
          const SizedBox(height: 18),
          const Text(
            '${AppConstants.appName} ${AppConstants.partnerTitle}',
            textAlign: TextAlign.center,
            style: AppTypography.caption,
          ),
        ],
      ),
    );
  }
}
