# How the assistant builds the model interactively

Principle: the stored rows are the source of truth; diagrams are generated views; the assistant only proposes changes (BC-F7).

## Loop
1. **Scope**: assistant asks which company (tenant) and which view to build first (value network, a value stream, capabilities, scorecard).
2. **Elicit**: guided questions, one topic at a time. Example order:
   - Who are the actors (customers, suppliers, partners, regulators, community, environment)?
   - What does each give and receive (deliverables and value propositions)?
   - For one value proposition, what are the stages (activities) from trigger to delivery?
   - Which capabilities and processes realise each stage?
   - What would tell you this stage works (measures)? Any environmental or social impact?
3. **Enrich (optional)**: with consent, read connected sources (invoices, CRM, calendar patterns, documents) to suggest candidates, each with provenance and a confidence score.
4. **Propose**: assistant writes a `model_proposals` row: a list of operations (add, update, link, remove) plus rationale, sources and confidence.
5. **Preview**: UI renders the proposed change as a diff on the generated diagram (new elements highlighted).
6. **Decide**: owner/admin approves, edits or rejects. Rejections are remembered so the assistant does not re-suggest them.
7. **Apply**: a server function applies approved operations under the user's own session, so RLS still protects every write. Origin is set (assistant-proposed, founder-approved). An audit entry is written.
8. **Check**: coverage report (BC-F13) shows gaps, which seed the next questions.
9. **Iterate**: repeat until coverage is acceptable; version snapshot taken at milestones.

## Guardrails
- Assistant output is a draft; nothing changes without approval.
- Proposals cite sources; low-confidence items are labelled.
- No environmental or social numbers without a stored source (BC-N7).
- Proposals expire if the model changed underneath them (stale check on apply).
- Per-tenant isolation: the assistant context contains only the active tenant's data.

## Proposal operation shape (JSON)
```json
{"ops":[
 {"op":"add","type":"actor","temp_id":"a1","data":{"name":"Retail clients","kind":"customer"}},
 {"op":"add","type":"value_proposition","data":{"name":"Fast onboarding","provider_role":"r1","recipient_role":"r2"}},
 {"op":"link","from":{"type":"activity","id":"..."},"to":{"type":"capability","id":"..."},"relation":"realised_by"}
]}
```
Allowed types: actor, role, value_proposition, deliverable_flow, value_stream, activity, capability, process, scorecard, perspective, objective, measure, okr_cycle, okr_objective, key_result.
