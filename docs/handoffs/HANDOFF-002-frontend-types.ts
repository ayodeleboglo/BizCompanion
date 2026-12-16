// Entity types mirror the BizCompanion spec tables. Company is the data boundary:
// every company-scoped row carries company_id.

export type Role =
  | "founder"
  | "owner"
  | "administrator"
  | "executive"
  | "manager"
  | "employee"
  | "analyst"
  | "external_advisor";

export type Provenance = "observed" | "user_stated" | "inferred";

export interface Explanation {
  claim: string;
  confidence: number; // 0..1
  evidence: string[];
  assumptions: string[];
  missing_evidence: string[];
}

export interface AppUser {
  id: string;
  full_name: string;
  email: string;
}

export interface Portfolio {
  id: string;
  name: string;
  founder_id: string;
}

export interface Company {
  id: string;
  portfolio_id: string;
  name: string;
  industry: string;
  stage: string;
  currency: string;
  scorecard_template: ScorecardTemplate;
}

export interface BusinessUnit {
  id: string;
  company_id: string;
  name: string;
}

export interface Membership {
  id: string;
  user_id: string;
  company_id: string;
  role: Role;
}

export type ScorecardTemplate = "classic" | "sustainability_theme" | "tbl" | "custom";

export interface Scorecard {
  id: string;
  company_id: string;
  name: string;
  template: ScorecardTemplate;
}

export interface Perspective {
  id: string;
  company_id: string;
  scorecard_id: string;
  name: string;
  sort_order: number;
}

export interface StrategicObjective {
  id: string;
  company_id: string;
  perspective_id: string;
  name: string;
  owner: string;
  causes: string[]; // objective ids this one drives (strategy map arrows)
  provenance: Provenance;
}

export type TblTag = "economic" | "environmental" | "social" | "none";

export interface Measure {
  id: string;
  company_id: string;
  objective_id: string | null;
  name: string;
  definition: string;
  owner: string;
  source: string;
  unit: string;
  baseline: number;
  target: number;
  direction: "up" | "down";
  indicator_type: "lagging" | "leading";
  tbl_tag: TblTag;
  threshold_warning: number;
  threshold_critical: number;
}

export interface MeasureValue {
  id: string;
  company_id: string;
  measure_id: string;
  period: string; // YYYY-MM
  value: number;
  recorded_at: string;
  source: string;
}

export interface OkrCycle {
  id: string;
  company_id: string;
  name: string; // e.g. 2026-Q4
  starts_on: string;
  ends_on: string;
  status: "planning" | "active" | "closed";
}

export type OkrStatus = "on_track" | "at_risk" | "off_track" | "done";

export interface OkrObjective {
  id: string;
  company_id: string;
  cycle_id: string;
  title: string;
  owner: string;
  objective_id: string | null; // linked scorecard objective
}

export interface KeyResult {
  id: string;
  company_id: string;
  okr_objective_id: string;
  title: string;
  start_value: number;
  target_value: number;
  current_value: number;
  unit: string;
  measure_id: string | null;
  status: OkrStatus;
}

export type ModelEntityType =
  | "actor"
  | "role"
  | "value_proposition"
  | "deliverable_flow"
  | "value_stream"
  | "activity"
  | "capability"
  | "process"
  | "scorecard"
  | "perspective"
  | "objective"
  | "measure"
  | "okr_cycle"
  | "okr_objective"
  | "key_result";

export interface ModelEntity {
  id: string;
  company_id: string;
  entity_type: ModelEntityType;
  name: string;
  description: string;
  parent_id: string | null;
  links: string[];
  provenance: Provenance;
  owner: string | null;
}

export type OperationKind = "add" | "update" | "link" | "remove";

export interface ProposalOperation {
  id: string;
  op: OperationKind;
  entity_type: ModelEntityType;
  target_id: string | null;
  target_name: string;
  before: Record<string, string> | null;
  after: Record<string, string> | null;
  link_to: string | null;
}

export type ProposalStatus = "pending" | "approved" | "rejected";

export interface ModelProposal {
  id: string;
  company_id: string;
  title: string;
  rationale: string;
  sources: string[];
  confidence: number;
  operations: ProposalOperation[];
  status: ProposalStatus;
  created_at: string;
  created_by: string;
  decided_by: string | null;
  decided_at: string | null;
  decision_note: string | null;
}

export type MemoryKind = "commitment" | "decision" | "relationship" | "goal" | "deferred_idea";

export interface MemoryItem {
  id: string;
  company_id: string;
  kind: MemoryKind;
  title: string;
  detail: string;
  due_on: string | null;
  status: "open" | "done" | "archived";
  provenance: Provenance;
  created_at: string;
}

export type Severity = "low" | "medium" | "high" | "critical";

export interface Risk {
  id: string;
  company_id: string;
  title: string;
  severity: Severity;
  owner: string;
  explanation: Explanation;
}

export interface Approval {
  id: string;
  company_id: string;
  title: string;
  kind: "spend" | "hire" | "contract" | "model_proposal";
  amount: number | null;
  requested_by: string;
  requested_at: string;
  status: "pending" | "approved" | "rejected";
  proposal_id: string | null;
}

export interface Meeting {
  id: string;
  company_id: string;
  title: string;
  starts_at: string;
  with_whom: string;
  prep_note: string;
}

export interface CashPosition {
  company_id: string;
  balance: number;
  monthly_burn: number;
  as_of: string;
  source: string;
}

export interface Initiative {
  id: string;
  company_id: string;
  name: string;
  status: "active" | "blocked" | "done";
  blocker: string | null;
}

export interface Recommendation {
  id: string;
  company_id: string;
  rank: number;
  action: string;
  explanation: Explanation;
}

export interface DailyBrief {
  company: Company;
  generated_at: string;
  top_three: Recommendation[];
  urgent: MemoryItem[];
  meetings: Meeting[];
  anomalies: KpiStatus[];
  okrs: { objective: OkrObjective; key_results: KeyResult[] }[];
  approvals: Approval[];
  risks: Risk[];
  cash: CashPosition;
}

export type Health = "good" | "warning" | "critical";

export interface KpiStatus {
  measure: Measure;
  values: MeasureValue[];
  latest: MeasureValue | null;
  health: Health;
  change_pct: number;
}

export interface PortfolioCompanySummary {
  company: Company;
  role: Role;
  health_score: number; // 0..100
  trend: number[]; // last 6 months health
  open_risks: number;
  critical_risks: number;
  pending_approvals: number;
  blocked_initiatives: number;
  attention_index: number; // 0..100, higher needs more founder attention
  runway_months: number;
}
