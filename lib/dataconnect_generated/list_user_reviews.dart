part of 'generated.dart';

@immutable
class ListUserReviewsData {
  const ListUserReviewsData({this.user});
  ListUserReviewsData.fromJson(Map<String, dynamic> json)
    : user = json['user'] == null ? null : ListUserReviewsUser.fromJson(json['user'] as Map<String, dynamic>);
  final ListUserReviewsUser? user;
  @override
  int get hashCode => user.hashCode;

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) {
      return true;
    }
    if (other is! ListUserReviewsData) {
      return false;
    }

    final otherTyped = other;
    return user == otherTyped.user;
  }

  Map<String, dynamic> toJson() {
    final json = <String, dynamic>{};
    if (user != null) {
      json['user'] = user!.toJson();
    }
    return json;
  }
}

@immutable
class ListUserReviewsUser {
  const ListUserReviewsUser({required this.id, required this.username, required this.reviews});
  ListUserReviewsUser.fromJson(Map<String, dynamic> json)
    : id = nativeFromJson<String>(json['id']),
      username = nativeFromJson<String>(json['username']),
      reviews = (json['reviews'] as List<dynamic>)
          .map((e) => ListUserReviewsUserReviews.fromJson(e as Map<String, dynamic>))
          .toList();
  final String id;
  final String username;
  final List<ListUserReviewsUserReviews> reviews;
  @override
  int get hashCode => Object.hashAll([id.hashCode, username.hashCode, reviews.hashCode]);

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) {
      return true;
    }
    if (other is! ListUserReviewsUser) {
      return false;
    }

    final otherTyped = other;
    return id == otherTyped.id && username == otherTyped.username && reviews == otherTyped.reviews;
  }

  Map<String, dynamic> toJson() {
    final json = <String, dynamic>{};
    json['id'] = nativeToJson<String>(id);
    json['username'] = nativeToJson<String>(username);
    json['reviews'] = reviews.map((e) => e.toJson()).toList();
    return json;
  }
}

@immutable
class ListUserReviewsUserReviews {
  const ListUserReviewsUserReviews({required this.reviewDate, required this.movie, this.rating, this.reviewText});
  ListUserReviewsUserReviews.fromJson(Map<String, dynamic> json)
    : rating = json['rating'] == null ? null : nativeFromJson<int>(json['rating']),
      reviewDate = nativeFromJson<DateTime>(json['reviewDate']),
      reviewText = json['reviewText'] == null ? null : nativeFromJson<String>(json['reviewText']),
      movie = ListUserReviewsUserReviewsMovie.fromJson(json['movie'] as Map<String, dynamic>);
  final int? rating;
  final DateTime reviewDate;
  final String? reviewText;
  final ListUserReviewsUserReviewsMovie movie;
  @override
  int get hashCode => Object.hashAll([rating.hashCode, reviewDate.hashCode, reviewText.hashCode, movie.hashCode]);

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) {
      return true;
    }
    if (other is! ListUserReviewsUserReviews) {
      return false;
    }

    final otherTyped = other;
    return rating == otherTyped.rating &&
        reviewDate == otherTyped.reviewDate &&
        reviewText == otherTyped.reviewText &&
        movie == otherTyped.movie;
  }

  Map<String, dynamic> toJson() {
    final json = <String, dynamic>{};
    if (rating != null) {
      json['rating'] = nativeToJson<int?>(rating);
    }
    json['reviewDate'] = nativeToJson<DateTime>(reviewDate);
    if (reviewText != null) {
      json['reviewText'] = nativeToJson<String?>(reviewText);
    }
    json['movie'] = movie.toJson();
    return json;
  }
}

@immutable
class ListUserReviewsUserReviewsMovie {
  const ListUserReviewsUserReviewsMovie({required this.id, required this.title});
  ListUserReviewsUserReviewsMovie.fromJson(Map<String, dynamic> json)
    : id = nativeFromJson<String>(json['id']),
      title = nativeFromJson<String>(json['title']);
  final String id;
  final String title;
  @override
  int get hashCode => Object.hashAll([id.hashCode, title.hashCode]);

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) {
      return true;
    }
    if (other is! ListUserReviewsUserReviewsMovie) {
      return false;
    }

    final otherTyped = other;
    return id == otherTyped.id && title == otherTyped.title;
  }

  Map<String, dynamic> toJson() {
    final json = <String, dynamic>{};
    json['id'] = nativeToJson<String>(id);
    json['title'] = nativeToJson<String>(title);
    return json;
  }
}

class ListUserReviewsVariablesBuilder {
  ListUserReviewsVariablesBuilder(this._dataConnect);
  final FirebaseDataConnect _dataConnect;
  Deserializer<ListUserReviewsData> dataDeserializer = (json) =>
      ListUserReviewsData.fromJson(jsonDecode(json) as Map<String, dynamic>);

  Future<QueryResult<ListUserReviewsData, void>> execute({
    QueryFetchPolicy fetchPolicy = QueryFetchPolicy.preferCache,
  }) => ref().execute(fetchPolicy: fetchPolicy);

  QueryRef<ListUserReviewsData, void> ref() =>
      _dataConnect.query('ListUserReviews', dataDeserializer, emptySerializer, null);
}
