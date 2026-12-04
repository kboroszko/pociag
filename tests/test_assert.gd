class_name TestAssert
extends RefCounted
## Lightweight assertion helper for headless GDScript tests.

var failures: Array[String] = []
var checks_run: int = 0


func check(condition: bool, message: String) -> void:
	checks_run += 1
	if not condition:
		failures.append(message)


func eq(actual: Variant, expected: Variant, message: String) -> void:
	checks_run += 1
	if actual != expected:
		failures.append("%s (expected=%s, actual=%s)" % [message, str(expected), str(actual)])


func near(actual: float, expected: float, eps: float, message: String) -> void:
	checks_run += 1
	if absf(actual - expected) > eps:
		failures.append("%s (expected=%.4f, actual=%.4f)" % [message, expected, actual])
