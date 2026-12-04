// The launch state's app-side half (brand §5.1, web IA §7.67).
//
// app.html carries the overlay itself -- the markup, the critical CSS and
// the colours -- because it has to paint before any bundle arrives. This
// module is the only thing the app says to it: "the content's first frame
// is on screen" (the exit condition) and the one translated line it shows
// while the boot runs long.
//
// The overlay's clock (the 900ms shortest beat, the 250ms fade, the 2500ms
// loading line) lives in app.html's inline script, beside the markup whose
// life it owns. Nothing here duplicates it: a second timeline in the bundle
// is exactly the drift the spec's single-timeline rule forbids.
//
// The contract with app.html is the tiny `window.__lumemorLaunch` handle it
// installs (and does not install at all under reduced motion, or after it
// has removed itself).

import { _ } from 'svelte-i18n';

/** The handle app.html's inline script installs before any bundle runs. */
type LaunchHandle = {
	/** The content's first frame is painted: begin the exit (after the beat). */
	ready: () => void;
	/** Fill the waiting line with an already-translated string. */
	status: (text: string) => void;
};

declare global {
	interface Window {
		__lumemorLaunch?: LaunchHandle;
	}
}

/** The key both platforms show once the launch state has waited 2.5s. */
export const LAUNCH_LOADING_KEY = 'splash_loading';

/**
 * Keep the waiting line in the active locale.
 *
 * Called by the root layout's load right after the shared table initializes
 * -- before the session probe, which is the one network call on the boot
 * path. The line is invisible until 2500ms, so this normally lands long
 * before anyone can read it; it exists so a boot that really is slow shows
 * the user's own language. Subscribing to the formatter (not reading it
 * once) also covers a locale switch mid-boot.
 */
export function initLaunchText(): void {
	// The boot path only; the subscription lives as long as the app does,
	// exactly like i18n's own <html lang> mirror.
	_.subscribe((format) => {
		const text = format(LAUNCH_LOADING_KEY);
		// Before svelte-i18n's init, the formatter echoes the key. Writing
		// that into the visible line would be a leak, so skip it: init's own
		// emit runs this again with the real string.
		if (text !== LAUNCH_LOADING_KEY) {
			window.__lumemorLaunch?.status(text);
		}
	});
}

/**
 * Report that the app's content has painted its first frame.
 *
 * The caller is the root layout, once. The overlay turns this into the exit:
 * it waits out the remainder of the 900ms beat and fades. Calling it again
 * -- or never having an overlay, because the markup is not a component and
 * has not re-parsed -- is a no-op, which is what makes client-side
 * navigation incapable of replaying the launch state.
 */
export function markContentReady(): void {
	window.__lumemorLaunch?.ready();
}
