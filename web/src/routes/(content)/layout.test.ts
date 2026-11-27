import { createRawSnippet, flushSync, mount, unmount } from 'svelte';
import { beforeEach, expect, test, vi } from 'vitest';
import { initI18n } from '$lib/i18n';
import { goto } from '$app/navigation';
import Layout from './+layout.svelte';

// The content shell's app frame: the h-dvh root pins the top
// bar by layout (no sticky hack), <main> is the frame's one scroll
// container, and the browser's keyboard scrolling follows FOCUS -- a
// body-focused page no longer scrolls once the document itself stops
// scrolling, so the frame keeps the focus on its scroll root
// (tabindex -1 keeps it out of the tab order). $app/navigation is
// mocked because the real router needs a running SvelteKit app; the
// mock captures the afterNavigate callbacks the frame registers. The
// router delivers the MOUNTING navigation only after the route
// renders (bind:this included), so each test fires its navigation
// explicitly after the mount.

const { navigationCallbacks, pageState, connectionState } = vi.hoisted(() => ({
	navigationCallbacks: [] as Array<(navigation: { type: string }) => void>,
	// The route state the layout's topbar-hiding rule reads: the
	// album detail's route id hides the shell topbar (the page
	// owns its chrome there); every other route keeps it.
	pageState: {
		route: { id: '/(content)/timeline' as string | null },
		// The pathname the shell hands the drawer for its selected row.
		url: { pathname: '/timeline' }
	},
	// The offline strip's truth, mocked at the store the strip
	// reads: the layout's pins drive the state directly instead of
	// stubbing an EventSource chain the layout never owns.
	connectionState: {
		status: 'closed' as 'closed' | 'connecting' | 'open' | 'down',
		downSince: null as number | null
	}
}));

vi.mock('$app/navigation', () => ({
	goto: vi.fn(),
	afterNavigate: (callback: (navigation: { type: string }) => void) => {
		navigationCallbacks.push(callback);
	}
}));
vi.mock('$app/state', () => ({ page: pageState }));
vi.mock('$lib/events/connection.svelte', () => ({
	streamStatus: () => connectionState.status,
	streamDownSince: () => connectionState.downSince,
	markStreamConnecting: () => undefined,
	markStreamOpen: () => undefined,
	markStreamDown: () => undefined,
	markStreamClosed: () => undefined
}));

function mountLayout(): ReturnType<typeof mount> {
	return mount(Layout, {
		target: document.body,
		props: {
			data: {},
			params: {},
			children: createRawSnippet(() => ({ render: () => '<p>page body</p>' }))
		}
	});
}

/** Replace main's scrollTop with an observing accessor (jsdom clamps the real one to 0). */
function observeScrollTop(main: HTMLElement): ReturnType<typeof vi.fn> {
	const setter = vi.fn();
	Object.defineProperty(main, 'scrollTop', {
		get: () => 0,
		set: setter,
		configurable: true
	});
	return setter;
}

/** Fire one completed navigation to every registered callback (the router's delivery). */
function navigate(type: string): void {
	for (const callback of [...navigationCallbacks]) {
		callback({ type });
	}
	flushSync();
}

beforeEach(async () => {
	document.body.textContent = '';
	navigationCallbacks.length = 0;
	pageState.route.id = '/(content)/timeline';
	connectionState.status = 'closed';
	connectionState.downSince = null;
	vi.clearAllMocks();
	await initI18n();
});

test('the shell is an h-dvh frame whose one scroller is <main>', () => {
	const app = mountLayout();
	flushSync();

	const shell = document.body.querySelector<HTMLElement>('.shell');
	expect(shell?.className).toContain('h-dvh');
	expect(shell?.className).toContain('overflow-hidden');
	expect(shell?.className).toContain('flex');
	expect(shell?.className).toContain('flex-col');
	// The document-level scrolling frame is gone.
	expect(shell?.className).not.toContain('min-h-screen');

	const main = document.body.querySelector<HTMLElement>('main.shell-main');
	expect(main?.className).toContain('overflow-y-auto');
	expect(main?.className).toContain('flex-1');
	expect(main?.className).toContain('min-h-0');

	// The top bar is pinned by the frame itself: no sticky positioning.
	const topbar = document.body.querySelector<HTMLElement>('.shell-topbar');
	expect(topbar?.className).not.toContain('sticky');
	unmount(app);
	flushSync();
});

