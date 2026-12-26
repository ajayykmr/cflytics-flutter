import 'dart:convert';

import 'package:cflytics/models/contest_list.dart';
import 'package:cflytics/models/contest_standings.dart';
import 'package:cflytics/models/return_objects/contest.dart';
import 'package:cflytics/models/return_objects/rating_changes.dart';
import 'package:cflytics/models/return_objects/submission.dart';
import 'package:cflytics/models/return_objects/user.dart';
import 'package:cflytics/models/user_all_submissions.dart';
import 'package:cflytics/models/user_contest_submissions.dart';
import 'package:cflytics/models/user_friends_list.dart';
import 'package:cflytics/models/user_rating_history.dart';
import 'package:cflytics/models/users_info.dart';
import 'package:crypto/crypto.dart';
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'api_provider.g.dart';

const _baseURL = "https://codeforces.com/api/";

@riverpod
// https://codeforces.com/api/user.info?handles=qubitt;princemishra01;
Future<List<User>?> getUsers(GetUsersRef ref, List<String> handles) async {

  final sb = StringBuffer();
  sb.writeAll(handles, ';');

  final url = "${_baseURL}user.info?handles=${sb.toString()};";

  final response = await http.get(Uri.parse(url));

  if (response.statusCode == 200) {
    final List<User> userList = usersInfoFromJson(response.body).result ?? [];
    return userList;
  } else {
    return null;
  }
}

@riverpod
Future<User?> getSingleUser(GetSingleUserRef ref, String handle) async {
  final url = "${_baseURL}user.info?handles=${handle};";
  final response = await http.get(Uri.parse(url));

  ref.keepAlive();
  if (response.statusCode == 200) {
    final List<User> userList = usersInfoFromJson(response.body).result ?? [];
    if (userList.isNotEmpty) {
      return userList[0];
    }
  } else {
    throw Exception();
  }

}


@riverpod
//https://codeforces.com/api/user.rating?handle=qubitt
Future<List<RatingChanges>?> getUserRatingHistory(
    GetUserRatingHistoryRef ref, String handle) async {
  final url = "${_baseURL}user.rating?handle=$handle";
  final response = await http.get(Uri.parse(url));

  ref.keepAlive();

  if (response.statusCode == 200) {
    final ratingChangesList = userRatingHistoryFromJson(response.body).result;
    return ratingChangesList;
  }
  return null;
}

@riverpod
//https://codeforces.com/api/user.status?handle=qubitt&from=1&count=10
Future<List<Submission>?> getUserAllSubmissions(
    GetUserAllSubmissionsRef ref, String handle) async {
  final url = "${_baseURL}user.status?handle=$handle&from=1&count=50";
  final response = await http.get(Uri.parse(url));


  if (response.statusCode == 200) {
    final List<Submission> submissionsList =
        userAllSubmissionsHistoryFromJson(response.body).result!;
    return submissionsList;
  }

  return null;
}

@riverpod
//https://codeforces.com/api/contest.status?contestId=1861&asManager=false&handle=qubitt
Future<List<Submission>?> getUserContestSubmissions(GetUserContestSubmissionsRef ref, int contestID, String handle) async {
  final url =
      "${_baseURL}contest.status?contestId=$contestID&asManager=false&handle=$handle";
  final response = await http.get(Uri.parse(url));

  if (response.statusCode == 200) {
    final List<Submission> submissionsList =
        userContestSubmissionsFromJson(response.body).result!;
    return submissionsList;
  }

  return null;
}

@riverpod
Future<List<User>?> getFriendsList( GetFriendsListRef ref,
    String handle, String apiKey, String apiSecret) async {


  return null;
  String unixTime = (DateTime.now().millisecondsSinceEpoch ~/ 1000).toString();
  int random = 123456;

  String convertToHex =
      "$random/user.friends?apiKey=$apiKey&time=$unixTime#$apiSecret";
  String convertedHex =
      sha512.convert(utf8.encode(convertToHex)).toString().toLowerCase();

  String apiSig = "$random$convertedHex";
  final url = "${_baseURL}user.friends"
      "?apiKey=$apiKey"
      "&time=$unixTime"
      "&apiSig=$apiSig";

  final response = await http.get(Uri.parse(url));

  ref.keepAlive();

  // if (response.statusCode == 200) {
  //   List<String> friendsListString =
  //       userFriendsListFromJson(response.body).result!;
  //   if (friendsListString.isNotEmpty) {
  //     final getUsers = ref.watch(getUsersProvider(friendsListString));
  //
  //     return getUsers.when(
  //       loading: () => null,
  //       error: (err, stack) => null,
  //       data: (data) {
  //         return data;
  //       },
  //     );
  //     // return getUsers(friendsListString);
  //   }
  // }
  return null;
}

@riverpod
//https://codeforces.com/api/contest.list?gym=true
Future<List<Contest>?> getContestsList(GetContestsListRef ref) async {
  const url = "${_baseURL}contest.list?gym=false";
  final response = await http.get(Uri.parse(url));

  ref.keepAlive();

  if (response.statusCode == 200) {
    final contestList = contestListFromJson(response.body).result;
    return contestList;
  }
  return null;
}

@riverpod
//https://codeforces.com/api/user.ratedList?activeOnly=true&includeRetired=false
Future<List<User>?> getLeaderBoard(GetLeaderBoardRef ref) async {
  const url = "${_baseURL}user.ratedList?activeOnly=true&includeRetired=false";
  final response = await http.get(Uri.parse(url));

  ref.keepAlive();
  if (response.statusCode == 200) {
    final List<User> leaderboard =
        usersInfoFromJson(response.body).result ?? [];
    return leaderboard;
  }

  return null;
}

// Codeforces rejects this request with a 400 if it has any parameter other than
// contestId, so the app downloads the full standings once and picks rows from them.
@riverpod
Future<ContestStandings?> getFullContestStandings(
    GetFullContestStandingsRef ref, int contestID) async {
  final url = "${_baseURL}contest.standings?contestId=$contestID";
  final response = await http.get(Uri.parse(url));

  if (response.statusCode == 200) {
    return compute(contestStandingsFromJson, response.body);
  }

  return null;
}

@riverpod
Future<ContestStandings?> getContestStandings(GetContestStandingsRef ref, int contestID) async {
  final standings =
      await ref.watch(getFullContestStandingsProvider(contestID).future);
  return standings?.top(50);
}

@riverpod
Future<ContestStandings?> getContestStandingsFriends(GetContestStandingsFriendsRef ref,
    String myHandle, String apiKey, String apiSecret, int contestID) async {
  final fullStandings =
      ref.watch(getFullContestStandingsProvider(contestID).future);
  String unixTime = (DateTime.now().millisecondsSinceEpoch ~/ 1000).toString();
  int random = 123456;

  String convertToHex =
      "$random/user.friends?apiKey=$apiKey&time=$unixTime#$apiSecret";
  String convertedHex =
      sha512.convert(utf8.encode(convertToHex)).toString().toLowerCase();

  String apiSig = "$random$convertedHex";
  final url = "${_baseURL}user.friends"
      "?apiKey=$apiKey"
      "&time=$unixTime"
      "&apiSig=$apiSig";

  final response = await http.get(Uri.parse(url));

  if (response.statusCode == 200) {
    List<String> handles = userFriendsListFromJson(response.body).result!;
    if (handles.isNotEmpty) {
      final standings = await fullStandings;
      return standings?.onlyHandles([myHandle, ...handles]);
    }
  }

  return null;
}
