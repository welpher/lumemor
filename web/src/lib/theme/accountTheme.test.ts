import { beforeEach, expect, test, vi } from 'vitest';
import { adoptAccountTheme } from './accountTheme';
import { setThemePreference, themePreference } from './theme.svelte';

// The account-theme adoption's precedence: the LOCAL explicit choice
// wins, and the account's row is only a default for a browser that has
// made no choice. Each test states one cell of that table.

function selfBody(theme: string): Record<string, unknown> {
	return {
		id: '0192f2a1-3b4c-7d8e-9f0a-1b2c3d4e5f60',
		name: 'Ada Lovelace',
		email: 'ada@example.com',
		role: 'admin',
		theme,
		locale: 'en',
		downloadFormat: 'zip',
		downloadIncludeVideos: true,
		downloadIncludeSidecars: false,
		downloadIncludeEmbeddedVideos: false
	};
}

function stubSelf(theme: string): typeof fetch {
	return async () =>
		new Response(JSON.stringify(selfBody(theme)), {
			status: 200,
			headers: { 'Content-Type': 'application/json' }
		});
}

beforeEach(() => {
	localStorage.clear();
	document.documentElement.classList.remove('dark');
	// The store's baseline: `system` (what a browser with no stored
	// preference carries). Each test then states its own local cell.
	setThemePreference('system');
	localStorage.clear();
});

test('C1: an explicit local dark choice outranks the account light theme', async () => {
	// The user picked dark on THIS browser; the account row says light
	// (some other device's choice). Signing in must not flip the page
	// back -- and the account read must not even run, since the local
	// choice already settled the question.
	setThemePreference('dark');
	const fetcher = vi.fn(stubSelf('light'));
	await adoptAccountTheme(fetcher);

	expect(themePreference()).toBe('dark');
	expect(document.documentElement.classList.contains('dark')).toBe(true);
	expect(localStorage.getItem('lumemor:theme')).toBe('dark');
	expect(fetcher).not.toHaveBeenCalled();
});

test('C2: a local `system` preference adopts the account dark theme', async () => {
	// `system` is "this browser holds no explicit choice" -- the
	// account's value fills the gap.
	expect(themePreference()).toBe('system');
	await adoptAccountTheme(stubSelf('dark'));

	expect(themePreference()).toBe('dark');
	expect(document.documentElement.classList.contains('dark')).toBe(true);
});

test('C3: a browser with no stored preference adopts the account theme', async () => {
	// PR #71's original intent, pinned as a regression: a new device (a
	// cleared profile, an empty storage) opens in the account's theme
	// instead of the OS default.
	expect(localStorage.getItem('lumemor:theme')).toBeNull();
	expect(themePreference()).toBe('system');
	await adoptAccountTheme(stubSelf('dark'));

	expect(themePreference()).toBe('dark');
	expect(document.documentElement.classList.contains('dark')).toBe(true);
	expect(localStorage.getItem('lumemor:theme')).toBe('dark');
});

test('C4: after the user picks "follow system", signing in adopts the account value', async () => {
	// A pick of "follow system" clears the explicit local claim on
	// purpose: the user yielded it, so the next sign-in resumes the
	// account-first default.
	setThemePreference('dark');
	setThemePreference('system');
	expect(localStorage.getItem('lumemor:theme')).toBe('system');
	await adoptAccountTheme(stubSelf('dark'));

	expect(themePreference()).toBe('dark');
});

test('the account auto theme becomes the system preference, not a manual one', async () => {
	await adoptAccountTheme(stubSelf('auto'));
	expect(themePreference()).toBe('system');
});

test('a failed read leaves the local choice standing', async () => {
	const failing: typeof fetch = async () => new Response('{}', { status: 500 });
	await adoptAccountTheme(failing);
	expect(document.documentElement.classList.contains('dark')).toBe(false);
	expect(themePreference()).toBe('system');
});

test('a local choice made while the account read is in flight is not overwritten', async () => {
	// The adoption awaits the network; the settings page can land a
	// pick in that window. Re-reading the state after the await keeps
	// that pick -- otherwise the read's answer would silently win a
	// race it started first.
	setThemePreference('system');
	const slow: typeof fetch = async () => {
		setThemePreference('dark');
		return new Response(JSON.stringify(selfBody('light')), {
			status: 200,
			headers: { 'Content-Type': 'application/json' }
		});
	};
	await adoptAccountTheme(slow);
	expect(themePreference()).toBe('dark');
});
