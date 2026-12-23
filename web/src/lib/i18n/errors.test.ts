import { expect, test } from 'vitest';
import { firstIssueText, resolveErrorText, resolveIssueText } from './errors';

// The shared unknown-code fallback rule, pinned on a fake translator
// (the components' tests exercise it through their reactive `$_`).

test('a known code renders its message', () => {
	const translate = (key: string): string => (key === 'internal' ? 'generic' : 'message');
	expect(resolveErrorText(translate, 'asset_not_found')).toBe('message');
});

test('an unknown code falls back to the generic message', () => {
	// svelte-i18n echoes an unknown key back as the text.
	const translate = (key: string): string => (key === 'internal' ? 'generic' : key);
	expect(resolveErrorText(translate, 'proxy_teapot')).toBe('generic');
});

// The issue renderer: the server sends the code and its bounds, the
// table supplies the sentence. A fake translator reproduces
// svelte-i18n's two behaviours: an unknown key echoes itself, and
// {name} placeholders interpolate from `values`.
function fakeTranslate(table: Record<string, string>) {
	return (key: string, options?: { values?: Record<string, string | number> }): string => {
		const template = table[key];
		if (template === undefined) {
			return key;
		}
		return template.replace(/\{(\w+)\}/g, (_, name: string) => String(options?.values?.[name] ?? ''));
	};
}

const table: Record<string, string> = {
	validation_failed: 'generic validation',
	validation_required: 'required',
	validation_invalid_format: 'bad format',
	validation_invalid_format_email: 'bad email',
	validation_invalid_format_hex: 'bad hex',
	validation_invalid_format_hex_exact: 'exactly {exact} hex characters',
	validation_too_short: 'at least {minimum}',
	validation_too_short_characters: 'at least {minimum} characters',
	validation_too_long: 'at most {maximum}',
	validation_too_long_bytes: 'at most {maximum} bytes',
	validation_too_few: 'pick at least {minimum}',
	validation_too_many: 'pick at most {maximum}',
	validation_too_small: 'no less than {minimum}',
	validation_too_big: 'no more than {maximum}',
	validation_invalid_choice: 'pick a choice',
	validation_invalid_value: 'invalid value',
	validation_malformed_body: 'malformed body',
	validation_body_too_large: 'body too large',
	validation_file_rejected: 'file rejected'
};

function issue(overrides: Partial<Parameters<typeof resolveIssueText>[1]>): Parameters<typeof resolveIssueText>[1] {
	return { path: ['field'], code: 'required', message: 'technical', ...overrides };
}

test('a format narrows the invalid_format sentence', () => {
	const translate = fakeTranslate(table);
	expect(resolveIssueText(translate, issue({ code: 'invalid_format', format: 'email' }))).toBe('bad email');
	// A format the table does not know falls back to the generic format sentence.
	expect(resolveIssueText(translate, issue({ code: 'invalid_format', format: 'uuid' }))).toBe('bad format');
	// No format at all: the generic sentence too.
	expect(resolveIssueText(translate, issue({ code: 'invalid_format' }))).toBe('bad format');
});

test('a fixed-length hex format renders its exact width', () => {
	const translate = fakeTranslate(table);
	expect(resolveIssueText(translate, issue({ code: 'invalid_format', format: 'hex', exact: 64 }))).toBe(
		'exactly 64 hex characters'
	);
	expect(resolveIssueText(translate, issue({ code: 'invalid_format', format: 'hex' }))).toBe('bad hex');
});

test('a length bound picks the unit-specific sentence and interpolates the number', () => {
	const translate = fakeTranslate(table);
	expect(resolveIssueText(translate, issue({ code: 'too_short', unit: 'characters', minimum: 8 }))).toBe(
		'at least 8 characters'
	);
	// A unit with no dedicated sentence falls back to the bare bound template.
	expect(resolveIssueText(translate, issue({ code: 'too_short', unit: 'items', minimum: 2 }))).toBe('at least 2');
	expect(resolveIssueText(translate, issue({ code: 'too_long', unit: 'bytes', maximum: 255 }))).toBe(
		'at most 255 bytes'
	);
});

test('the remaining codes map onto their own sentences', () => {
	const translate = fakeTranslate(table);
	expect(resolveIssueText(translate, issue({ code: 'required' }))).toBe('required');
	expect(resolveIssueText(translate, issue({ code: 'too_few', unit: 'items', minimum: 1 }))).toBe('pick at least 1');
	expect(resolveIssueText(translate, issue({ code: 'too_many', unit: 'items', maximum: 500 }))).toBe(
		'pick at most 500'
	);
	expect(resolveIssueText(translate, issue({ code: 'too_small', minimum: 0 }))).toBe('no less than 0');
	expect(resolveIssueText(translate, issue({ code: 'too_big', maximum: 100 }))).toBe('no more than 100');
	expect(resolveIssueText(translate, issue({ code: 'invalid_choice' }))).toBe('pick a choice');
	expect(resolveIssueText(translate, issue({ code: 'invalid_value' }))).toBe('invalid value');
	expect(resolveIssueText(translate, issue({ code: 'malformed_body' }))).toBe('malformed body');
	expect(resolveIssueText(translate, issue({ code: 'body_too_large' }))).toBe('body too large');
	expect(resolveIssueText(translate, issue({ code: 'file_rejected' }))).toBe('file rejected');
});

test('an unknown code or a bound without its number falls back to the generic sentence', () => {
	const translate = fakeTranslate(table);
	expect(resolveIssueText(translate, issue({ code: 'from_the_future' as never }))).toBe('generic validation');
	expect(resolveIssueText(translate, issue({ code: 'too_short', unit: 'characters' }))).toBe('generic validation');
});

test('firstIssueText reads the first issue, or null when none came', () => {
	const translate = fakeTranslate(table);
	expect(firstIssueText(translate, [])).toBeNull();
	expect(firstIssueText(translate, [issue({ code: 'required' }), issue({ code: 'invalid_value' })])).toBe('required');
});
