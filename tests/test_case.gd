extends RefCounted
## Base mínima para suites de test. Cada método que empieza por "test_" es un caso.
## Se llama a before_each() antes de cada caso.

var failures: Array[String] = []
var current_test: String = ""


func before_each() -> void:
	pass


func assert_true(condition: bool, message: String = "") -> void:
	if not condition:
		failures.append("%s → esperado verdadero. %s" % [current_test, message])


func assert_false(condition: bool, message: String = "") -> void:
	if condition:
		failures.append("%s → esperado falso. %s" % [current_test, message])


func assert_eq(actual: Variant, expected: Variant, message: String = "") -> void:
	if actual != expected:
		failures.append("%s → obtenido %s, esperado %s. %s" % [current_test, str(actual), str(expected), message])
