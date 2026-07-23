part of 'generated.dart';

@immutable
class GetMovieByIdData {

  const GetMovieByIdData({
    this.movie,
  });
  GetMovieByIdData.fromJson(Map<String, dynamic> json)
      : movie = json['movie'] == null
            ? null
            : GetMovieByIdMovie.fromJson(json['movie'] as Map<String, dynamic>);
  final GetMovieByIdMovie? movie;
  @override
  int get hashCode => movie.hashCode;

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) {
      return true;
    }
    if (other is! GetMovieByIdData) {
      return false;
    }

    final otherTyped = other;
    return movie == otherTyped.movie;
  }

  Map<String, dynamic> toJson() {
    final json = <String, dynamic>{};
    if (movie != null) {
      json['movie'] = movie!.toJson();
    }
    return json;
  }
}

@immutable
class GetMovieByIdMovie {

  const GetMovieByIdMovie({
    required this.id,
    required this.title,
    required this.imageUrl,
    required this.reviews, this.genre,
    this.metadata,
  });
  GetMovieByIdMovie.fromJson(Map<String, dynamic> json)
      : id = nativeFromJson<String>(json['id']),
        title = nativeFromJson<String>(json['title']),
        imageUrl = nativeFromJson<String>(json['imageUrl']),
        genre = json['genre'] == null
            ? null
            : nativeFromJson<String>(json['genre']),
        metadata = json['metadata'] == null
            ? null
            : GetMovieByIdMovieMetadata.fromJson(json['metadata'] as Map<String, dynamic>),
        reviews = (json['reviews'] as List<dynamic>)
            .map((e) => GetMovieByIdMovieReviews.fromJson(e as Map<String, dynamic>))
            .toList();
  final String id;
  final String title;
  final String imageUrl;
  final String? genre;
  final GetMovieByIdMovieMetadata? metadata;
  final List<GetMovieByIdMovieReviews> reviews;
  @override
  int get hashCode => Object.hashAll([
        id.hashCode,
        title.hashCode,
        imageUrl.hashCode,
        genre.hashCode,
        metadata.hashCode,
        reviews.hashCode,
      ]);

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) {
      return true;
    }
    if (other is! GetMovieByIdMovie) {
      return false;
    }

    final otherTyped = other;
    return id == otherTyped.id &&
        title == otherTyped.title &&
        imageUrl == otherTyped.imageUrl &&
        genre == otherTyped.genre &&
        metadata == otherTyped.metadata &&
        reviews == otherTyped.reviews;
  }

  Map<String, dynamic> toJson() {
    final json = <String, dynamic>{};
    json['id'] = nativeToJson<String>(id);
    json['title'] = nativeToJson<String>(title);
    json['imageUrl'] = nativeToJson<String>(imageUrl);
    if (genre != null) {
      json['genre'] = nativeToJson<String?>(genre);
    }
    if (metadata != null) {
      json['metadata'] = metadata!.toJson();
    }
    json['reviews'] = reviews.map((e) => e.toJson()).toList();
    return json;
  }
}

@immutable
class GetMovieByIdMovieMetadata {

  const GetMovieByIdMovieMetadata({
    this.rating,
    this.releaseYear,
    this.description,
  });
  GetMovieByIdMovieMetadata.fromJson(Map<String, dynamic> json)
      : rating = json['rating'] == null
            ? null
            : nativeFromJson<double>(json['rating']),
        releaseYear = json['releaseYear'] == null
            ? null
            : nativeFromJson<int>(json['releaseYear']),
        description = json['description'] == null
            ? null
            : nativeFromJson<String>(json['description']);
  final double? rating;
  final int? releaseYear;
  final String? description;
  @override
  int get hashCode => Object.hashAll(
      [rating.hashCode, releaseYear.hashCode, description.hashCode],);

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) {
      return true;
    }
    if (other is! GetMovieByIdMovieMetadata) {
      return false;
    }

    final otherTyped = other;
    return rating == otherTyped.rating &&
        releaseYear == otherTyped.releaseYear &&
        description == otherTyped.description;
  }

  Map<String, dynamic> toJson() {
    final json = <String, dynamic>{};
    if (rating != null) {
      json['rating'] = nativeToJson<double?>(rating);
    }
    if (releaseYear != null) {
      json['releaseYear'] = nativeToJson<int?>(releaseYear);
    }
    if (description != null) {
      json['description'] = nativeToJson<String?>(description);
    }
    return json;
  }
}

