import { afterEach, expect, test, vi } from 'vitest';
import { publishWallItems, wallItems } from '$lib/timeline/wall-sequence.svelte';
import type { TimelineItem } from '$lib/api/timeline';
import { logout } from './session.svelte';
// The side-effect import under test: it registers the session-boundary
// reset this file asserts.
import './reset-client-state';

const item: TimelineItem = {
	id: 'a1',
	ownerId: '0192f2a1-3b4c-7d8e-9f0a-1b2c3d4e5f60',
	kind: 'image',
	originalFilename: 'IMG_1234.jpg',
	fileSize: 4821933,
	mimeType: 'image/jpeg',
	checksum: '9f86d081884c7d65a2feaa0c55ad015',
	createdAt: '2026-10-29T09:12:00Z',
	takenAt: '2026-10-29T09:12:00Z',
	takenAtSource: 'exif',
	isTrashed: false,
	isArchived: false,
	isFavorite: false,
	isReady: true,
	width: 4032,
	height: 3024,
	durationMs: null,
	blurhash: 'UHL6aAof00WB00ayWB00',
	livePhotoVideoId: null
};

afterEach(() => {
	vi.unstubAllGlobals();
});

test('the session boundary drops the wall snapshot the departed account published', async () => {
	publishWallItems([item]);
	expect(wallItems()).toHaveLength(1);

	// The logout POST is best-effort; the local reset runs regardless.
	vi.stubGlobal(
		'fetch',
		vi.fn(async () => new Response(null, { status: 204 }))
	);
	await logout();

	// The next account on this browser must never open a viewer onto the
	// previous account's filenames.
	expect(wallItems()).toHaveLength(0);
});
