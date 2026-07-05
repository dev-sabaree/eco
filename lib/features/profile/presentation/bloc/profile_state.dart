import 'package:equatable/equatable.dart';
import 'package:ecomerceapp/features/profile/domain/entities/profile_entity.dart';

abstract class ProfileState extends Equatable {
  const ProfileState();

  @override
  List<Object?> get props => [];
}

class ProfileInitial extends ProfileState {}

class ProfileLoading extends ProfileState {}

/// Profile failed to load. There is no profile to show yet.
class ProfileLoadFailure extends ProfileState {
  final String messageKey;

  const ProfileLoadFailure(this.messageKey);

  @override
  List<Object?> get props => [messageKey];
}

/// Profile loaded successfully and is ready to be viewed/edited.
class ProfileLoaded extends ProfileState {
  final ProfileEntity profile;

  const ProfileLoaded(this.profile);

  @override
  List<Object?> get props => [profile];
}

/// A save is in flight. [profile] is the last known-good profile so the
/// UI can keep rendering existing values while the request completes.
class ProfileUpdating extends ProfileState {
  final ProfileEntity profile;

  const ProfileUpdating(this.profile);

  @override
  List<Object?> get props => [profile];
}

/// Save completed successfully with the refreshed profile.
class ProfileUpdateSuccess extends ProfileState {
  final ProfileEntity profile;

  const ProfileUpdateSuccess(this.profile);

  @override
  List<Object?> get props => [profile];
}

/// The user pressed save but nothing had actually changed, so no
/// repository call was made.
class ProfileNoChanges extends ProfileState {
  final ProfileEntity profile;

  const ProfileNoChanges(this.profile);

  @override
  List<Object?> get props => [profile];
}

/// Save failed. [profile] retains the previous (pre-failed-update)
/// values so the UI can safely fall back to them.
class ProfileUpdateFailure extends ProfileState {
  final ProfileEntity profile;
  final String messageKey;

  const ProfileUpdateFailure(this.profile, this.messageKey);

  @override
  List<Object?> get props => [profile, messageKey];
}
