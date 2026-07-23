part of 'generated.dart';

@immutable
class SearchMovieData {
  const SearchMovieData({required this.movies});
  SearchMovieData.fromJson(Map<String, dynamic> json)
    : movies = (json['movies'] as List<dynamic>)
          .map((e) => SearchMovieMovies.fromJson(e as Map<String, dynamic>))
          .toList();
  final List<SearchMovieMovies> movies;
  @override
  int get hashCode => movies.hashCode;

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) {
      return true;
    }
    if (other is! SearchMovieData) {
      return false;
    }

    final otherTyped = other;
    return movies == otherTyped.movies;
  }

  Map<String, dynamic> toJson() {
    final json = <String, dynamic>{};
    json['movies'] = movies.map((e) => e.toJson()).toList();
    return json;
  }
}

@immutable
class SearchMovieMovies {
  const SearchMovieMovies({required this.id, required this.title, required this.imageUrl, this.genre});
  SearchMovieMovies.fromJson(Map<String, dynamic> json)
    : id = nativeFromJson<String>(json['id']),
      title = nativeFromJson<String>(json['title']),
      genre = json['genre'] == null ? null : nativeFromJson<String>(json['genre']),
      imageUrl = nativeFromJson<String>(json['imageUrl']);
  final String id;
  final String title;
  final String? genre;
  final String imageUrl;
  @override
  int get hashCode => Object.hashAll([id.hashCode, title.hashCode, genre.hashCode, imageUrl.hashCode]);

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) {
      return true;
    }
    if (other is! SearchMovieMovies) {
      return false;
    }

    final otherTyped = other;
    return id == otherTyped.id &&
        title == otherTyped.title &&
        genre == otherTyped.genre &&
        imageUrl == otherTyped.imageUrl;
  }

  Map<String, dynamic> toJson() {
    final json = <String, dynamic>{};
    json['id'] = nativeToJson<String>(id);
    json['title'] = nativeToJson<String>(title);
    if (genre != null) {
      json['genre'] = nativeToJson<String?>(genre);
    }
    json['imageUrl'] = nativeToJson<String>(imageUrl);
    return json;
  }
}

@immutable
class SearchMovieVariables {
  SearchMovieVariables({required this.titleInput, required this.genre});
  @Deprecated('fromJson is deprecated for Variable classes as they are no longer required for deserialization.')
  SearchMovieVariables.fromJson(Map<String, dynamic> json) {
    titleInput = Optional.optional(nativeFromJson, nativeToJson);
    titleInput.value = json['titleInput'] == null ? null : nativeFromJson<String>(json['titleInput']);

    genre = Optional.optional(nativeFromJson, nativeToJson);
    genre.value = json['genre'] == null ? null : nativeFromJson<String>(json['genre']);
  }
  late final Optional<String> titleInput;
  late final Optional<String> genre;
  @override
  int get hashCode => Object.hashAll([titleInput.hashCode, genre.hashCode]);

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) {
      return true;
    }
    if (other is! SearchMovieVariables) {
      return false;
    }

    final otherTyped = other;
    return titleInput == otherTyped.titleInput && genre == otherTyped.genre;
  }

  Map<String, dynamic> toJson() {
    final json = <String, dynamic>{};
    if (titleInput.state == OptionalState.set) {
      json['titleInput'] = titleInput.toJson();
    }
    if (genre.state == OptionalState.set) {
      json['genre'] = genre.toJson();
    }
    return json;
  }
}

class SearchMovieVariablesBuilder {
  SearchMovieVariablesBuilder(this._dataConnect);
  final Optional<String> _titleInput = Optional.optional(nativeFromJson, nativeToJson);
  final Optional<String> _genre = Optional.optional(nativeFromJson, nativeToJson);

  final FirebaseDataConnect _dataConnect;
  Deserializer<SearchMovieData> dataDeserializer = (String json) =>
      SearchMovieData.fromJson(jsonDecode(json) as Map<String, dynamic>);

  Serializer<SearchMovieVariables> varsSerializer = (dynamic vars) => jsonEncode((vars).toJson());
  Future<QueryResult<SearchMovieData, SearchMovieVariables>> execute({
    QueryFetchPolicy fetchPolicy = QueryFetchPolicy.preferCache,
  }) => ref().execute(fetchPolicy: fetchPolicy);
  SearchMovieVariablesBuilder genre(String? t) {
    _genre.value = t;
    return this;
  }

  QueryRef<SearchMovieData, SearchMovieVariables> ref() {
    final vars = SearchMovieVariables(titleInput: _titleInput, genre: _genre);
    return _dataConnect.query('SearchMovie', dataDeserializer, varsSerializer, vars);
  }

  SearchMovieVariablesBuilder titleInput(String? t) {
    _titleInput.value = t;
    return this;
  }
}
