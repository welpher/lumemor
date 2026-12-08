// The session boundary's reset: everything module-scoped that belongs
// to the signed-in account goes when the account does.
//
// This module exists so the dependency runs one way. session.svelte.ts
// must fire the reset, but it must not import the upload queue (the
// queue imports forceLogout from it). The hook keeps the call graph
// acyclic and the state list in one place.

import { setSessionResetHook } from '$lib/auth/session.svelte';
import { clearWallItems } from '$lib/timeline/wall-sequence.svelte';
import { resetUploadQueue } from '$lib/upload/queue.svelte';

/** Drop the wall snapshot and the upload queue: the next account on
 * this browser starts with neither the previous one's filenames nor its
 * upload rows. Idempotent -- a 401 storm fires it as often as the
 * boundary is crossed. */
export function resetClientState(): void {
	clearWallItems();
	resetUploadQueue();
}

setSessionResetHook(resetClientState);
