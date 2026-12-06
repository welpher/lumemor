//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:built_collection/built_collection.dart';
import 'package:lumemor_api/src/model/album_share_entry.dart';
import 'package:lumemor_api/src/model/album_item.dart';
import 'package:built_value/built_value.dart';
import 'package:built_value/serializer.dart';

part 'album_detail.g.dart';

/// One album's detail as the calling user sees it: the metadata, the caller's role, the member count, the photo count and one keyset page of the members. 
///
/// Properties:
/// * [id] - Identifier of the album.
/// * [title] - The album's display title.
/// * [type] - The album's type. `memory` is a reference set the caller owns or that is shared to them; `sync` is the caller's own default album -- system-managed at the ALBUM level (no rename, cover pin, rescan, audience or album removal; the display name is the client's localized one keyed by the type) while its photos are the caller's own and follow the photo-level faces below. Another account's sync album never reaches this shape: it answers the single-shape 404. 
/// * [coverAssetIds] - The owner's stored pin, in pick order: the frames the owner picked, exactly as written (the server stores and returns the order given), or an empty array when the album is on the automatic weekly group. A pinned frame that has since left the album (moved out, trashed, archived) still appears here: the picker seeds from this list and marks the cells that are no longer in the album. The wall card's own `coverAssetIds` is the FILLED group (the dead pins replaced from the caller's visible pool); this field is the pin itself, never the rendered card. 
/// * [rootPath] - The album's source directory: the RESOLVED absolute path the album row stores, present exactly on `directory` albums **on the owner's view** (the edit dialog's read-only source line; the property patch carries no field for it -- the source is pinned at creation). A sharee browses the album, not its place on disk: the path names the server's own directory layout, so it rides the owner-only facts beside `allowAppWrites` and `deletable`. Memory and sync albums omit it: a memory has no source. 
/// * [sourceWritable] - The creation-time write probe's fact: whether the source directory could be written, read back and removed from when the album was created. Present exactly on `directory` albums, both roles -- the fact is the album's own, not a role's. `false` is not an error state: a readable but read-only directory is a legitimate source whose photos cannot be deleted through the application. The truth is discovered exactly once, at creation; nothing re-probes it at runtime. The sync album never carries it: it has no external root to probe. 
/// * [allowAppWrites] - The owner's write switch: whether the application may modify this album's photos -- deleting one (its source file goes when the trash's retention expires), and the metadata write-back of a capture-time edit. Present on the OWNER's view of a `directory` album (the edit dialog's switch state; a viewer holds no write affordance to read it for) and of the `sync` album, where it is always true -- built in and locked on, because every row is the caller's own library-owned blob copy and there is no external file to protect. The sync album has no control for it; the edit dialog's switch row renders only on a `directory` album. A read-only directory source carries its stored value too, but it governs nothing there: the derived `deletable` face and the assets' `metadataWritable` stay false whatever it says. 
/// * [deletable] - Whether the photos in this album are deletable by the caller -- ONE question, answered as one boolean, so a client gates its delete affordances on this field alone and never special-cases an album type. This is a different question from whether the ALBUM itself can be deleted: that is a type fact (the sync album never, the directory and memory albums yes) and it is not this field. Present on the OWNER's view: `true` on the `sync` album by construction (the built-in, locked-on switch above -- its rows are the caller's own blob copies), and on a `directory` album the conjunction of the creation-time `sourceWritable` fact and the stored `allowAppWrites` switch. A `memory` album omits the field: its members come from mixed sources, so the per-row facts answer each photo rather than one album boolean. Computed server-side as pure data -- no runtime probing; the sync value is derived, never stored -- and it drives the affordance only: the delete itself stays the operating system's authority, and a move it refuses answers the honest error. 
/// * [callerRole] - The caller's relation to this album: the owner holds the write affordances, a viewer is read-only. 
/// * [itemCount] - The album's member count, the same predicate as the items below (every media kind). 
/// * [photoCount] - The album's photo count: the member predicate narrowed to image-kind members. The contextual bar's count idiom renders this field (the image glyph says \"photos\"); the wall beside it carries videos as their own tiles, never as photos. Equal to `itemCount` when the album holds no videos. 
/// * [items] - One page of the album's members, `takenAt` descending with the asset id as the tiebreak. 
/// * [nextCursor] - The opaque continuation cursor: pass it back as the `cursor` query parameter to fetch the next page. Absent exactly when this is the last page. 
/// * [shares] - The album's grantee list, riding ONLY the owner's view: one entry per `album_shares` row in the grant order (`grantedAt` ascending) -- the share management dialog's list. The owner's response always carries the field, an empty array when the album holds no grants; viewer responses never carry it at all. 
/// * [inTimeline] - The caller's timeline preference of this album: whether it feeds their aggregated timeline. Present exactly when the album is excludable for the caller -- an own `directory` album or an album shared to them; an own `memory` album omits the field (it never feeds the caller's own timeline), and the caller's own `sync` album omits it too (the core stream is never excludable). The value is the preference row's switch, true when no row exists (the default). The preference scopes the aggregated timeline only: it never filters this album's own items, whatever the switch says. 
@BuiltValue()
abstract class AlbumDetail implements Built<AlbumDetail, AlbumDetailBuilder> {
  /// Identifier of the album.
  @BuiltValueField(wireName: r'id')
  String get id;

