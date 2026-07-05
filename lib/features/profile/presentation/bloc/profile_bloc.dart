import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:ecomerceapp/core/errors/exceptions.dart';
import 'package:ecomerceapp/features/profile/domain/entities/profile_entity.dart';
import 'package:ecomerceapp/features/profile/domain/usecases/get_profile_usecase.dart';
import 'package:ecomerceapp/features/profile/domain/usecases/update_profile_usecase.dart';
import 'profile_event.dart';
import 'profile_state.dart';

class ProfileBloc extends Bloc<ProfileEvent, ProfileState> {
  final GetProfileUsecase getProfileUsecase;
  final UpdateProfileUsecase updateProfileUsecase;

  /// Tracks the last successfully loaded profile so update requests have
  /// something to diff against, and so a failed save can fall back to it.
  ProfileEntity? _lastKnownProfile;

  /// Guards against duplicate save requests firing concurrently.
  bool _isUpdating = false;

  ProfileBloc({
    required this.getProfileUsecase,
    required this.updateProfileUsecase,
  }) : super(ProfileInitial()) {
    on<ProfileLoadRequested>(_onLoadRequested);
    on<ProfileUpdateRequested>(_onUpdateRequested);
  }

  Future<void> _onLoadRequested(
    ProfileLoadRequested event,
    Emitter<ProfileState> emit,
  ) async {
    emit(ProfileLoading());
    try {
      final profile = await getProfileUsecase();
      _lastKnownProfile = profile;
      emit(ProfileLoaded(profile));
    } catch (e) {
      emit(ProfileLoadFailure(_mapErrorToMessageKey(e)));
    }
  }

  Future<void> _onUpdateRequested(
    ProfileUpdateRequested event,
    Emitter<ProfileState> emit,
  ) async {
    final current = _lastKnownProfile;
    if (current == null || _isUpdating) {
      // Nothing loaded yet, or a save is already in progress: ignore.
      return;
    }

    _isUpdating = true;
    emit(ProfileUpdating(current));

    try {
      final updated = await updateProfileUsecase(
        currentProfile: current,
        fullName: event.fullName,
        phoneNumber: event.phoneNumber,
      );

      if (updated == null) {
        emit(ProfileNoChanges(current));
      } else {
        _lastKnownProfile = updated;
        emit(ProfileUpdateSuccess(updated));
      }
    } catch (e) {
      // Keep the previous known-good profile so the UI can safely
      // revert to it instead of showing a broken/half-updated state.
      emit(ProfileUpdateFailure(current, _mapErrorToMessageKey(e)));
    } finally {
      _isUpdating = false;
    }
  }

  String _mapErrorToMessageKey(Object error) {
    if (error is ValidationException) {
      return error.message;
    }
    if (error is AuthException) {
      final text = error.toString();
      if (text.contains('Failed to fetch') || text.contains('ClientException')) {
        return 'errorNetwork';
      }
      return error.message;
    }
    if (error is NetworkException || error is TimeoutException) {
      return 'errorNetwork';
    }
    if (error is UnauthorizedException) {
      return error.message;
    }
    return 'errorUnknown';
  }
}
