part of 'generated.dart';

@immutable
class CreateMovieData {
  const CreateMovieData({required this.movie_insert});
  CreateMovieData.fromJson(Map<String, dynamic> json)
    : movie_insert = CreateMovieMovieInsert.fromJson(json['movie_insert'] as Map<String, dynamic>);
  final CreateMovieMovieInsert movie_insert;
  @override
  int get hashCode => movie_insert.hashCode;

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) {
      return true;
    }
    if (other is! CreateMovieData) {
      return false;
    }

    final otherTyped = other;
    return movie_insert == otherTyped.movie_insert;
  }

  Map<String, dynamic> toJson() {
    final json = <String, dynamic>{};
    json['movie_insert'] = movie_insert.toJson();
    return json;
  }
}

@immutable
class CreateMovieMovieInsert {
  const CreateMovieMovieInsert({required this.id});
  CreateMovieMovieInsert.fromJson(Map<String, dynamic> json) : id = nativeFromJson<String>(json['id']);
  final String id;
  @override
  int get hashCode => id.hashCode;

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) {
      return true;
    }
    if (other is! CreateMovieMovieInsert) {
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

@immutable
class CreateMovieVariables {
  const CreateMovieVariables({required this.title, required this.genre, required this.imageUrl});
  @Deprecated('fromJson is deprecated for Variable classes as they are no longer required for deserialization.')
  CreateMovieVariables.fromJson(Map<String, dynamic> json)
    : title = nativeFromJson<String>(json['title']),
      genre = nativeFromJson<String>(json['genre']),
      imageUrl = nativeFromJson<String>(json['imageUrl']);
  final String title;
  final String genre;
  final String imageUrl;
  @override
  int get hashCode => Object.hashAll([title.hashCode, genre.hashCode, imageUrl.hashCode]);

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) {
      return true;
    }
    if (other is! CreateMovieVariables) {
      return false;
    }

    final otherTyped = other;
    return title == otherTyped.title && genre == otherTyped.genre && imageUrl == otherTyped.imageUrl;
  }

  Map<String, dynamic> toJson() {
    final json = <String, dynamic>{};
    json['title'] = nativeToJson<String>(title);
    json['genre'] = nativeToJson<String>(genre);
    json['imageUrl'] = nativeToJson<String>(imageUrl);
    return json;
  }
}

class CreateMovieVariablesBuilder {
  CreateMovieVariablesBuilder(this._dataConnect, {required this.title, required this.genre, required this.imageUrl});
  String title;
  String genre;
  String imageUrl;

  final FirebaseDataConnect _dataConnect;
  Deserializer<CreateMovieData> dataDeserializer = (json) =>
      CreateMovieData.fromJson(jsonDecode(json) as Map<String, dynamic>);
  Serializer<CreateMovieVariables> varsSerializer = (vars) => jsonEncode(vars.toJson());
  Future<OperationResult<CreateMovieData, CreateMovieVariables>> execute() => ref().execute();

  MutationRef<CreateMovieData, CreateMovieVariables> ref() {
    final vars = CreateMovieVariables(title: title, genre: genre, imageUrl: imageUrl);
    return _dataConnect.mutation('CreateMovie', dataDeserializer, varsSerializer, vars);
  }
}
