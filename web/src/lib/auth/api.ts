// The shared fetch wrapper of the web app: every API call goes
// through apiFetch, plus the response helpers the error-code
// convention needs (the error envelope and the rate-limit hint).
//
// THE 401 INTERCEPTOR (the pinned mechanism, see the report):
// a 401 response while the session store says `authenticated`
// means the session died mid-session (expired, revoked, disabled
// account). The wrapper flips the store to unauthenticated exactly
// once -- the flip is idempotent, and SessionGuard.svelte (mounted
// once in the root layout) reacts to the flip with the redirect to
// the login page -- so no route keeps rendering on a dead session
// and no fetch retries into a loop. A 401 while already
// unauthenticated (the boot probe, the login form's own credential
// failures) never triggers the interceptor.

import { forceLogout, sessionStatus } from './session.svelte';
import type { components } from '../../../../openapi/generated/web/api';

/** One machine-readable reason a VALIDATION_FAILED envelope carries (the contract's ValidationIssue). */
export type ValidationIssue = components['schemas']['ValidationIssue'];

/**
 * The API error envelope: a stable code clients map to i18n keys, the
 * structured validation issues the server names, and the legacy
 * field-name mirror kept for older clients.
 */
export type ApiErrorEnvelope = { code: string; fields: string[]; issues: ValidationIssue[] };

/**
 * Fetch an API path through the 401 interceptor. Callers keep the
 * Response and own their error mapping; only the global
 * mid-session-expiry reaction lives here. `fetcher` defaults to the
 * global fetch (the component-level norm); load functions pass the
 * fetch they receive from their load event, which is what SvelteKit
 * wants called inside a load.
 */
export async function apiFetch(
	path: string,
	init?: RequestInit,
	fetcher: typeof fetch = globalThis.fetch
): Promise<Response> {
	const response = await fetcher(path, init);
	if (response.status === 401 && sessionStatus() === 'authenticated') {
		forceLogout();
	}
	return response;
}

/**
 * Parse a response's error envelope; null when the body is not one
 * (a proxy answered, the connection broke mid-body). The code maps
 * to the i18n key by lowercasing (the repo-wide convention); a
 * VALIDATION_FAILED envelope's `details.issues` carries the
 * machine-readable reasons the client localizes (see
 * $lib/i18n/errors), and `details.fields` mirrors their dotted paths
 * for the pre-issues clients.
 */
export async function errorEnvelope(response: Response): Promise<ApiErrorEnvelope | null> {
	try {
		const body: unknown = await response.json();
		if (body !== null && typeof body === 'object' && typeof (body as ApiErrorEnvelope).code === 'string') {
			const envelope = body as { code: string; details?: unknown };
			return {
				code: envelope.code,
				fields: fieldsOf(envelope.details),
				issues: issuesOf(envelope.details)
			};
		}
	} catch {
		// Not JSON: the caller falls back to the generic message.
	}
	return null;
}

/** The field names an error envelope's details carry ([] when none are named). */
export function fieldsOf(details: unknown): string[] {
	if (details === null || typeof details !== 'object') {
		return [];
	}
	const fields = (details as { fields?: unknown }).fields;
	if (!Array.isArray(fields)) {
		return [];
	}
	return fields.filter((field): field is string => typeof field === 'string');
}

/** The structured validation issues an error envelope's details carry ([] when none are named). */
export function issuesOf(details: unknown): ValidationIssue[] {
	if (details === null || typeof details !== 'object') {
		return [];
	}
	const issues = (details as { issues?: unknown }).issues;
	if (!Array.isArray(issues)) {
		return [];
	}
	return issues.filter(isValidationIssue);
}

/**
 * Structural guard for one issue. It checks the shape only, not the
 * code's membership: a code a newer server knows and this client
 * does not still reaches the renderer, whose unknown-code fallback
 * renders the generic message.
 */
function isValidationIssue(value: unknown): value is ValidationIssue {
	if (value === null || typeof value !== 'object') {
		return false;
	}
	const candidate = value as Partial<ValidationIssue>;
	if (!Array.isArray(candidate.path) || candidate.path.length === 0) {
		return false;
	}
	if (!candidate.path.every((segment) => typeof segment === 'string')) {
		return false;
	}
	if (typeof candidate.code !== 'string' || typeof candidate.message !== 'string') {
		return false;
	}
	if (candidate.format !== undefined && typeof candidate.format !== 'string') {
		return false;
	}
	if (candidate.unit !== undefined && typeof candidate.unit !== 'string') {
		return false;
	}
	if (candidate.minimum !== undefined && typeof candidate.minimum !== 'number') {
		return false;
	}
	if (candidate.maximum !== undefined && typeof candidate.maximum !== 'number') {
		return false;
	}
	if (candidate.inclusive !== undefined && typeof candidate.inclusive !== 'boolean') {
		return false;
	}
	if (candidate.exact !== undefined && typeof candidate.exact !== 'number') {
		return false;
	}
	return true;
}

/**
 * Parse the Retry-After header of a 429 as whole seconds; null when
 * absent or invalid (the login form then shows no countdown hint).
 */
export function parseRetryAfter(response: Response): number | null {
	const value = response.headers.get('Retry-After');
	if (value === null) {
		return null;
	}
	const seconds = Number.parseInt(value, 10);
	return Number.isFinite(seconds) && seconds > 0 ? seconds : null;
}
