<script lang="ts">
	// The app shell root: global styles, fonts and theme state live
	// here so every route -- the standalone login page included --
	// shares them, and the SessionGuard watcher covers mid-session
	// expiry for every guarded tree. The visible chrome (top bar,
	// drawer, avatar menu) belongs to the (content) group layout.
	import '@fontsource/nunito/400.css';
	import '@fontsource/nunito/600.css';
	import '@fontsource/nunito/700.css';
	import '../lib/theme/theme.css';
	import { page } from '$app/state';
	import { initTheme } from '$lib/theme/theme.svelte';
	import { adoptAccountTheme } from '$lib/theme/accountTheme';
	import { sessionStatus } from '$lib/auth/session.svelte';
	// Side effect: registers the session-boundary reset (the wall
	// snapshot and the upload queue) before any route can sign out.
	import '$lib/auth/reset-client-state';
	import { markContentReady } from '$lib/splash/launch';
	import SessionGuard from '$lib/auth/SessionGuard.svelte';
	import Toasts from '$lib/components/Toasts.svelte';

	let { children } = $props();

	initTheme();

	// The launch state (brand §5.1, web IA §7.67) hands over here: this
	// node is the app's shell root, so its first committed frame is the
	// first frame the user sees of the app behind the overlay. One call,
	// once -- a client-side navigation re-uses this node and must never
	// replay the launch (the overlay itself is app.html markup, outside
	// the router, and is already gone by then either way).
	if (typeof window !== 'undefined') {
		requestAnimationFrame(() => markContentReady());
	}

	// The account's theme, once the session resolves: a restored session
	// is authenticated before the first render (the boot probe), a fresh
	// sign-in flips the status later -- both land here exactly once. The
	// account row is the cross-device truth the settings chip renders,
	// so the page's class must follow it too (a browser with no stored
	// preference otherwise opens in the OS theme while the chip says
	// something else).
	let adoptedAccountTheme = false;
	$effect(() => {
		if (adoptedAccountTheme || sessionStatus() !== 'authenticated') {
			return;
		}
		adoptedAccountTheme = true;
		void adoptAccountTheme();
	});
</script>

<SessionGuard currentPath={page.url.pathname + page.url.search} />
<!-- The transient-confirmation organ: mounted once at the root so
     every surface's success echo (the face-correction flows, the
     batch counts) renders above whatever page is live. -->
<Toasts />
{@render children()}
