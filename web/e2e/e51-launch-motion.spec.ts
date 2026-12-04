// The E51 launch state, walked against the real compose stack
// (scripts/e2e-suite.sh builds the stack, waits for /healthz and runs this
// spec on its own fresh instance; the bootstrap creates the administrator,
// the acceptance-script pattern the other stories use).
//
// THE CLAIMS (brand §5.1, web IA §7.67):
//
//  1. The document alone paints the whole composition -- ground, blank
//     tiles, then the developed mark -- with no bundle at all. The first
//     frame is never a blank page.
//  2. The 900ms shortest beat holds: early data does not skip it.
//  3. The exit is a real 250ms cross-fade, and the node is removed after it.
//  4. Client-side navigation never replays it.
//  5. Reduced motion never shows it at all.
//
// HOW EACH IS MEASURED -- this matters, because "the first frame does not
// flash" is a claim that needs pixels, not an assurance:
//
//  - Claim 1: the bundle's JavaScript is REFUSED (not delayed: module scripts
//    run before DOMContentLoaded, so any later navigation milestone would
//    wait them out). What remains on screen is exactly what the document
//    paints. The frame is screenshotted and decoded back inside the page, and
//    sampled at element centres, so every assertion is about the colours that
//    actually reached the screen.
//  - Claim 3: the fade's computed opacity is sampled every animation frame,
//    so the grading is measured rather than assumed (a mid-fade screenshot is
//    racy; getComputedStyle is not).
//  - Claims 2/4/5: a MutationObserver installed at document_start timestamps
//    every appearance, class flip and removal -- the browser's own clock.

import { expect, test, type Page } from '@playwright/test';

const BASE_URL = 'http://localhost:8244';

const ADMIN_EMAIL = 'e51-e2e@example.com';
const ADMIN_PASSWORD = 'e51-e2e-password';

/** The app's page role on paper (theme.css --color-page -> Paper). */
const PAPER = '#fbf7f2';
/** The four developed inks, in the composition's slot order (t1..t4). */
const INKS = ['#3f2b75', '#5b3fa0', '#f5c518', '#7e63c4'];
/** The wordmark's ink: the text role. */
const TEXT = '#1b2a5b';

/** The block's own lockup metrics (brand §5.1). */
const ICON = 128;
const GAP = 18;
const WORDMARK_HEIGHT = (148 * 803) / 4086;
const LOCKUP_HEIGHT = ICON + GAP + WORDMARK_HEIGHT;

/* ------------------------------------------------------------------ */
/* Pixel measurement                                                    */
/* ------------------------------------------------------------------ */

type Rgb = [number, number, number];

const rgbOf = (hex: string): Rgb => [
	Number.parseInt(hex.slice(1, 3), 16),
	Number.parseInt(hex.slice(3, 5), 16),
	Number.parseInt(hex.slice(5, 7), 16)
];

const distance = (a: Rgb, b: Rgb): number => Math.sqrt((a[0] - b[0]) ** 2 + (a[1] - b[1]) ** 2 + (a[2] - b[2]) ** 2);

/**
 * A screenshot's colours at the named points, decoded inside the page (the
 * test runner has no image decoder, and passing base64 across is cheap).
 */
async function sample(page: Page, points: Record<string, [number, number]>): Promise<Record<string, Rgb>> {
	const shot = (await page.screenshot()).toString('base64');
	return page.evaluate(
		async ({ shot, points }) => {
			const bytes = Uint8Array.from(atob(shot), (char) => char.charCodeAt(0));
			const bitmap = await createImageBitmap(new Blob([bytes], { type: 'image/png' }));
			const canvas = document.createElement('canvas');
			canvas.width = bitmap.width;
			canvas.height = bitmap.height;
			const context = canvas.getContext('2d')!;
			context.drawImage(bitmap, 0, 0);
			const out: Record<string, [number, number, number]> = {};
			for (const [name, [x, y]] of Object.entries(points)) {
				const data = context.getImageData(Math.round(x), Math.round(y), 1, 1).data;
				out[name] = [data[0]!, data[1]!, data[2]!];
			}
			return out;
		},
		{ shot, points }
	);
}

/** The page ground: a corner far from anything the overlay paints. */
const GROUND_POINT: [number, number] = [24, 640];

