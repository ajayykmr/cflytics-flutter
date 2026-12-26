# CFlytics

An Android and web app for following competitive programming on [Codeforces](https://codeforces.com), built with Flutter. Enter a handle to see its profile, rating history and submissions, and browse contests and the leaderboard.

I built it in college, when I was into competitive programming and couldn't find an app that did this. I shared it with friends as an APK and published it on the Play Store, where it's no longer listed because my developer account was closed for inactivity. I also set up automatic builds with Codemagic, which are no longer active.

<p>
  <img src="screenshots/profile.png" width="32%" alt="Profile with rating graph">
  <img src="screenshots/rating-changes.png" width="32%" alt="Rating change after each contest">
  <img src="screenshots/submissions.png" width="32%" alt="Recent submissions with verdicts">
</p>
<p>
  <img src="screenshots/contest-problems.png" width="32%" alt="Problems in a contest">
  <img src="screenshots/contest-standings.png" width="32%" alt="Contest standings">
  <img src="screenshots/participant-submissions.png" width="32%" alt="A participant's submissions in a contest">
</p>

## What you can check

| Screen | What it shows |
|---|---|
| Profile | Name, photo, institution, location, current and highest rating, and a graph of the rating over time |
| Friends | Your Codeforces friends, highest rating first. Needs your API key. Tapping one opens their profile |
| Rating changes | Every rated contest, with rank, date, new rating and points gained or lost |
| Submissions | The last 50 submissions, with verdict, time and memory. Tapping one opens it on Codeforces |
| Contests | Upcoming and past contests, with start times in your time zone |
| Contest page | Problems, the top 50 standings, standings among your friends, and your own submissions. Tapping a participant shows their submissions |
| Leaderboard | Active rated users, highest rating first. Tapping one opens their profile |

Ratings use the same colours as Codeforces ranks.

## How it works

- **No backend.** The app calls the [Codeforces API](https://codeforces.com/apiHelp) directly from the phone or browser.
- **State.** Riverpod providers fetch the data and give each screen its loading, error and loaded states. The profile, rating history, contest list and leaderboard stay in memory, so moving between screens doesn't fetch them again.
- **Standings.** The app downloads a contest's full standings once, then picks out the top 50 and your friends.
- **Friends.** Codeforces shares a user's friends only through signed requests. The app signs them with SHA-512, using an API key and secret the user creates on Codeforces.
- **Credentials.** The handle, API key and secret are stored on the device with `flutter_secure_storage`. The secret is only used to sign requests and is never sent anywhere.
- **Tables and charts.** The standings table keeps the handle column in place while the problems scroll sideways. The rating graph uses `fl_chart`.

The first version was a [native Android app in Kotlin](https://github.com/ajayykmr/cflytics-kotlin). I rebuilt it in Flutter and added the contest pages and the rating graph.

## Run it

```bash
flutter pub get
dart run build_runner build
flutter run
```

For the web version, use `flutter run -d chrome`.

Needs Flutter 3.27 or newer.
