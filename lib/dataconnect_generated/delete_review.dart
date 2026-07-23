part of 'generated.dart';

@immutable
class DeleteReviewData {
  const DeleteReviewData({this.review_delete});
  DeleteReviewData.fromJson(Map<String, dynamic> json)
    : review_delete = json['review_delete'] == null
          ? null
          : DeleteReviewReviewDelete.fromJson(json['review_delete'] as Map<String, dynamic>);
  final DeleteReviewReviewDelete? review_delete;
  @override
  int get hashCode => review_delete.hashCode;

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) {
      return true;
    }
    if (other is! DeleteReviewData) {
      return false;
    }

    final otherTyped = other;
    return review_delete == otherTyped.review_delete;
  }

  Map<String, dynamic> toJson() {
    final json = <String, dynamic>{};
    if (review_delete != null) {
      json['review_delete'] = review_delete!.toJson();
    }
    return json;
  }
}

@immutable
class DeleteReviewReviewDelete {
  const DeleteReviewReviewDelete({required this.userId, required this.movieId});
  DeleteReviewReviewDelete.fromJson(Map<String, dynamic> json)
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
    if (other is! DeleteReviewReviewDelete) {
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
class DeleteReviewVariables {
  const DeleteReviewVariables({required this.movieId});
  @Deprecated('fromJson is deprecated for Variable classes as they are no longer required for deserialization.')
  DeleteReviewVariables.fromJson(Map<String, dynamic> json) : movieId = nativeFromJson<String>(json['movieId']);
  final String movieId;
  @override
  int get hashCode => movieId.hashCode;

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) {
      return true;
    }
    if (other is! DeleteReviewVariables) {
      return false;
    }

    final otherTyped = other;
    return movieId == otherTyped.movieId;
  }

  Map<String, dynamic> toJson() {
    final json = <String, dynamic>{};
    json['movieId'] = nativeToJson<String>(movieId);
    return json;
  }
}

class DeleteReviewVariablesBuilder {
  DeleteReviewVariablesBuilder(this._dataConnect, {required this.movieId});
  String movieId;

  final FirebaseDataConnect _dataConnect;
  Deserializer<DeleteReviewData> dataDeserializer = (String json) =>
      DeleteReviewData.fromJson(jsonDecode(json) as Map<String, dynamic>);
  Serializer<DeleteReviewVariables> varsSerializer = (dynamic vars) => jsonEncode((vars).toJson());
  Future<OperationResult<DeleteReviewData, DeleteReviewVariables>> execute() => ref().execute();

  MutationRef<DeleteReviewData, DeleteReviewVariables> ref() {
    final vars = DeleteReviewVariables(movieId: movieId);
    return _dataConnect.mutation('DeleteReview', dataDeserializer, varsSerializer, vars);
  }
}
