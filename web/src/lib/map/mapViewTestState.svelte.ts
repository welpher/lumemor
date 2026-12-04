// The map view's test state: a $state object the tests mutate from
// outside while the mounted component reads it through getter props
// (the documented external-reactivity pattern -- a plain props object
// cannot change under a mounted Svelte 5 component). The cover
// picker's test state is the same shape.
export const mapState = $state({
	point: null as { lat: number; lon: number } | null,
	places: [] as Array<{ placeId: number; name: string; count: number; lat: number; lon: number }>
});
