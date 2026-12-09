# Known limitations

The boundaries this release ships with on purpose. Each one is a decision,
not an oversight; an item leaves this list when the behavior changes.

## The instance serves one family

Every deployment is a single household: one shared library, one set of
users, no tenant isolation. Two families in one instance would see each
other's photos, so multi-tenancy is out of scope by design.

## The mobile app is separate

The mobile app ships in this repository too (`mobile/`, Flutter; its
gates run in `.github/workflows/mobile.yml`) and has not been released.
The OpenAPI contract in [`openapi/lumemor.yaml`](../openapi/lumemor.yaml)
is the integration point for both clients.

## Model loading runs in-process

A custom model is digest-pinned and admin-uploaded, but the ONNX runtime
loads it inside the server process: a malformed model that still matches
its pin can terminate the process instead of failing the probe. Running
inference behind a process boundary is the honest fix and is not
scheduled.

## AI features are optional and need a download

Faces, semantic search and OCR run locally, but the model weights are not
bundled. An instance that never downloads them simply runs without AI:
search keeps its text and filters, and no face, place or OCR intelligence
runs.

## The map needs a tile source you choose

No tile service ships as a default — a public provider's usage policy
cannot carry an application's whole install base. Until an administrator
configures one, the map draws its pins over a stated missing base layer,
never a blank canvas.

## Directory albums are references, not copies

A directory album points at files where they already live: the application
never writes into the folder. A photo inside a read-only source cannot be
deleted from the library (delete it where it lives and the next scan
notices); a writable source's photo can move to the trash.

## Archived photos leave the family flows

An archived photo disappears from the timeline, search, favorites, people,
places, maps, memories and every count, while staying inside the albums it
belongs to. Unarchiving brings it back everywhere.

## Two translations are maintained

`en` and `zh-Hans` are official. Other languages are welcome as pull
requests; a translation platform is planned for when the community
outgrows that.

## One instance per data directory

The boot repairs (the upload-staging recovery and the originals adoption)
assume a single process owns the data directory. Two instances sharing one
would settle each other's in-flight uploads.

## A rebuilt catalog restores photos, not their context

If the database loses its rows while `originals/` keeps the files, the next
boot rebuilds an asset row for every file nothing names -- owner, file name,
size, checksum, format, dimensions and capture time all come back from the
bytes. So do the pictures themselves: the timeline, search by content, and
the AI features (faces re-cluster, places re-resolve) return.

What the disk cannot give back was only ever in the database:

- **Face names.** Detection and clustering re-run, so the boxes and the
  groups come back, but every name has to be typed in again.
- **Album membership** beyond the sync album. Rebuilt photos land in
  "My photos" (the timeline); the albums they were sorted into are gone.
- **Descriptions and tags**, and any manual location edit.

If a file's path names an account that no longer exists, its row is not
rebuilt and the file is left in place: the server will not guess who a
photo belongs to. A deleted account's directory therefore stays on disk,
unadopted, until an operator decides what to do with it.

## A background check, not a guarantee

Metadata write-back rewrites an original in place; if the row commit that
follows fails, the file's bytes and the row's recorded checksum disagree.
The weekly originals verification converges that drift in the file's
favour (an administrator can also run it on demand from the task panel),
but it is a periodic pass: between two runs the row can hold the previous
content's facts. A capture-time edit in that window answers 409 rather
than guessing, and the next pass repairs the row.

## A person's avatar can stay stale across sessions

If another session changes a face box, an already-open session may show the
old crop until it reloads. Crop URLs are immutable by design; a reload
picks up the new crop.