/** The centre of one element's box (immune to its antialiased edges). */
async function centreOf(page: Page, selector: string): Promise<[number, number]> {
	const box = await page.locator(selector).boundingBox();
	expect(box, `${selector} has a box`).not.toBeNull();
	return [box!.x + box!.width / 2, box!.y + box!.height / 2];
}

/**
 * A grid of sample points across one element's box. Shape centres are fine
 * for a solid fill; a glyph run is not -- the middle of a word can fall in
 * the letter spacing, which is the ground -- so ink is looked for over the
 * whole box instead.
 */
async function gridOf(page: Page, selector: string, columns = 9, rows = 3): Promise<Record<string, [number, number]>> {
	const box = await page.locator(selector).boundingBox();
	expect(box, `${selector} has a box`).not.toBeNull();
	const points: Record<string, [number, number]> = {};
	for (let column = 0; column < columns; column++) {
		for (let row = 0; row < rows; row++) {
			points[`${column}:${row}`] = [
				box!.x + ((column + 0.5) / columns) * box!.width,
				box!.y + ((row + 0.5) / rows) * box!.height
			];
		}
	}
	return points;
}

/** The closest of a set of sampled colours to a target. */
function closest(colours: Rgb[], target: Rgb): number {
	return Math.min(...colours.map((colour) => distance(colour, target)));
}

/* ------------------------------------------------------------------ */
/* The launch trace                                                     */
/* ------------------------------------------------------------------ */

type LaunchStep = { at: number; what: string };

type LaunchTrace = {
	steps: LaunchStep[];
	overlayAdds: number;
	overlayRemoves: number;
	develop?: { names: string[]; durations: string[] };
	contentFrame?: number;
};

type TraceWindow = Window & { __launchTrace: LaunchTrace };

async function traceLaunch(page: Page): Promise<void> {
	await page.addInitScript(() => {
		const trace: LaunchTrace = { steps: [], overlayAdds: 0, overlayRemoves: 0 };
		(window as unknown as TraceWindow).__launchTrace = trace;
		const step = (what: string) => trace.steps.push({ at: performance.now(), what });
		step('init');

		const hook = (node: Element): void => {
			step('overlay-added');
			new MutationObserver(() => {
				if (node.classList.contains('is-running') && !trace.develop) {
					step('develop-start');
					const inks = [...node.querySelectorAll('.lumemor-splash__ink')];
					trace.develop = {
						names: inks.map((ink) => getComputedStyle(ink).animationName),
						durations: inks.map((ink) => getComputedStyle(ink).animationDuration)
					};
				}
				if (node.classList.contains('is-done')) step('fade-start');
				if (node.classList.contains('is-slow')) step('slow-line');
			}).observe(node, { attributes: true, attributeFilter: ['class'] });
		};

		// The document observer sees the overlay arrive (the parser building
		// it) and leave (the inline script's removal / the fade's).
		new MutationObserver((records) => {
			for (const record of records) {
				for (const node of record.addedNodes) {
					if (node.nodeType === 1 && (node as Element).id === 'lumemor-splash') {
						trace.overlayAdds += 1;
						hook(node as Element);
					}
				}
				for (const node of record.removedNodes) {
					if (node.nodeType === 1 && (node as Element).id === 'lumemor-splash') {
						trace.overlayRemoves += 1;
						step('overlay-removed');
					}
				}
			}
		}).observe(document, { childList: true, subtree: true });

		requestAnimationFrame(() => step('first-rAF'));

		// The hand-over's other half: the first frame the app's own content
		// exists in the DOM.
		const watchContent = () => {
			const root = document.getElementById('app');
			if (root && root.childElementCount > 0) {
				trace.contentFrame = performance.now();
				step('content-painted');
				return;
			}
			requestAnimationFrame(watchContent);
		};
		requestAnimationFrame(watchContent);
	});
}

const at = (trace: LaunchTrace, what: string): number | undefined =>
	trace.steps.find((entry) => entry.what === what)?.at;

const traceOf = (page: Page) => page.evaluate(() => (window as unknown as TraceWindow).__launchTrace);

async function settledTrace(page: Page): Promise<LaunchTrace> {
	await expect(page.locator('#lumemor-splash')).toHaveCount(0);
	const trace = await traceOf(page);
	expect(trace, 'the init script recorded a trace').toBeTruthy();
	return trace;
}

