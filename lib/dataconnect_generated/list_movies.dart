part of 'generated.dart';

@immutable
class ListMoviesData {
  const ListMoviesData({required this.movies});
  ListMoviesData.fromJson(Map<String, dynamic> json)
    : movies = (json['movies'] as List<dynamic>)
          .map((e) => ListMoviesMovies.fromJson(e as Map<String, dynamic>))
          .toList();
  final List<ListMoviesMovies> movies;
  @override
  int get hashCode => movies.hashCode;

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) {
      return true;
    }
    if (other is! ListMoviesData) {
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
class ListMoviesMovies {
  const ListMoviesMovies({required this.id, required this.title, required this.imageUrl, this.genre});
  ListMoviesMovies.fromJson(Map<String, dynamic> json)
    : id = nativeFromJson<String>(json['id']),
      title = nativeFromJson<String>(json['title']),
      imageUrl = nativeFromJson<String>(json['imageUrl']),
      genre = json['genre'] == null ? null : nativeFromJson<String>(json['genre']);
  final String id;
  final String title;
  final String imageUrl;
  final String? genre;
  @override
  int get hashCode => Object.hashAll([id.hashCode, title.hashCode, imageUrl.hashCode, genre.hashCode]);

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) {
      return true;
    }
    if (other is! ListMoviesMovies) {
      return false;
    }

    final otherTyped = other;
    return id == otherTyped.id &&
        title == otherTyped.title &&
        imageUrl == otherTyped.imageUrl &&
        genre == otherTyped.genre;
  }

  Map<String, dynamic> toJson() {
    final json = <String, dynamic>{};
    json['id'] = nativeToJson<String>(id);
    json['title'] = nativeToJson<String>(title);
    json['imageUrl'] = nativeToJson<String>(imageUrl);
    if (genre != null) {
      json['genre'] = nativeToJson<String?>(genre);
    }
    return json;
  }
}

class ListMoviesVariablesBuilder {
  ListMoviesVariablesBuilder(this._dataConnect);
  final FirebaseDataConnect _dataConnect;
  Deserializer<ListMoviesData> dataDeserializer = (json) =>
      ListMoviesData.fromJson(jsonDecode(json) as Map<String, dynamic>);

  Future<QueryResult<ListMoviesData, void>> execute({QueryFetchPolicy fetchPolicy = QueryFetchPolicy.preferCache}) =>
      ref().execute(fetchPolicy: fetchPolicy);

  QueryRef<ListMoviesData, void> ref() => _dataConnect.query('ListMovies', dataDeserializer, emptySerializer, null);
}
