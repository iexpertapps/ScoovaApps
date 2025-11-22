import 'package:flutter/material.dart';
import '../../../schools/presentation/screens/edit_staff_screen.dart';

/// Platform Admin version of Edit Person Screen
/// Wraps the existing EditStaffScreen with admin capabilities
class AdminEditPersonScreen extends StatelessWidget {
  final String personId;
  final String? schoolId;

  const AdminEditPersonScreen({
    super.key,
    required this.personId,
    this.schoolId,
  });

  @override
  Widget build(BuildContext context) {
    // Reuse the existing EditStaffScreen
    // Platform admins have full access to edit any person
    return EditStaffScreen(
      schoolId: schoolId ?? '', // Use provided schoolId or empty string
      personId: personId,
    );
  }
}
