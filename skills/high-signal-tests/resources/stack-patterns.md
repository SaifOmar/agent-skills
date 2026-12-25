# Stack Test Idioms

## Go
- Use table-driven tests (`t.Run`) only when cases share identical setup/assertion shape; otherwise keep separate clear test functions.
- Use `t.Helper()` on assertion helpers and `t.TempDir()` for filesystem isolation.
- Prefer real dependencies or tiny in-memory fakes over heavy mock frameworks.
- Run with `go test -race` when touching goroutines, channels, locks, or shared state.

## PHP (Pest / PHPUnit / Laravel)
- Match the repo: if `tests/Pest.php` is used, write Pest; otherwise PHPUnit.
- Use feature/HTTP tests with the test database (transactions/`RefreshDatabase`) for controller, auth, validation, and query boundaries.
- Use unit tests only for pure domain logic; avoid mocking Eloquent/ORM query builders when a real DB test is fast and honest.

## React / Frontend UI
- Query by user-visible semantics: `getByRole`, `getByLabelText`, `getByText` (avoid `data-testid` unless no accessible query fits, and never assert internal state or CSS class names).
- Test real user flows (click, type, submit, loading/error states) using `userEvent`.
- Mock only at the network boundary (e.g. MSW or fetch stub), not child components.

## Database / SQL
- Test constraints (unique, foreign keys, NOT NULL), transactions/rollbacks, and pagination/filtering edge cases against a real test DB whenever available.
- Keep fixtures minimal: create only the rows required for the scenario being asserted.
