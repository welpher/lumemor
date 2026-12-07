// The decode bound every libvips read of this server shares.

package media

import (
	"fmt"

	"github.com/davidbyttow/govips/v2/vips"
)

// MaxDecodedPixels bounds one image decode. 250 million pixels is
// roughly 16000x16000 -- beyond any camera body this library serves,
// and orders of magnitude below what a decompression bomb declares.
// The bound exists because libvips is otherwise happy to allocate the
// declared raster: a five-megabyte PNG declaring 100000x100000 would
// ask for tens of gigabytes inside the server process, where no
// subprocess limit applies, and the retry would ask again.
const MaxDecodedPixels = 250_000_000

// openImage loads one image's header and refuses one whose DECLARED
// pixel count exceeds MaxDecodedPixels. libvips reads the header
// lazily -- width and height come from the file's own header -- so the
// refusal costs no decode; every evaluation after it (rotate,
// thumbnail, export) runs only on a bounded image.
func openImage(path string) (*vips.ImageRef, error) {
	ref, err := vips.NewImageFromFile(path)
	if err != nil {
		return nil, err
	}
	width, height := ref.Width(), ref.Height()
	if pixels := int64(width) * int64(height); pixels > MaxDecodedPixels {
		ref.Close()
		return nil, fmt.Errorf("the image declares %dx%d = %d pixels, above the %d pixel decode limit", width, height, pixels, MaxDecodedPixels)
	}
	return ref, nil
}
