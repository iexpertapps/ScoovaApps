import 'package:flutter/material.dart';
import '../../../schools/presentation/screens/edit_school_profile_screen.dart';

/// Platform Admin version of Edit School Screen
/// Wraps the existing EditSchoolProfileScreen with admin capabilities
class AdminEditSchoolScreen extends StatelessWidget {
  final String schoolId;

  const AdminEditSchoolScreen({
    super.key,
    required this.schoolId,
  });

  @override
  Widget build(BuildContext context) {
    // Reuse the existing EditSchoolProfileScreen
    // Platform admins have full access to edit any school
    return EditSchoolProfileScreen(schoolId: schoolId);
  }
}