test('the frame focuses its scroll root so keyboard scrolling follows it', () => {
	const app = mountLayout();
	flushSync();

	// The mounting navigation (delivered after the render) leaves the
	// focus on the scroll root.
	navigate('enter');
	const main = document.body.querySelector<HTMLElement>('main.shell-main');
	// Out of the tab order (a scroll vehicle, never a focus target),
	// but focusable so Space / PageDown / the arrows scroll it and a
	// click on any non-focusable content keeps the focus there too.
	expect(main?.getAttribute('tabindex')).toBe('-1');
	expect(document.activeElement).toBe(main);

	// A navigation whose focus already sits on a real element (an
	// autofocus field, a persisted link) never steals it: only the
	// body-focused state takes the scroll root.
	const button = document.body.querySelector<HTMLButtonElement>('button[aria-label="Open navigation"]');
	button?.focus();
	navigate('link');
	expect(document.activeElement).toBe(button);
	unmount(app);
	flushSync();
});

test('a push navigation resets the scroll root; a popstate keeps it', () => {
	const app = mountLayout();
	flushSync();
	const main = document.body.querySelector<HTMLElement>('main.shell-main');
	if (main === null) {
		throw new Error('missing main');
	}
	const setter = observeScrollTop(main);
	setter.mockClear();

	// A route entered by a link or a goto starts at the frame's top:
	// SvelteKit's document scroll reset no longer reaches <main>.
	navigate('link');
	expect(setter).toHaveBeenCalledWith(0);
	setter.mockClear();

	// A history navigation keeps the scroll root where the wall left
	// it (the back-from-viewer return: the wall remounts and refetches
	// either way -- nothing restores a stale offset).
	navigate('popstate');
	expect(setter).not.toHaveBeenCalled();
	unmount(app);
	flushSync();
});

test('the top bar hides while a detail route is active (the page owns its chrome)', () => {
	// THE DETAIL ROUTES SHARE ONE RULE: the album, person and place
	// detail each replace the shell's global topbar with their own
	// contextual bar -- while the route is active the shell renders NO
	// topbar (the main region fills the frame), and every other route
	// keeps it. The memory wall keeps the shell bar: a memory opens an
	// overlay over its own page, not a route with its own chrome.
	for (const routeId of ['/(content)/albums/[id]', '/(content)/people/[id]', '/(content)/places/[id]']) {
		pageState.route.id = routeId;
		const detail = mountLayout();
		flushSync();
		expect(document.body.querySelector('.shell-topbar')).toBeNull();
		const detailMain = document.body.querySelector<HTMLElement>('main.shell-main');
		expect(detailMain).not.toBeNull();
		unmount(detail);
		flushSync();
	}

	// Any other route: the topbar is back.
	pageState.route.id = '/(content)/timeline';
	const regular = mountLayout();
	flushSync();
	expect(document.body.querySelector('.shell-topbar')).not.toBeNull();
	unmount(regular);
	flushSync();
});

test('the top bar carries the lucide chrome icons (menu, search, account)', () => {
	const app = mountLayout();
	flushSync();

	// The hamburger: an icon-only button, its accessible name the
	// aria-label, the svg decorative and lucide (the 24-grid/2px
	// round-cap icon language of the brand). It is the NARROW-screen
	// menu: the >= 1280 icon rail takes its place (the same xl step),
	// so the button hides there and the two are never both visible.
	const hamburger = document.body.querySelector<HTMLButtonElement>('button[aria-label="Open navigation"]');
	expect(hamburger?.querySelector('svg.lucide-menu')).not.toBeNull();
	expect(hamburger?.className.split(/\s+/)).toContain('xl:hidden');

	// The search field's leading magnifier: decorative, inside the
	// field's wrap, before the input.
	const search = document.body.querySelector<HTMLInputElement>('input.topbar-search');
	const wrap = search?.closest('.topbar-search-wrap');
	expect(wrap).not.toBeNull();
	const icon = wrap?.querySelector('svg.lucide-search');
	expect(icon).not.toBeNull();
	expect(wrap?.firstElementChild).toBe(icon);

	// The account avatar: an icon-only button with its aria-label.
	const avatar = document.body.querySelector<HTMLButtonElement>('button[aria-label="Account"]');
	expect(avatar?.querySelector('svg.lucide-circle-user')).not.toBeNull();
	unmount(app);
	flushSync();
});

