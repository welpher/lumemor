// The structured half of the validation envelope: every
// VALIDATION_FAILED answer carries `details.issues` -- the contract's
// ValidationIssue list -- beside the legacy `details.fields` names.
//
// THE SHAPE: each issue carries path / code / message plus the
// optional format, unit, minimum, maximum, inclusive and exact bound
// fields, so a client can localize a failure without parsing English.
// The `code` enum is lumemor's own finite vocabulary: the client
// localizes it as `validation_<code>` (narrowed by `format` or
// `unit`), which is what turns "please check your entries" into a
// sentence a person can act on. `message` stays the English technical
// description the envelope already carried -- debugging only.
//
// `details.fields` stays, derived from each issue's dotted path: the
// pre-issues clients and the test suite read it, and the legacy list
// costs nothing next to the issues it mirrors.
//
// THE MESSAGE-KEY EXCEPTIONS ARE NOT ISSUES: the album faces'
// `details.key` (+ `count`) answers are already localized message
// keys (see writeMessageKey), so they stay exactly as they were.
package api

import (
	"encoding/json"
	"errors"
	"fmt"
	"net/http"
	"strings"

	oapitypes "github.com/oapi-codegen/runtime/types"

	apigen "github.com/welpher/lumemor/server/internal/api/gen"
)

// issuePath splits a dotted field path into the contract's path
// segments (`name` -> ["name"], `params.faceDetectMinScore` ->
// ["params", "faceDetectMinScore"]); request field names carry no dot
// of their own.
func issuePath(field string) []string {
	return strings.Split(field, ".")
}

// issueMalformedBody names a request body that could not be read or
// did not parse (JSON, multipart, or an unreadable stream): the path
// is the body itself, never a field inside it.
func issueMalformedBody(message string) apigen.ValidationIssue {
	return apigen.ValidationIssue{
		Path:    []string{"body"},
		Code:    apigen.MalformedBody,
		Message: message,
	}
}

// issueBodyTooLarge names a body that crossed the request size bound.
func issueBodyTooLarge(message string) apigen.ValidationIssue {
	return apigen.ValidationIssue{
		Path:    []string{"body"},
		Code:    apigen.BodyTooLarge,
		Message: message,
	}
}

// writeBodyDecodeError answers a failed JSON decode with the most
// specific issue the error carries: the body cap as `body_too_large`,
// the generated Email type's refusal as `invalid_format` on `email`,
// and a JSON type mismatch as `invalid_value` on the named field.
// Everything else -- syntax errors, an unreadable stream, a top-level
// shape mismatch with no field -- is `malformed_body` on `body`.
func (s *server) writeBodyDecodeError(w http.ResponseWriter, err error) {
	var maxBytesErr *http.MaxBytesError
	if errors.As(err, &maxBytesErr) {
		const message = "request body exceeds the size limit"
		s.writeValidationIssues(w, message, issueBodyTooLarge(message))
		return
	}
	if errors.Is(err, oapitypes.ErrValidationEmail) {
		const message = "email must be a valid address"
		s.writeValidationIssues(w, message,
			issueInvalidFormat("email", apigen.ValidationIssueFormatEmail, message))
		return
	}
	var typeErr *json.UnmarshalTypeError
	if errors.As(err, &typeErr) && typeErr.Field != "" {
		message := fmt.Sprintf("%s has the wrong type", typeErr.Field)
		s.writeValidationIssues(w, message, issueInvalidValue(typeErr.Field, message))
		return
	}
	const message = "request body must be valid JSON"
	s.writeValidationIssues(w, message, issueMalformedBody(message))
}

// issueRequired names an absent required field.
func issueRequired(field, message string) apigen.ValidationIssue {
	return apigen.ValidationIssue{
		Path:    issuePath(field),
		Code:    apigen.Required,
		Message: message,
	}
}

// issuesOn builds one issue per field for the rules a group of fields
// shares -- the required-list refusals, the mutually exclusive
// narrows, the batch-limit overruns.
func issuesOn(fields []string, code apigen.ValidationIssueCode, message string) []apigen.ValidationIssue {
	issues := make([]apigen.ValidationIssue, len(fields))
	for i, field := range fields {
		issues[i] = apigen.ValidationIssue{
			Path:    issuePath(field),
			Code:    code,
			Message: message,
		}
	}
	return issues
}

// issueInvalidFormat names a value whose shape did not parse as the
// named format (email, url, uuid, date, time, hex, path, cursor).
func issueInvalidFormat(field string, format apigen.ValidationIssueFormat, message string) apigen.ValidationIssue {
	return apigen.ValidationIssue{
		Path:    issuePath(field),
		Code:    apigen.InvalidFormat,
		Format:  &format,
		Message: message,
	}
}

// issueExactFormat names a value of the named shape whose length did
// not match the exact bound (a fixed-width digest, a fixed-length id).
func issueExactFormat(field string, format apigen.ValidationIssueFormat, exact int, message string) apigen.ValidationIssue {
	issue := issueInvalidFormat(field, format, message)
	issue.Exact = &exact
	return issue
}

// issueTooShort names a string under its rune minimum.
func issueTooShort(field string, minimum int, message string) apigen.ValidationIssue {
	return lengthIssue(field, apigen.TooShort, apigen.Characters, &minimum, nil, message)
}

