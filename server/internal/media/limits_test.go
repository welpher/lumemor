//go:build cgo

// The decode bound's tests: a well-formed header that declares more
// pixels than the bound is refused before any pixel is decoded, and
// the same shape within the bound still derives.

package media

import (
	"bytes"
	"encoding/binary"
	"hash/crc32"
	"image"
	"image/color"
	"image/png"
	"path/filepath"
	"strings"
	"testing"
)

// pngChunk renders one PNG chunk with its CRC.
func pngChunk(kind string, data []byte) []byte {
	var buf bytes.Buffer
	_ = binary.Write(&buf, binary.BigEndian, uint32(len(data)))
	buf.WriteString(kind)
	buf.Write(data)
	crc := crc32.ChecksumIEEE(append([]byte(kind), data...))
	_ = binary.Write(&buf, binary.BigEndian, crc)
	return buf.Bytes()
}

// bombPNG is a well-formed PNG header declaring width x height: the
// pixels never exist, so only the header read is needed to see the
// claim. A decoder that trusted it would allocate width*height*3 bytes.
func bombPNG(width, height uint32) []byte {
	var out bytes.Buffer
	out.Write([]byte{0x89, 'P', 'N', 'G', 0x0d, 0x0a, 0x1a, 0x0a})
	ihdr := make([]byte, 13)
	binary.BigEndian.PutUint32(ihdr[0:], width)
	binary.BigEndian.PutUint32(ihdr[4:], height)
	ihdr[8] = 8 // bit depth
	ihdr[9] = 2 // colour type: truecolour
	out.Write(pngChunk("IHDR", ihdr))
	out.Write(pngChunk("IDAT", []byte{0x78, 0x9c, 0x03, 0x00, 0x00, 0x00, 0x00, 0x01}))
	out.Write(pngChunk("IEND", nil))
	return out.Bytes()
}

func TestThumbnailsRefuseAnOversizedDeclaredImage(t *testing.T) {
	dataDir := newMediaEnv(t)
	assetID := writeOriginal(t, dataDir, "bomb.png", bombPNG(100_000, 100_000))
	opts := DeriveOptions{TileBox: 320, ViewLongEdge: 1440, Format: FormatWebp}
	_, err := GenerateThumbnailsWithOptions(
		filepath.Join(dataDir, "originals", "aa", "bb", "bomb.png"), assetID, opts)
	if err == nil || !strings.Contains(err.Error(), "pixel decode limit") {
		t.Fatalf("GenerateThumbnailsWithOptions(oversized) error = %v, want the decode-limit refusal", err)
	}
}

func TestThumbnailsStillDeriveWithinTheBound(t *testing.T) {
	dataDir := newMediaEnv(t)
	var encoded bytes.Buffer
	img := image.NewRGBA(image.Rect(0, 0, 8, 8))
	for y := 0; y < 8; y++ {
		for x := 0; x < 8; x++ {
			img.Set(x, y, color.RGBA{R: 0x20, G: 0x60, B: 0xa0, A: 0xff})
		}
	}
	if err := png.Encode(&encoded, img); err != nil {
		t.Fatalf("encode the small fixture: %v", err)
	}
	assetID := writeOriginal(t, dataDir, "small.png", encoded.Bytes())
	opts := DeriveOptions{TileBox: 320, ViewLongEdge: 1440, Format: FormatWebp}
	if _, err := GenerateThumbnailsWithOptions(
		filepath.Join(dataDir, "originals", "aa", "bb", "small.png"), assetID, opts); err != nil {
		t.Fatalf("GenerateThumbnailsWithOptions(small) error = %v, want a derivation", err)
	}
}