test('the top bar brand is the 40px mark beside the 28px lowercase wordmark (brand §7.1)', () => {
	const app = mountLayout();
	flushSync();

	const topbar = document.body.querySelector<HTMLElement>('.shell-topbar');
	// The bar's height is a decision (66px), pinned so the inherited line
	// box never decides it.
	expect(topbar?.className).toContain('min-h-[66px]');
	expect(topbar?.className).toContain('py-2.5');

	// The brand block is the way home, its accessible name the product's.
	const brand = document.body.querySelector<HTMLAnchorElement>('a.topbar-brand');
	expect(brand?.getAttribute('href')).toBe('/timeline');
	expect(brand?.getAttribute('aria-label')).toBe('lumemor');

	// Two decorative marks (light and dark), both at 40x40: the night face
	// is the SAME colour mark with the pupil turned cream, never the
	// single-colour cream asset (a theme switch changes only the pupil).
	// Decorative -- the link's name carries the product, the images never
	// add a second one.
	const marks = [...document.body.querySelectorAll<HTMLImageElement>('a.topbar-brand img.brand__mark')];
	expect(marks).toHaveLength(2);
	expect(marks[0]?.getAttribute('src')).toBe('/brand/mark-color.svg');
	expect(marks[0]?.className).toContain('dark:hidden');
	expect(marks[1]?.getAttribute('src')).toBe('/brand/mark-color-dark.svg');
	expect(marks[1]?.className).toContain('dark:block');
	for (const mark of marks) {
		expect(mark.className).toContain('h-10');
		expect(mark.className).toContain('w-10');
		expect(mark.getAttribute('alt')).toBe('');
		expect(mark.getAttribute('aria-hidden')).toBe('true');
	}

	// The wordmark stays COPY: the lowercase product name at 28px display
	// bold (no second casing introduced by the asset).
	const word = document.body.querySelector<HTMLElement>('a.topbar-brand .brand__word');
	expect(word?.textContent?.trim()).toBe('lumemor');
	expect(word?.className).toContain('text-[28px]');
	expect(word?.className).toContain('font-display');
	expect(word?.className).toContain('font-bold');

	unmount(app);
	flushSync();
});

test('the icon rail shares the body row with <main> and leaves the layout below xl', () => {
	const app = mountLayout();
	flushSync();

	const shell = document.body.querySelector<HTMLElement>('.shell');
	const body = shell?.querySelector<HTMLElement>('.shell-body');
	expect(body).not.toBeNull();
	// The rail is the body row's FIRST column, in normal flow (a sizing
	// wrapper, not a fixed overlay): the panel inside grows over <main>.
	const wrap = body?.firstElementChild as HTMLElement | null;
	expect(wrap?.className).toContain('shell-rail-wrap');
	expect(wrap?.className).toContain('w-14');
	// The breakpoint contract: the rail exists only at >= 1280 (the xl
	// step), exactly where the hamburger's `xl:hidden` retires it.
	expect(wrap?.className.split(/\s+/)).toContain('hidden');
	expect(wrap?.className.split(/\s+/)).toContain('xl:block');
	const rail = wrap?.querySelector<HTMLElement>('nav.shell-rail[data-rail]');
	expect(rail).not.toBeNull();
	expect(rail?.getAttribute('aria-label')).toBe('Navigation');
	// Eight content destinations, the timeline marked as the current one.
	const links = [...(rail?.querySelectorAll('a.rail__item') ?? [])];
	expect(links).toHaveLength(8);
	expect(rail?.querySelector('a.rail__item[href="/timeline"]')?.getAttribute('aria-current')).toBe('page');
	// <main> stays the row's flex column beside the rail.
	const main = body?.querySelector<HTMLElement>('main.shell-main');
	expect(main?.className).toContain('flex-1');
	expect(wrap?.nextElementSibling).toBe(main);

	unmount(app);
	flushSync();
});

test('the rail stays out of the own-chrome routes and the viewer', () => {
	// The detail routes and the search page replace the shell bar with
	// their own contextual bar, and the viewer is an immersive stage:
	// none of them renders the rail (web IA §1's scope pin).
	for (const routeId of [
		'/(content)/albums/[id]',
		'/(content)/people/[id]',
		'/(content)/places/[id]',
		'/(content)/search',
		'/(content)/a/[id]'
	]) {
		pageState.route.id = routeId;
		const app = mountLayout();
		flushSync();
		expect(document.body.querySelector('.shell-rail'), routeId).toBeNull();
		expect(document.body.querySelector('main.shell-main'), routeId).not.toBeNull();
		unmount(app);
		flushSync();
	}

	// A shell-bar route gets it back.
	pageState.route.id = '/(content)/timeline';
	const regular = mountLayout();
	flushSync();
	expect(document.body.querySelector('.shell-rail')).not.toBeNull();
	unmount(regular);
	flushSync();
});

