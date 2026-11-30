import { readFileSync } from 'node:fs';
import { join } from 'node:path';
import { expect, test } from 'vitest';

// The rail's motion contract (web IA §1, the 2026-11-30 notes): the
// hover waits 140ms before the panel moves and 200ms before it returns
// (a cursor crossing the wall's edge neither pops nor slams the rail),
// the keyboard skips the wait, and the GEOMETRY IS CONSTANT -- the icon
// keeps the same x in both states, so nothing jitters on hover. The
// behaviour itself is walked by e2e/m2-full-chain (scene 11); this file
// pins the numbers and the geometry so a later "tidy" of the block
// cannot quietly reintroduce the animated gap or the moving icon.

const themeCss = readFileSync(join(import.meta.dirname, 'theme.css'), 'utf8');

// The rail's section: from its banner comment to the end of the file
// (the block is unlayered and last by design -- see its own note).
const sectionStart = themeCss.indexOf("/* The content shell's icon rail");
expect(sectionStart, "theme.css carries the rail's banner comment").toBeGreaterThanOrEqual(0);
const railCss = themeCss.slice(sectionStart).replace(/\/\*[\s\S]*?\*\//g, '');

/** Every rule of the rail section, keyed by its whitespace-normalized selector. */
const rules = new Map<string, string>();
for (const match of railCss.matchAll(/([^{}]+)\{([^{}]*)\}/g)) {
	rules.set(match[1]!.replace(/\s+/g, ' ').trim(), match[2]!.trim());
}

/** One rule's body, found by its normalized selector. */
function rule(selector: string): string {
	const body = rules.get(selector);
	expect(body, `theme.css carries the "${selector}" rule`).toBeDefined();
	return body!;
}

test('the pointer waits 140ms to open and 200ms to close', () => {
	// The base rule is the CLOSING arm: hold 200ms, then ease 180ms.
	const closed = rule('.shell-rail');
	expect(closed).toContain('width 180ms var(--ease-standard) 200ms');
	expect(closed).toContain('box-shadow 180ms var(--ease-standard) 200ms');

	// The hover arm is the OPENING arm: 140ms of intent, then the same ease.
	const open = rule('.shell-rail:hover, .shell-rail:focus-within');
	expect(open).toContain('width: 15rem;');
	expect(open).toContain('transition-delay: 140ms, 140ms;');
});

test('the keyboard does not wait for a pointer that is not there', () => {
	expect(rule('.shell-rail:focus-within')).toContain('transition-delay: 0ms, 0ms;');
});

test('the icon sits at the same x in both states (constant geometry)', () => {
	// The row is a 44px chip inside the 56px panel: 6px margin + 12px start
	// padding puts the glyph at x = 18, the same x the open panel keeps.
	const item = rule('.shell-rail .rail__item');
	expect(item).toContain('justify-content: flex-start;');
	expect(item).toContain('gap: 0.75rem;');
	expect(item).toContain('padding-inline-start: 0.75rem;');
	expect(item).toContain('padding-inline-end: 0;');
	// THE GUTTER IS A MARGIN (2026-11-30): a width that animates under auto
	// margins re-centres every frame and the glyph swings (18 -> 40 -> 24 ->
	// 18). The row width is fixed at panel minus 12px and NEVER transitions.
	expect(item).toContain('width: calc(100% - 0.75rem);');
	expect(item).toContain('margin-inline: 0.375rem;');
	expect(item).not.toMatch(/transition:[^;]*\bwidth\b/);
	// The row's own motion is the end padding, on the same clock (the
	// declaration runs over several lines: the fill keeps its fast fade).
	expect(item).toMatch(/transition:\s*padding 180ms var\(--ease-standard\) 200ms,/);
	// The unlayered transition REPLACES the utility's, so the hover fill has
	// to be declared here or the row snaps instead of fading.
	expect(item).toContain('background-color var(--motion-fast) var(--ease-standard)');
	expect(item).toContain('color var(--motion-fast) var(--ease-standard)');

	// The OPEN row changes the end padding ALONE: a width, justify,
	// start-padding or gap switch here is the jitter the pin removed.
	const openItem = rule('.shell-rail:hover .rail__item, .shell-rail:focus-within .rail__item');
	expect(openItem).toContain('padding-inline-end: 0.75rem;');
	for (const forbidden of ['width', 'justify-content', 'padding-inline-start', 'gap']) {
		expect(openItem, `the open row does not touch ${forbidden}`).not.toContain(forbidden);
	}
});

test('the glyph is 20px and never shrinks', () => {
	// 1.25rem at the 16px root is the sample's 20px -- the drawer's 18px
	// rows must not leak into the rail through a shared icon size.
	const glyph = rule('.shell-rail .rail__item > svg');
	expect(glyph).toContain('flex: none;');
	expect(glyph).toContain('width: 1.25rem;');
	expect(glyph).toContain('height: 1.25rem;');
	const px = Number.parseFloat(/width:\s*([\d.]+)rem/.exec(glyph)![1]!) * 16;
	expect(px, 'the rail glyph is the sample’s 20px').toBe(20);
});

test('the label is revealed by the row width, not its own max-width', () => {
	// No max-width animation (2026-11-30): the ROW grows and the label is
	// the flex item that consumes the leftover space -- the text can never
	// vanish before the edge has arrived.
	const label = rule('.shell-rail .rail__label');
	expect(label).toContain('display: inline-block;');
	expect(label).toContain('opacity: 0;');
	expect(label).toContain('overflow: hidden;');
	expect(label).toContain('white-space: nowrap;');
	expect(label).not.toContain('max-width');
	expect(label).toContain('transition: opacity 120ms var(--ease-standard) 200ms;');

	// Open: only the ink changes; nothing shifts the box.
	const openLabel = rule('.shell-rail:hover .rail__label, .shell-rail:focus-within .rail__label');
	expect(openLabel).toContain('opacity: 1;');
	expect(openLabel).toContain('transition-delay: 260ms;');
	for (const forbidden of ['max-width', 'width', 'padding', 'margin', 'translate', 'left', 'position']) {
		expect(openLabel, `the open label does not move via ${forbidden}`).not.toContain(forbidden);
	}
});

test('the ambient face is a 3px accent bar and the deep ink, on no ground', () => {
	// The bar is the accent itself: it reads on paper and merges into the
	// fill when the pointer lands on the row (no second, deeper violet).
	const bar = rule(".rail__item[aria-current='page']::before, .drawer__item[aria-current='page']::before");
	expect(bar).toContain('width: 3px;');
	expect(bar).toContain('border-radius: 2px;');
	expect(bar).toContain('left: 0;');
	expect(bar).toContain('top: 26%;');
	expect(bar).toContain('bottom: 26%;');
	expect(bar).toContain('background: var(--color-accent);');

	// The ink is the deep accent, and it is scoped away from the pointer
	// states: the pointer arm must be able to repaint it (an unlayered rule
	// beats every utility, so the exclusion is what keeps the two homes
	// apart). Both navs share the one rule.
	const ink = rule(
		".rail__item[aria-current='page']:not(:hover):not(:focus-visible), .drawer__item[aria-current='page']:not(:hover):not(:focus-visible)"
	);
	expect(ink).toContain('color: var(--color-accent-soft-text);');
	// Violet 900 on paper; the semantic role flips to Violet 300 on Night.
	expect(ink).not.toContain('background');
});

test('the divider follows the panel on the same clock', () => {
	expect(rule('.shell-rail .rail__divider')).toContain('width: 2rem;');
	expect(rule('.shell-rail .rail__divider')).toContain('transition: width 180ms var(--ease-standard) 200ms;');
	const openDivider = rule('.shell-rail:hover .rail__divider, .shell-rail:focus-within .rail__divider');
	expect(openDivider).toContain('width: calc(100% - 1.5rem);');
	expect(openDivider).toContain('transition-delay: 140ms;');
});
