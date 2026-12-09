package jobs

import (
	"bytes"
	"context"
	"errors"
	"fmt"
	"os/exec"
	"time"
)

// The exiftool subprocess discipline: a
// FIXED argument template, no shell, no user-controlled arguments --
// the one file path is the only variable, and it is a server-generated
// content-addressed path guarded by the job's assetPath. Every
// invocation runs under a context timeout, in its own process group so
// a timeout kills the whole group (exiftool plus anything it
// spawned), and on Linux under an address-space cap.
//
// exiftoolBinary and exiftoolTimeout are package variables on purpose:
// they are the test seam the timeout test pins (a wrapper script as
// the binary, a shortened timeout).
var (
	// exiftoolBinary is the exiftool executable the job runs. The PATH
	// lookup covers the dev container and the runtime image; tests
	// substitute a wrapper script through this variable.
	exiftoolBinary = "exiftool"

	// exiftoolTimeout bounds one extraction. The budget is pinned
	// at 30s: generous for pathological files, small enough that a wedged
	// process cannot stall a worker slot for long.
	exiftoolTimeout = 30 * time.Second

	// maxToolStdout bounds one subprocess stdout capture (exiftool's
	// JSON, or one binary tag's bytes). An honest metadata block is a
	// few hundred kilobytes; a JPEG carrying a large APP1/XMP blob
	// makes the tool emit it as one JSON string, and an unbounded
	// capture would turn one hostile file into the whole binary's
	// memory -- the child's address-space limit does not bound the
	// parent's buffer. Exceeding it fails the job with a reason; the
	// capture never silently truncates a document. A variable because
	// the overflow test lowers it rather than writing 64 MiB.
	maxToolStdout = 64 << 20
)

// cappedBuffer is a bytes.Buffer with a hard limit. Bytes past the
// limit are discarded, overflow records that they were, and
// onOverflow (when set) runs once so the caller can stop the child
// instead of draining an unbounded stream. Write always reports the
// full length: the child must see a working stdout, not a short-write
// loop.
type cappedBuffer struct {
	buf        bytes.Buffer
	limit      int
	overflow   bool
	onOverflow func()
}

func (c *cappedBuffer) Write(p []byte) (int, error) {
	remaining := c.limit - c.buf.Len()
	if remaining <= 0 {
		c.markOverflow()
		return len(p), nil
	}
	if len(p) > remaining {
		c.buf.Write(p[:remaining])
		c.markOverflow()
		return len(p), nil
	}
	return c.buf.Write(p)
}

func (c *cappedBuffer) markOverflow() {
	if c.overflow {
		return
	}
	c.overflow = true
	if c.onOverflow != nil {
		c.onOverflow()
	}
}

// exiftoolArgs is the fixed argument template beyond the binary:
// -json (machine-readable output), -n (numeric tag values, so GPS
// coordinates arrive as numbers instead of degree-minute-second
// strings), -struct (keep structured XMP structured: without it the
// container directories a motion photo's XMP carries flatten into
// scalar tags and the motion inside can no longer be located),
// -charset filename=utf8 (file names are interpreted as UTF-8).
// Nothing here is user-controlled; the one file path is appended by
// the platform command builders and guarded by the job's assetPath.
var exiftoolArgs = []string{"-json", "-n", "-struct", "-charset", "filename=utf8"}

// extractMetadata runs one exiftool invocation over path with the
// fixed argument template and returns the raw JSON output. On timeout
// the whole process group is killed; the error wraps the context's
// cause. The caller holds no database connection while this runs.
func extractMetadata(ctx context.Context, path string) ([]byte, error) {
	runCtx, cancel := context.WithTimeout(ctx, exiftoolTimeout)
	defer cancel()

	cmd := exiftoolCommand(runCtx, path)
	cmd.SysProcAttr = procAttr()
	// CommandContext's default cancellation kills only the process
	// itself; override it to kill the whole process group so nothing
	// exiftool spawned survives a timeout.
	cmd.Cancel = func() error {
		if cmd.Process == nil {
			return nil
		}
		return killProcessGroup(cmd.Process.Pid)
	}
	// Backstop: if the group kill fails or a descendant keeps the
	// pipes open past the kill, force the pipes closed and terminate
	// instead of hanging on Wait.
	cmd.WaitDelay = 5 * time.Second

	// The captured stdout is bounded: past the limit the capture is
	// dropped, the child is killed, and the caller sees an explicit
	// overflow error -- one hostile file must not own the process's
	// memory.
	out := &cappedBuffer{limit: maxToolStdout, onOverflow: cancel}
	cmd.Stdout = out
	err := cmd.Run()
	if out.overflow {
		return nil, fmt.Errorf("exiftool wrote more than the %d byte output limit", maxToolStdout)
	}
	if runCtx.Err() != nil {
		return nil, fmt.Errorf("exiftool exceeded its %s budget and its process group was killed: %w", exiftoolTimeout, runCtx.Err())
	}
	if err != nil {
		return nil, fmt.Errorf("run exiftool: %w: %s", err, stderrOf(err))
	}
	return out.buf.Bytes(), nil
}

// stderrOf extracts the captured stderr of a failed command, bounded
// to keep the error message readable.
func stderrOf(err error) string {
	var exitErr *exec.ExitError
	if errors.As(err, &exitErr) && len(exitErr.Stderr) > 0 {
		const max = 512
		stderr := string(exitErr.Stderr)
		if len(stderr) > max {
			stderr = stderr[:max]
		}
		return stderr
	}
	return ""
}
