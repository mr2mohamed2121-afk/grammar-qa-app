part of 'generated.dart';

@immutable
class UpsertUserData {
  const UpsertUserData({required this.user_upsert});
  UpsertUserData.fromJson(Map<String, dynamic> json)
    : user_upsert = UpsertUserUserUpsert.fromJson(json['user_upsert'] as Map<String, dynamic>);
  final UpsertUserUserUpsert user_upsert;
  @override
  int get hashCode => user_upsert.hashCode;

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) {
      return true;
    }
    if (other is! UpsertUserData) {
      return false;
    }

    final otherTyped = other;
    return user_upsert == otherTyped.user_upsert;
  }

  Map<String, dynamic> toJson() {
    final json = <String, dynamic>{};
    json['user_upsert'] = user_upsert.toJson();
    return json;
  }
}

@immutable
class UpsertUserUserUpsert {
  const UpsertUserUserUpsert({required this.id});
  UpsertUserUserUpsert.fromJson(Map<String, dynamic> json) : id = nativeFromJson<String>(json['id']);
  final String id;
  @override
  int get hashCode => id.hashCode;

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) {
      return true;
    }
    if (other is! UpsertUserUserUpsert) {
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
class UpsertUserVariables {
  const UpsertUserVariables({required this.username});
  @Deprecated('fromJson is deprecated for Variable classes as they are no longer required for deserialization.')
  UpsertUserVariables.fromJson(Map<String, dynamic> json) : username = nativeFromJson<String>(json['username']);
  final String username;
  @override
  int get hashCode => username.hashCode;

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) {
      return true;
    }
    if (other is! UpsertUserVariables) {
      return false;
    }

    final otherTyped = other;
    return username == otherTyped.username;
  }

  Map<String, dynamic> toJson() {
    final json = <String, dynamic>{};
    json['username'] = nativeToJson<String>(username);
    return json;
  }
}

class UpsertUserVariablesBuilder {
  UpsertUserVariablesBuilder(this._dataConnect, {required this.username});
  String username;

  final FirebaseDataConnect _dataConnect;
  Deserializer<UpsertUserData> dataDeserializer = (json) =>
      UpsertUserData.fromJson(jsonDecode(json) as Map<String, dynamic>);
  Serializer<UpsertUserVariables> varsSerializer = (vars) => jsonEncode(vars.toJson());
  Future<OperationResult<UpsertUserData, UpsertUserVariables>> execute() => ref().execute();

  MutationRef<UpsertUserData, UpsertUserVariables> ref() {
    final vars = UpsertUserVariables(username: username);
    return _dataConnect.mutation('UpsertUser', dataDeserializer, varsSerializer, vars);
  }
}
