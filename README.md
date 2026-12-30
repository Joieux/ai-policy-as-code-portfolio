# Policy-as-code: AI production release gate

[![Portfolio checks](https://github.com/Joieux/ai-policy-as-code-portfolio/actions/workflows/ci.yml/badge.svg)](https://github.com/Joieux/ai-policy-as-code-portfolio/actions/workflows/ci.yml)
[![License: MIT](https://img.shields.io/badge/License-MIT-155142.svg)](LICENSE)

Scenario: a fictional internal customer support assistant is being promoted to production. The gate makes review requirements executable and reports reasons to the release owner. It is a reference implementation, not a deployment or certification.

## Visual Preview

![AI Production Release Gate sample decisions showing ALLOWED exit 0 and DENIED exit 1](docs/screenshots/gate-preview.svg)

| Control | Policy requirement | Result on violation |
|---|---|---|
| `INPUT&#8209;01` | Identify the system, production environment, low/high risk tier, evidence reference and boolean control statuses. | Block malformed or incomplete input. |
| `EVAL&#8209;01` | Evaluation must pass; a reference is required. | Block, not waivable. |
| `APP&#8209;01` | A high-risk release requires human review. | Block, not waivable. |
| `MON&#8209;01` | Monitoring must be enabled. Only a low-risk release can have a system-specific risk owner exception with a ticket, issuance and future expiration, no more than seven days. | Block absent a valid exception, report when waived. |

## Run from the repository root

Requires OPA 1.4.2 (or compatible Rego v1) on PATH and Python 3.10+.

    opa test policy/*.rego -v
    python3 policy/gate.py policy/examples/allowed.json
    python3 policy/gate.py policy/examples/denied.json

The program returns 0 for allow, 1 for explicit deny, 2 for an execution/input error. CI should treat **any** nonzero code as a failed gate. The denied fixture lacks human review, passing evaluation and monitoring. Try changing one field at a time and rerun to demonstrate why the decision changes.

## Trust boundary

This sample uses synthetic fixture data. In a deployed system, risk tier must come from the AI inventory, approval and exception fields from trusted review systems, and evaluation references from the evidence pipeline. A caller must not be allowed to self-attest these fields. Neither a well-formed evidence ID nor a true flag independently verifies the underlying artifact. Bind evaluation and approval to the immutable build identifier and corroborate the current deployment in the compliance monitoring project. Store the decision beside the workflow run, without embedding customer data. Enforce as a required status check; this sample cannot set branch protection.

## Sample decisions

See [allowed](sample-decisions/allowed.json) and [denied](sample-decisions/denied.json) decision outputs.

## Verify policy behavior

The denied example fails evaluation, required human approval, and monitoring. A valid low-risk monitoring exception does not waive evaluation or approval requirements. The included tests exercise the allow and deny paths and exception bounds. Review the trust boundary above before integrating this gate into a release pipeline.

Illustrative framework mapping: [NIST AI RMF 1.0](https://doi.org/10.6028/NIST.AI.100-1), particularly MEASURE and MANAGE. These are illustrative, not certification mappings.

## Scope and limitations

This reference implementation uses synthetic data for demonstration and testing. It is not a production deployment, audit opinion, or certification.

## Related projects

- [AI release policy gate](https://github.com/Joieux/ai-policy-as-code-portfolio)
- [Continuous AI control monitoring](https://github.com/Joieux/ai-compliance-as-code)
- [Evidence-to-remediation workflow](https://github.com/Joieux/ai-grc-remediation-engine)
- [AI risk registry and RACI matrix](https://github.com/Joieux/ai-risk-registry)
- [AI risk assessment matrix generator](https://github.com/Joieux/ai-risk-matrix-portfolio)
