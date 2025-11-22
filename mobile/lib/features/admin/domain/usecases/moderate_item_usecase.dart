import '../../../../core/errors/failures.dart';
import '../../../../core/utils/result.dart';
import '../repositories/admin_repository.dart';

/// Use case: Moderate item
class ModerateItemUseCase {
  final AdminRepository repository;
  
  ModerateItemUseCase(this.repository);
  
  Future<Result<void>> execute({
    required String itemId,
    required String action,
    String? reason,
  }) async {
    if (itemId.isEmpty) {
      return const FailureResult(
        ValidationFailure('Item ID cannot be empty'),
      );
    }
    
    if (action != 'approve' && action != 'reject') {
      return const FailureResult(
        ValidationFailure('Action must be "approve" or "reject"'),
      );
    }
    
    return await repository.moderateItem(
      itemId: itemId,
      action: action,
      reason: reason,
    );
  }
}

