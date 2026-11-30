import { flushSync, mount, unmount } from 'svelte';
import { beforeEach, expect, test, vi } from 'vitest';
import { initI18n } from '$lib/i18n';
import { probeSession, sessionStatus } from '$lib/auth/session.svelte';
import Drawer from './Drawer.svelte';
import Rail from './Rail.svelte';
import { adminNavItem, contentNavItems } from './navigation';

// THE SINGLE-SOURCE PIN (web IA §1, the 2026-11-27 rail decision): the
// drawer and the wide-screen icon rail are two faces of ONE list. This
// file proves the promise at the rendered face, not only at the module:
// both components mount over navigation.ts, their hrefs, labels, icons
// and role gate agree, and a destination added to one face alone would
// fail here. The selected-state shape is the drawer's own string
// (selectedState.test.ts pins the language); this file pins that the
// rail reuses it rather than carrying a second idle/selected pair.

function jsonResponse(status: number, body: unknown): Response {
	return new Response(JSON.stringify(body), {
		status,
		headers: { 'Content-Type': 'application/json' }
	});
}

async function bootSession(role: 'admin' | 'user' | null): Promise<void> {
	if (role === null) {
		vi.stubGlobal(
			'fetch',
			vi.fn(async () => jsonResponse(401, { code: 'AUTH_INVALID_CREDENTIALS' }))
		);
	} else {
		vi.stubGlobal(
			'fetch',
			vi.fn(async () =>
				jsonResponse(200, [
					{
						id: '6f9c2d18-9a4c-4a1b-b1a1-000000000002',
						kind: 'WEB',
						userId: '6f9c2d18-9a4c-4a1b-b1a1-00000000000a',
						role,
						deviceName: 'Mozilla/5.0 (test)',
						createdAt: '2026-11-01T10:00:00Z',
						lastSeenAt: '2026-11-02T10:00:00Z'
					}
				])
			)
		);
	}
	await probeSession();
}

beforeEach(async () => {
	document.body.textContent = '';
	await bootSession(null);
	await initI18n();
	vi.unstubAllGlobals();
});

/** The hrefs one face rendered, in document order. */
function hrefs(selector: string): string[] {
	return [...document.body.querySelectorAll<HTMLAnchorElement>(selector)].map(
		(link) => link.getAttribute('href') ?? ''
	);
}

/** The label text one face rendered, in document order. */
function labels(selector: string): string[] {
	return [...document.body.querySelectorAll<HTMLElement>(selector)].map((row) => row.textContent?.trim() ?? '');
}

/** The lucide glyphs one face rendered, by class (the icon identity). */
function glyphs(selector: string): string[] {
	return [...document.body.querySelectorAll<HTMLElement>(selector)].map((row) => {
		const icon = row.querySelector('svg');
		return [...(icon?.classList ?? [])].find((name) => name.startsWith('lucide-')) ?? '';
	});
}

test('the drawer and the rail render the same destinations, labels, icons and order', () => {
	const drawer = mount(Drawer, { target: document.body, props: { open: true } });
	flushSync();
	const rail = mount(Rail, { target: document.body, props: { currentPath: '/timeline' } });
	flushSync();

	// The module is the source: eight content sections, in route-table order.
	expect(contentNavItems.map((item) => item.href)).toEqual([
		'/timeline',
		'/albums',
		'/people',
		'/places',
		'/memories',
		'/favorites',
		'/archived',
		'/trash'
	]);

	// Both faces render that list, in that order, with the same hrefs.
	expect(hrefs('.drawer__item')).toEqual(contentNavItems.map((item) => item.href));
	expect(hrefs('.rail__item')).toEqual(contentNavItems.map((item) => item.href));
	// Same accessible names (the i18n labels), in the same order.
	expect(labels('.drawer__item')).toEqual(labels('.rail__item'));
	expect(labels('.rail__item')).toEqual([
		'Timeline',
		'Albums',
		'People',
		'Places',
		'Memories',
		'Favorites',
		'Archive',
		'Trash'
	]);
	// The same glyph per destination: the icons come from the one list,
	// so a re-copied row would show up as a glyph mismatch here.
	expect(glyphs('.rail__item')).toEqual(glyphs('.drawer__item'));
	expect(new Set(glyphs('.rail__item')).size).toBe(8);

	unmount(drawer);
	unmount(rail);
	flushSync();
});

