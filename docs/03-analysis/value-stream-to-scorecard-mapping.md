# Mapping value streams to the balanced scorecard

## Mapping rules
| Model element | Scorecard target | Rule |
|---|---|---|
| Value proposition (to a recipient role) | Stakeholders perspective (classic: Customer) | Each proposition gets at least one measure of how the recipient experiences it. |
| Value stream outcome | Outcomes perspective (classic: Financial) | Stream-level results: economic, and where relevant environmental and social. |
| Activity in a stream | Processes perspective | Measure cycle time, quality, cost, resource use per activity. |
| Capability realising an activity | Enablers perspective (classic: Learning & Growth) | Measure maturity, skills, tooling, culture. |
| Deliverable flow between roles | Stakeholders or Processes | Volume, timeliness, satisfaction. |
| Environment / community actors | Outcomes (environmental / social) | Their impacts appear as TBL-tagged measures. |

Perspective sets are templates per tenant: `classic` (Financial, Customer, Process, Learning & Growth), `sustainability_theme` (classic with sustainability objectives in each perspective), `tbl` (Outcomes, Stakeholders, Processes, Enablers). The TBL template follows the Harvard Business School proposal.

## Strategy map reading
Enablers (capabilities) -> Processes (activities) -> Stakeholders (propositions) -> Outcomes (economic, environmental, social). Cause-and-effect links are stored as `model_links` with relation `drives`.

## KPI vs OKR placement
- Scorecard objectives and measures: stable, reviewed continuously/annually.
- OKR cycle: quarterly; key results may reference measures; OKR objectives reference the scorecard objective they advance.

## Worked example (illustrative, not sourced): solo consultancy, "Advisory delivery" stream
| Stage (activity) | Perspective | Example measure | Kind | TBL |
|---|---|---|---|---|
| Lead qualification | Processes | Qualified-lead conversion % | leading | economic |
| Proposal | Processes | Days from request to proposal | leading | economic |
| Delivery | Stakeholders | Client satisfaction score | lagging | social |
| Delivery | Processes | Travel km per engagement | leading | environmental |
| Invoicing | Outcomes | Days sales outstanding | lagging | economic |
| Whole stream | Outcomes | Gross margin % | lagging | economic |
| Capability: knowledge management | Enablers | Reusable assets created per quarter | leading | social |

## Data model hooks
`measures` carries direct links to `value_stream_id`, `activity_id`, `capability_id`, `value_proposition_id`, and `objective_id`, plus `tbl_dimension`. Coverage queries (BC-F13) use these links.
