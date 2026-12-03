import 'package:test/test.dart';
import 'package:lumemor_api/lumemor_api.dart';

// tests for AssetAlbumRef
void main() {
  final instance = AssetAlbumRefBuilder();
  // TODO add properties to the builder and call build()

  group(AssetAlbumRef, () {
    // Identifier of the album (the detail face's deep link).
    // String id
    test('to test the property `id`', () async {
      // TODO
    });

    // The same delete answer the album detail serves, attached to this membership so a viewer never re-derives it: may the caller delete the photos THROUGH this album. True on the sync entry (built in by construction), the directory entry's `sourceWritable` and `allowAppWrites` conjunction on the owner's view, and absent everywhere else -- a `memory` entry has no single answer (its members come from mixed sources, so the asset-side facts answer each photo), and a viewer's entry holds no delete at all. 
    // bool deletable
    test('to test the property `deletable`', () async {
      // TODO
    });

    // The album's write switch as its OWNER set it. True (the creation default) means the application may modify the album's source files -- delete them through the trash move and write capture-time edits into their metadata. Carried on the owner's rows; a viewer's row carries false (a viewer holds no write to read it for). The detail's delete affordance folds this with `sourceWritable`. 
    // bool allowAppWrites
    test('to test the property `allowAppWrites`', () async {
      // TODO
    });

    // Whether the album's source directory can take the application's writes. False only for a directory album whose creation-time write probe answered no -- every other type (sync, memory, a writable directory) is true. The photo-detail faces read this to gate the destructive affordances: a photo housed only in a read-only source is the scan's verdict alone and offers no delete. 
    // bool sourceWritable
    test('to test the property `sourceWritable`', () async {
      // TODO
    });

    // The album's display title (the sync card's internal label).
    // String title
    test('to test the property `title`', () async {
      // TODO
    });

    // The album's type. A `memory` entry is one of the viewer's own or shared reference sets; `directory` entries are sources. The one `sync` entry, when present, is the viewer's own default album (never another account's). 
    // String type
    test('to test the property `type`', () async {
      // TODO
    });

    // The caller's relation to this album: `owner` items are the caller's own (the sync stream's entry is always one), `viewer` items the albums shared to them. 
    // String callerRole
    test('to test the property `callerRole`', () async {
      // TODO
    });

  });
}
