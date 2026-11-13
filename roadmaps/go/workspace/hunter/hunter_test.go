package hunter

import (
	"errors"
	"testing"
)

func TestMust(t *testing.T) {
	if got := Must(42, nil); got != 42 {
		t.Fatalf("Must(42, nil) = %d, want 42", got)
	}
	defer func() {
		if recover() == nil {
			t.Fatal("Must did not panic on an error")
		}
	}()
	Must(0, errors.New("boom"))
}
