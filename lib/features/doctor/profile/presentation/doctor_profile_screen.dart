import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:frontend/core/router/app_routes.dart';
import 'package:frontend/core/widgets/app_snackbar.dart';
import 'package:frontend/core/widgets/error_state.dart';
import 'package:frontend/core/widgets/primary_button.dart';
import 'package:frontend/features/auth/presentation/providers/auth_provider.dart';
import 'package:frontend/features/doctor/profile/providers/doctor_profile_provider.dart';
import 'package:frontend/features/widgets/profile/info_section.dart';
import 'package:frontend/features/widgets/profile/profile_header.dart';
import 'package:go_router/go_router.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

class DoctorProfileScreen extends ConsumerStatefulWidget {
  const DoctorProfileScreen({super.key});

  @override
  ConsumerState<DoctorProfileScreen> createState() =>
      _DoctorProfileScreenState();
}

class _DoctorProfileScreenState extends ConsumerState<DoctorProfileScreen> {
  @override
  void initState() {
    super.initState();

    debugPrint('========== GET DOCTOR PROFILE INITSTATE ==========');

    ref.listenManual(doctorProfileProvider, (prev, next) {
      debugPrint('========== GET DOCTOR PROFILE LISTENER ==========');

      debugPrint('Previous State: $prev');
      debugPrint('Next State: $next');

      next.whenOrNull(
        loading: () {
          debugPrint('[GET DOCTOR PROFILE] LOADING');
        },
        data: (data) {
          debugPrint('[GET DOCTOR PROFILE] SUCCESS');
          debugPrint('Name: ${data.name}');
          debugPrint('Email: ${data.email}');
          debugPrint('Phone: ${data.phoneNumber}');
          debugPrint('Specialization: ${data.specialization}');
          debugPrint('Qualification: ${data.qualification}');
          debugPrint('Experience: ${data.experienceInYears}');
        },
        error: (err, stackTrace) {
          debugPrint('[GET DOCTOR PROFILE] ERROR: $err');
          debugPrint('StackTrace: $stackTrace');

          AppSnackBar.error(context, err.toString());
        },
      );
    }, fireImmediately: true);
  }

  @override
  Widget build(BuildContext context) {
    final doctorProfileAsync = ref.watch(doctorProfileProvider);
    final user = ref.watch(authProvider).user;
    final name = user?.name ?? "Doctor";
    final role = user?.role.name ?? "DOCTOR";
    final doctorId = user?.staffId ?? "";

    return SafeArea(
      child: Scaffold(
        backgroundColor: Colors.grey.shade200,
        body: Column(
          children: [
            ProfileHeader(name: name, role: role, isEditable: false),

            SizedBox(height: 15),

            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 12),
              child: Column(
                children: [
                  SizedBox(height: 15),
                  doctorProfileAsync.when(
                    error: (err, _) {
                      debugPrint('[GET DOCTOR PROFILE] ERROR: $err');

                      return ErrorState(
                        title: "Error",
                        subtitle: err.toString(),
                      );
                    },
                    loading: () {
                      debugPrint('[GET DOCTOR PROFILE] LOADING');

                      return const CircularProgressIndicator();
                    },
                    data: (data) {
                      debugPrint('========== GET DOCTOR PROFILE ==========');
                      debugPrint('Name: ${data.name}');
                      debugPrint('Email: ${data.email}');
                      debugPrint('Phone: ${data.phoneNumber}');
                      debugPrint('Specialization: ${data.specialization}');
                      debugPrint('Qualification: ${data.qualification}');
                      debugPrint('Experience: ${data.experienceInYears}');
                      debugPrint('========================================');

                      return InfoSectionCard(
                        icon: LucideIcons.briefcaseMedical,
                        title: 'Medical Details',
                        rows: [
                          InfoRowData(label: 'Doctor ID', value: doctorId),
                          InfoRowData(
                            label: 'Specialization',
                            value: data.specialization,
                          ),
                          InfoRowData(
                            label: 'Qualification',
                            value: data.qualification,
                          ),
                          InfoRowData(
                            label: 'Experince',
                            value: '${data.experienceInYears} years',
                          ),
                          InfoRowData(label: 'Email', value: data.email),
                          InfoRowData(
                            label: 'Phone Number',
                            value: data.phoneNumber,
                          ),
                        ],
                      );
                    },
                  ),

                  SizedBox(height: 20),

                  PrimaryButton.primary(
                    text: "Edit Profile",
                    prefixIcon: LucideIcons.edit,
                    onPressed: () {
                      context.push(AppRoutes.editDoctorProfile);
                    },
                  ),
                  SizedBox(height: 15),
                  PrimaryButton.outlinedFilled(
                    text: 'Logout',
                    prefixIcon: LucideIcons.logOut600,
                    color: Colors.red,
                    onPressed: () => ref.read(authProvider.notifier).logout(),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
