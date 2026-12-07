import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../data/feedback.dart';
import '../data/services.dart';

class AppState extends Equatable {
  const AppState({
    this.owner,
    this.step = 0,
    this.name = '',
    this.email = '',
    this.phone = '',
    this.issue = 'Bug report',
    this.description = '',
    this.media = const [],
    this.count = 0,
    this.busy = false,
    this.message,
    this.error,
  });
  final String? owner;
  final int step;
  final String name, email, phone, issue, description;
  final List<String> media;
  final int count;
  final bool busy;
  final String? message, error;
  AppState copy({
    String? owner,
    bool clearOwner = false,
    int? step,
    String? name,
    String? email,
    String? phone,
    String? issue,
    String? description,
    List<String>? media,
    int? count,
    bool? busy,
    String? message,
    bool clearMessage = false,
    String? error,
    bool clearError = false,
  }) => AppState(
    owner: clearOwner ? null : owner ?? this.owner,
    step: step ?? this.step,
    name: name ?? this.name,
    email: email ?? this.email,
    phone: phone ?? this.phone,
    issue: issue ?? this.issue,
    description: description ?? this.description,
    media: media ?? this.media,
    count: count ?? this.count,
    busy: busy ?? this.busy,
    message: clearMessage ? null : message ?? this.message,
    error: clearError ? null : error ?? this.error,
  );
  @override
  List<Object?> get props => [
    owner,
    step,
    name,
    email,
    phone,
    issue,
    description,
    media,
    count,
    busy,
    message,
    error,
  ];
}

sealed class AppEvent {}

class Booted extends AppEvent {
  final String? owner;
  Booted(this.owner);
}

class SignInPressed extends AppEvent {}

class SignOutPressed extends AppEvent {}

class FieldChanged extends AppEvent {
  final String field, value;
  FieldChanged(this.field, this.value);
}

class NextPressed extends AppEvent {}

class BackPressed extends AppEvent {}

class MediaPressed extends AppEvent {}

class SubmitPressed extends AppEvent {}

class ExportPressed extends AppEvent {}

class DismissNotice extends AppEvent {}

class ResetForNext extends AppEvent {}

class AppBloc extends Bloc<AppEvent, AppState> {
  AppBloc(this.auth, this.db, this.media, this.security, this.exporter)
    : super(const AppState()) {
    on<Booted>((e, emit) async {
      try {
        emit(
          state.copy(
            owner: e.owner,
            step: e.owner == null ? 0 : 1,
            count: await db.count(),
          ),
        );
      } catch (error) {
        emit(
          state.copy(
            owner: e.owner,
            step: e.owner == null ? 0 : 1,
            error: 'Could not open feedback storage: $error',
          ),
        );
      }
    });
    on<SignInPressed>(
      (e, emit) async => _run(emit, () async {
        final user = await auth.signIn();
        emit(state.copy(owner: user.user?.email ?? user.user?.uid, step: 1));
      }),
    );
    on<SignOutPressed>(
      (e, emit) async => _run(emit, () async {
        await auth.signOut();
        emit(const AppState());
      }),
    );
    on<FieldChanged>((e, emit) {
      if (!_isAuthenticatedOwner) return;
      switch (e.field) {
        case 'name':
          emit(state.copy(name: e.value));
          break;
        case 'email':
          emit(state.copy(email: e.value));
          break;
        case 'phone':
          emit(state.copy(phone: e.value));
          break;
        case 'issue':
          emit(state.copy(issue: e.value));
          break;
        case 'description':
          emit(state.copy(description: e.value));
          break;
      }
    });
    on<NextPressed>((e, emit) {
      if (!_isAuthenticatedOwner) return;
      if (state.step == 1 &&
          (state.name.trim().isEmpty || !state.email.contains('@'))) {
        emit(state.copy(error: 'Add a name and a valid email to continue.'));
        return;
      }
      if (state.step == 2 && state.description.trim().length < 12) {
        emit(
          state.copy(
            error: 'Add a little more detail (at least 12 characters).',
          ),
        );
        return;
      }
      emit(state.copy(step: (state.step + 1).clamp(1, 4), clearError: true));
    });
    on<BackPressed>((e, emit) {
      if (_isAuthenticatedOwner) {
        emit(state.copy(step: (state.step - 1).clamp(1, 4)));
      }
    });
    on<MediaPressed>(
      (e, emit) async => _run(emit, () async {
        _requireOwner();
        final paths = await media.pick();
        emit(state.copy(media: [...state.media, ...paths]));
      }),
    );
    on<SubmitPressed>(
      (e, emit) async => _run(emit, () async {
        _requireOwner();
        final entry = FeedbackEntry(
          id: DateTime.now().microsecondsSinceEpoch.toString(),
          owner: state.owner ?? '',
          name: state.name,
          email: state.email,
          phone: state.phone,
          issue: state.issue,
          description: state.description,
          device: await deviceLabel(),
          media: state.media.join(' | '),
          createdAt: DateTime.now().toIso8601String(),
        );
        await db.insert(entry);
        emit(
          state.copy(
            step: 4,
            count: state.count + 1,
            message: 'Feedback submitted securely',
          ),
        );
      }),
    );
    on<ExportPressed>(
      (e, emit) async => _run(emit, () async {
        _requireOwner();
        if (!await security.authenticate()) {
          throw StateError('Biometric verification was cancelled.');
        }
        final path = await exporter.export(await db.all());
        emit(
          state.copy(
            message: path.startsWith('content://')
                ? 'CSV saved to Downloads/Fieldnote'
                : 'CSV saved to $path',
          ),
        );
      }),
    );
    on<DismissNotice>(
      (e, emit) => emit(state.copy(clearMessage: true, clearError: true)),
    );
    on<ResetForNext>(
      (e, emit) => emit(
        state.copy(
          step: 1,
          name: '',
          email: '',
          phone: '',
          issue: 'Bug report',
          description: '',
          media: const [],
          clearMessage: true,
        ),
      ),
    );
  }
  final AuthService auth;
  final FeedbackDatabase db;
  final MediaService media;
  final SecurityService security;
  final ExportService exporter;
  bool get _isAuthenticatedOwner {
    final user = auth.currentUser;
    return state.owner != null && (user?.email ?? user?.uid) == state.owner;
  }

  void _requireOwner() {
    if (!_isAuthenticatedOwner) {
      throw StateError('Sign in as the workspace owner to continue.');
    }
  }

  Future<void> _run(
    Emitter<AppState> emit,
    Future<void> Function() action,
  ) async {
    emit(state.copy(busy: true, clearError: true, clearMessage: true));
    try {
      await action();
    } catch (e) {
      emit(
        state.copy(
          error: e.toString().replaceFirst('Bad state: ', ''),
          busy: false,
        ),
      );
      return;
    }
    emit(state.copy(busy: false));
  }
}
