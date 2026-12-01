// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'job_run_state.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

const JobRunState _$queued = const JobRunState._('queued');
const JobRunState _$running = const JobRunState._('running');
const JobRunState _$succeeded = const JobRunState._('succeeded');
const JobRunState _$failed = const JobRunState._('failed');
const JobRunState _$cancelled = const JobRunState._('cancelled');

JobRunState _$valueOf(String name) {
  switch (name) {
    case 'queued':
      return _$queued;
    case 'running':
      return _$running;
    case 'succeeded':
      return _$succeeded;
    case 'failed':
      return _$failed;
    case 'cancelled':
      return _$cancelled;
    default:
      throw ArgumentError(name);
  }
}

final BuiltSet<JobRunState> _$values =
    BuiltSet<JobRunState>(const <JobRunState>[
  _$queued,
  _$running,
  _$succeeded,
  _$failed,
  _$cancelled,
]);

class _$JobRunStateMeta {
  const _$JobRunStateMeta();
  JobRunState get queued => _$queued;
  JobRunState get running => _$running;
  JobRunState get succeeded => _$succeeded;
  JobRunState get failed => _$failed;
  JobRunState get cancelled => _$cancelled;
  JobRunState valueOf(String name) => _$valueOf(name);
  BuiltSet<JobRunState> get values => _$values;
}

abstract class _$JobRunStateMixin {
  // ignore: non_constant_identifier_names
  _$JobRunStateMeta get JobRunState => const _$JobRunStateMeta();
}

Serializer<JobRunState> _$jobRunStateSerializer = _$JobRunStateSerializer();

class _$JobRunStateSerializer implements PrimitiveSerializer<JobRunState> {
  static const Map<String, Object> _toWire = const <String, Object>{
    'queued': 'queued',
    'running': 'running',
    'succeeded': 'succeeded',
    'failed': 'failed',
    'cancelled': 'cancelled',
  };
  static const Map<Object, String> _fromWire = const <Object, String>{
    'queued': 'queued',
    'running': 'running',
    'succeeded': 'succeeded',
    'failed': 'failed',
    'cancelled': 'cancelled',
  };

  @override
  final Iterable<Type> types = const <Type>[JobRunState];
  @override
  final String wireName = 'JobRunState';

  @override
  Object serialize(Serializers serializers, JobRunState object,
          {FullType specifiedType = FullType.unspecified}) =>
      _toWire[object.name] ?? object.name;

  @override
  JobRunState deserialize(Serializers serializers, Object serialized,
          {FullType specifiedType = FullType.unspecified}) =>
      JobRunState.valueOf(
          _fromWire[serialized] ?? (serialized is String ? serialized : ''));
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint
