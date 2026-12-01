import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../auth/domain/entities/user_entity.dart';
import '../../../auth/domain/use_cases/auth_use_case.dart';

// cache: off — the user comes from the signed-in session already in memory
class ProfileCubit extends Cubit<UserEntity?> {
  ProfileCubit({required AuthUseCase authUseCase})
    : super(authUseCase.currentUser);
}
