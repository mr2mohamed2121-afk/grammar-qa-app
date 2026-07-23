part of 'generated.dart';

@immutable
class ListUsersData {
  const ListUsersData({required this.users});
  ListUsersData.fromJson(Map<String, dynamic> json)
    : users = (json['users'] as List<dynamic>).map((e) => ListUsersUsers.fromJson(e as Map<String, dynamic>)).toList();
  final List<ListUsersUsers> users;
  @override
  int get hashCode => users.hashCode;

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) {
      return true;
    }
    if (other is! ListUsersData) {
      return false;
    }

    final otherTyped = other;
    return users == otherTyped.users;
  }

  Map<String, dynamic> toJson() {
    final json = <String, dynamic>{};
    json['users'] = users.map((e) => e.toJson()).toList();
    return json;
  }
}

@immutable
class ListUsersUsers {
  const ListUsersUsers({required this.id, required this.username});
  ListUsersUsers.fromJson(Map<String, dynamic> json)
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
    if (other is! ListUsersUsers) {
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

class ListUsersVariablesBuilder {
  ListUsersVariablesBuilder(this._dataConnect);
  final FirebaseDataConnect _dataConnect;
  Deserializer<ListUsersData> dataDeserializer = (String json) =>
      ListUsersData.fromJson(jsonDecode(json) as Map<String, dynamic>);

  Future<QueryResult<ListUsersData, void>> execute({QueryFetchPolicy fetchPolicy = QueryFetchPolicy.preferCache}) =>
      ref().execute(fetchPolicy: fetchPolicy);

  QueryRef<ListUsersData, void> ref() => _dataConnect.query('ListUsers', dataDeserializer, emptySerializer, null);
}