test.beforeAll(async ({ playwright }) => {
	// The first-run administrator, through the setup API; the sign-in test
	// below goes through the form. Each spec owns its stack lifetime, so on a
	// fresh stack this creates the account. A 409 means it already exists (a
	// re-run of the hook against the same lifetime) -- which is only
	// acceptable once proven to be OUR account, never a silent pass.
	const api = await playwright.request.newContext({ baseURL: BASE_URL });
	const setup = await api.post('/api/v1/server/setup/admin', {
		data: { name: 'E51 E2E', email: ADMIN_EMAIL, password: ADMIN_PASSWORD }
	});
	expect([200, 409], `setup answered ${setup.status()}`).toContain(setup.status());
	if (setup.status() === 409) {
		const login = await api.post('/api/v1/auth/login', {
			data: { email: ADMIN_EMAIL, password: ADMIN_PASSWORD }
		});
		expect(login.status(), 'the existing administrator is ours').toBe(200);
	}
	await api.dispose();
});

test('the document alone paints the whole composition: never a blank page', async ({ page }) => {
	// Refuse the bundle: what remains is exactly what the document paints --
	// the overlay's markup and its inline critical CSS. This is the frame the
	// "no flash" claim is about, so it is measured in pixels.
	await page.route('**/*.js', (route) => route.abort());
	await traceLaunch(page);
	await page.goto('/login', { waitUntil: 'commit' });
	await expect(page.locator('#lumemor-splash')).toBeVisible();

	// The app never rendered (its bundle was refused): any pixel on screen
	// belongs to the document.
	await expect(page.getByRole('heading', { level: 1, name: 'Sign in', exact: true })).toHaveCount(0);

	// THE EARLIEST FRAME. Sampled as soon as the overlay exists, while the
	// develop is still opening out. What matters for the flash: nothing is
	// the browser's white, and the ground is the app's own page role.
	const early = await sample(page, {
		ground: GROUND_POINT,
		tile1: await centreOf(page, '#lumemor-splash .t1'),
		tile3: await centreOf(page, '#lumemor-splash .t3')
	});
	expect(distance(early.ground!, [255, 255, 255]), 'the ground is not the UA white').toBeGreaterThan(6);
	expect(distance(early.ground!, rgbOf(PAPER)), 'the ground is the page role').toBeLessThan(6);
	for (const [name, value] of Object.entries(early)) {
		if (name === 'ground') continue;
		expect(distance(value, [255, 255, 255]), `${name} is painted`).toBeGreaterThan(6);
	}

	// THE SETTLED MARK, still document-only: the develop completes and holds,
	// because no bundle will ever report its content. This is the slow boot's
	// shape too -- the mark stays put, nothing loops.
	await page.waitForTimeout(1600);
	const settled = await sample(page, {
		tile1: await centreOf(page, '#lumemor-splash .t1'),
		tile2: await centreOf(page, '#lumemor-splash .t2'),
		tile3: await centreOf(page, '#lumemor-splash .t3'),
		tile4: await centreOf(page, '#lumemor-splash .t4')
	});
	(['tile1', 'tile2', 'tile3', 'tile4'] as const).forEach((tile, index) => {
		expect(distance(settled[tile]!, rgbOf(INKS[index]!)), `${tile} is its asset colour`).toBeLessThan(12);
	});
	// The gold tile is the gold.
	expect(distance(settled.tile3!, rgbOf('#f5c518')), 'the gold tile is gold').toBeLessThan(12);
	// The wordmark has risen: its box carries glyph ink (the text role), which
	// it did not while it was still transparent.
	const wordPixels = Object.values(
		await sample(page, await gridOf(page, '#lumemor-splash .lumemor-splash__word', 13, 3))
	);
	expect(closest(wordPixels, rgbOf(TEXT)), 'the wordmark is the text ink').toBeLessThan(40);

	// THE GEOMETRY: the lockup is the block's own box, centred -- the same box
	// the native launch screens centre, so the hand-over moves nothing.
	const mark = await page.locator('#lumemor-splash .lumemor-splash__mark').boundingBox();
	expect(mark!.width).toBeCloseTo(ICON, 0);
	expect(mark!.height).toBeCloseTo(ICON, 0);
	const viewport = page.viewportSize()!;
	expect(mark!.x + mark!.width / 2).toBeCloseTo(viewport.width / 2, 0);
	// The lockup (icon + gap + wordmark) is centred as one box, so the mark's
	// centre sits above the viewport's by half the wordmark's worth.
	expect(mark!.y + LOCKUP_HEIGHT / 2).toBeCloseTo(viewport.height / 2, 0);
});