test('crossing the 1280 step closes an open drawer (the two faces never stand together)', () => {
	// jsdom has no matchMedia; this stub hands the layout a controllable
	// change channel so the resize crossing can be fired by hand.
	const listeners: Array<(event: { matches: boolean }) => void> = [];
	vi.stubGlobal('matchMedia', () => ({
		matches: false,
		media: '(min-width: 80rem)',
		onchange: null,
		addEventListener: (_type: string, callback: (event: { matches: boolean }) => void) => {
			listeners.push(callback);
		},
		removeEventListener: () => undefined,
		dispatchEvent: () => false
	}));
	const app = mountLayout();
	flushSync();

	const hamburger = document.body.querySelector<HTMLButtonElement>('button[aria-label="Open navigation"]');
	hamburger?.click();
	flushSync();
	expect(document.body.querySelector('.drawer__panel')).not.toBeNull();

	// The window grows past 1280: the rail takes the navigation over and
	// the open drawer (the narrow side's face) closes itself.
	for (const listener of listeners) {
		listener({ matches: true });
	}
	flushSync();
	expect(document.body.querySelector('.drawer__panel')).toBeNull();

	unmount(app);
	flushSync();
	vi.unstubAllGlobals();
});

test('the top bar search box navigates to the search page on commit (Enter)', () => {
	const app = mountLayout();
	flushSync();

	// The box rides a search form: typing and committing (Enter)
	// navigates to /search with the typed text as the query -- a
	// navigation trigger, not live search; the search page owns the
	// query state from there.
	const form = document.body.querySelector<HTMLFormElement>('form.topbar-search-wrap');
	expect(form?.getAttribute('role')).toBe('search');
	const box = form?.querySelector<HTMLInputElement>('input.topbar-search');
	if (form === null || box === null) {
		throw new Error('missing topbar search form');
	}

	box!.value = '海边 日落';
	box!.dispatchEvent(new Event('input', { bubbles: true }));
	flushSync();
	form.dispatchEvent(new Event('submit', { bubbles: true, cancelable: true }));

	// The navigation carries the encoded query.
	expect(goto).toHaveBeenCalledWith(`/search?query=${encodeURIComponent('海边 日落')}`);

	// An empty commit lands on the bare search page (the filter
	// browse's own face).
	box!.value = '   ';
	box!.dispatchEvent(new Event('input', { bubbles: true }));
	flushSync();
	form.dispatchEvent(new Event('submit', { bubbles: true, cancelable: true }));
	expect(goto).toHaveBeenLastCalledWith('/search');

	unmount(app);
	flushSync();
});

// --- the offline strip ------------------

test('the offline strip pins above the topbar content and rises only on a dropped connection', () => {
	// The mocked store answers at mount (the live transitions are
	// the component test's own pins, against the real store): each
	// state gets its own mount.
	connectionState.status = 'open';
	const healthy = mountLayout();
	flushSync();
	expect(document.body.querySelector('.offline-strip')).toBeNull();
	unmount(healthy);
	flushSync();

	// The dropped connection rises the yellow band -- and it is the
	// FRAME'S FIRST CHILD, standing above the topbar content (the
	// placement rule: the strip stands above everything the bar carries).
	connectionState.status = 'down';
	connectionState.downSince = Date.now();
	const dropped = mountLayout();
	flushSync();

	const shell = document.body.querySelector<HTMLElement>('.shell');
	if (shell === null) {
		throw new Error('missing shell');
	}
	const strip = document.body.querySelector<HTMLElement>('.offline-strip');
	expect(strip).not.toBeNull();
	expect(strip?.textContent).toContain('Connection lost — reconnecting');
	expect(shell.firstElementChild).toBe(strip);
	expect(shell.firstElementChild?.nextElementSibling?.className).toContain('shell-topbar');

	unmount(dropped);
	flushSync();
});

