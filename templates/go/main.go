// Package main provides the {{PROJECT_NAME}} entrypoint.
package main

import (
	"errors"
	"fmt"
	"os"
)

var errDivideByZero = errors.New("division by zero")

func safeDiv(numerator, denominator int) (int, error) {
	if denominator == 0 {
		return 0, errDivideByZero
	}
	return numerator / denominator, nil
}

func run() error {
	result, err := safeDiv(42, 6)
	if err != nil {
		return fmt.Errorf("compute sample quotient: %w", err)
	}
	_, err = fmt.Fprintf(os.Stdout, "{{PROJECT_NAME}} ok: %d\n", result)
	return err
}

func main() {
	if err := run(); err != nil {
		_, _ = fmt.Fprintf(os.Stderr, "error: %v\n", err)
		os.Exit(1)
	}
}
