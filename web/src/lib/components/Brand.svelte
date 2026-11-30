<script lang="ts">
	// THE BRAND BLOCK (brand §2.2, the 2026-11-30 wall): the 32px-high
	// horizontal lockup -- four offset cells, the largest one lit gold,
	// beside the outlined Nunito 700 wordmark. It replaces the C-era
	// 40px mark + 28px live text: the face is now fixed and outlined, so
	// the lockup can be pinned as one asset. Both shells wear it.
	//
	// The lockup swaps face by theme: the light one keeps the violet
	// cells on paper, the dark one turns them cream -- a theme switch
	// changes the face, never the geometry. Decorative: alt="" +
	// aria-hidden; the link's accessible name is the product name.
	import { _ } from 'svelte-i18n';

	type Props = {
		/** Extra layout classes from the shell (the bar owns the spacing). */
		class?: string;
	};

	let { class: className = '' }: Props = $props();
</script>

<a
	class="brand topbar-brand inline-flex items-center shrink-0 no-underline {className}"
	href="/timeline"
	aria-label={$_('app_name')}
>
	<img
		class="brand__lockup h-8 w-auto dark:hidden"
		src="/brand/lockup-h.svg"
		alt=""
		aria-hidden="true"
		width="192"
		height="32"
	/>
	<img
		class="brand__lockup hidden dark:block h-8 w-auto"
		src="/brand/lockup-h-rev.svg"
		alt=""
		aria-hidden="true"
		width="192"
		height="32"
	/>
</a>
