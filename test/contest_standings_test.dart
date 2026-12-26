import 'dart:io';

import 'package:cflytics/models/contest_standings.dart';
import 'package:cflytics/providers/api_provider.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

// The last test calls Codeforces with a real key. It runs only when CF_HANDLE,
// CF_API_KEY and CF_API_SECRET are set in the environment.
void main() {
  ContestStandings sample() => ContestStandings.fromJson({
        "status": "OK",
        "result": {
          "contest": {"id": 1, "name": "Sample"},
          "problems": [],
          "rows": [
            for (final members in [
              ["alice"],
              ["Bob"],
              ["carol", "dave"],
              ["erin"],
            ])
              {
                "party": {
                  "members": [
                    for (final h in members) {"handle": h}
                  ]
                },
                "problemResults": [],
              }
          ],
        },
      });

  List<String?> firstHandles(ContestStandings s) =>
      [for (final r in s.result!.rows!) r.party!.members!.first.handle];

  test('top keeps the first rows and the contest', () {
    final s = sample().top(2);
    expect(firstHandles(s), ["alice", "Bob"]);
    expect(s.result!.contest!.name, "Sample");
  });

  test('onlyHandles ignores case and matches any team member', () {
    expect(firstHandles(sample().onlyHandles(["bob", "dave", "nobody"])),
        ["Bob", "carol"]);
  });

  final env = Platform.environment;
  final hasKey = ["CF_HANDLE", "CF_API_KEY", "CF_API_SECRET"]
      .every((k) => env[k]?.isNotEmpty ?? false);

  test('friends standings load from Codeforces', () async {
    final container = ProviderContainer();
    addTearDown(container.dispose);
    final provider = getContestStandingsFriendsProvider(
        env["CF_HANDLE"]!, env["CF_API_KEY"]!, env["CF_API_SECRET"]!, 1900);
    container.listen(provider, (_, __) {});
    final standings = await container.read(provider.future);
    expect(standings, isNotNull,
        reason: "Codeforces rejected the key, or the account has no friends");
    expect(standings!.result!.problems, isNotEmpty);
  }, skip: hasKey ? false : "CF_HANDLE, CF_API_KEY and CF_API_SECRET not set");
}
