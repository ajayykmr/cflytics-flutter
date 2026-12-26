import 'dart:convert';
import 'dart:io';

import 'package:cflytics/providers/api_provider.dart';
import 'package:crypto/crypto.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

// The last test calls Codeforces with a real key. It runs only when CF_HANDLE,
// CF_API_KEY and CF_API_SECRET are set in the environment.
void main() {
  Future<List<String?>> load(MockClient client) => http.runWithClient(() async {
        final container = ProviderContainer();
        addTearDown(container.dispose);
        final provider = getFriendsListProvider("me", "test-key", "test-secret");
        container.listen(provider, (_, __) {});
        final users = await container.read(provider.future);
        return [for (final u in users!) u.handle];
      }, () => client);

  test('signs the request and loads the user and their friends', () async {
    final handles = await load(MockClient((request) async {
      final query = request.url.queryParameters;
      if (request.url.path.endsWith("user.friends")) {
        final random = query["apiSig"]!.substring(0, 6);
        final expected = sha512.convert(utf8.encode(
            "$random/user.friends?apiKey=test-key&time=${query["time"]}#test-secret"));
        expect(query["apiSig"], "$random$expected");
        return http.Response('{"status":"OK","result":["rated","unrated"]}', 200);
      }
      expect(query["handles"], "me;rated;unrated;");
      return http.Response(
          '{"status":"OK","result":[{"handle":"me","rating":1500},'
          '{"handle":"rated","rating":1600},{"handle":"unrated"}]}',
          200);
    }));
    expect(handles, ["me", "rated", "unrated"]);
  });

  test('fails when Codeforces rejects the key', () {
    expect(
        load(MockClient((_) async => http.Response('{"status":"FAILED"}', 400))),
        throwsException);
  });

  final env = Platform.environment;
  final hasKey = ["CF_HANDLE", "CF_API_KEY", "CF_API_SECRET"]
      .every((k) => env[k]?.isNotEmpty ?? false);

  test('friends list loads from Codeforces', () async {
    final container = ProviderContainer();
    addTearDown(container.dispose);
    final provider = getFriendsListProvider(
        env["CF_HANDLE"]!, env["CF_API_KEY"]!, env["CF_API_SECRET"]!);
    container.listen(provider, (_, __) {});
    final users = await container.read(provider.future);
    expect(users!.length, greaterThan(1));
  }, skip: hasKey ? false : "CF_HANDLE, CF_API_KEY and CF_API_SECRET not set");
}
