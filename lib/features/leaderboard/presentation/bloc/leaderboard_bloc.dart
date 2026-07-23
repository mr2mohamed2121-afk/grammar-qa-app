import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:grammar_qa_app/features/leaderboard/models/leaderboard_entry.dart';
import 'package:grammar_qa_app/features/leaderboard/services/leaderboard_service.dart';

// ==================== BLoC ====================
class LeaderboardBloc extends Bloc<LeaderboardEvent, LeaderboardState> {
  LeaderboardBloc(this._service) : super(const LeaderboardInitial()) {
    on<LoadLeaderboard>(_onLoad);
    on<RefreshLeaderboard>(_onRefresh);
  }
  final LeaderboardService _service;

  Future<void> _onLoad(LoadLeaderboard event, Emitter<LeaderboardState> emit) async {
    emit(const LeaderboardLoading());
    try {
      final rank = await _service.getCurrentUserRank();
      await emit.forEach<List<LeaderboardEntry>>(
        _service.getTopPlayers(limit: event.limit),
        onData: (entries) => LeaderboardLoaded(entries, currentUserRank: rank),
        onError: (error, stackTrace) => LeaderboardError(error.toString()),
      );
    } on Exception catch (e) {
      emit(LeaderboardError(e.toString()));
    }
  }

  Future<void> _onRefresh(RefreshLeaderboard event, Emitter<LeaderboardState> emit) async {
    if (state is LeaderboardLoaded) {
      add(const LoadLeaderboard());
    }
  }
}

class LeaderboardError extends LeaderboardState {
  const LeaderboardError(this.message);
  final String message;

  @override
  List<Object?> get props => [message];
}

// ==================== EVENTS ====================
abstract class LeaderboardEvent extends Equatable {
  const LeaderboardEvent();
  @override
  List<Object?> get props => [];
}

class LeaderboardInitial extends LeaderboardState {
  const LeaderboardInitial();
}

class LeaderboardLoaded extends LeaderboardState {
  const LeaderboardLoaded(this.entries, {this.currentUserRank});
  final List<LeaderboardEntry> entries;
  final int? currentUserRank;

  @override
  List<Object?> get props => [entries, currentUserRank];
}

class LeaderboardLoading extends LeaderboardState {
  const LeaderboardLoading();
}

// ==================== STATES ====================
abstract class LeaderboardState extends Equatable {
  const LeaderboardState();
  @override
  List<Object?> get props => [];
}

class LoadLeaderboard extends LeaderboardEvent {
  const LoadLeaderboard({this.limit = 50});
  final int limit;
  @override
  List<Object?> get props => [limit];
}

class RefreshLeaderboard extends LeaderboardEvent {}
