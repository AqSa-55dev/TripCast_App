import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:get/get_core/src/get_main.dart';
import 'package:get/get_navigation/src/extension_navigation.dart';
import 'package:trip_cast/view/screens/main_screens/edit_profile.dart';
import 'package:trip_cast/view/screens/main_screens/notification_settings_screen.dart';

// TODO: update this import to wherever your AppColors class lives.
import '../../../../utils/app_colors.dart';
import '../../auth/login_signup_screen.dart';


class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  String name = '';
  String email = '';
  bool isProfileLoading = true;

  bool isCelsius = true;
  bool isKm = true;
  bool weatherAlerts = true;
  @override
  void initState() {
    super.initState();
    loadUserProfile();
  }

  Future<void> loadUserProfile() async {
    try {
      final user = FirebaseAuth.instance.currentUser;

      if (user == null) return;

      final doc = await FirebaseFirestore.instance
          .collection('users')
          .doc(user.uid)
          .get();

      if (doc.exists) {
        final data = doc.data()!;

        setState(() {
          name = data['name'] ?? user.displayName ?? 'User';
          email = data['email'] ?? user.email ?? '';
        });
      } else {
        setState(() {
          name = user.displayName ?? 'User';
          email = user.email ?? '';
        });
      }
    } catch (e) {
      debugPrint('Error loading profile: $e');
    } finally {
      if (mounted) {
        setState(() {
          isProfileLoading = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [AppColors.sky_grey, AppColors.background],
          ),
        ),
        child: SafeArea(
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(20, 24, 20, 24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _header(),
                const SizedBox(height: 24),
                _sectionLabel('APP PREFERENCES'),
                const SizedBox(height: 8),
                _card([
                  _preferenceRow(
                    'Temperature',
                    _segmented(
                      ['°C', '°F'],
                      isCelsius ? 0 : 1,
                          (i) => setState(() => isCelsius = i == 0),
                    ),
                  ),
                  _divider(),
                  _preferenceRow(
                    'Distance',
                    _segmented(
                      ['km', 'mi'],
                      isKm ? 0 : 1,
                          (i) => setState(() => isKm = i == 0),
                    ),
                  ),
                  _divider(),
                  _preferenceRow(
                    'Weather alerts',
                    Switch(
                      value: weatherAlerts,
                      onChanged: (v) => setState(() => weatherAlerts = v),
                      thumbColor: WidgetStateProperty.all(AppColors.pureWhite),
                      trackColor: WidgetStateProperty.resolveWith(
                            (states) => states.contains(WidgetState.selected)
                            ? AppColors.primary
                            : AppColors.soft_blue,
                      ),
                      trackOutlineColor:
                      WidgetStateProperty.all(Colors.transparent),
                    ),
                    subtitle: 'For your saved journeys',
                  ),
                ]),
                const SizedBox(height: 16),
                _card([
                  _navRow(Icons.notifications_none_rounded, 'Notifications',
                      'On', () {Get.to(()=>NotificationSettingsScreen());}),
                  _divider(),
                  _navRow(Icons.wifi_rounded, 'Connection status',
                      'Preview offline', () {}),
                  _divider(),
                  _navRow(Icons.info_outline_rounded, 'About TripCast',
                      'Version 1.0.0', () {}),
                ]),
                const SizedBox(height: 16),
                _logoutButton(),
              ],
            ),
          ),
        ),
      ),
    );
  }

  // ---------------------------------------------------------------------------
  // Header: avatar, name, email, edit button
  // ---------------------------------------------------------------------------
  Widget _header() {
    return Center(
      child: Column(
        children: [
          Stack(
            clipBehavior: Clip.none,
            children: [
              Container(
                width: 96,
                height: 96,
                padding: const EdgeInsets.all(4),
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: AppColors.pureWhite,
                  border: Border.all(color: AppColors.soft_blue, width: 2),
                ),
                child: Container(
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    gradient: LinearGradient(
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                      colors: [AppColors.light_voiletBlue, AppColors.primary],
                    ),
                  ),
                  child: Text(
                    isProfileLoading
                        ? '...'
                        : name.isNotEmpty
                        ? name[0].toUpperCase()
                        : 'U',
                    style: TextStyle(
                      color: AppColors.pureWhite,
                      fontSize: 38,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ),
              Positioned(
                right: -2,
                bottom: 2,
                child: Container(
                  width: 28,
                  height: 28,
                  decoration: BoxDecoration(
                    color: AppColors.primary,
                    shape: BoxShape.circle,
                    border: Border.all(color: AppColors.pureWhite, width: 2),
                  ),
                  child: Icon(Icons.photo_camera_outlined,
                      size: 14, color: AppColors.pureWhite),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Text(
            name,
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.w700,
              color: AppColors.ink,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            email,
            style: TextStyle(fontSize: 13, color: AppColors.muted),
          ),
          const SizedBox(height: 14),
          OutlinedButton.icon(
            onPressed: () async {
              await Get.to(() => EditProfileScreen());
              loadUserProfile();
            },
            icon: const Icon(Icons.edit_outlined, size: 16),
            label: const Text('Edit profile'),
            style: OutlinedButton.styleFrom(
              foregroundColor: AppColors.primary,
              backgroundColor: AppColors.pureWhite,
              side: BorderSide(color: AppColors.primary, width: 1.5),
              padding:
              const EdgeInsets.symmetric(horizontal: 28, vertical: 12),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(24),
              ),
              textStyle:
              const TextStyle(fontSize: 14, fontWeight: FontWeight.w600),
            ),
          ),
        ],
      ),
    );
  }

  // ---------------------------------------------------------------------------
  // Small helpers
  // ---------------------------------------------------------------------------
  Widget _sectionLabel(String text) {
    return Padding(
      padding: const EdgeInsets.only(left: 2),
      child: Text(
        text,
        style: TextStyle(
          fontSize: 12,
          fontWeight: FontWeight.w600,
          letterSpacing: 0.6,
          color: AppColors.slate_blue,
        ),
      ),
    );
  }

  Widget _card(List<Widget> children) {
    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        color: AppColors.pureWhite,
        borderRadius: BorderRadius.circular(18),
        boxShadow: [
          BoxShadow(
            color: AppColors.primary.withOpacity(0.08),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(children: children),
    );
  }

  Widget _divider() {
    return Divider(
      height: 1,
      thickness: 1,
      indent: 16,
      color: AppColors.softGreyBlueBorder,
    );
  }

  Widget _preferenceRow(String label, Widget trailing, {String? subtitle}) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                    color: AppColors.ink,
                  ),
                ),
                if (subtitle != null)
                  Text(
                    subtitle,
                    style: TextStyle(fontSize: 11, color: AppColors.muted),
                  ),
              ],
            ),
          ),
          trailing,
        ],
      ),
    );
  }

  Widget _segmented(
      List<String> options,
      int selectedIndex,
      ValueChanged<int> onChanged,
      ) {
    return Container(
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: AppColors.transparentBlue,
        borderRadius: BorderRadius.circular(14),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          for (int i = 0; i < options.length; i++)
            GestureDetector(
              onTap: () => onChanged(i),
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 180),
                width: 56,
                height: 34,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: i == selectedIndex
                      ? AppColors.pureWhite
                      : Colors.transparent,
                  borderRadius: BorderRadius.circular(10),
                  border: i == selectedIndex
                      ? Border.all(color: AppColors.primary, width: 1.2)
                      : null,
                ),
                child: Text(
                  options[i],
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: i == selectedIndex
                        ? FontWeight.w700
                        : FontWeight.w500,
                    color: i == selectedIndex
                        ? AppColors.ink
                        : AppColors.muted,
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }

  Widget _navRow(
      IconData icon,
      String title,
      String value,
      VoidCallback onTap,
      ) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(18),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
        child: Row(
          children: [
            Icon(icon, size: 20, color: AppColors.primary),
            const SizedBox(width: 14),
            Expanded(
              child: Text(
                title,
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                  color: AppColors.ink,
                ),
              ),
            ),
            Text(
              value,
              style: TextStyle(fontSize: 12, color: AppColors.muted),
            ),
            const SizedBox(width: 4),
            Icon(Icons.chevron_right_rounded,
                size: 20, color: AppColors.muted),
          ],
        ),
      ),
    );
  }


  Widget _logoutButton() {
    return SizedBox(
      width: double.infinity,
      height: 44,
      child: OutlinedButton.icon(
        onPressed: () {
          Get.dialog(
            AlertDialog(
              backgroundColor: AppColors.pureWhite,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
              ),
              title: Text(
                'Logout',
                style: TextStyle(
                  color: AppColors.ink,
                  fontWeight: FontWeight.w700,
                ),
              ),
              content: Text(
                'Are you sure you want to log out of TripCast?',
                style: TextStyle(
                  color: AppColors.muted,
                  fontSize: 14,
                ),
              ),
              actions: [
                TextButton(
                  onPressed: () {
                    Get.back();
                  },
                  child: Text(
                    'Cancel',
                    style: TextStyle(color: AppColors.muted),
                  ),
                ),
                TextButton(
                  onPressed: () async {
                    try {
                      // Close confirmation dialog
                      Get.back();

                      // Sign out from Firebase
                      await FirebaseAuth.instance.signOut();

                      // Navigate to Login / Signup screen
                      Get.offAll(
                            () => const LoginSignupScreen(),
                      );
                    } catch (e) {
                      Get.snackbar(
                        'Logout failed',
                        'Something went wrong. Please try again.',
                      );
                    }
                  },
                  child: Text(
                    'Logout',
                    style: TextStyle(
                      color: AppColors.darkRed,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ],
            ),
          );
        },
        icon: const Icon(Icons.logout_rounded, size: 18),
        label: const Text('Logout'),
        style: OutlinedButton.styleFrom(
          foregroundColor: AppColors.darkRed,
          backgroundColor: AppColors.light_red,
          side: BorderSide(
            color: AppColors.red.withOpacity(0.35),
          ),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          textStyle: const TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
    );
  }

}