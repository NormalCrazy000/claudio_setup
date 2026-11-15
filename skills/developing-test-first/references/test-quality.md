# Test quality rules

## Contents
- What to test
- Structure
- Isolation and determinism
- Test doubles
- Unit vs integration
- Anti-patterns

## What to test
- Behavior through the public interface, not implementation details. A test must survive a refactoring that does not change behavior.
- Per behavior: happy path, boundaries (empty, zero, one, many, max, off-by-one), invalid input, dependency failures, and every fixed bug (regression test).
- Don't test the language or framework, or trivial getters/setters. Do test your configuration of the framework when it carries logic (mappings, validation rules, routes).
- Every test must be able to fail. Coverage is a hint, not a goal.

## Structure
- Arrange / Act / Assert, visually separated. One Act per test.
- One behavior per test. Several asserts are fine if they check the same behavior.
- The name states scenario and expected outcome (`returns_empty_list_when_no_orders`, `rejectsExpiredToken`), in the project's naming style.
- Same behavior over many inputs → parametrized/table test, not copy-pasted tests.
- Minimal, explicit test data. Builders/factories with defaults for complex objects; override only fields that matter.
- No logic in tests (`if`, loops computing expected values, try/catch). Expected values are literals.

## Isolation and determinism
- Each test passes alone, in any order, in parallel, every time.
- No shared mutable state; reset in setup/teardown.
- Control time, randomness, environment: inject a clock, fix seeds, set env vars per test.
- No real calls to external services in unit tests.
- No `sleep` for async work: wait on a condition with a timeout.
- A flaky test is a bug: fix it, never rerun until green.

## Test doubles
- Prefer: real object → fake (in-memory implementation) → stub → mock.
- Mock only at boundaries you own (repositories, gateways, clocks, publishers). Don't mock value objects, the code under test, or third-party types (wrap them first).
- Verify interactions only when the interaction is the behavior (an email is sent, an event is published). Otherwise assert outputs and state.
- Many mocks needed → the design has too many dependencies; tell the user.

## Unit vs integration
- Unit: in memory, milliseconds; the majority.
- Integration: real DB/broker/filesystem/HTTP, preferably in containers (e.g. Testcontainers) rather than in-memory substitutes that behave differently from production.
- End-to-end: few, only critical user journeys.

## Anti-patterns
- Assertions that cannot fail (only `is not None`, asserting a stub returns what it was stubbed with).
- Tests mirroring the implementation line by line.
- Large snapshots nobody reads.
- Skipped/disabled tests.
- Catching exceptions in the test instead of the framework's expected-exception assertion.
- Tests depending on order or on data left by other tests.