test('the develop runs, the beat holds, and the exit is a real fade', async ({ page }) => {
	await traceLaunch(page);
	await page.goto('/login?redirectTo=%2Ftimeline');

	// A frame on the settled mark, before the exit: the tiles are developed
	// here, which is what the hand-over has to take away. The tile's centre
	// is read on the settled mark and reused after the exit.
	await page.waitForFunction(() => document.getElementById('lumemor-splash')?.classList.contains('is-running'));
	await page.waitForTimeout(700);
	const tilePoint = await centreOf(page, '#lumemor-splash .t1');
	const held = await sample(page, { tile: tilePoint, ground: GROUND_POINT });
	// The develop really developed this tile: the identity's violet, not the
	// blank paper it started as.
	expect(distance(held.tile!, rgbOf('#3f2b75'))).toBeLessThan(12);

	// The exit's grading, measured on the computed opacity every animation
	// frame: a 250ms cross-fade passes through intermediate values, and a
	// display:none jump cannot.
	const opacities = await page.evaluate(
		() =>
			new Promise<number[]>((resolve) => {
				const node = document.getElementById('lumemor-splash')!;
				const samples: number[] = [];
				const tick = () => {
					samples.push(Number(getComputedStyle(node).opacity));
					if (node.isConnected && samples.length < 40) requestAnimationFrame(tick);
					else resolve(samples);
				};
				const wait = () => {
					if (node.classList.contains('is-done')) requestAnimationFrame(tick);
					else requestAnimationFrame(wait);
				};
				requestAnimationFrame(wait);
			})
	);

	const trace = await settledTrace(page);

	// The develop is the specimen's animation, not a second timeline: four
	// ink layers on the develop keyframes, the gold one 600ms.
	expect(trace.develop, 'the develop ran').toBeDefined();
	expect(trace.develop!.names).toEqual(Array(4).fill('lumemor-splash-develop'));
	expect(trace.develop!.durations.filter((value) => value === '0.6s')).toHaveLength(1);
	expect(trace.develop!.durations.filter((value) => value === '0.52s')).toHaveLength(3);

	// The shortest beat: the fade begins no earlier than 900ms after the
	// develop starts, even though the login page's data was ready long before
	// (early data does not skip the beat).
	const fadeStart = at(trace, 'fade-start')!;
	const developStart = at(trace, 'develop-start')!;
	expect(fadeStart - developStart, 'the 900ms beat holds').toBeGreaterThanOrEqual(895);
	expect(fadeStart, 'the fade waits for the content frame too').toBeGreaterThanOrEqual(trace.contentFrame!);

	// The node survives the fade, then is removed.
	const removed = at(trace, 'overlay-removed')!;
	expect(removed - fadeStart, 'the node survives the 250ms fade').toBeGreaterThanOrEqual(240);
	expect(removed - fadeStart, 'and is gone shortly after it').toBeLessThan(700);

	// The fade is graded, monotone, and starts from (near) opaque. The first
	// sample lands a frame or two into the transition, so the bar is a frame's
	// worth of easing below 1, not exactly 1.
	expect(opacities[0]!, 'the fade starts opaque').toBeGreaterThan(0.8);
	expect(Math.max(...opacities), 'it never overshoots').toBeLessThanOrEqual(1);
	expect(Math.min(...opacities), 'and reaches transparent').toBeLessThan(0.1);
	expect(
		opacities.filter((value) => value > 0.02 && value < 0.98).length,
		'intermediate frames'
	).toBeGreaterThanOrEqual(3);
	for (let index = 1; index < opacities.length; index++) {
		expect(opacities[index]!, 'the fade never climbs back').toBeLessThanOrEqual(opacities[index - 1]! + 0.001);
	}

	// The settled frame lost the mark: that pixel now belongs to whatever the
	// route painted (the login face's own paper), never to the developed ink.
	// "What replaced it" is the route's business; the hand-over's claim is
	// only that the launch mark is gone and its slot was re-painted.
	const after = await sample(page, { tile: tilePoint });
	expect(distance(after.tile!, rgbOf('#3f2b75')), 'the tile ink is gone').toBeGreaterThan(30);
	expect(distance(held.tile!, after.tile!), 'the hand-over took the mark away').toBeGreaterThan(30);

	// No waiting line on a fast boot; the overlay mounted and unmounted once.
	expect(at(trace, 'slow-line')).toBeUndefined();
	expect(trace.overlayAdds).toBe(1);
	expect(trace.overlayRemoves).toBe(1);
});