test('the admin door is one role gate for both faces', async () => {
	// Signed out / member: neither face renders the management door.
	expect(adminNavItem(null)).toBeNull();
	expect(adminNavItem('user')).toBeNull();

	const rail = mount(Rail, { target: document.body, props: {} });
	const drawer = mount(Drawer, { target: document.body, props: { open: true } });
	flushSync();
	expect(hrefs('.rail__item')).not.toContain('/admin/users');
	expect(hrefs('.drawer__item')).not.toContain('/admin/users');
	unmount(rail);
	unmount(drawer);
	flushSync();

	// An administrator: both faces gain the same entry at the same href.
	await bootSession('admin');
	const adminRail = mount(Rail, { target: document.body, props: {} });
	const adminDrawer = mount(Drawer, { target: document.body, props: { open: true } });
	flushSync();

	expect(adminNavItem('admin')?.href).toBe('/admin/users');
	expect(hrefs('.rail__item')).toContain('/admin/users');
	expect(hrefs('.drawer__item')).toContain('/admin/users');
	// Both put the door below the content list, behind a divider.
	expect(document.body.querySelector('.rail__divider')).not.toBeNull();
	expect(document.body.querySelector('.drawer__divider')).not.toBeNull();

	unmount(adminRail);
	unmount(adminDrawer);
	flushSync();
});

test('the rail marks the current route with aria-current, not a filled class', () => {
	const rail = mount(Rail, { target: document.body, props: { currentPath: '/albums/6f9c2d18' } });
	flushSync();

	// A detail route lights its section, as the drawer's row does. LANGUAGE
	// C (web IA §1, 2026-11-30): the ambient face is bare -- theme.css
	// paints the 3px bar and the deep ink from aria-current.
	const albums = document.body.querySelector<HTMLAnchorElement>('a.rail__item[href="/albums"]');
	expect(albums?.getAttribute('aria-current')).toBe('page');
	expect(albums?.className.split(/\s+/)).toContain('bg-transparent');
	expect(albums?.className.split(/\s+/)).not.toContain('bg-accent');
	expect(albums?.className.split(/\s+/)).not.toContain('text-accent-on');
	// The pointer arm is on every row, the current one included.
	expect(albums?.className).toContain('hover:bg-accent');
	expect(albums?.className).toContain('active:bg-accent-strong');

	// Idle rows: the soft ink on a transparent ground -- and the SAME
	// pointer fill (the rail's chip, not the drawer's tint).
	for (const other of document.body.querySelectorAll<HTMLAnchorElement>('a.rail__item')) {
		if (other === albums) {
			continue;
		}
		expect(other.getAttribute('aria-current')).toBeNull();
		expect(other.className).toContain('bg-transparent');
		expect(other.className).toContain('text-text-soft');
		expect(other.className).toContain('hover:bg-accent');
		expect(other.className).not.toContain('hover:bg-accent-soft');
		expect(other.className.split(/\s+/)).not.toContain('bg-accent');
	}

	unmount(rail);
	flushSync();
});

test('every rail link carries the label as its accessible name and title', () => {
	const rail = mount(Rail, { target: document.body, props: { currentPath: '/timeline' } });
	flushSync();

	const nav = document.body.querySelector<HTMLElement>('nav.shell-rail');
	expect(nav?.getAttribute('aria-label')).toBe('Navigation');

	for (const link of document.body.querySelectorAll<HTMLAnchorElement>('a.rail__item')) {
		// The visible text stays in the DOM (the open state reveals it) and
		// the closed state's name comes from aria-label + title.
		const label = link.querySelector('.rail__label')?.textContent?.trim() ?? '';
		expect(label).not.toBe('');
		expect(link.getAttribute('aria-label')).toBe(label);
		expect(link.getAttribute('title')).toBe(label);
		const icon = link.querySelector('svg');
		expect(icon?.getAttribute('aria-hidden')).toBe('true');
	}

	unmount(rail);
	flushSync();
});

test('the signed-out shell never leaks a session role into the rail', () => {
	// bootSession(null) in beforeEach: the store reports unauthenticated
	// and the rail renders the content list only.
	expect(sessionStatus()).toBe('unauthenticated');
	const rail = mount(Rail, { target: document.body, props: {} });
	flushSync();
	expect(document.body.querySelectorAll('a.rail__item')).toHaveLength(8);
	expect(document.body.querySelector('.rail__divider')).toBeNull();
	unmount(rail);
	flushSync();
});
