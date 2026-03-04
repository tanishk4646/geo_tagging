// import 'package:bloc/bloc.dart';
// import 'package:equatable/equatable.dart';
// import '../models/user_model.dart';
// import '../repositories/profile_repository.dart';

// part 'profile_event.dart';
// part 'profile_state.dart';

// class ProfileBloc extends Bloc<ProfileEvent, ProfileState> {
//   final ProfileRepository repository;

//   ProfileBloc({required this.repository}) : super(ProfileInitial()) {
//     on<LoadProfile>((event, emit) async {
//       emit(ProfileLoading());
//       try {
//         final userProfile =
//             await repository.fetchProfile(event.userId, event.token);
//         emit(ProfileLoaded(userProfile));
//       } catch (e) {
//         emit(ProfileError('Failed to load profile.'));
//       }
//     });

//     on<UpdateProfile>((event, emit) async {
//       emit(ProfileUpdating());
//       try {
//         bool success = await repository.updateProfile(
//             event.userId, event.token, event.updatedProfile);
//         if (success) {
//           final updatedProfile =
//               await repository.fetchProfile(event.userId, event.token);
//           emit(ProfileUpdated(updatedProfile));
//         } else {
//           emit(ProfileError('Update failed.'));
//         }
//       } catch (e) {
//         emit(ProfileError('Update failed.'));
//       }
//     });
//   }
// }

// part of 'profile_bloc.dart';

// abstract class ProfileEvent extends Equatable {
//   const ProfileEvent();
//   @override
//   List<Object> get props => [];
// }

// class LoadProfile extends ProfileEvent {
//   final String userId;
//   final String token;

//   const LoadProfile(this.userId, this.token);

//   @override
//   List<Object> get props => [userId, token];
// }

// class UpdateProfile extends ProfileEvent {
//   final String userId;
//   final String token;
//   final dynamic updatedProfile; // UserModel or Map<String, dynamic>

//   const UpdateProfile(this.userId, this.token, this.updatedProfile);

//   @override
//   List<Object> get props => [userId, token, updatedProfile];
// }

// part of 'profile_bloc.dart';

// abstract class ProfileState extends Equatable {
//   const ProfileState();
//   @override
//   List<Object?> get props => [];
// }

// class ProfileInitial extends ProfileState {}

// class ProfileLoading extends ProfileState {}

// class ProfileLoaded extends ProfileState {
//   final UserModel profile;
//   const ProfileLoaded(this.profile);
//   @override
//   List<Object?> get props => [profile];
// }

// class ProfileUpdating extends ProfileState {}

// class ProfileUpdated extends ProfileState {
//   final UserModel profile;
//   const ProfileUpdated(this.profile);
//   @override
//   List<Object?> get props => [profile];
// }

// class ProfileError extends ProfileState {
//   final String message;
//   const ProfileError(this.message);
//   @override
//   List<Object?> get props => [message];
// }
