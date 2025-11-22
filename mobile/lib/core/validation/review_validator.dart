/// Review validation utilities
/// Ensures compliance with Scoova rules:
/// - People reviews can only use short form
/// - Reviews cannot be edited/deleted after submission
class ReviewValidator {
  /// Validates review form type for people reviews
  /// People reviews can only use short form (per .cursorrules)
  static bool validateReviewFormForPerson(String reviewForm) {
    if (reviewForm == 'long') {
      return false; // People reviews cannot use long form
    }
    return true;
  }
  
  /// Validates review data before submission
  static Map<String, String>? validateReviewData({
    required Map<String, dynamic> reviewData,
    required bool isPersonReview,
  }) {
    final errors = <String, String>{};
    
    // Check if person review is trying to use long form
    if (isPersonReview) {
      final reviewForm = reviewData['review_form'] as String?;
      if (reviewForm == 'long') {
        errors['review_form'] = 'People reviews can only use short form';
      }
    }
    
    // Validate required fields
    if (reviewData['school'] == null && reviewData['person'] == null) {
      errors['target'] = 'Either school or person must be specified';
    }
    
    if (reviewData['overall_rating'] == null || 
        (reviewData['overall_rating'] as int) < 1 ||
        (reviewData['overall_rating'] as int) > 5) {
      errors['rating'] = 'Rating must be between 1 and 5';
    }
    
    if (reviewData['content'] == null || 
        (reviewData['content'] as String).isEmpty) {
      errors['content'] = 'Review content is required';
    }
    
    return errors.isEmpty ? null : errors;
  }
}

