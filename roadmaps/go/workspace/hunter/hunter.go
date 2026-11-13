// Package hunter is your own library. The second time you write the same
// helper in a quest, move it here with a doc comment and a test.
package hunter

// Must returns v and panics if err is not nil. Use it only for values that
// cannot fail in practice, such as compiling a constant regular expression.
func Must[T any](v T, err error) T {
	if err != nil {
		panic(err)
	}
	return v
}
