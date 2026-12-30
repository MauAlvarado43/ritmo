import '../../data/store/store.dart';

/// Accepts or turns down a request between a coach and a member. Whoever sent it can also take it back.
Future<void> answerCoachLink(Object? id, {required bool accept}) => store.api.call(
  'POST',
  '/coach-links/$id/${accept ? 'accept' : 'reject'}',
  body: accept ? {} : null,
);
