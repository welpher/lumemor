// The account's theme is the cross-device truth: the settings page's
// chip renders it. The app shell adopts it once per boot (and once per
// fresh sign-in) -- but ONLY as a default, never as an override.
//
// The precedence is local-first: an explicit local choice (the user
// picked light or dark in this browser's settings page) outranks the
// account row, because that choice is made ON this device and the
// account's value is merely what some other device stored. A browser
// carrying no explicit choice -- a new device, a cleared profile, or
// one whose user selected "follow system" -- adopts the account value,
// which is what makes such a browser open in the account's theme
// instead of the OS default.
//
// Adopting unconditionally (the earlier form) meant a user who had just
// picked dark was flipped back on the very next sign-in; the account
// row would win on every device, and no device could keep its own
// choice. A failed read leaves the local choice standing.

import { getUserSelf } from '$lib/api/userSettings';
import { setThemePreference, themePreference, themePreferenceOf } from './theme.svelte';

/** Adopt the signed-in account's stored theme; a failed read is a no-op. */
export async function adoptAccountTheme(fetcher: typeof fetch = globalThis.fetch): Promise<void> {
	// The local guard reads the state, not the storage key: `system` is
	// exactly "this browser has no explicit choice" -- the default, and
	// what the settings page stores when the user picks "follow system"
	// (an explicit yield of the local claim, which is why adoption
	// resumes then).
	if (themePreference() !== 'system') {
		return;
	}
	const self = await getUserSelf(fetcher);
	// The state is re-read after the await: a choice made while the read
	// was in flight is just as explicit as one made before it, and the
	// adoption must not land on top of it.
	if (self.ok && themePreference() === 'system') {
		setThemePreference(themePreferenceOf(self.self.theme));
	}
}
