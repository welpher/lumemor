// THE SELECTED-STATE LANGUAGE, AS TWO GROUPS (web IA §1, the 2026-11-30
// owner ruling): AMBIENT is WHERE you are, POINTER is WHAT you are
// acting on. The ambient face is a 3px left bar in the accent plus the
// deep ink and NO ground; the fill follows the hand and appears only on
// hover / keyboard focus. Loudness is colour x area, so the groups carry
// two pointer arms: the rail's 44px chip fills, the drawer's ~200px row
// only tints.
//
// ONE HOME PER GROUP: the ambient bar and ink are painted in theme.css
// against `[aria-current='page']` (a pseudo-element has no utility, and
// one geometry must serve both navs -- see that block), so the ambient
// string here is the row's whole utility arm and stays bare. The pointer
// strings live HERE and every nav takes its own arm, so the drawer and
// the rail cannot drift apart.

/** AMBIENT — the current route's row at rest. Bare on purpose: no fill,
 * no tint. theme.css supplies the 3px bar and the deep ink through
 * `aria-current`, so this string must never gain a ground. */
export const navItemAmbient = 'bg-transparent text-text';

/** POINTER — the rail's 44px chip: it fills with the accent and carries
 * the on-accent ink; pressing deepens the fill. */
export const navPointerChip =
	'hover:bg-accent hover:text-accent-on focus-visible:bg-accent focus-visible:text-accent-on active:bg-accent-strong';

/** POINTER — the drawer's ~200px row: four times the chip's area, so a
 * soft tint and the deep ink instead of a slab. */
export const navPointerRow =
	'hover:bg-accent-soft hover:text-accent-soft-text focus-visible:bg-accent-soft focus-visible:text-accent-soft-text';

/** The rail's idle ink: the soft tier -- the rail is chrome, quieter
 * than the drawer's text rows. The pointer fills either way. */
export const navItemIdleRail = 'bg-transparent text-text-soft';

/** The idle row for the tool shell's sidebar (which keeps a tint before
 * the pointer arrives): the ambient row's bare ground plus the pointer
 * row. */
export const navItemIdle = `bg-transparent text-text ${navPointerRow}`;

/** The tool shell's sidebar keeps the older filled face (the design
 * sample never converted it): an accent mass carrying the on-accent
 * ink, with NO hover arm of its own -- under the pointer it behaves
 * like every other row, and the row's own hover never deepens it. */
export const navItemSelected = 'bg-accent text-accent-on';

// The same two faces for the admin's tab pairs (the face sits on the
// group's own page-coloured track, so the idle ink is the soft tier).
export const tabSelected = 'bg-accent text-accent-on hover:bg-accent-strong';

export const tabIdle = 'bg-transparent text-text-soft hover:bg-accent-soft hover:text-accent-soft-text';

/** Whether `href`'s section owns `pathname`: its own route or any route beneath it. */
export function navItemIsCurrent(pathname: string | undefined, href: string): boolean {
	if (pathname === undefined || pathname === '') {
		return false;
	}
	return pathname === href || pathname.startsWith(href.endsWith('/') ? href : `${href}/`);
}
