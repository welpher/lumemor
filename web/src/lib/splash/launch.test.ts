import { readFileSync } from 'node:fs';
import { join } from 'node:path';
import { describe, expect, test } from 'vitest';

// The launch state's contract with its design sources (brand §5.1, web IA
// §7.67).
//
// app.html is the one file the app cannot import: the overlay has to paint
// before the bundle, so its markup, its critical CSS and its colours are
// literals in the shell. That makes drift invisible to every other test --
// a theme change or a re-timed specimen would leave a stale copy in the
// first frame. This file reads app.html as text and pins each literal to
// the source it mirrors:
//
//   - the grounds, the ink and the waiting line to theme.css's roles,
//   - the four tile fills to the identity's own asset colours,
//   - the blank tile to the specimen's color-mix of text over page,
//   - the geometry and the timeline to brand §5.1's constants.

const webRoot = join(import.meta.dirname, '..', '..', '..');
const appHtml = readFileSync(join(webRoot, 'src', 'app.html'), 'utf8');
const themeCss = readFileSync(join(webRoot, 'src', 'lib', 'theme', 'theme.css'), 'utf8');

/* ------------------------------------------------------------------ */
/* A tiny, comment-aware CSS reader (enough for both files' shapes).  */
/* ------------------------------------------------------------------ */

