import 'package:equatable/equatable.dart';

abstract class ProfileEvent extends Equatable {
  const ProfileEvent();

  @override
  List<Object?> get props => [];
}

/// Loads the current user's profile. Fired when the screen opens.
class ProfileLoadRequested extends ProfileEvent {}

/// Requests a save of the (potentially) edited fields. Email is
/// intentionally not part of this event since it can't be changed here.
class ProfileUpdateRequested extends ProfileEvent {
  final String fullName;
  final String phoneNumber;

  const ProfileUpdateRequested({
    required this.fullName,
    required this.phoneNumber,
  });

  @override
  List<Object?> get props => [fullName, phoneNumber];
}