  /// The album's display title.
  @BuiltValueField(wireName: r'title')
  String get title;

  /// The album's type. `memory` is a reference set the caller owns or that is shared to them; `sync` is the caller's own default album -- system-managed at the ALBUM level (no rename, cover pin, rescan, audience or album removal; the display name is the client's localized one keyed by the type) while its photos are the caller's own and follow the photo-level faces below. Another account's sync album never reaches this shape: it answers the single-shape 404. 
  @BuiltValueField(wireName: r'type')
  AlbumDetailTypeEnum get type;
  // enum typeEnum {  memory,  directory,  sync,  };

  /// The owner's stored pin, in pick order: the frames the owner picked, exactly as written (the server stores and returns the order given), or an empty array when the album is on the automatic weekly group. A pinned frame that has since left the album (moved out, trashed, archived) still appears here: the picker seeds from this list and marks the cells that are no longer in the album. The wall card's own `coverAssetIds` is the FILLED group (the dead pins replaced from the caller's visible pool); this field is the pin itself, never the rendered card. 
  @BuiltValueField(wireName: r'coverAssetIds')
  BuiltList<String> get coverAssetIds;

  /// The album's source directory: the RESOLVED absolute path the album row stores, present exactly on `directory` albums **on the owner's view** (the edit dialog's read-only source line; the property patch carries no field for it -- the source is pinned at creation). A sharee browses the album, not its place on disk: the path names the server's own directory layout, so it rides the owner-only facts beside `allowAppWrites` and `deletable`. Memory and sync albums omit it: a memory has no source. 
  @BuiltValueField(wireName: r'rootPath')
  String? get rootPath;

  /// The creation-time write probe's fact: whether the source directory could be written, read back and removed from when the album was created. Present exactly on `directory` albums, both roles -- the fact is the album's own, not a role's. `false` is not an error state: a readable but read-only directory is a legitimate source whose photos cannot be deleted through the application. The truth is discovered exactly once, at creation; nothing re-probes it at runtime. The sync album never carries it: it has no external root to probe. 
  @BuiltValueField(wireName: r'sourceWritable')
  bool? get sourceWritable;

  /// The owner's write switch: whether the application may modify this album's photos -- deleting one (its source file goes when the trash's retention expires), and the metadata write-back of a capture-time edit. Present on the OWNER's view of a `directory` album (the edit dialog's switch state; a viewer holds no write affordance to read it for) and of the `sync` album, where it is always true -- built in and locked on, because every row is the caller's own library-owned blob copy and there is no external file to protect. The sync album has no control for it; the edit dialog's switch row renders only on a `directory` album. A read-only directory source carries its stored value too, but it governs nothing there: the derived `deletable` face and the assets' `metadataWritable` stay false whatever it says. 
  @BuiltValueField(wireName: r'allowAppWrites')
  bool? get allowAppWrites;

