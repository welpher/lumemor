import { createRawSnippet, flushSync, mount, unmount } from 'svelte';
import { beforeEach, expect, test, vi } from 'vitest';
import { initI18n } from '$lib/i18n';
import Layout from './+layout.svelte';

// The admin section's layout under the full-bleed
// rework: the rail is a FLUSH FULL-HEIGHT TRACK (border-r as the
// only separator at `lg` -- no outer radius, no outer border, no
// shadow, no gap to the content, no top offset; the rounded capsule
// is dead), and the content column owns the gutter main no longer
// carries (px-4/pt-4/pb-12 with the wider 24px gutter from `sm`), with
// the row's min-h-full floor keeping the track tall as the viewport
// even when a page's content is short. Below `lg` the rail is the
// pinned horizontal bar instead (full width, bottom edge, sideways
// scrolling pin). The 200px rail proportion is unchanged from `lg` up.

function mountLayout(): ReturnType<typeof mount> {
	return mount(Layout, {
		target: document.body,
		props: {
			data: {},
			params: {},
			children: createRawSnippet(() => ({ render: () => '<p>admin body</p>' }))
		}
	});
}

beforeEach(async () => {
	document.body.textContent = '';
	vi.clearAllMocks();
	await initI18n();
});

test('the rail is a flush full-height track at lg, a horizontal bar below it', () => {
	const app = mountLayout();
	flushSync();

	const row = document.body.querySelector<HTMLElement>('.admin');
	expect(row?.className).toContain('flex');
	expect(row?.className).toContain('min-h-full');
	// No gap between the rail and the content column.
	expect(row?.className).not.toContain('gap-');

	const rail = document.body.querySelector<HTMLElement>('.admin-nav');
	// The rail's two faces, one element: the narrow shape is the
	// horizontal bar (full width, separated by its bottom edge), the
	// wide shape is the 200px track (separated by its right edge).
	// Both halves of the pair are asserted so neither can regress
	// silently into the other's layout.
	expect(rail?.className).toContain('w-full');
	expect(rail?.className).toContain('border-b');
	expect(rail?.className).toContain('lg:w-[200px]');
	expect(rail?.className).toContain('lg:border-b-0');
	expect(rail?.className).toContain('lg:border-r');
	// The capsule chrome is dead: no outer border (beyond the
	// border-r), no radius, no shadow, no top offset. (The rail's
	// own internal gap-2 between the list and the footnote stays --
	// inner rhythm, not the capsule's outer gap.)
	expect(rail?.className).not.toContain('top-4');
	expect(rail?.className).not.toContain('rounded-card');
	expect(rail?.className).not.toContain('shadow-card');
	// The row's direction flips, never collapses: a column below
	// `lg` (bar over content), a row from `lg` up (rail beside it).
	expect(row?.className).toContain('flex-col');
	expect(row?.className).toContain('lg:flex-row');
	// The rail's FACE spans the column: the outer nav takes the row's
	// stretch (no self-start) so its background and border-r reach the
	// content column's full height.
	expect(rail?.className).not.toContain('self-start');
	expect(rail?.className).not.toContain('sticky');

	// The menu pins on the INNER layer: sticky + self-start (a
	// stretched sticky element has zero travel and scrolls away), the
	// viewport cap, and its own overflow so the menu scrolls alone.
	const pin = rail?.querySelector<HTMLElement>('.admin-nav__pin');
	expect(pin?.className).toContain('sticky');
	expect(pin?.className).toContain('top-0');
	expect(pin?.className).toContain('self-start');
	expect(pin?.className).toContain('max-h-[calc(100dvh-53px)]');
	expect(pin?.className).toContain('overflow-y-auto');
	// The pin's direction flips with the rail's: a sideways strip
	// below `lg` (row, scrolling on x, no wrapping) and the vertical
	// menu from `lg` up.
	expect(pin?.className).toContain('flex-row');
	expect(pin?.className).toContain('overflow-x-auto');
	expect(pin?.className).toContain('lg:flex-col');
	expect(pin?.className).toContain('lg:overflow-y-auto');

	// The list and the items follow: the list is a row below `lg`
	// and a column from it; every item is content-sized and never
	// wraps on the bar, and takes the full track width from `lg`.
	const list = rail?.querySelector<HTMLElement>('.admin-nav__list');
	expect(list?.className).toContain('flex-row');
	expect(list?.className).toContain('lg:flex-col');
	for (const item of Array.from(rail?.querySelectorAll<HTMLElement>('.admin-nav__item') ?? [])) {
		expect(item.className).toContain('w-auto');
		expect(item.className).toContain('shrink-0');
		expect(item.className).toContain('whitespace-nowrap');
		expect(item.className).toContain('lg:w-full');
	}

	// The footnote has no place on the bar: hidden below `lg`, back
	// from it.
	const footnote = rail?.querySelector<HTMLElement>('.admin-nav__footnote');
	expect(footnote?.className).toContain('hidden');
	expect(footnote?.className).toContain('lg:block');

	unmount(app);
	flushSync();
});

test('the content column owns the gutter main no longer carries', () => {
	const app = mountLayout();
	flushSync();

	const body = document.body.querySelector<HTMLElement>('.admin-body');
	expect(body?.className).toContain('flex-1');
	expect(body?.className).toContain('min-w-0');
	// The narrow gutter is 16px (the bar sits above, the content owns
	// the full width); the 24px gutter returns from `sm` up.
	expect(body?.className).toContain('px-4');
	expect(body?.className).toContain('sm:px-6');
	expect(body?.className).toContain('pt-4');
	// The 48px bottom breathing room.
	expect(body?.className).toContain('pb-12');

	unmount(app);
	flushSync();
});

test('the nav renders the five sections with Machine learning named and Backup inert', () => {
	const app = mountLayout();
	flushSync();

	const nav = document.body.querySelector<HTMLElement>('.admin-nav');
	expect(nav?.getAttribute('aria-label')).toBe('Administration');
	const links = Array.from(nav?.querySelectorAll<HTMLAnchorElement>('a') ?? []);
	expect(links.map((link) => link.textContent?.trim())).toEqual([
		'Users',
		'Instance settings',
		'Machine learning',
		'Jobs'
	]);
	// The backup placeholder stays visible but inert.
	const placeholder = nav?.querySelector<HTMLButtonElement>('button[disabled]');
	expect(placeholder?.textContent?.trim()).toBe('Backup');

	unmount(app);
	flushSync();
});