test('client-side navigation never replays the launch state', async ({ page }) => {
	await traceLaunch(page);
	await page.goto('/login?redirectTo=%2Ftimeline');
	await page.getByLabel('Email').fill(ADMIN_EMAIL);
	await page.getByLabel('Password').fill(ADMIN_PASSWORD);
	await page.getByRole('button', { name: 'Sign in', exact: true }).click();
	await expect(page).toHaveURL(/\/timeline$/);
	await settledTrace(page);

	// One in-app navigation through the shell's own link (the icon rail at
	// the default 1280 viewport). The document is never re-parsed, so the
	// overlay cannot come back -- and the add count is the machine's answer.
	await page.locator('a[href="/albums"]').first().click();
	await expect(page).toHaveURL(/\/albums$/);

	const trace = await traceOf(page);
	expect(trace.overlayAdds, 'the overlay mounted exactly once for the session').toBe(1);
	expect(trace.steps.filter((entry) => entry.what === 'overlay-added')).toHaveLength(1);
	await expect(page.locator('#lumemor-splash')).toHaveCount(0);
	// The document really did not reload: the init script's first step
	// appears once.
	expect(trace.steps.filter((entry) => entry.what === 'init')).toHaveLength(1);
});

test('a slow boot settles on the mark and shows the waiting line once', async ({ page }) => {
	// The session probe is the boot path's one network call; parking it keeps
	// the app from ever committing its first route frame -- exactly the "data
	// is late" case. The develop must finish, then hold, with the one line
	// appearing at 2500ms.
	await traceLaunch(page);
	await page.route('**/api/v1/auth/sessions', async (route) => {
		await new Promise((resolve) => setTimeout(resolve, 6000));
		await route.continue();
	});
	await page.goto('/login', { waitUntil: 'commit' });

	const line = page.locator('#lumemor-splash [data-launch-status]');
	// The text is filled at boot (invisible until now); its APPEARANCE is
	// the opacity reaching 1, which is what the 2500ms governs.
	await expect(line).toHaveText('Loading…', { timeout: 6000 });
	await expect.poll(() => line.evaluate((node) => getComputedStyle(node).opacity), { timeout: 6000 }).toBe('1');

	// The waiting face is exactly this line: no progressbar, no spinner.
	await expect(page.locator('#lumemor-splash [role="progressbar"], #lumemor-splash [class*="spinner"]')).toHaveCount(
		0
	);

	// It is the text-faint role at 13px, per the spec.
	const style = await line.evaluate((node) => {
		const computed = getComputedStyle(node);
		return { size: computed.fontSize, colour: computed.color };
	});
	expect(style.size).toBe('13px');
	expect(style.colour, 'text-faint on paper').toBe('rgb(120, 112, 95)');

	const trace = await traceOf(page);
	expect(trace.steps.filter((entry) => entry.what === 'develop-start')).toHaveLength(1);
	expect(trace.steps.filter((entry) => entry.what === 'slow-line')).toHaveLength(1);
	expect(at(trace, 'slow-line')! - at(trace, 'develop-start')!).toBeGreaterThanOrEqual(2490);
});

test.describe('reduced motion', () => {
	test.use({ reducedMotion: 'reduce' });

	test('skips the launch state entirely instead of shortening it', async ({ page }) => {
		await traceLaunch(page);
		await page.goto('/login?redirectTo=%2Ftimeline');
		const trace = await settledTrace(page);

		// The removal beats the first animation frame, so the node could
		// never have painted.
		expect(trace.overlayRemoves, 'the node was removed').toBe(1);
		expect(at(trace, 'overlay-removed')!, 'removed before the first frame').toBeLessThanOrEqual(
			at(trace, 'first-rAF')!
		);
		// Straight to content, not a shortened dance.
		expect(at(trace, 'develop-start'), 'no develop ran').toBeUndefined();
		expect(at(trace, 'fade-start'), 'no fade ran').toBeUndefined();
		await expect(page.getByRole('heading', { level: 1, name: 'Sign in', exact: true })).toBeVisible();
	});
});