  /// Whether the photos in this album are deletable by the caller -- ONE question, answered as one boolean, so a client gates its delete affordances on this field alone and never special-cases an album type. This is a different question from whether the ALBUM itself can be deleted: that is a type fact (the sync album never, the directory and memory albums yes) and it is not this field. Present on the OWNER's view: `true` on the `sync` album by construction (the built-in, locked-on switch above -- its rows are the caller's own blob copies), and on a `directory` album the conjunction of the creation-time `sourceWritable` fact and the stored `allowAppWrites` switch. A `memory` album omits the field: its members come from mixed sources, so the per-row facts answer each photo rather than one album boolean. Computed server-side as pure data -- no runtime probing; the sync value is derived, never stored -- and it drives the affordance only: the delete itself stays the operating system's authority, and a move it refuses answers the honest error. 
  @BuiltValueField(wireName: r'deletable')
  bool? get deletable;

  /// The caller's relation to this album: the owner holds the write affordances, a viewer is read-only. 
  @BuiltValueField(wireName: r'callerRole')
  AlbumDetailCallerRoleEnum get callerRole;
  // enum callerRoleEnum {  owner,  viewer,  };

  /// The album's member count, the same predicate as the items below (every media kind). 
  @BuiltValueField(wireName: r'itemCount')
  int get itemCount;

  /// The album's photo count: the member predicate narrowed to image-kind members. The contextual bar's count idiom renders this field (the image glyph says \"photos\"); the wall beside it carries videos as their own tiles, never as photos. Equal to `itemCount` when the album holds no videos. 
  @BuiltValueField(wireName: r'photoCount')
  int get photoCount;

  /// One page of the album's members, `takenAt` descending with the asset id as the tiebreak. 
  @BuiltValueField(wireName: r'items')
  BuiltList<AlbumItem> get items;

  /// The opaque continuation cursor: pass it back as the `cursor` query parameter to fetch the next page. Absent exactly when this is the last page. 
  @BuiltValueField(wireName: r'nextCursor')
  String? get nextCursor;

  /// The album's grantee list, riding ONLY the owner's view: one entry per `album_shares` row in the grant order (`grantedAt` ascending) -- the share management dialog's list. The owner's response always carries the field, an empty array when the album holds no grants; viewer responses never carry it at all. 
  @BuiltValueField(wireName: r'shares')
  BuiltList<AlbumShareEntry>? get shares;

  /// The caller's timeline preference of this album: whether it feeds their aggregated timeline. Present exactly when the album is excludable for the caller -- an own `directory` album or an album shared to them; an own `memory` album omits the field (it never feeds the caller's own timeline), and the caller's own `sync` album omits it too (the core stream is never excludable). The value is the preference row's switch, true when no row exists (the default). The preference scopes the aggregated timeline only: it never filters this album's own items, whatever the switch says. 
  @BuiltValueField(wireName: r'inTimeline')
  bool? get inTimeline;

  AlbumDetail._();

  factory AlbumDetail([void updates(AlbumDetailBuilder b)]) = _$AlbumDetail;

  @BuiltValueHook(initializeBuilder: true)
  static void _defaults(AlbumDetailBuilder b) => b;

  @BuiltValueSerializer(custom: true)
  static Serializer<AlbumDetail> get serializer => _$AlbumDetailSerializer();
}

class _$AlbumDetailSerializer implements PrimitiveSerializer<AlbumDetail> {
  @override
  final Iterable<Type> types = const [AlbumDetail, _$AlbumDetail];

  @override
  final String wireName = r'AlbumDetail';

