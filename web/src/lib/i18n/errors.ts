// The shared error-code rendering rule of the web app.
//
// Server error codes map to i18n keys by lowercasing (the repo-wide
// convention), but an UNKNOWN code -- a proxy answer, a drifted
// contract -- has no key, and svelte-i18n then echoes the key itself,
// which would leak code jargon into the UI. Every error surface
// renders through this rule: an unknown code falls back to the
// generic message. The helper takes the translate function so
// components pass their reactive `$_` (a plain `get(_)` here would
// not be tracked by the template, and a locale switch would leave a
// rendered error line in the old language).

import type { ValidationIssue } from '$lib/auth/api';

/** The translate function (`$_`), narrowed to the one option the issue renderer passes. */
export type Translate = (key: string, options?: { values?: Record<string, string | number> }) => string;

/**
 * Translate one error-code key with the unknown-code fallback: the
 * generic message when the code has no entry in the table.
 */
export function resolveErrorText(translate: (key: string) => string, key: string): string {
	const text = translate(key);
	return text === key ? translate('internal') : text;
}

/**
 * Translate one validation issue into the sentence a person can act
 * on. The server sends the code and its bounds; the words live in the
 * i18n tables, narrowed by `format` (invalid_format), `unit` (length
 * bounds) or the exact width (a fixed-length hex digest). Every
 * lumemor bound is inclusive, so the range templates read "at least" /
 * "at most"; the `inclusive` flag is not consulted. An unknown code or
 * a bound without its number falls back to the generic message.
 */
export function resolveIssueText(translate: Translate, issue: ValidationIssue): string {
	switch (issue.code) {
		case 'required':
			return translate('validation_required');
		case 'invalid_format':
			return invalidFormatText(translate, issue);
		case 'too_short':
			return boundText(translate, issue, 'minimum', 'validation_too_short');
		case 'too_long':
			return boundText(translate, issue, 'maximum', 'validation_too_long');
		case 'too_few':
			return boundText(translate, issue, 'minimum', 'validation_too_few');
		case 'too_many':
			return boundText(translate, issue, 'maximum', 'validation_too_many');
		case 'too_small':
			return boundText(translate, issue, 'minimum', 'validation_too_small');
		case 'too_big':
			return boundText(translate, issue, 'maximum', 'validation_too_big');
		case 'invalid_choice':
			return translate('validation_invalid_choice');
		case 'invalid_value':
			return translate('validation_invalid_value');
		case 'malformed_body':
			return translate('validation_malformed_body');
		case 'body_too_large':
			return translate('validation_body_too_large');
		case 'file_rejected':
			return translate('validation_file_rejected');
		default:
			// A code a newer server knows and this client does not.
			return translate('validation_failed');
	}
}

/** The text of an envelope's first validation issue; null when it carried none. */
export function firstIssueText(translate: Translate, issues: ValidationIssue[]): string | null {
	const issue = issues[0];
	return issue === undefined ? null : resolveIssueText(translate, issue);
}

/** invalid_format: the format-specific sentence when the table has one. */
function invalidFormatText(translate: Translate, issue: ValidationIssue): string {
	if (issue.format === 'hex' && issue.exact !== undefined) {
		return translate('validation_invalid_format_hex_exact', { values: { exact: issue.exact } });
	}
	if (issue.format !== undefined) {
		const key = `validation_invalid_format_${issue.format}`;
		const text = translate(key);
		if (text !== key) {
			return text;
		}
	}
	return translate('validation_invalid_format');
}

/**
 * A length or range bound: the unit-specific template when the table
 * carries one, the bare bound template otherwise. A missing number
 * renders the generic message (an interpolated template without its
 * value would throw).
 */
function boundText(
	translate: Translate,
	issue: ValidationIssue,
	bound: 'minimum' | 'maximum',
	baseKey: string
): string {
	const value = bound === 'minimum' ? issue.minimum : issue.maximum;
	if (value === undefined) {
		return translate('validation_failed');
	}
	if (issue.unit !== undefined) {
		const unitKey = `${baseKey}_${issue.unit}`;
		if (translate(unitKey) !== unitKey) {
			return translate(unitKey, { values: { [bound]: value } });
		}
	}
	return translate(baseKey, { values: { [bound]: value } });
}
