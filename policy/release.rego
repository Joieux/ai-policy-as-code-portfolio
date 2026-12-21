package release

import rego.v1

default allow := false

valid if {
	is_object(input)
	is_string(input.system_id)
	count(input.system_id) > 0
	input.environment == "production"
	input.risk in {"low", "high"}
	is_boolean(input.human_review)
	is_boolean(input.eval_passed)
	is_string(input.evidence_id)
	count(input.evidence_id) > 0
	is_boolean(input.monitoring_enabled)
}

exception_valid if {
	e := input.exception
	e.control == "MON-01"
	e.system_id == input.system_id
	e.approved_by_role == "risk_owner"
	is_string(e.ticket)
	count(e.ticket) > 0
	issued := time.parse_rfc3339_ns(e.issued_at)
	expiry := time.parse_rfc3339_ns(e.expires_at)
	issued <= time.now_ns()
	time.now_ns() < expiry
	expiry - issued <= (((7 * 24) * 60) * 60) * 1000000000
}

deny contains {"id": "INPUT-01", "reason": "Missing or invalid production manifest fields."} if {
	not valid
}

deny contains {"id": "EVAL-01", "reason": "Passing evaluation with an evidence reference is required."} if {
	valid
	input.eval_passed == false
}

deny contains {"id": "APP-01", "reason": "High-risk releases require human review."} if {
	valid
	input.risk == "high"
	input.human_review == false
}

deny contains {"id": "MON-01", "reason": "Monitoring must be enabled or have a valid low-risk exception."} if {
	valid
	input.monitoring_enabled == false
	not monitoring_exception_applies
}

monitoring_exception_applies if {
	input.risk == "low"
	exception_valid
}

allow if {
	valid
	count(deny) == 0
}

decision := {"allow": allow, "denials": sort([d | some d in deny]), "waived_controls": sort([c | some c in waived])}

waived contains "MON-01" if {
	allow
	input.monitoring_enabled == false
	monitoring_exception_applies
}