  Iterable<Object?> _serializeProperties(
    Serializers serializers,
    AlbumDetail object, {
    FullType specifiedType = FullType.unspecified,
  }) sync* {
    yield r'id';
    yield serializers.serialize(
      object.id,
      specifiedType: const FullType(String),
    );
    yield r'title';
    yield serializers.serialize(
      object.title,
      specifiedType: const FullType(String),
    );
    yield r'type';
    yield serializers.serialize(
      object.type,
      specifiedType: const FullType(AlbumDetailTypeEnum),
    );
    yield r'coverAssetIds';
    yield serializers.serialize(
      object.coverAssetIds,
      specifiedType: const FullType(BuiltList, [FullType(String)]),
    );
    if (object.rootPath != null) {
      yield r'rootPath';
      yield serializers.serialize(
        object.rootPath,
        specifiedType: const FullType(String),
      );
    }
    if (object.sourceWritable != null) {
      yield r'sourceWritable';
      yield serializers.serialize(
        object.sourceWritable,
        specifiedType: const FullType(bool),
      );
    }
    if (object.allowAppWrites != null) {
      yield r'allowAppWrites';
      yield serializers.serialize(
        object.allowAppWrites,
        specifiedType: const FullType(bool),
      );
    }
    if (object.deletable != null) {
      yield r'deletable';
      yield serializers.serialize(
        object.deletable,
        specifiedType: const FullType(bool),
      );
    }
    yield r'callerRole';
    yield serializers.serialize(
      object.callerRole,
      specifiedType: const FullType(AlbumDetailCallerRoleEnum),
    );
    yield r'itemCount';
    yield serializers.serialize(
      object.itemCount,
      specifiedType: const FullType(int),
    );
    yield r'photoCount';
    yield serializers.serialize(
      object.photoCount,
      specifiedType: const FullType(int),
    );
    yield r'items';
    yield serializers.serialize(
      object.items,
      specifiedType: const FullType(BuiltList, [FullType(AlbumItem)]),
    );
    if (object.nextCursor != null) {
      yield r'nextCursor';
      yield serializers.serialize(
        object.nextCursor,
        specifiedType: const FullType(String),
      );
    }
    if (object.shares != null) {
      yield r'shares';
      yield serializers.serialize(
        object.shares,
        specifiedType: const FullType(BuiltList, [FullType(AlbumShareEntry)]),
      );
    }
    if (object.inTimeline != null) {
      yield r'inTimeline';
      yield serializers.serialize(
        object.inTimeline,
        specifiedType: const FullType(bool),
      );
    }
  }

  @override
  Object serialize(
    Serializers serializers,
    AlbumDetail object, {
    FullType specifiedType = FullType.unspecified,
  }) {
    return _serializeProperties(serializers, object, specifiedType: specifiedType).toList();
  }

