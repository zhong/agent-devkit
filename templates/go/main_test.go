package main

import (
	"errors"
	"testing"
)

func TestSafeDiv(t *testing.T) {
	t.Parallel()

	got, err := safeDiv(42, 6)
	if err != nil {
		t.Fatalf("unexpected error: %v", err)
	}
	if got != 7 {
		t.Fatalf("got %d, want 7", got)
	}

	_, err = safeDiv(1, 0)
	if !errors.Is(err, errDivideByZero) {
		t.Fatalf("got error %v, want %v", err, errDivideByZero)
	}
}
