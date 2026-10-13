import 'package:freezed_annotation/freezed_annotation.dart';

part 'result.freezed.dart';

/// What a repository returns instead of throwing: the value, or why it failed.
/// The switch over it is exhaustive, so every caller handles both cases.
@freezed
sealed class Result<T, F> with _$Result<T, F> {
  const factory Result.ok(T value) = Ok<T, F>;
  const factory Result.failure(F failure) = Failure<T, F>;
}
