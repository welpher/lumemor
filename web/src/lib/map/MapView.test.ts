import { flushSync, mount, tick, unmount } from 'svelte';
import { afterEach, beforeEach, expect, test, vi } from 'vitest';
import { initI18n } from '$lib/i18n';
import { mapState } from './mapViewTestState.svelte';
import MapView from './MapView.svelte';

// The map's camera rule (the E50 pin): the viewer's mini map is a
// chart of ONE asset's location, so the camera moves when the POINT
// changes -- a neighbor with another GPS point re-centers the map,
// while a `places` change and a refetch of the same point leave the
// camera alone. The load handler frames the point the props carry AT
// LOAD TIME, and records it, so the first effect run after load never
// jumps a second time.
//
// The library is mocked at the module boundary: the component loads it
// lazily through `import('maplibre-gl')`, so the double is what the
// dynamic import resolves to -- one constructor recording every
// `jumpTo`, with a hand-driven `load` event (the real library's own).

const calls = vi.hoisted(() => ({
	jumps: [] as Array<{ center: [number, number]; zoom: number }>,
	// The event handlers the component registered, by name: the test
	// fires 'load' itself (the real map's async first layout).
	listeners: new Map<string, () => void>()
}));

vi.mock('maplibre-gl', () => {
	class FakeMap {
		on(name: string, handler: () => void) {
			calls.listeners.set(name, handler);
		}
		project(lngLat: [number, number]) {
			return { x: lngLat[0], y: lngLat[1] };
		}
		jumpTo(options: { center: [number, number]; zoom: number }) {
			calls.jumps.push({ center: options.center, zoom: options.zoom });
		}
		fitBounds() {
			// The bounds arm is not this spec's subject (the mini map
			// always carries a point).
		}
		resize() {}
		setStyle() {}
		areTilesLoaded() {
			return true;
		}
		remove() {}
	}
	return { Map: FakeMap };
});

vi.mock('maplibre-gl/dist/maplibre-gl.css', () => ({}));

// The config read: no tile source, so the component spends no time
// resolving one (the base layer is not this spec's subject) and the
// empty style is applied straight away.
vi.mock('$lib/api/mapConfig', () => ({
	getMapConfig: async () => ({ ok: true, tilejsonUrl: null, darkTilejsonUrl: null })
}));

type Point = { lat: number; lon: number };

/** Mount the mini map over the test state (the picker's pattern). */
function mountMap(): ReturnType<typeof mount> {
	const component = mount(MapView, {
		target: document.body,
		props: {
			get point() {
				return mapState.point;
			},
			get places() {
				return mapState.places;
			},
			cluster: false,
			interactive: false,
			label: 'Photo location'
		}
	});
	flushSync();
	return component;
}

/** Let the lazy library import and the mount's own microtasks land. */
async function settle(): Promise<void> {
	await new Promise((resolve) => setTimeout(resolve, 0));
	await new Promise((resolve) => setTimeout(resolve, 0));
	await tick();
}

/** Fire the map's own first-layout event. */
function load(): void {
	calls.listeners.get('load')?.();
	flushSync();
}

const paris: Point = { lat: 48.8584, lon: 2.2945 };
const nice: Point = { lat: 43.7102, lon: 7.262 };

beforeEach(async () => {
	document.body.textContent = '';
	calls.jumps.length = 0;
	calls.listeners.clear();
	mapState.point = null;
	mapState.places = [];
	await initI18n();
});

afterEach(() => {
	vi.unstubAllGlobals();
});

test('a point change after load jumps the camera to the new point, statically', async () => {
	mapState.point = paris;
	const app = mountMap();
	await settle();

	// The load handler framed the point the props carried at load
	// time: one static jump, zoom 12.
	load();
	expect(calls.jumps).toEqual([{ center: [paris.lon, paris.lat], zoom: 12 }]);

	// The first effect run after load finds the key the load handler
	// recorded: the same point never jumps twice.
	await tick();
	expect(calls.jumps).toHaveLength(1);

	// A neighbor with another GPS point: the camera moves to it.
	mapState.point = nice;
	await tick();
	expect(calls.jumps).toHaveLength(2);
	expect(calls.jumps[1]).toEqual({ center: [nice.lon, nice.lat], zoom: 12 });
	unmount(app);
	flushSync();
});

test('a refetch of the same point never moves the camera', async () => {
	mapState.point = paris;
	const app = mountMap();
	await settle();
	load();
	expect(calls.jumps).toHaveLength(1);

	// The SSE convergence replaces the point object with an equal
	// pair (the detail refetch's shape): the key is unchanged, so the
	// camera holds.
	mapState.point = { lat: paris.lat, lon: paris.lon };
	await tick();
	mapState.point = { lat: paris.lat, lon: paris.lon };
	await tick();
	expect(calls.jumps).toHaveLength(1);
	unmount(app);
	flushSync();
});

test('a places change alone never moves the camera', async () => {
	mapState.point = paris;
	const app = mountMap();
	await settle();
	load();
	expect(calls.jumps).toHaveLength(1);

	// The places tab's own read lands beside a point (the component
	// is shared): the pins move, the camera does not.
	mapState.places = [
		{ placeId: 2988507, name: 'Paris', count: 3, lat: paris.lat, lon: paris.lon },
		{ placeId: 2990440, name: 'Nice', count: 1, lat: nice.lat, lon: nice.lon }
	];
	await tick();
	mapState.places = [];
	await tick();
	expect(calls.jumps).toHaveLength(1);
	unmount(app);
	flushSync();
});

test('a point changed before load is the one the load handler frames', async () => {
	mapState.point = paris;
	const app = mountMap();
	await settle();

	// The neighbor's navigation lands while the library is still
	// loading: the props carry Nice by the time the map is ready.
	mapState.point = nice;
	await tick();
	expect(calls.jumps).toHaveLength(0);

	load();
	// ONE jump, to the latest point -- never Paris first.
	expect(calls.jumps).toEqual([{ center: [nice.lon, nice.lat], zoom: 12 }]);
	await tick();
	expect(calls.jumps).toHaveLength(1);
	unmount(app);
	flushSync();
});

test('a null point never jumps', async () => {
	mapState.point = null;
	const app = mountMap();
	await settle();
	load();
	expect(calls.jumps).toHaveLength(0);

	// A photo without GPS renders no map row at all; a mount with
	// none still frames nothing.
	mapState.point = paris;
	await tick();
	expect(calls.jumps).toHaveLength(1);
	mapState.point = null;
	await tick();
	expect(calls.jumps).toHaveLength(1);
	unmount(app);
	flushSync();
});
