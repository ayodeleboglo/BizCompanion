package BizCompanion {
  private import ScalarValues::*;

  // ---- Enumerations ----
  enum def TblDimension { enum economic; enum environmental; enum social; }
  enum def MeasureKind { enum lagging; enum leading; }
  enum def ScorecardTemplate { enum classic; enum sustainabilityTheme; enum tbl; enum custom; }
  enum def MemberRole { enum owner; enum admin; enum member; enum viewer; }
  enum def Origin { enum founder; enum assistant; enum imported; }

  // ---- Tenant and access ----
  part def Founder;
  part def Tenant { attribute name : String; }
  part def Membership { attribute role : MemberRole; }

  // ---- Value network (VDML-aligned) ----
  part def Actor { attribute name : String; attribute kind : String; attribute origin : Origin; }
  part def Role { attribute name : String; }
  part def ValuePropositionElement { attribute name : String; }
  part def DeliverableFlow { attribute deliverable : String; }
  part def ValueNetwork { part actors : Actor[0..*]; part roles : Role[0..*]; part propositions : ValuePropositionElement[0..*]; part flows : DeliverableFlow[0..*]; }

  // ---- Value streams, capabilities, processes ----
  part def Capability { attribute name : String; attribute maturity : Integer; }
  part def ProcessModel { attribute bpmnRef : String; }
  part def Activity { attribute seq : Integer; attribute name : String; }
  part def ValueStream { attribute name : String; part activities : Activity[1..*] ordered; }

  // ---- Measurement ----
  part def Measure { attribute name : String; attribute kind : MeasureKind; attribute dimension : TblDimension[0..1]; attribute target : Real[0..1]; }
  part def MeasureValue { attribute value : Real; attribute source : String; attribute isManual : Boolean; }
  part def Objective { attribute title : String; attribute dimension : TblDimension[0..1]; }
  part def Perspective { attribute name : String; part objectives : Objective[0..*]; }
  part def Scorecard { attribute template : ScorecardTemplate; part perspectives : Perspective[1..*]; }
  part def OkrCycle { attribute name : String; }
  part def OkrObjective { attribute title : String; }
  part def KeyResult { attribute title : String; }

  // ---- Assistant and proposals ----
  item def ActivityEvent { attribute source : String; attribute timestamp : String; }
  item def ProposedAction { attribute irreversible : Boolean; attribute rationale : String; }
  item def ModelProposal { attribute operations : String; attribute confidence : Real; attribute status : String; }
  item def ApprovalDecision { attribute approved : Boolean; }
  port def EventPort { in item event : ActivityEvent; }
  port def ProposalPort { out item proposal : ModelProposal; }
  port def ActionPort { out item action : ProposedAction; }
  port def ApprovalPort { in item decision : ApprovalDecision; }

  // ---- External systems ----
  part def MailCalendarProvider;
  part def AccountingSystem;
  part def CrmSystem;
  part def LlmProvider;

  // ---- Logical architecture ----
  part def ConnectorService { port events : ~EventPort; }
  part def ModelRepository {
    part network : ValueNetwork;
    part streams : ValueStream[0..*];
    part capabilities : Capability[0..*];
    part processes : ProcessModel[0..*];
  }
  part def ScorecardService {
    part scorecards : Scorecard[0..*];
    part measures : Measure[0..*];
    part values : MeasureValue[0..*];
    part cycles : OkrCycle[0..*];
  }
  part def DiagramGenerator;
  part def ReasoningEngine { port actions : ActionPort; port proposals : ProposalPort; }
  part def ApprovalGate { port decisions : ApprovalPort; }
  part def AuditLog;
  part def ObservabilityStack;

  part def BizCompanionSystem {
    part connectors : ConnectorService;
    part repository : ModelRepository;
    part scorecardService : ScorecardService;
    part diagrams : DiagramGenerator;
    part engine : ReasoningEngine;
    part gate : ApprovalGate;
    part audit : AuditLog;
    part observability : ObservabilityStack;
  }

  part def Context {
    part founder : Founder;
    part system : BizCompanionSystem;
    part mail : MailCalendarProvider;
    part accounting : AccountingSystem;
    part crm : CrmSystem;
    part llm : LlmProvider;
    part tenants : Tenant[1..*];
  }

  // ---- Requirements (see docs/02-requirements/requirements.md) ----
  requirement def <'BC-F'> FunctionalRequirement { doc /* Base functional requirement */ }
  requirement def <'BC-N'> NonFunctionalRequirement { doc /* Base quality requirement */ }

  requirement <'BC-F1'> approval : FunctionalRequirement { doc /* Irreversible agent actions require owner/admin approval. */ }
  requirement <'BC-F2'> ingest : FunctionalRequirement { doc /* Ingest events from mail, calendar, accounting, CRM. */ }
  requirement <'BC-F3'> modelPerCompany : FunctionalRequirement { doc /* Separate model per company. */ }
  requirement <'BC-F4'> generateArtefacts : FunctionalRequirement { doc /* Generate context, DFD and process diagrams. */ }
  requirement <'BC-F5'> valueNetwork : FunctionalRequirement { doc /* Maintain a value network per company. */ }
  requirement <'BC-F6'> valueStreams : FunctionalRequirement { doc /* Value streams as ordered activities realised by capabilities and processes. */ }
  requirement <'BC-F7'> interactiveBuild : FunctionalRequirement { doc /* Build the model via propose, review, approve, apply. */ }
  requirement <'BC-F8'> scorecardTemplates : FunctionalRequirement { doc /* Configurable scorecard perspectives incl. triple bottom line. */ }
  requirement <'BC-F9'> mapStreamsToScorecard : FunctionalRequirement { doc /* Map streams, activities, capabilities, propositions to measures and objectives. */ }
  requirement <'BC-F10'> kpis : FunctionalRequirement { doc /* KPIs with targets, direction, kind and TBL tag. */ }
  requirement <'BC-F11'> okrs : FunctionalRequirement { doc /* OKR cycles linked to scorecard objectives and measures. */ }
  requirement <'BC-F12'> ingestActuals : FunctionalRequirement { doc /* Measure actuals with source and timestamp. */ }
  requirement <'BC-F13'> coverage : FunctionalRequirement { doc /* Coverage report of unmeasured elements. */ }
  requirement <'BC-F14'> generateViews : FunctionalRequirement { doc /* Generate value network, value stream, capability and strategy-map diagrams. */ }
  requirement <'BC-N1'> tenantIsolation : NonFunctionalRequirement { doc /* Tenant isolation enforced in the database. */ }
  requirement <'BC-N2'> auditability : NonFunctionalRequirement { doc /* Immutable audit log. */ }
  requirement <'BC-N3'> leastPrivilege : NonFunctionalRequirement { doc /* Minimum OAuth scopes. */ }
  requirement <'BC-N4'> observable : NonFunctionalRequirement { doc /* Traces, metrics, logs. */ }
  requirement <'BC-N5'> provenance : NonFunctionalRequirement { doc /* Every measure value has source and timestamp. */ }
  requirement <'BC-N6'> originVersioned : NonFunctionalRequirement { doc /* Elements record origin and are versioned. */ }
  requirement <'BC-N7'> noInventedNumbers : NonFunctionalRequirement { doc /* Assistant must cite stored sources for environmental and social figures. */ }

  part biz : BizCompanionSystem {
    satisfy approval by gate;
    satisfy ingest by connectors;
    satisfy modelPerCompany by repository;
    satisfy valueNetwork by repository;
    satisfy valueStreams by repository;
    satisfy interactiveBuild by engine;
    satisfy scorecardTemplates by scorecardService;
    satisfy mapStreamsToScorecard by scorecardService;
    satisfy kpis by scorecardService;
    satisfy okrs by scorecardService;
    satisfy ingestActuals by connectors;
    satisfy coverage by scorecardService;
    satisfy generateArtefacts by diagrams;
    satisfy generateViews by diagrams;
    satisfy auditability by audit;
    satisfy observable by observability;
  }

  // ---- Behaviour ----
  action def HandleEvent {
    action ingest; action updateModel; action reason; action requestApproval; action execute;
    first ingest then updateModel; first updateModel then reason;
    first reason then requestApproval; first requestApproval then execute;
  }
  action def BuildModelInteractively {
    action scope; action elicit; action enrich; action propose; action preview; action decide; action apply; action check;
    first scope then elicit; first elicit then enrich; first enrich then propose;
    first propose then preview; first preview then decide; first decide then apply; first apply then check;
  }
}
