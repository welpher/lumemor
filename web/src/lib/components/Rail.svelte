<script lang="ts">
	// THE CONTENT SHELL'S ICON RAIL (web IA §1, the 2026-11-27 rail pin):
	// the wide-screen face of the drawer's navigation. At >= 1280 it
	// takes 56px of the layout in NORMAL FLOW (the row under the topbar:
	// never a fixed panel with a pixel offset, which is how the design
	// sample clipped the topbar's 1px bottom border); hovering it or
	// moving keyboard focus into it grows the panel to 240px OVER the
	// wall, so the photo columns never reflow, and the labels appear
	// beside their icons.
	//
	// THE DATA IS THE DRAWER'S (navigation.ts): same hrefs, same icons,
	// same label keys, same admin role gate. This component renders that
	// list -- it never carries a destination of its own.
	//
	// THE STRUCTURAL CSS LIVES UNLAYERED IN theme.css (`shell-rail`):
	// the width reveal and the label visibility must beat the utility
	// layer, and the open layer must outrank the wall's sticky month
	// headers (--z-rail above --z-sticky). See that block's note.
	import { _ } from 'svelte-i18n';
	import { sessionRole } from '$lib/auth/session.svelte';
	import { adminNavItem, contentNavItems } from './navigation';
	import { navItemIsCurrent, navItemSelected } from './selectedState';

	type Props = {
		/** The route the shell is on: the owning item is the filled accent
		 * block with aria-current="page", exactly as in the drawer. */
		currentPath?: string;
	};

	let { currentPath = '' }: Props = $props();

	// The rail carries live destinations only: a disabled placeholder is
	// the drawer's inert face, not a navigation target.
	const items = $derived(contentNavItems.filter((item) => !item.disabled));
	const adminEntry = $derived(adminNavItem(sessionRole()));

	// The selected face is the drawer's own string (selectedState.ts,
	// mutually exclusive by construction); the idle face keeps the SOFT
	// ink -- the rail is chrome, quieter than the drawer's text rows.
	const railIdle =
		'bg-transparent text-text-soft hover:bg-accent-soft hover:text-accent-soft-text focus-visible:text-accent-soft-text';

	function itemClass(current: boolean): string {
		// The row spans the panel in BOTH states (the geometry is constant,
		// web IA §1, 2026-11-30): the closed 56px row spends its start
		// padding on centring the glyph, and opening only adds the end
		// padding -- the icon's x never moves, so nothing jitters on hover.
		return `rail__item relative flex w-full items-center gap-3 h-11 rounded-control no-underline ${current ? navItemSelected : railIdle}`;
	}

	function isCurrent(item: { href: string; section?: string }): boolean {
		return navItemIsCurrent(currentPath, item.section ?? item.href);
	}
</script>

<!-- The wrapper OWNS the 56px of the layout row; the nav inside is the
     panel that grows over the wall. `hidden xl:block` is the breakpoint
     contract: below 1280 the rail leaves the layout (display:none, so it
     can neither take width nor receive the hover), and the drawer is the
     navigation -- the two are never visible together. -->
<div class="shell-rail-wrap relative hidden xl:block w-14 shrink-0">
	<nav
		class="shell-rail absolute inset-y-0 left-0 flex flex-col items-center gap-1 py-2 bg-card border-r border-border overflow-hidden"
		aria-label={$_('nav_label')}
		data-rail
	>
		<ul class="rail__list flex w-full list-none flex-col items-center gap-1 p-0 m-0">
			{#each items as item (item.labelKey)}
				<li class="flex w-full justify-center">
					<!-- Closed: the icon keeps the row's centred x, the label
					     collapsed to zero width but still the link's accessible
					     name (aria-label + title); open: the panel grows and the
					     label fades in place (theme.css carries the motion). -->
					<a
						class={itemClass(isCurrent(item))}
						href={item.href}
						aria-current={isCurrent(item) ? 'page' : undefined}
						aria-label={$_(item.labelKey)}
						title={$_(item.labelKey)}
					>
						<item.icon size={22} class="shrink-0" aria-hidden="true" />
						<span class="rail__label whitespace-nowrap font-body font-semibold text-[14px] leading-[1.4]"
							>{$_(item.labelKey)}</span
						>
					</a>
				</li>
			{/each}
		</ul>
		{#if adminEntry !== null}
			<!-- The management door, below the divider and the same role
			     gate as the drawer's: an administrator's session alone. -->
			<span class="rail__divider mt-auto mb-1 h-px bg-border" aria-hidden="true"></span>
			<ul class="rail__list flex w-full list-none flex-col items-center gap-1 p-0 m-0">
				<li class="flex w-full justify-center">
					<a
						class={itemClass(isCurrent(adminEntry))}
						href={adminEntry.href}
						aria-current={isCurrent(adminEntry) ? 'page' : undefined}
						aria-label={$_(adminEntry.labelKey)}
						title={$_(adminEntry.labelKey)}
					>
						<adminEntry.icon size={22} class="shrink-0" aria-hidden="true" />
						<span class="rail__label whitespace-nowrap font-body font-semibold text-[14px] leading-[1.4]"
							>{$_(adminEntry.labelKey)}</span
						>
					</a>
				</li>
			</ul>
		{/if}
	</nav>
</div>
