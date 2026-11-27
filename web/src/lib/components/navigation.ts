// THE CONTENT SHELL'S NAVIGATION, ONE SOURCE (web IA §1, the 2026-11-27
// rail pin): the drawer and the wide-screen icon rail are two FACES of
// the same list -- the same hrefs, the same icons, the same i18n label
// keys, the same role gate. Drift between them is the failure the pin
// names (one navigation datum for both faces), so neither component may
// carry its own copy: a destination is added or reordered HERE and both
// faces follow.
//
// The list is the eight content sections and NOTHING else: settings is
// not a drawer/rail item (the 2026-11-09 single-home rule -- the account
// dropdown owns it). Below the content list, behind a divider, the
// management surface's door renders for an administrator's session only
// (the identity seam's role arm).
import type { Component } from 'svelte';
import type { SessionRole } from '$lib/auth/session.svelte';
import Images from '@lucide/svelte/icons/images';
import BookImage from '@lucide/svelte/icons/book-image';
import Users from '@lucide/svelte/icons/users';
import MapPin from '@lucide/svelte/icons/map-pin';
import Sparkles from '@lucide/svelte/icons/sparkles';
import Star from '@lucide/svelte/icons/star';
import Archive from '@lucide/svelte/icons/archive';
import Trash2 from '@lucide/svelte/icons/trash-2';
import Shield from '@lucide/svelte/icons/shield';

export type NavItem = {
	/** The i18n label key the row reads its text from. */
	labelKey: string;
	href: string;
	/** Disabled items are future-scope placeholders, not hidden: the
	 * drawer keeps the section visible in an inert state. Every entry is
	 * live today; the rail skips a disabled one (it has no inert face). */
	disabled: boolean;
	/** The leading icon component (decorative, aria-hidden). */
	icon: Component;
	/** The route family the item owns, when it is not simply its href
	 * (the admin door links to its landing but lights up for every
	 * management route). */
	section?: string;
};

/** The eight content sections, in route-table order. */
export const contentNavItems: readonly NavItem[] = [
	{ labelKey: 'nav_timeline', href: '/timeline', disabled: false, icon: Images },
	{ labelKey: 'nav_albums', href: '/albums', disabled: false, icon: BookImage },
	{ labelKey: 'nav_people', href: '/people', disabled: false, icon: Users },
	{ labelKey: 'nav_places', href: '/places', disabled: false, icon: MapPin },
	{ labelKey: 'nav_memories', href: '/memories', disabled: false, icon: Sparkles },
	{ labelKey: 'nav_favorites', href: '/favorites', disabled: false, icon: Star },
	{ labelKey: 'nav_archived', href: '/archived', disabled: false, icon: Archive },
	{ labelKey: 'nav_trash', href: '/trash', disabled: false, icon: Trash2 }
];

/** The admin panel's door: the tool shell's landing (the users page --
 * /admin itself has no index route), lighting up for every /admin route. */
const adminItem: NavItem = {
	labelKey: 'nav_admin',
	href: '/admin/users',
	disabled: false,
	section: '/admin',
	icon: Shield
};

/** The role gate: an administrator's session renders the management
 * door in both faces; every other role (and the signed-out mount) does
 * not. */
export function adminNavItem(role: SessionRole | null): NavItem | null {
	return role === 'admin' ? adminItem : null;
}
