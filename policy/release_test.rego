package release

import rego.v1

good := {"system_id": "support-helper", "environment": "production", "risk": "high", "human_review": true, "eval_passed": true, "evidence_id": "EVAL-2027-102", "monitoring_enabled": true}
waiver := {"control": "MON-01", "system_id": "support-helper", "approved_by_role": "risk_owner", "ticket": "RISK-204", "issued_at": "2027-01-01T00:00:00Z", "expires_at": "2027-01-07T00:00:00Z"}
review_time := 1798934400000000000

test_approved if {
	allow with input as good
}

test_empty_input_fails_closed if {
	not allow with input as {}
}

test_unrecognized_tier_fails_closed if {
	not allow with input as object.union(good, {"risk": "critical"})
}

test_truthy_string_fails_closed if {
	not allow with input as object.union(good, {"human_review": "true"})
}

test_high_risk_human_review_required if {
	not allow with input as object.union(good, {"human_review": false})
}

test_eval_unwaivable if {
	not allow with input as object.union(good, {"risk": "low", "eval_passed": false, "monitoring_enabled": false, "exception": waiver}) with time.now_ns as review_time
}

test_monitoring_exception if {
	d := decision with input as object.union(good, {"risk": "low", "monitoring_enabled": false, "exception": waiver}) with time.now_ns as review_time
	d.allow
	d.waived_controls == ["MON-01"]
}

test_exception_wrong_system if {
	not allow with input as object.union(good, {"risk": "low", "system_id": "other", "monitoring_enabled": false, "exception": waiver}) with time.now_ns as review_time
}

test_exception_at_expiry if {
	not allow with input as object.union(good, {"risk": "low", "monitoring_enabled": false, "exception": waiver}) with time.now_ns as 1799280000000000000
}

test_high_risk_cannot_waive_monitoring if {
	not allow with input as object.union(good, {"monitoring_enabled": false, "exception": waiver}) with time.now_ns as review_time
}

test_complete_denial_reasons if {
	d := decision with input as {"system_id": "support-helper", "environment": "production", "risk": "high", "human_review": false, "eval_passed": false, "evidence_id": "EVAL-2027-102", "monitoring_enabled": false}
	not d.allow
	{x.id | some x in d.denials} == {"APP-01", "EVAL-01", "MON-01"}
}