test('the strip stays pinned above <main> while the album detail hides the topbar', () => {
	// The connection is shell-wide truth, not the topbar's: the
	// album detail route owns its chrome, and the strip still rides
	// the frame's top edge above it.
	pageState.route.id = '/(content)/albums/[id]';
	connectionState.status = 'down';
	connectionState.downSince = Date.now();
	const app = mountLayout();
	flushSync();

	expect(document.body.querySelector('.shell-topbar')).toBeNull();
	const shell = document.body.querySelector<HTMLElement>('.shell');
	expect(shell?.firstElementChild?.className).toContain('offline-strip');
	// The body row (the rail's slot and <main>) follows the strip
	// directly on a route whose own chrome replaced the shell bar.
	const body = shell?.firstElementChild?.nextElementSibling;
	expect(body?.className).toContain('shell-body');
	expect(body?.querySelector('main.shell-main')).not.toBeNull();

	unmount(app);
	flushSync();
});

// --- the `/` focus search and the `?` sheet ----------------------

test('`/` lands the focus on the topbar search box outside editable contexts', () => {
	const app = mountLayout();
	flushSync();
	const box = document.body.querySelector<HTMLInputElement>('input.topbar-search');
	if (box === null) {
		throw new Error('missing topbar search');
	}

	// The stroke focuses the search box and takes its default
	// (Firefox's quick-find would otherwise own it).
	const onWindow = pressShell('/');
	expect(onWindow.defaultPrevented).toBe(true);
	expect(document.activeElement).toBe(box);

	// Typing in a field keeps the stroke: dispatched at the input,
	// the handler never touches it (no preventDefault, no focus
	// theft -- the field's own text owns the key).
	const inField = pressShellOn('/', box);
	expect(inField.defaultPrevented).toBe(false);
	expect(document.activeElement).toBe(box);

	unmount(app);
	flushSync();
});

test('`/` defers to the open layering: the drawer, the account menu and any open dialog', () => {
	// The viewer route: the shell bar is hidden behind the page's
	// fixed surface -- there is no box to focus, the stroke passes
	// through untouched.
	pageState.route.id = '/(content)/a/[id]';
	const viewer = mountLayout();
	flushSync();
	const passes = pressShell('/');
	expect(passes.defaultPrevented).toBe(false);
	unmount(viewer);
	flushSync();

	pageState.route.id = '/(content)/timeline';
	const app = mountLayout();
	flushSync();

	// A dialog is open: it owns the keyboard, the stroke never
	// focuses a box behind it.
	const dialog = document.createElement('div');
	dialog.setAttribute('role', 'dialog');
	document.body.appendChild(dialog);
	const behindDialog = pressShell('/');
	expect(behindDialog.defaultPrevented).toBe(false);
	dialog.remove();

	unmount(app);
	flushSync();
});

test("`/` lands on the search page's own field while the shell bar is hidden", () => {
	// The search route: the page's context bar replaces the shell
	// topbar, and the stroke's promise ("focus the search box")
	// follows the field there.
	pageState.route.id = '/(content)/search';
	const app = mount(Layout, {
		target: document.body,
		props: {
			data: {},
			params: {},
			children: createRawSnippet(() => ({
				render: () => '<input class="search-query" type="search" aria-label="Search" />'
			}))
		}
	});
	flushSync();

	expect(document.body.querySelector('.shell-topbar')).toBeNull();
	const box = document.body.querySelector<HTMLInputElement>('input.search-query');
	if (box === null) {
		throw new Error('missing page search field');
	}
	const onWindow = pressShell('/');
	expect(onWindow.defaultPrevented).toBe(true);
	expect(document.activeElement).toBe(box);

	unmount(app);
	flushSync();
	pageState.route.id = '/(content)/timeline';
});

test('the `?` sheet mounts with the shell and answers the toggle', () => {
	const app = mountLayout();
	flushSync();
	expect(document.body.querySelector('.modal__panel')).toBeNull();

	pressShell('?');
	const sheet = document.body.querySelector<HTMLElement>('.modal__panel[role="dialog"]');
	expect(sheet?.getAttribute('aria-label')).toBe('Keyboard shortcuts');

	pressShell('Escape');
	expect(document.body.querySelector('.modal__panel')).toBeNull();

	unmount(app);
	flushSync();
});

/** Press one key on the window (the shell handler's input). */
function pressShell(key: string): KeyboardEvent {
	const event = new KeyboardEvent('keydown', { key, cancelable: true, bubbles: true });
	window.dispatchEvent(event);
	flushSync();
	return event;
}

/** Press one key targeted at a field (the editable guard's input). */
function pressShellOn(key: string, target: HTMLElement): KeyboardEvent {
	const event = new KeyboardEvent('keydown', { key, cancelable: true, bubbles: true });
	Object.defineProperty(event, 'target', { value: target });
	target.dispatchEvent(event);
	flushSync();
	return event;
}