// issueTooLong names a string over its rune maximum.
func issueTooLong(field string, maximum int, message string) apigen.ValidationIssue {
	return lengthIssue(field, apigen.TooLong, apigen.Characters, nil, &maximum, message)
}

// issueTooLongBytes names a string over its byte maximum (the path
// bounds count bytes, not runes).
func issueTooLongBytes(field string, maximum int, message string) apigen.ValidationIssue {
	return lengthIssue(field, apigen.TooLong, apigen.Bytes, nil, &maximum, message)
}

// issueTooFew names a list under its minimum item count.
func issueTooFew(field string, minimum int, message string) apigen.ValidationIssue {
	return lengthIssue(field, apigen.TooFew, apigen.Items, &minimum, nil, message)
}

// issueTooMany names a list over its maximum item count.
func issueTooMany(field string, maximum int, message string) apigen.ValidationIssue {
	return lengthIssue(field, apigen.TooMany, apigen.Items, nil, &maximum, message)
}

// lengthIssue packs the bound that tripped into the issue, with the
// unit the bound counts (values are inclusive bounds).
func lengthIssue(field string, code apigen.ValidationIssueCode, unit apigen.ValidationIssueUnit, minimum, maximum *int, message string) apigen.ValidationIssue {
	issue := apigen.ValidationIssue{
		Path:    issuePath(field),
		Code:    code,
		Unit:    &unit,
		Message: message,
	}
	if minimum != nil {
		value := float64(*minimum)
		issue.Minimum = &value
	}
	if maximum != nil {
		value := float64(*maximum)
		issue.Maximum = &value
	}
	return issue
}

// issueTooSmall names a number under its minimum.
func issueTooSmall(field string, minimum float64, message string) apigen.ValidationIssue {
	return rangedNumberIssue(field, apigen.TooSmall, &minimum, nil, message)
}

// issueTooBig names a number over its maximum.
func issueTooBig(field string, maximum float64, message string) apigen.ValidationIssue {
	return rangedNumberIssue(field, apigen.TooBig, nil, &maximum, message)
}

// rangedIssue picks the side of an inclusive numeric range a value
// fell outside of.
func rangedIssue(field string, value, minimum, maximum float64, message string) apigen.ValidationIssue {
	if value < minimum {
		return issueTooSmall(field, minimum, message)
	}
	return issueTooBig(field, maximum, message)
}

// rangedNumberIssue packs the numeric bound that tripped into the
// issue; the bound is inclusive, as every lumemor numeric range is.
func rangedNumberIssue(field string, code apigen.ValidationIssueCode, minimum, maximum *float64, message string) apigen.ValidationIssue {
	inclusive := true
	return apigen.ValidationIssue{
		Path:      issuePath(field),
		Code:      code,
		Message:   message,
		Minimum:   minimum,
		Maximum:   maximum,
		Inclusive: &inclusive,
	}
}

// issueInvalidChoice names a value outside a finite set of options.
func issueInvalidChoice(field, message string) apigen.ValidationIssue {
	return apigen.ValidationIssue{
		Path:    issuePath(field),
		Code:    apigen.InvalidChoice,
		Message: message,
	}
}

// issueInvalidValue names a value that parsed but carries no valid
// meaning for the field (a rule the enum cannot express: a mismatch,
// a mutual exclusion, an out-of-order pair).
func issueInvalidValue(field, message string) apigen.ValidationIssue {
	return apigen.ValidationIssue{
		Path:    issuePath(field),
		Code:    apigen.InvalidValue,
		Message: message,
	}
}

// issueOn builds an issue for the codes that carry no format, unit or
// bound (`required`, `invalid_choice`, `invalid_value`,
// `malformed_body`, ...).
func issueOn(field string, code apigen.ValidationIssueCode, message string) apigen.ValidationIssue {
	return apigen.ValidationIssue{
		Path:    issuePath(field),
		Code:    code,
		Message: message,
	}
}

// issueFileRejected names an uploaded file the storage layer refused
// (the extension whitelist, the sniffed content type).
func issueFileRejected(field, message string) apigen.ValidationIssue {
	return apigen.ValidationIssue{
		Path:    issuePath(field),
		Code:    apigen.FileRejected,
		Message: message,
	}
}

// writeValidationIssues answers the 400 validation envelope with the
// structured issues; `details.fields` mirrors their dotted paths for
// the clients that predate the issues.
func (s *server) writeValidationIssues(w http.ResponseWriter, message string, issues ...apigen.ValidationIssue) {
	details := map[string]interface{}{"issues": issues}
	if fields := issueFieldNames(issues); len(fields) > 0 {
		details["fields"] = fields
	}
	s.writeError(w, http.StatusBadRequest, apigen.VALIDATIONFAILED, message, &details)
}

// issueFieldNames projects the issues onto their dotted paths, in
// order and without repeats: the legacy `fields` list (a nested path
// reads `params.faceDetectMinScore`, the spelling the pre-issues
// envelope already used there).
func issueFieldNames(issues []apigen.ValidationIssue) []string {
	fields := make([]string, 0, len(issues))
	seen := make(map[string]bool, len(issues))
	for _, issue := range issues {
		name := strings.Join(issue.Path, ".")
		if name == "" || seen[name] {
			continue
		}
		seen[name] = true
		fields = append(fields, name)
	}
	return fields
}