/** Strip CSS comments (they carry braces and semicolons of their own). */
function stripComments(source: string): string {
	return source.replace(/\/\*[\s\S]*?\*\//g, '');
}

/**
 * The declaration body of the rule whose selector list contains
 * `selector`, searched inside `source` (already comment-stripped).
 */
function bodyOf(source: string, selector: string): string {
	const escaped = selector.replace(/[.*+?^${}()|[\]\\]/g, '\\$&');
	// The selector may stand alone or be one arm of a comma list, so the
	// match must start where no identifier character precedes it.
	const anchor = new RegExp(`(?:^|[^a-zA-Z0-9_-])${escaped}\\s*[,{]`).exec(stripComments(source));
	expect(anchor, `${selector} is declared`).not.toBeNull();
	const text = stripComments(source);
	const open = text.indexOf('{', anchor!.index);
	let depth = 0;
	for (let index = open; index < text.length; index++) {
		if (text[index] === '{') depth++;
		if (text[index] === '}') {
			depth--;
			if (depth === 0) return text.slice(open + 1, index);
		}
	}
	throw new Error(`${selector} never closes`);
}

/** Every custom property a body declares, as a name -> value map. */
function properties(body: string): Map<string, string> {
	const tokens = new Map<string, string>();
	for (const match of body.matchAll(/(--[a-z0-9-]+):\s*([^;]+);/g)) {
		tokens.set(match[1]!, match[2]!.trim());
	}
	return tokens;
}

/** The one declared value of `property` in a body (last one wins, as in CSS). */
function declaration(body: string, property: string): string {
	const parts = body
		.split(';')
		.map((part) => part.trim())
		.filter((part) => part !== '');
	const match = parts.reverse().find((part) => part.startsWith(`${property}:`));
	expect(match, `${property} is declared`).toBeDefined();
	return match!
		.slice(property.length + 1)
		.trim()
		.toLowerCase();
}

/* ------------------------------------------------------------------ */
/* theme.css's three scopes.                                           */
/* ------------------------------------------------------------------ */

// The raw palette (@theme), the light roles (:root) and the dark roles
// (the .dark class flips them at runtime). Comments are stripped once, up
// front, so the blocks read cleanly.
const strippedTheme = stripComments(themeCss);
const palette = properties(bodyOf(strippedTheme, '@theme'));
const lightRoles = properties(bodyOf(strippedTheme, ':root'));
const darkRoles = properties(bodyOf(strippedTheme, 'html.dark'));

/** Resolve a role or palette token to a literal, following var() hops. */
function literal(scopes: Map<string, string>[], name: string): string {
	for (const scope of scopes) {
		const value = scope.get(`--${name}`);
		if (value === undefined) continue;
		const alias = /^var\((--[a-z0-9-]+)\)$/.exec(value);
		return alias ? literal(scopes, alias[1]!.slice(2)) : value.toLowerCase();
	}
	throw new Error(`theme.css does not declare --${name}`);
}

const lightScope = [lightRoles, palette];
const darkScope = [darkRoles, lightRoles, palette];

const page = literal(lightScope, 'color-page');
const pageDark = literal(darkScope, 'color-page');
const text = literal(lightScope, 'color-text');
const textDark = literal(darkScope, 'color-text');

/** `color-mix(in srgb, a weight, b)` over two opaque hex colours. */
function mix(hexA: string, hexB: string, weight: number): string {
	const channels = (hex: string): number[] => [
		Number.parseInt(hex.slice(1, 3), 16),
		Number.parseInt(hex.slice(3, 5), 16),
		Number.parseInt(hex.slice(5, 7), 16)
	];
	const a = channels(hexA);
	const b = channels(hexB);
	const mixed = a.map((channel, index) => Math.round(channel * weight + b[index]! * (1 - weight)));
	return `#${mixed.map((value) => value.toString(16).padStart(2, '0')).join('')}`;
}

/** The fills of one identity asset, in document order (t1, t2, t3, t4). */
function assetFills(file: string): string[] {
	const svg = readFileSync(join(webRoot, 'static', 'brand', file), 'utf8');
	return [...svg.matchAll(/fill="(#[0-9a-fA-F]{6})"/g)].map((match) => match[1]!.toLowerCase());
}

/** One rule of app.html's critical CSS. */
function rule(selector: string): string {
	return bodyOf(appHtml, selector);
}

describe('app.html paints the launch state before the bundle', () => {
	test('the overlay markup and its critical CSS precede the SvelteKit head', () => {
		// The order is the mechanism: a stylesheet link or a head-inserted
		// style would wait for the bundle; only markup and an inline <style>
		// parsed with the document paint on the first frame.
		const styleAt = appHtml.indexOf('THE LAUNCH OVERLAY');
		const headAt = appHtml.indexOf('%sveltekit.head%');
		const overlayAt = appHtml.indexOf('id="lumemor-splash"');
		expect(styleAt).toBeGreaterThan(-1);
		expect(headAt).toBeGreaterThan(styleAt);
		expect(overlayAt).toBeGreaterThan(headAt);
	});

	test('the four tile fills are the identity assets, in slot order', () => {
		const lightFills = assetFills('mark-on-light.svg');
		const darkFills = assetFills('mark-on-dark.svg');
		expect(lightFills).toHaveLength(4);
		expect(darkFills).toHaveLength(4);

		// The light theme: every slot takes its asset fill verbatim.
		['t1', 't2', 't3', 't4'].forEach((slot, slotIndex) => {
			expect(declaration(rule(`.${slot} > .lumemor-splash__ink`), 'background')).toBe(lightFills[slotIndex]);
		});

		// The dark theme: t1 and t4 share the cream fill, t2 the gold-200
		// fill, and the gold tile is the same gold in both faces.
		expect(declaration(rule('html.dark .t1 > .lumemor-splash__ink'), 'background')).toBe(darkFills[0]);
		expect(declaration(rule('html.dark .t4 > .lumemor-splash__ink'), 'background')).toBe(darkFills[0]);
		expect(darkFills[3]).toBe(darkFills[0]);
		expect(declaration(rule('html.dark .t2 > .lumemor-splash__ink'), 'background')).toBe(darkFills[1]);
		expect(darkFills[2]).toBe(lightFills[2]);
	});

	test('the ground is the page role and the wordmark ink is the text role', () => {
		expect(declaration(rule('#lumemor-splash'), 'background')).toBe(page);
		expect(declaration(rule('html.dark #lumemor-splash'), 'background')).toBe(pageDark);
		// The pre-bundle ground on <html>/<body> guards the corners the
		// overlay's own box does not cover while the bundle CSS is absent.
		expect(declaration(rule('html,\n\t\t\tbody'), 'background')).toBe(page);
		expect(declaration(rule('html.dark,\n\t\t\thtml.dark body'), 'background')).toBe(pageDark);

		expect(declaration(rule('.lumemor-splash__word'), 'color')).toBe(text);
		expect(declaration(rule('html.dark .lumemor-splash__word'), 'color')).toBe(textDark);
	});

	test('the blank tile is the specimen mix of text over page, per theme', () => {
		// The specimen paints the blank paper as
		// `color-mix(in srgb, var(--color-text) 8%, var(--color-page))`;
		// a pre-paint stylesheet cannot rely on color-mix support, so the
		// literal must be that mix's own arithmetic -- in both faces.
		expect(declaration(rule('.lumemor-splash__tile'), 'background')).toBe(mix(text, page, 0.08));
		expect(declaration(rule('html.dark .lumemor-splash__tile'), 'background')).toBe(mix(textDark, pageDark, 0.08));
	});

	test('the waiting line wears the text-faint role at 13px', () => {
		expect(declaration(rule('.lumemor-splash__status'), 'font-size')).toBe('13px');
		// Light: text-faint aliases the muted token directly.
		expect(literal(lightScope, 'color-text-faint')).toBe(literal(lightScope, 'color-muted'));
		expect(declaration(rule('.lumemor-splash__status'), 'color')).toBe(literal(lightScope, 'color-text-faint'));
		// Dark: text-faint is the cream token at 60%, which a pre-paint
		// style cannot reach through the role -- the literal is that mix.
		expect(literal(darkScope, 'color-cream-text')).toBe('#f5efe2');
		expect(declaration(rule('html.dark .lumemor-splash__status'), 'color')).toBe('rgb(245 239 226 / 0.6)');
	});
});

describe('app.html carries the block timeline, not a second one', () => {
	test('the develop staggers 0/80/160/280 and the gold tile runs 600ms', () => {
		expect(declaration(rule('.lumemor-splash__tile.t1'), '--launch-delay')).toBe('0ms');
		expect(declaration(rule('.lumemor-splash__tile.t2'), '--launch-delay')).toBe('80ms');
		expect(declaration(rule('.lumemor-splash__tile.t4'), '--launch-delay')).toBe('160ms');
		expect(declaration(rule('.lumemor-splash__tile.t3'), '--launch-delay')).toBe('280ms');

		const develop = rule('#lumemor-splash.is-running .lumemor-splash__ink');
		expect(declaration(develop, 'animation')).toContain('520ms');
		expect(declaration(develop, 'animation-delay')).toBe('var(--launch-delay)');
		expect(declaration(rule('#lumemor-splash.is-running .t3 > .lumemor-splash__ink'), 'animation-duration')).toBe(
			'600ms'
		);
	});

	test('the wordmark rises 280ms after a 620ms hold', () => {
		const word = rule('#lumemor-splash.is-running .lumemor-splash__word');
		expect(declaration(word, 'animation')).toContain('280ms');
		expect(declaration(word, 'animation')).toContain('620ms');
	});

	test('the exit, the beat and the waiting line are the pinned milliseconds', () => {
		expect(declaration(rule('#lumemor-splash'), 'transition')).toBe('opacity 250ms ease-out');
		expect(appHtml).toContain('var BEAT = 900;');
		expect(appHtml).toContain('var FADE = 250;');
		expect(appHtml).toContain('var SLOW = 2500;');
		// The fade removes the node instead of leaving a display:none jump.
		expect(appHtml).toContain('node.remove();');
	});

	test('the composition is the launch lockup, not the vertical one', () => {
		// 128 icon / 148 wordmark width / 18 gap, as brand §5.1 states them
		// (the launch lockup's own composition).
		expect(declaration(rule('.lumemor-splash__mark'), 'width')).toBe('clamp(104px, 24vw, 128px)');
		expect(declaration(rule('.lumemor-splash__word'), 'width')).toBe('clamp(122px, 28vw, 148px)');
		expect(declaration(rule('.lumemor-splash__lockup'), 'gap')).toBe('18px');

		// The four tile boxes, in the specimen's percentages.
		expect(declaration(rule('.lumemor-splash__tile.t1'), 'width')).toBe('40.565%');
		expect(declaration(rule('.lumemor-splash__tile.t1'), 'height')).toBe('33.052%');
		expect(declaration(rule('.lumemor-splash__tile.t2'), 'left')).toBe('57.512%');
		expect(declaration(rule('.lumemor-splash__tile.t2'), 'width')).toBe('31.55%');
		expect(declaration(rule('.lumemor-splash__tile.t3'), 'top')).toBe('50%');
		expect(declaration(rule('.lumemor-splash__tile.t3'), 'height')).toBe('40.565%');
		expect(declaration(rule('.lumemor-splash__tile.t4'), 'width')).toBe('31.55%');
	});
});

describe('app.html mounts the overlay on a cold load only', () => {
	test('the overlay is markup outside the router, not a component', () => {
		// A component would re-mount on every client-side navigation. The
		// overlay is a body-level node parsed once with the document.
		expect(appHtml).toContain('<div id="lumemor-splash" aria-hidden="true">');
		expect(appHtml).not.toContain('<script type="module"');
	});

	test('reduced motion never shows it, and no-JS pages are not trapped', () => {
		expect(appHtml).toMatch(/@media \(prefers-reduced-motion: reduce\) \{\s*#lumemor-splash \{\s*display: none;/);
		// The inline script removes the node outright under reduced motion;
		// the CSS arm above holds even if the script never runs.
		expect(appHtml).toContain("window.matchMedia('(prefers-reduced-motion: reduce)')");
		expect(appHtml).toContain('node.remove();\n\t\t\t\t\treturn;');
		// Without JavaScript the app never hands off, so the overlay must
		// not stand in front of the page's own fallback.
		expect(appHtml).toMatch(/<noscript>\s*<style>[\s\S]*?#lumemor-splash \{\s*display: none;/);
	});
});
