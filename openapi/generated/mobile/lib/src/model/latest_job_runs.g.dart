// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'latest_job_runs.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

class _$LatestJobRuns extends LatestJobRuns {
  @override
  final JobRunSummary? rebuildDerivatives;
  @override
  final JobRunSummary? placesRerun;
  @override
  final JobRunSummary? albumRescanAll;
  @override
  final JobRunSummary? folderSync;
  @override
  final JobRunSummary? modelDownload;
  @override
  final JobRunSummary? verifyOriginals;

  factory _$LatestJobRuns([void Function(LatestJobRunsBuilder)? updates]) =>
      (LatestJobRunsBuilder()..update(updates))._build();

  _$LatestJobRuns._(
      {this.rebuildDerivatives,
      this.placesRerun,
      this.albumRescanAll,
      this.folderSync,
      this.modelDownload,
      this.verifyOriginals})
      : super._();
  @override
  LatestJobRuns rebuild(void Function(LatestJobRunsBuilder) updates) =>
      (toBuilder()..update(updates)).build();

  @override
  LatestJobRunsBuilder toBuilder() => LatestJobRunsBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is LatestJobRuns &&
        rebuildDerivatives == other.rebuildDerivatives &&
        placesRerun == other.placesRerun &&
        albumRescanAll == other.albumRescanAll &&
        folderSync == other.folderSync &&
        modelDownload == other.modelDownload &&
        verifyOriginals == other.verifyOriginals;
  }

  @override
  int get hashCode {
    var _$hash = 0;
    _$hash = $jc(_$hash, rebuildDerivatives.hashCode);
    _$hash = $jc(_$hash, placesRerun.hashCode);
    _$hash = $jc(_$hash, albumRescanAll.hashCode);
    _$hash = $jc(_$hash, folderSync.hashCode);
    _$hash = $jc(_$hash, modelDownload.hashCode);
    _$hash = $jc(_$hash, verifyOriginals.hashCode);
    _$hash = $jf(_$hash);
    return _$hash;
  }

  @override
  String toString() {
    return (newBuiltValueToStringHelper(r'LatestJobRuns')
          ..add('rebuildDerivatives', rebuildDerivatives)
          ..add('placesRerun', placesRerun)
          ..add('albumRescanAll', albumRescanAll)
          ..add('folderSync', folderSync)
          ..add('modelDownload', modelDownload)
          ..add('verifyOriginals', verifyOriginals))
        .toString();
  }
}

class LatestJobRunsBuilder
    implements Builder<LatestJobRuns, LatestJobRunsBuilder> {
  _$LatestJobRuns? _$v;

  JobRunSummaryBuilder? _rebuildDerivatives;
  JobRunSummaryBuilder get rebuildDerivatives =>
      _$this._rebuildDerivatives ??= JobRunSummaryBuilder();
  set rebuildDerivatives(JobRunSummaryBuilder? rebuildDerivatives) =>
      _$this._rebuildDerivatives = rebuildDerivatives;

  JobRunSummaryBuilder? _placesRerun;
  JobRunSummaryBuilder get placesRerun =>
      _$this._placesRerun ??= JobRunSummaryBuilder();
  set placesRerun(JobRunSummaryBuilder? placesRerun) =>
      _$this._placesRerun = placesRerun;

  JobRunSummaryBuilder? _albumRescanAll;
  JobRunSummaryBuilder get albumRescanAll =>
      _$this._albumRescanAll ??= JobRunSummaryBuilder();
  set albumRescanAll(JobRunSummaryBuilder? albumRescanAll) =>
      _$this._albumRescanAll = albumRescanAll;

  JobRunSummaryBuilder? _folderSync;
  JobRunSummaryBuilder get folderSync =>
      _$this._folderSync ??= JobRunSummaryBuilder();
  set folderSync(JobRunSummaryBuilder? folderSync) =>
      _$this._folderSync = folderSync;

  JobRunSummaryBuilder? _modelDownload;
  JobRunSummaryBuilder get modelDownload =>
      _$this._modelDownload ??= JobRunSummaryBuilder();
  set modelDownload(JobRunSummaryBuilder? modelDownload) =>
      _$this._modelDownload = modelDownload;

  JobRunSummaryBuilder? _verifyOriginals;
  JobRunSummaryBuilder get verifyOriginals =>
      _$this._verifyOriginals ??= JobRunSummaryBuilder();
  set verifyOriginals(JobRunSummaryBuilder? verifyOriginals) =>
      _$this._verifyOriginals = verifyOriginals;

  LatestJobRunsBuilder() {
    LatestJobRuns._defaults(this);
  }

  LatestJobRunsBuilder get _$this {
    final $v = _$v;
    if ($v != null) {
      _rebuildDerivatives = $v.rebuildDerivatives?.toBuilder();
      _placesRerun = $v.placesRerun?.toBuilder();
      _albumRescanAll = $v.albumRescanAll?.toBuilder();
      _folderSync = $v.folderSync?.toBuilder();
      _modelDownload = $v.modelDownload?.toBuilder();
      _verifyOriginals = $v.verifyOriginals?.toBuilder();
      _$v = null;
    }
    return this;
  }

  @override
  void replace(LatestJobRuns other) {
    _$v = other as _$LatestJobRuns;
  }

  @override
  void update(void Function(LatestJobRunsBuilder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  LatestJobRuns build() => _build();

  _$LatestJobRuns _build() {
    _$LatestJobRuns _$result;
    try {
      _$result = _$v ??
          _$LatestJobRuns._(
            rebuildDerivatives: _rebuildDerivatives?.build(),
            placesRerun: _placesRerun?.build(),
            albumRescanAll: _albumRescanAll?.build(),
            folderSync: _folderSync?.build(),
            modelDownload: _modelDownload?.build(),
            verifyOriginals: _verifyOriginals?.build(),
          );
    } catch (_) {
      late String _$failedField;
      try {
        _$failedField = 'rebuildDerivatives';
        _rebuildDerivatives?.build();
        _$failedField = 'placesRerun';
        _placesRerun?.build();
        _$failedField = 'albumRescanAll';
        _albumRescanAll?.build();
        _$failedField = 'folderSync';
        _folderSync?.build();
        _$failedField = 'modelDownload';
        _modelDownload?.build();
        _$failedField = 'verifyOriginals';
        _verifyOriginals?.build();
      } catch (e) {
        throw BuiltValueNestedFieldError(
            r'LatestJobRuns', _$failedField, e.toString());
      }
      rethrow;
    }
    replace(_$result);
    return _$result;
  }
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint
