// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'run_budget_settings_response.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

class _$RunBudgetSettingsResponse extends RunBudgetSettingsResponse {
  @override
  final ConcurrencyPreset concurrencyPreset;
  @override
  final bool nightlyEnabled;
  @override
  final String nightlyStart;
  @override
  final String nightlyEnd;
  @override
  final PausedJobsState pausedJobs;

  factory _$RunBudgetSettingsResponse(
          [void Function(RunBudgetSettingsResponseBuilder)? updates]) =>
      (RunBudgetSettingsResponseBuilder()..update(updates))._build();

  _$RunBudgetSettingsResponse._(
      {required this.concurrencyPreset,
      required this.nightlyEnabled,
      required this.nightlyStart,
      required this.nightlyEnd,
      required this.pausedJobs})
      : super._();
  @override
  RunBudgetSettingsResponse rebuild(
          void Function(RunBudgetSettingsResponseBuilder) updates) =>
      (toBuilder()..update(updates)).build();

  @override
  RunBudgetSettingsResponseBuilder toBuilder() =>
      RunBudgetSettingsResponseBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is RunBudgetSettingsResponse &&
        concurrencyPreset == other.concurrencyPreset &&
        nightlyEnabled == other.nightlyEnabled &&
        nightlyStart == other.nightlyStart &&
        nightlyEnd == other.nightlyEnd &&
        pausedJobs == other.pausedJobs;
  }

  @override
  int get hashCode {
    var _$hash = 0;
    _$hash = $jc(_$hash, concurrencyPreset.hashCode);
    _$hash = $jc(_$hash, nightlyEnabled.hashCode);
    _$hash = $jc(_$hash, nightlyStart.hashCode);
    _$hash = $jc(_$hash, nightlyEnd.hashCode);
    _$hash = $jc(_$hash, pausedJobs.hashCode);
    _$hash = $jf(_$hash);
    return _$hash;
  }

  @override
  String toString() {
    return (newBuiltValueToStringHelper(r'RunBudgetSettingsResponse')
          ..add('concurrencyPreset', concurrencyPreset)
          ..add('nightlyEnabled', nightlyEnabled)
          ..add('nightlyStart', nightlyStart)
          ..add('nightlyEnd', nightlyEnd)
          ..add('pausedJobs', pausedJobs))
        .toString();
  }
}

class RunBudgetSettingsResponseBuilder
    implements
        Builder<RunBudgetSettingsResponse, RunBudgetSettingsResponseBuilder> {
  _$RunBudgetSettingsResponse? _$v;

  ConcurrencyPreset? _concurrencyPreset;
  ConcurrencyPreset? get concurrencyPreset => _$this._concurrencyPreset;
  set concurrencyPreset(ConcurrencyPreset? concurrencyPreset) =>
      _$this._concurrencyPreset = concurrencyPreset;

  bool? _nightlyEnabled;
  bool? get nightlyEnabled => _$this._nightlyEnabled;
  set nightlyEnabled(bool? nightlyEnabled) =>
      _$this._nightlyEnabled = nightlyEnabled;

  String? _nightlyStart;
  String? get nightlyStart => _$this._nightlyStart;
  set nightlyStart(String? nightlyStart) => _$this._nightlyStart = nightlyStart;

  String? _nightlyEnd;
  String? get nightlyEnd => _$this._nightlyEnd;
  set nightlyEnd(String? nightlyEnd) => _$this._nightlyEnd = nightlyEnd;

  PausedJobsStateBuilder? _pausedJobs;
  PausedJobsStateBuilder get pausedJobs =>
      _$this._pausedJobs ??= PausedJobsStateBuilder();
  set pausedJobs(PausedJobsStateBuilder? pausedJobs) =>
      _$this._pausedJobs = pausedJobs;

  RunBudgetSettingsResponseBuilder() {
    RunBudgetSettingsResponse._defaults(this);
  }

  RunBudgetSettingsResponseBuilder get _$this {
    final $v = _$v;
    if ($v != null) {
      _concurrencyPreset = $v.concurrencyPreset;
      _nightlyEnabled = $v.nightlyEnabled;
      _nightlyStart = $v.nightlyStart;
      _nightlyEnd = $v.nightlyEnd;
      _pausedJobs = $v.pausedJobs.toBuilder();
      _$v = null;
    }
    return this;
  }

  @override
  void replace(RunBudgetSettingsResponse other) {
    _$v = other as _$RunBudgetSettingsResponse;
  }

  @override
  void update(void Function(RunBudgetSettingsResponseBuilder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  RunBudgetSettingsResponse build() => _build();

  _$RunBudgetSettingsResponse _build() {
    _$RunBudgetSettingsResponse _$result;
    try {
      _$result = _$v ??
          _$RunBudgetSettingsResponse._(
            concurrencyPreset: BuiltValueNullFieldError.checkNotNull(
                concurrencyPreset,
                r'RunBudgetSettingsResponse',
                'concurrencyPreset'),
            nightlyEnabled: BuiltValueNullFieldError.checkNotNull(
                nightlyEnabled, r'RunBudgetSettingsResponse', 'nightlyEnabled'),
            nightlyStart: BuiltValueNullFieldError.checkNotNull(
                nightlyStart, r'RunBudgetSettingsResponse', 'nightlyStart'),
            nightlyEnd: BuiltValueNullFieldError.checkNotNull(
                nightlyEnd, r'RunBudgetSettingsResponse', 'nightlyEnd'),
            pausedJobs: pausedJobs.build(),
          );
    } catch (_) {
      late String _$failedField;
      try {
        _$failedField = 'pausedJobs';
        pausedJobs.build();
      } catch (e) {
        throw BuiltValueNestedFieldError(
            r'RunBudgetSettingsResponse', _$failedField, e.toString());
      }
      rethrow;
    }
    replace(_$result);
    return _$result;
  }
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint
