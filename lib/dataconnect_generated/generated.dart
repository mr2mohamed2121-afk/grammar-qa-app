library;

import 'dart:convert';

import 'package:firebase_data_connect/firebase_data_connect.dart';
import 'package:flutter/foundation.dart';

part 'add_review.dart';
part 'create_movie.dart';
part 'delete_review.dart';
part 'get_movie_by_id.dart';
part 'list_movies.dart';
part 'list_user_reviews.dart';
part 'list_users.dart';
part 'search_movie.dart';
part 'upsert_user.dart';

class ExampleConnector {
  ExampleConnector({required this.dataConnect});
  static ConnectorConfig connectorConfig = ConnectorConfig('us-east4', 'example', 'downloads');

  static ExampleConnector get instance {
    final cacheSettings = CacheSettings(storage: CacheStorage.persistent);

    return ExampleConnector(
      dataConnect: FirebaseDataConnect.instanceFor(
        connectorConfig: connectorConfig,
        cacheSettings: cacheSettings,
        sdkType: CallerSDKType.generated,
      ),
    );
  }

  final FirebaseDataConnect dataConnect;

  AddReviewVariablesBuilder addReview({required String movieId, required int rating, required String reviewText}) =>
      AddReviewVariablesBuilder(dataConnect, movieId: movieId, rating: rating, reviewText: reviewText);

  CreateMovieVariablesBuilder createMovie({required String title, required String genre, required String imageUrl}) =>
      CreateMovieVariablesBuilder(dataConnect, title: title, genre: genre, imageUrl: imageUrl);

  DeleteReviewVariablesBuilder deleteReview({required String movieId}) =>
      DeleteReviewVariablesBuilder(dataConnect, movieId: movieId);

  GetMovieByIdVariablesBuilder getMovieById({required String id}) => GetMovieByIdVariablesBuilder(dataConnect, id: id);

  ListMoviesVariablesBuilder listMovies() => ListMoviesVariablesBuilder(dataConnect);

  ListUserReviewsVariablesBuilder listUserReviews() => ListUserReviewsVariablesBuilder(dataConnect);

  ListUsersVariablesBuilder listUsers() => ListUsersVariablesBuilder(dataConnect);
  SearchMovieVariablesBuilder searchMovie() => SearchMovieVariablesBuilder(dataConnect);

  UpsertUserVariablesBuilder upsertUser({required String username}) =>
      UpsertUserVariablesBuilder(dataConnect, username: username);
}
