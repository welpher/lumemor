<script lang="ts">
	// THE BRAND BLOCK (brand §7.1, the 2026-11-27 decision): a 40px
	// coloured mark beside a 28px lowercase wordmark -- 40/28 after the
	// 26/20 -> 30/22 -> 32/24 rounds, because the six-leaf silhouette only
	// reads at 40, and the wordmark is still COPY set in the product's
	// lowercase voice, not the horizontal lockup asset (its font is not
	// final, so pinning it here would freeze an undecided face). Both
	// shells wear it: the content shell's topbar and the tool shell's.
	//
	// The mark flips with the theme (mark-color on paper, mark-cream on
	// night -- the card ground is the bar's own surface). Decorative:
	// alt="" + aria-hidden, the link's accessible name is the product
	// name. The block is the way home (/timeline).
	import { _ } from 'svelte-i18n';

	type Props = {
		/** Extra layout classes from the shell (the bar owns the spacing). */
		class?: string;
	};

	let { class: className = '' }: Props = $props();
</script>

<a
	class="brand topbar-brand inline-flex items-center gap-2 shrink-0 no-underline {className}"
	href="/timeline"
	aria-label={$_('app_name')}
>
	<img
		class="brand__mark h-10 w-10 dark:hidden"
		src="/brand/mark-color.svg"
		alt=""
		aria-hidden="true"
		width="40"
		height="40"
	/>
	<img
		class="brand__mark hidden dark:block h-10 w-10"
		src="/brand/mark-cream.svg"
		alt=""
		aria-hidden="true"
		width="40"
		height="40"
	/>
	<span class="brand__word font-display font-bold text-[28px] text-text">{$_('app_name')}</span>
</a>