@immutable
class GetMovieByIdMovieReviews {

  const GetMovieByIdMovieReviews({
    required this.reviewDate, required this.user, this.reviewText,
    this.rating,
  });
  GetMovieByIdMovieReviews.fromJson(Map<String, dynamic> json)
      : reviewText = json['reviewText'] == null
            ? null
            : nativeFromJson<String>(json['reviewText']),
        reviewDate = nativeFromJson<DateTime>(json['reviewDate']),
        rating =
            json['rating'] == null ? null : nativeFromJson<int>(json['rating']),
        user = GetMovieByIdMovieReviewsUser.fromJson(json['user'] as Map<String, dynamic>);
  final String? reviewText;
  final DateTime reviewDate;
  final int? rating;
  final GetMovieByIdMovieReviewsUser user;
  @override
  int get hashCode => Object.hashAll([
        reviewText.hashCode,
        reviewDate.hashCode,
        rating.hashCode,
        user.hashCode,
      ]);

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) {
      return true;
    }
    if (other is! GetMovieByIdMovieReviews) {
      return false;
    }

    final otherTyped = other;
    return reviewText == otherTyped.reviewText &&
        reviewDate == otherTyped.reviewDate &&
        rating == otherTyped.rating &&
        user == otherTyped.user;
  }

  Map<String, dynamic> toJson() {
    final json = <String, dynamic>{};
    if (reviewText != null) {
      json['reviewText'] = nativeToJson<String?>(reviewText);
    }
    json['reviewDate'] = nativeToJson<DateTime>(reviewDate);
    if (rating != null) {
      json['rating'] = nativeToJson<int?>(rating);
    }
    json['user'] = user.toJson();
    return json;
  }
}

@immutable
class GetMovieByIdMovieReviewsUser {

  const GetMovieByIdMovieReviewsUser({
    required this.id,
    required this.username,
  });
  GetMovieByIdMovieReviewsUser.fromJson(Map<String, dynamic> json)
      : id = nativeFromJson<String>(json['id']),
        username = nativeFromJson<String>(json['username']);
  final String id;
  final String username;
  @override
  int get hashCode => Object.hashAll([id.hashCode, username.hashCode]);

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) {
      return true;
    }
    if (other is! GetMovieByIdMovieReviewsUser) {
      return false;
    }

    final otherTyped = other;
    return id == otherTyped.id && username == otherTyped.username;
  }

  Map<String, dynamic> toJson() {
    final json = <String, dynamic>{};
    json['id'] = nativeToJson<String>(id);
    json['username'] = nativeToJson<String>(username);
    return json;
  }
}

@immutable
class GetMovieByIdVariables {

  const GetMovieByIdVariables({
    required this.id,
  });
  @Deprecated(
      'fromJson is deprecated for Variable classes as they are no longer required for deserialization.',)
  GetMovieByIdVariables.fromJson(Map<String, dynamic> json)
      : id = nativeFromJson<String>(json['id']);
  final String id;
  @override
  int get hashCode => id.hashCode;

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) {
      return true;
    }
    if (other is! GetMovieByIdVariables) {
      return false;
    }

    final otherTyped = other;
    return id == otherTyped.id;
  }

  Map<String, dynamic> toJson() {
    final json = <String, dynamic>{};
    json['id'] = nativeToJson<String>(id);
    return json;
  }
}

class GetMovieByIdVariablesBuilder {
  GetMovieByIdVariablesBuilder(
    this._dataConnect, {
    required this.id,
  });
  String id;

  final FirebaseDataConnect _dataConnect;
  Deserializer<GetMovieByIdData> dataDeserializer =
      (json) => GetMovieByIdData.fromJson(jsonDecode(json) as Map<String, dynamic>);
  Serializer<GetMovieByIdVariables> varsSerializer =
      (vars) => jsonEncode(vars.toJson());
  Future<QueryResult<GetMovieByIdData, GetMovieByIdVariables>> execute(
      {QueryFetchPolicy fetchPolicy = QueryFetchPolicy.preferCache,}) => ref().execute(fetchPolicy: fetchPolicy);

  QueryRef<GetMovieByIdData, GetMovieByIdVariables> ref() {
    final vars = GetMovieByIdVariables(
      id: id,
    );
    return _dataConnect.query(
        'GetMovieById', dataDeserializer, varsSerializer, vars,);
  }
}