  void _deserializeProperties(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
    required List<Object?> serializedList,
    required AlbumDetailBuilder result,
    required List<Object?> unhandled,
  }) {
    for (var i = 0; i < serializedList.length; i += 2) {
      final key = serializedList[i] as String;
      final value = serializedList[i + 1];
      switch (key) {
        case r'id':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(String),
          ) as String;
          result.id = valueDes;
          break;
        case r'title':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(String),
          ) as String;
          result.title = valueDes;
          break;
        case r'type':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(AlbumDetailTypeEnum),
          ) as AlbumDetailTypeEnum;
          result.type = valueDes;
          break;
        case r'coverAssetIds':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(BuiltList, [FullType(String)]),
          ) as BuiltList<String>;
          result.coverAssetIds.replace(valueDes);
          break;
        case r'rootPath':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType.nullable(String),
          ) as String?;
          if (valueDes == null) continue;
          result.rootPath = valueDes;
          break;
        case r'sourceWritable':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType.nullable(bool),
          ) as bool?;
          if (valueDes == null) continue;
          result.sourceWritable = valueDes;
          break;
        case r'allowAppWrites':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType.nullable(bool),
          ) as bool?;
          if (valueDes == null) continue;
          result.allowAppWrites = valueDes;
          break;
        case r'deletable':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType.nullable(bool),
          ) as bool?;
          if (valueDes == null) continue;
          result.deletable = valueDes;
          break;
        case r'callerRole':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(AlbumDetailCallerRoleEnum),
          ) as AlbumDetailCallerRoleEnum;
          result.callerRole = valueDes;
          break;
        case r'itemCount':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(int),
          ) as int;
          result.itemCount = valueDes;
          break;
        case r'photoCount':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(int),
          ) as int;
          result.photoCount = valueDes;
          break;
        case r'items':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(BuiltList, [FullType(AlbumItem)]),
          ) as BuiltList<AlbumItem>;
          result.items.replace(valueDes);
          break;
        case r'nextCursor':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType.nullable(String),
          ) as String?;
          if (valueDes == null) continue;
          result.nextCursor = valueDes;
          break;
        case r'shares':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType.nullable(BuiltList, [FullType(AlbumShareEntry)]),
          ) as BuiltList<AlbumShareEntry>?;
          if (valueDes == null) continue;
          result.shares.replace(valueDes);
          break;
        case r'inTimeline':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType.nullable(bool),
          ) as bool?;
          if (valueDes == null) continue;
          result.inTimeline = valueDes;
          break;
        default:
          unhandled.add(key);
          unhandled.add(value);
          break;
      }
    }
  }

  @override
  AlbumDetail deserialize(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
  }) {
    final result = AlbumDetailBuilder();
    final serializedList = (serialized as Iterable<Object?>).toList();
    final unhandled = <Object?>[];
    _deserializeProperties(
      serializers,
      serialized,
      specifiedType: specifiedType,
      serializedList: serializedList,
      unhandled: unhandled,
      result: result,
    );
    return result.build();
  }
}


/// The album's type. `memory` is a reference set the caller owns or that is shared to them; `sync` is the caller's own default album -- system-managed at the ALBUM level (no rename, cover pin, rescan, audience or album removal; the display name is the client's localized one keyed by the type) while its photos are the caller's own and follow the photo-level faces below. Another account's sync album never reaches this shape: it answers the single-shape 404. 
class AlbumDetailTypeEnum extends EnumClass {

  @BuiltValueEnumConst(wireName: r'memory')
  static const AlbumDetailTypeEnum memory = _$albumDetailTypeEnum_memory;
  @BuiltValueEnumConst(wireName: r'directory')
  static const AlbumDetailTypeEnum directory = _$albumDetailTypeEnum_directory;
  @BuiltValueEnumConst(wireName: r'sync')
  static const AlbumDetailTypeEnum sync_ = _$albumDetailTypeEnum_sync_;

  static Serializer<AlbumDetailTypeEnum> get serializer => _$albumDetailTypeEnumSerializer;

  const AlbumDetailTypeEnum._(String name): super(name);

  static BuiltSet<AlbumDetailTypeEnum> get values => _$albumDetailTypeEnumValues;
  static AlbumDetailTypeEnum valueOf(String name) => _$albumDetailTypeEnumValueOf(name);
}

/// The caller's relation to this album: the owner holds the write affordances, a viewer is read-only. 
class AlbumDetailCallerRoleEnum extends EnumClass {

  @BuiltValueEnumConst(wireName: r'owner')
  static const AlbumDetailCallerRoleEnum owner = _$albumDetailCallerRoleEnum_owner;
  @BuiltValueEnumConst(wireName: r'viewer')
  static const AlbumDetailCallerRoleEnum viewer = _$albumDetailCallerRoleEnum_viewer;

  static Serializer<AlbumDetailCallerRoleEnum> get serializer => _$albumDetailCallerRoleEnumSerializer;

  const AlbumDetailCallerRoleEnum._(String name): super(name);

  static BuiltSet<AlbumDetailCallerRoleEnum> get values => _$albumDetailCallerRoleEnumValues;
  static AlbumDetailCallerRoleEnum valueOf(String name) => _$albumDetailCallerRoleEnumValueOf(name);
}

