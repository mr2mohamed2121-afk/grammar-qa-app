part of 'generated.dart';

@immutable
class AddReviewData {
  const AddReviewData({required this.review_upsert});
  AddReviewData.fromJson(Map<String, dynamic> json)
    : review_upsert = AddReviewReviewUpsert.fromJson(json['review_upsert'] as Map<String, dynamic>);
  final AddReviewReviewUpsert review_upsert;
  @override
  int get hashCode => review_upsert.hashCode;

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) {
      return true;
    }
    if (other is! AddReviewData) {
      return false;
    }

    final otherTyped = other;
    return review_upsert == otherTyped.review_upsert;
  }

  Map<String, dynamic> toJson() {
    final json = <String, dynamic>{};
    json['review_upsert'] = review_upsert.toJson();
    return json;
  }
}

@immutable
class AddReviewReviewUpsert {
  const AddReviewReviewUpsert({required this.userId, required this.movieId});
  AddReviewReviewUpsert.fromJson(Map<String, dynamic> json)
    : userId = nativeFromJson<String>(json['userId']),
      movieId = nativeFromJson<String>(json['movieId']);
  final String userId;
  final String movieId;
  @override
  int get hashCode => Object.hashAll([userId.hashCode, movieId.hashCode]);

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) {
      return true;
    }
    if (other is! AddReviewReviewUpsert) {
      return false;
    }

    final otherTyped = other;
    return userId == otherTyped.userId && movieId == otherTyped.movieId;
  }

  Map<String, dynamic> toJson() {
    final json = <String, dynamic>{};
    json['userId'] = nativeToJson<String>(userId);
    json['movieId'] = nativeToJson<String>(movieId);
    return json;
  }
}

@immutable
class AddReviewVariables {
  const AddReviewVariables({required this.movieId, required this.rating, required this.reviewText});
  @Deprecated('fromJson is deprecated for Variable classes as they are no longer required for deserialization.')
  AddReviewVariables.fromJson(Map<String, dynamic> json)
    : movieId = nativeFromJson<String>(json['movieId']),
      rating = nativeFromJson<int>(json['rating']),
      reviewText = nativeFromJson<String>(json['reviewText']);
  final String movieId;
  final int rating;
  final String reviewText;
  @override
  int get hashCode => Object.hashAll([movieId.hashCode, rating.hashCode, reviewText.hashCode]);

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) {
      return true;
    }
    if (other is! AddReviewVariables) {
      return false;
    }

    final otherTyped = other;
    return movieId == otherTyped.movieId && rating == otherTyped.rating && reviewText == otherTyped.reviewText;
  }

  Map<String, dynamic> toJson() {
    final json = <String, dynamic>{};
    json['movieId'] = nativeToJson<String>(movieId);
    json['rating'] = nativeToJson<int>(rating);
    json['reviewText'] = nativeToJson<String>(reviewText);
    return json;
  }
}

class AddReviewVariablesBuilder {
  AddReviewVariablesBuilder(this._dataConnect, {required this.movieId, required this.rating, required this.reviewText});
  String movieId;
  int rating;
  String reviewText;

  final FirebaseDataConnect _dataConnect;
  Deserializer<AddReviewData> dataDeserializer = (json) =>
      AddReviewData.fromJson(jsonDecode(json) as Map<String, dynamic>);
  Serializer<AddReviewVariables> varsSerializer = (vars) => jsonEncode(vars.toJson());
  Future<OperationResult<AddReviewData, AddReviewVariables>> execute() => ref().execute();

  MutationRef<AddReviewData, AddReviewVariables> ref() {
    final vars = AddReviewVariables(movieId: movieId, rating: rating, reviewText: reviewText);
    return _dataConnect.mutation('AddReview', dataDeserializer, varsSerializer, vars);
  }
}
