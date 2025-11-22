import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:equatable/equatable.dart';
import '../../../../core/utils/result.dart';
import '../../domain/entities/person.dart';
import 'dart:io';
import '../../domain/usecases/get_person_detail_usecase.dart';
import '../../domain/usecases/search_people_usecase.dart';
import '../../domain/usecases/create_person_usecase.dart';
import '../../domain/usecases/update_person_usecase.dart';
import '../../domain/usecases/delete_person_usecase.dart';
import '../../domain/repositories/person_repository.dart';

// Events
abstract class PeopleEvent extends Equatable {
  const PeopleEvent();

  @override
  List<Object?> get props => [];
}

class LoadPersonProfileEvent extends PeopleEvent {
  final String personId;

  const LoadPersonProfileEvent(this.personId);

  @override
  List<Object?> get props => [personId];
}

class SearchPeopleEvent extends PeopleEvent {
  final String query;
  final int page;
  final int pageSize;

  const SearchPeopleEvent({
    required this.query,
    this.page = 1,
    this.pageSize = 20,
  });

  @override
  List<Object?> get props => [query, page, pageSize];
}

class CreatePersonEvent extends PeopleEvent {
  final String name;
  final String schoolId;
  final String? title;
  final String? bio;
  final File? imageFile;

  const CreatePersonEvent({
    required this.name,
    required this.schoolId,
    this.title,
    this.bio,
    this.imageFile,
  });

  @override
  List<Object?> get props => [name, schoolId, title, bio, imageFile];
}

class UpdatePersonEvent extends PeopleEvent {
  final String personId;
  final String? name;
  final String? title;
  final String? bio;
  final File? imageFile;

  const UpdatePersonEvent({
    required this.personId,
    this.name,
    this.title,
    this.bio,
    this.imageFile,
  });

  @override
  List<Object?> get props => [personId, name, title, bio, imageFile];
}

class DeletePersonEvent extends PeopleEvent {
  final String personId;

  const DeletePersonEvent(this.personId);

  @override
  List<Object?> get props => [personId];
}

class LoadPeopleBySchoolEvent extends PeopleEvent {
  final String schoolId;
  final int page;
  final int pageSize;

  const LoadPeopleBySchoolEvent({
    required this.schoolId,
    this.page = 1,
    this.pageSize = 50,
  });

  @override
  List<Object?> get props => [schoolId, page, pageSize];
}

// States
abstract class PeopleState extends Equatable {
  const PeopleState();

  @override
  List<Object?> get props => [];
}

class PeopleInitial extends PeopleState {}

class PeopleLoading extends PeopleState {}

class PersonLoaded extends PeopleState {
  final Person person;

  const PersonLoaded(this.person);

  @override
  List<Object?> get props => [person];
}

class PeopleListLoaded extends PeopleState {
  final List<Person> people;

  const PeopleListLoaded(this.people);

  @override
  List<Object?> get props => [people];
}

class PeopleError extends PeopleState {
  final String message;

  const PeopleError(this.message);

  @override
  List<Object?> get props => [message];
}

class PersonCreating extends PeopleState {}

class PersonCreated extends PeopleState {
  final Person person;

  const PersonCreated(this.person);

  @override
  List<Object?> get props => [person];
}

class PersonUpdating extends PeopleState {}

class PersonUpdated extends PeopleState {
  final Person person;

  const PersonUpdated(this.person);

  @override
  List<Object?> get props => [person];
}

class PersonDeleting extends PeopleState {}

class PersonDeleted extends PeopleState {
  final String personId;

  const PersonDeleted(this.personId);

  @override
  List<Object?> get props => [personId];
}

// BLoC
class PeopleBloc extends Bloc<PeopleEvent, PeopleState> {
  final GetPersonDetailUseCase getPersonDetailUseCase;
  final SearchPeopleUseCase searchPeopleUseCase;
  final CreatePersonUseCase createPersonUseCase;
  final UpdatePersonUseCase updatePersonUseCase;
  final DeletePersonUseCase deletePersonUseCase;
  final PersonRepository repository;

  PeopleBloc({
    required this.getPersonDetailUseCase,
    required this.searchPeopleUseCase,
    required this.createPersonUseCase,
    required this.updatePersonUseCase,
    required this.deletePersonUseCase,
    required this.repository,
  }) : super(PeopleInitial()) {
    on<LoadPersonProfileEvent>(_onLoadPersonProfile);
    on<SearchPeopleEvent>(_onSearchPeople);
    on<CreatePersonEvent>(_onCreatePerson);
    on<UpdatePersonEvent>(_onUpdatePerson);
    on<DeletePersonEvent>(_onDeletePerson);
    on<LoadPeopleBySchoolEvent>(_onLoadPeopleBySchool);
  }

  Future<void> _onLoadPersonProfile(
    LoadPersonProfileEvent event,
    Emitter<PeopleState> emit,
  ) async {
    emit(PeopleLoading());

    final result = await getPersonDetailUseCase.execute(event.personId);

    result.foldNamed(
      onSuccess: (person) => emit(PersonLoaded(person)),
      onFailure: (failure) => emit(PeopleError(failure.message)),
    );
  }

  Future<void> _onSearchPeople(
    SearchPeopleEvent event,
    Emitter<PeopleState> emit,
  ) async {
    emit(PeopleLoading());

    final result = await searchPeopleUseCase.execute(
      event.query,
      page: event.page,
      pageSize: event.pageSize,
    );

    result.foldNamed(
      onSuccess: (people) => emit(PeopleListLoaded(people)),
      onFailure: (failure) => emit(PeopleError(failure.message)),
    );
  }

  Future<void> _onCreatePerson(
    CreatePersonEvent event,
    Emitter<PeopleState> emit,
  ) async {
    emit(PersonCreating());

    final result = await createPersonUseCase.execute(
      name: event.name,
      schoolId: event.schoolId,
      title: event.title,
      bio: event.bio,
      imageFile: event.imageFile,
    );

    result.foldNamed(
      onSuccess: (person) => emit(PersonCreated(person)),
      onFailure: (failure) => emit(PeopleError(failure.message)),
    );
  }

  Future<void> _onUpdatePerson(
    UpdatePersonEvent event,
    Emitter<PeopleState> emit,
  ) async {
    emit(PersonUpdating());

    final result = await updatePersonUseCase.execute(
      personId: event.personId,
      name: event.name,
      title: event.title,
      bio: event.bio,
      imageFile: event.imageFile,
    );

    result.foldNamed(
      onSuccess: (person) => emit(PersonUpdated(person)),
      onFailure: (failure) => emit(PeopleError(failure.message)),
    );
  }

  Future<void> _onDeletePerson(
    DeletePersonEvent event,
    Emitter<PeopleState> emit,
  ) async {
    emit(PersonDeleting());

    final result = await deletePersonUseCase.execute(event.personId);

    result.foldNamed(
      onSuccess: (_) => emit(PersonDeleted(event.personId)),
      onFailure: (failure) => emit(PeopleError(failure.message)),
    );
  }

  Future<void> _onLoadPeopleBySchool(
    LoadPeopleBySchoolEvent event,
    Emitter<PeopleState> emit,
  ) async {
    emit(PeopleLoading());

    final result = await repository.getPeopleBySchool(
      event.schoolId,
      page: event.page,
      pageSize: event.pageSize,
    );

    result.foldNamed(
      onSuccess: (people) => emit(PeopleListLoaded(people)),
      onFailure: (failure) => emit(PeopleError(failure.message)),
    );
  }
}
