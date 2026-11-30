import { expect, test } from 'vitest';
import {
	navItemAmbient,
	navItemIdle,
	navItemIdleRail,
	navItemIsCurrent,
	navItemSelected,
	navPointerChip,
	navPointerRow,
	tabIdle,
	tabSelected
} from './selectedState';

// THE SELECTED LANGUAGE C (web IA §1, the 2026-11-30 owner ruling): the
// ambient state is WHERE you are -- the 3px bar and the deep ink, no
// ground -- and the FILL belongs to the pointer. These strings are the
// two groups' utility arms (the bar itself is painted in theme.css and
// pinned by the rail contract); the point of the split is that the
// drawer and the rail take their own pointer arm from ONE module.

test('the ambient row is bare: no ground, no tint of its own', () => {
	expect(navItemAmbient).toContain('bg-transparent');
	// A ground here would be the pre-C filled block: quiet is the point.
	for (const ground of ['bg-accent ', 'bg-accent-soft', 'hover:bg-accent', 'focus-visible:bg-accent']) {
		expect(navItemAmbient, `the ambient arm carries no ${ground.trim()}`).not.toContain(ground.trim());
	}
});

test('the rail chip fills on the pointer and deepens while pressed', () => {
	expect(navPointerChip).toContain('hover:bg-accent');
	expect(navPointerChip).toContain('hover:text-accent-on');
	expect(navPointerChip).toContain('focus-visible:bg-accent');
	expect(navPointerChip).toContain('focus-visible:text-accent-on');
	expect(navPointerChip).toContain('active:bg-accent-strong');
	// The chip is 44px: no soft tint arm (that is the drawer's, below).
	expect(navPointerChip).not.toContain('accent-soft');
});

test('the drawer row tints on the pointer instead of filling (4x the area)', () => {
	expect(navPointerRow).toContain('hover:bg-accent-soft');
	expect(navPointerRow).toContain('hover:text-accent-soft-text');
	expect(navPointerRow).toContain('focus-visible:bg-accent-soft');
	// No slab at 200px: the accent FILL belongs to the rail's chip.
	expect(navPointerRow).not.toMatch(/hover:bg-accent(?!-)/);
	expect(navPointerRow).not.toContain('text-accent-on');
});

test('each nav takes its own arm from this one module', () => {
	// The rail's idle ink is the soft tier; the drawer's is the plain one.
	expect(navItemIdleRail).toContain('text-text-soft');
	expect(navItemIdle).toContain('text-text');
	expect(navItemIdle).toContain('hover:bg-accent-soft');
	expect(navItemIdle).not.toContain('bg-accent ');
});

test('the tool shell keeps its filled face but never deepens on its own hover', () => {
	expect(navItemSelected).toContain('bg-accent');
	expect(navItemSelected).toContain('text-accent-on');
	// Language C removed the hover arm: the selected row behaves like every
	// other row under the hand (the old hover:bg-accent-strong is gone).
	expect(navItemSelected).not.toContain('hover:bg-accent-strong');
	expect(navItemSelected.split(/\s+/)).not.toContain('bg-transparent');
	expect(navItemSelected.split(/\s+/)).not.toContain('text-text');
});

test('the tab faces carry the same exclusive pair', () => {
	expect(tabSelected).toContain('bg-accent');
	expect(tabSelected).toContain('text-accent-on');
	expect(tabSelected.split(/\s+/)).not.toContain('bg-transparent');
	expect(tabSelected.split(/\s+/)).not.toContain('text-text-soft');
	expect(tabIdle).toContain('bg-transparent');
	expect(tabIdle).toContain('text-text-soft');
	expect(tabIdle).toContain('hover:bg-accent-soft');
});

test('a section owns its own route and every route beneath it', () => {
	expect(navItemIsCurrent('/timeline', '/timeline')).toBe(true);
	expect(navItemIsCurrent('/albums', '/albums')).toBe(true);
	expect(navItemIsCurrent('/albums/6f9c2d18', '/albums')).toBe(true);
	expect(navItemIsCurrent('/people/unnamed', '/people')).toBe(true);
	expect(navItemIsCurrent('/people/6f9c2d18', '/people')).toBe(true);
	expect(navItemIsCurrent('/places/6f9c2d18', '/places')).toBe(true);
	expect(navItemIsCurrent('/admin/jobs', '/admin')).toBe(true);
});

test('a sibling route and a bare prefix never claim the section', () => {
	expect(navItemIsCurrent('/timeline', '/albums')).toBe(false);
	expect(navItemIsCurrent('/people', '/places')).toBe(false);
	// `/peoplefoo` is not under `/people`: the boundary is the slash.
	expect(navItemIsCurrent('/peoplefoo', '/people')).toBe(false);
	// The drawer's row for the timeline is exact, not the whole app.
	expect(navItemIsCurrent('/settings', '/timeline')).toBe(false);
	// An unset path (the test mount) selects nothing.
	expect(navItemIsCurrent(undefined, '/timeline')).toBe(false);
	expect(navItemIsCurrent('', '/timeline')).toBe(false);
});
