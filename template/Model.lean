/-
  Leangineer Generic System Model Template
  Example system (invented): LockerPing — a parcel-locker pickup notification service.

  One Lean model defines the whole system across all 16 scopes and two loops:
    - Release loop: proposal (shared foundations) -> slices -> release report
    - Slice loop:   one thin end-to-end feature (design -> build -> test -> slice report)
  The repository (this model, code, and test results) holds state across sessions.

  Commands:
    lean template/Model.lean              Verify all #guard checks (exit 0 = pass)
    lean --run template/Model.lean        Render the Markdown specification & report
    lean --run template/Model.lean facts  Print each canonical fact and where it is used

  As a project grows, move each `namespace` below into its own `.lean` module file.
-/

namespace Core

structure Fact where
  key      : String
  subject  : String
  property : String
  value    : String
  source   : String
deriving Repr, BEq

inductive Priority where
  | must
  | should
  | nice
deriving Repr, BEq

def Priority.label : Priority -> String
  | .must   => "must"
  | .should => "should"
  | .nice   => "nice"

structure Requirement where
  id       : String
  priority : Priority
  summary  : String
  metric   : String
deriving Repr, BEq

inductive DesignLayer where
  | shared
  | slice (sliceId : String)
deriving Repr, BEq

def DesignLayer.label : DesignLayer -> String
  | .shared    => "shared (up-front)"
  | .slice sid => s!"slice ({sid})"

structure DesignItem where
  id        : String
  scope     : String
  layer     : DesignLayer
  summary   : String
  satisfies : List String
deriving Repr, BEq

structure Decision where
  id           : String
  title        : String
  chosen       : String
  alternatives : List String
  rationale    : String
deriving Repr, BEq

structure TestCase where
  id      : String
  covers  : List String
  command : String
deriving Repr, BEq

inductive TestStatus where
  | pass
  | fail
  | notRun
deriving Repr, BEq

def TestStatus.label : TestStatus -> String
  | .pass   => "PASS"
  | .fail   => "FAIL"
  | .notRun => "NOT RUN"

structure TestResult where
  testId   : String
  status   : TestStatus
  measured : String
  evidence : String
deriving Repr, BEq

inductive SliceStatus where
  | planned
  | inProgress
  | done
  | deferred
deriving Repr, BEq

def SliceStatus.label : SliceStatus -> String
  | .planned    => "PLANNED"
  | .inProgress => "IN PROGRESS"
  | .done       => "DONE"
  | .deferred   => "DEFERRED"

structure Slice where
  id            : String
  title         : String
  goal          : String
  reqIds        : List String
  designIds     : List String
  testIds       : List String
  status        : SliceStatus
  reportSummary : String
deriving Repr, BEq

inductive GapClass where
  | bug
  | designGap
  | goalChange
  | niceToHave
deriving Repr, BEq

structure Gap where
  id              : String
  sliceId         : String
  gapClass        : GapClass
  blocksMustOrSLO : Bool
  summary         : String
  resolved        : Bool
deriving Repr, BEq

structure AmendmentRound where
  round            : Nat
  sliceId          : String
  reason           : String
  gapIds           : List String
  openBlockingGaps : Nat
deriving Repr, BEq

structure Approval where
  id      : String
  gate    : String
  status  : String
  timeBox : String
  costBox : String
  note    : String
deriving Repr, BEq

structure ChangeEntry where
  version : String
  summary : String
deriving Repr, BEq

structure ProseEntry where
  location : String
  text     : String
deriving Repr, BEq

end Core

open Core

/-! ## Scope 0: Canonical Facts (declared once, referenced via `{fact_key}` everywhere) -/
namespace Facts

def all : List Fact := [
  { key := "pickup_code_digits",  subject := "pickup_code",        property := "digit_length",                    value := "6",     source := "UX spec" },
  { key := "hold_window_hours",   subject := "parcel_hold",        property := "duration_hours",                  value := "72",    source := "Operations policy" },
  { key := "expiry_flag_slo_pct", subject := "parcel_hold",        property := "expiry_flag_coverage",            value := "100%",  source := "Operations policy" },
  { key := "expiry_flag_minutes", subject := "parcel_hold",        property := "expiry_flag_lag_minutes",         value := "5",     source := "Operations policy" },
  { key := "notify_p95_seconds",  subject := "notification",       property := "delivery_p95_seconds",            value := "30",    source := "SLO agreement" },
  { key := "availability_slo",    subject := "service",            property := "monthly_availability",            value := "99.5%", source := "SLO agreement" },
  { key := "retention_days",      subject := "recipient_data",     property := "retention_days",                  value := "30",    source := "Privacy policy" },
  { key := "resend_limit",        subject := "code_resend",        property := "max_requests_per_window",         value := "1",     source := "Product spec" },
  { key := "resend_window_hours", subject := "code_resend",        property := "rate_limit_window_hours",         value := "1",     source := "Product spec" },
  { key := "max_sms_retries",     subject := "sms_gateway",        property := "max_retries",                     value := "3",     source := "Amendment" },
  { key := "daily_deposits_cap",  subject := "site_load",          property := "max_daily_deposits",              value := "500",   source := "Capacity assumption" },
  { key := "max_kiosk_attempts",  subject := "kiosk_verification", property := "max_failed_attempts",             value := "5",     source := "Security policy" },
  { key := "budget_hours",        subject := "release_budget",     property := "engineering_hours_cap",           value := "40",    source := "Proposal approval gate" },
  { key := "budget_usd",          subject := "release_budget",     property := "monthly_operating_usd_cap",       value := "120",   source := "Proposal approval gate" },
  { key := "actual_hours",        subject := "release_actuals",    property := "engineering_hours_spent",         value := "34",    source := "Slice reports" },
  { key := "projected_usd",       subject := "release_actuals",    property := "monthly_operating_usd_projected", value := "85",    source := "Cost projection" }
]

def lookup (facts : List Fact) (key : String) : Option String :=
  (facts.find? (fun f => f.key == key)).map (fun f => f.value)

end Facts

/-! ## Scope 1: Requirements -/
namespace Requirements

def all : List Requirement := [
  { id := "REQ-01", priority := .must,
    summary := "Deliver a {pickup_code_digits}-digit pickup code after parcel deposit",
    metric  := "p95 delivery latency <= {notify_p95_seconds}s" },
  { id := "REQ-02", priority := .must,
    summary := "Expire unclaimed parcels after {hold_window_hours}h and notify courier",
    metric  := "{expiry_flag_slo_pct} of expired holds flagged within {expiry_flag_minutes} minutes of deadline" },
  { id := "REQ-03", priority := .must,
    summary := "Redact recipient phone in logs and purge records after {retention_days} days",
    metric  := "No raw phone numbers in log scan; purge job deletes rows older than {retention_days} days" },
  { id := "REQ-04", priority := .should,
    summary := "Allow recipient to request up to {resend_limit} pickup-code resend per rate-limit window",
    metric  := "Resend rate-limited to {resend_limit} per parcel per {resend_window_hours}h" }
]

end Requirements

/-! ## Scope 2: UI/UX Design Guideline (slice-local) -/
namespace UIUX

def items : List DesignItem := [
  { id := "DES-UI-01", scope := "UI/UX", layer := .slice "SLC-01",
    summary := "SMS template displays {pickup_code_digits}-digit code, locker bay, and {hold_window_hours}h expiry",
    satisfies := ["REQ-01", "REQ-02"] }
]

end UIUX

/-! ## Scope 3: Data Model (shared up-front) -/
namespace DataModel

def items : List DesignItem := [
  { id := "DES-DATA-01", scope := "Data Model", layer := .shared,
    summary := "ParcelDeposit(id, locker_id, phone_hash, deposited_at, expires_at, state) holding {hold_window_hours}h windows and purging after {retention_days} days, plus PickupToken(deposit_id, code_hash, attempts)",
    satisfies := ["REQ-01", "REQ-02", "REQ-03"] }
]

end DataModel

/-! ## Scope 4: API Contracts (shared up-front) -/
namespace API

def items : List DesignItem := [
  { id := "DES-API-01", scope := "API", layer := .shared,
    summary := "POST /v1/deposits, POST /v1/pickups/verify ({pickup_code_digits}-digit token), and POST /v1/deposits/:id/resend (capped at {resend_limit} per {resend_window_hours}h) with idempotency key header",
    satisfies := ["REQ-01", "REQ-04"] }
]

end API

/-! ## Scope 5: Architecture & Decisions (shared up-front) -/
namespace Architecture

def items : List DesignItem := [
  { id := "DES-ARCH-01", scope := "Architecture", layer := .shared,
    summary := "Single HTTP service + SQLite WAL store + bounded retry worker (max {max_sms_retries} SMS retries)",
    satisfies := ["REQ-01", "REQ-02"] }
]

def decisions : List Decision := [
  { id := "ADR-01",
    title := "Use SQLite WAL for deposit and retry state",
    chosen := "SQLite WAL on local volume",
    alternatives := ["PostgreSQL cluster", "External message broker"],
    rationale := "Single-site load (< {daily_deposits_cap} deposits/day) fits one node without extra infrastructure." }
]

end Architecture

/-! ## Scope 6: Security (shared up-front) -/
namespace Security

def items : List DesignItem := [
  { id := "DES-SEC-01", scope := "Security", layer := .shared,
    summary := "Store salted SHA-256 hashes of {pickup_code_digits}-digit codes, constant-time verification, lock after {max_kiosk_attempts} failed kiosk attempts",
    satisfies := ["REQ-01", "REQ-03"] }
]

end Security

/-! ## Scope 7: Privacy & Legal (slice-local) -/
namespace PrivacyLegal

def items : List DesignItem := [
  { id := "DES-PRIV-01", scope := "Privacy/Legal", layer := .slice "SLC-03",
    summary := "Mask phone numbers before logging and run nightly purge after {retention_days} days",
    satisfies := ["REQ-03"] }
]

end PrivacyLegal

/-! ## Scope 8: Accessibility (slice-local) -/
namespace Accessibility

def items : List DesignItem := [
  { id := "DES-A11Y-01", scope := "Accessibility", layer := .slice "SLC-01",
    summary := "Plain-text SMS for the {pickup_code_digits}-digit code without image-only codes; kiosk keypad has tactile markers and high-contrast prompt",
    satisfies := ["REQ-01"] }
]

end Accessibility

/-! ## Scope 9: SRE (SLI/SLO, shared up-front) -/
namespace SRE

def items : List DesignItem := [
  { id := "DES-SRE-01", scope := "SRE", layer := .shared,
    summary := "SLI: deposit-to-SMS p95 <= {notify_p95_seconds}s; monthly availability SLO >= {availability_slo}",
    satisfies := ["REQ-01", "REQ-02"] }
]

end SRE

/-! ## Scope 10: Tests -/
namespace Tests

def all : List TestCase := [
  { id := "TST-01", covers := ["REQ-01"], command := "pytest tests/test_notify.py" },
  { id := "TST-02", covers := ["REQ-02"], command := "pytest tests/test_expiry.py" },
  { id := "TST-03", covers := ["REQ-03"], command := "pytest tests/test_privacy.py" },
  { id := "TST-04", covers := ["REQ-04"], command := "pytest tests/test_resend.py" }
]

end Tests

/-! ## Scope 11: Deployment & Operations (shared up-front) -/
namespace Operations

def items : List DesignItem := [
  { id := "DES-OPS-01", scope := "Operations", layer := .shared,
    summary := "Single container with daily encrypted SQLite snapshot targeting {availability_slo} availability; rollback restores previous image tag and snapshot",
    satisfies := ["REQ-02"] }
]

end Operations

/-! ## Scope 12: Risks (shared up-front) -/
namespace Risks

def items : List DesignItem := [
  { id := "DES-RISK-01", scope := "Risks", layer := .shared,
    summary := "Mitigate transient SMS gateway failures via exponential backoff up to {max_sms_retries} retries to hold p95 <= {notify_p95_seconds}s, with dead-letter alert",
    satisfies := ["REQ-01"] }
]

end Risks

/-! ## Scope 13: Cost (shared up-front) -/
namespace Cost

def items : List DesignItem := [
  { id := "DES-COST-01", scope := "Cost", layer := .shared,
    summary := "Delivery capped at {budget_hours} engineering hours and ${budget_usd}/month operating cost",
    satisfies := ["REQ-01"] }
]

end Cost

/-! ## Slice Loop Plan & Slice Reports (design -> build -> test -> slice report) -/
namespace Slices

def all : List Slice := [
  { id := "SLC-01",
    title := "Deposit & Pickup Notification",
    goal := "Deliver {pickup_code_digits}-digit pickup SMS within p95 <= {notify_p95_seconds}s end-to-end",
    reqIds := ["REQ-01"],
    designIds := ["DES-DATA-01", "DES-API-01", "DES-ARCH-01", "DES-SEC-01", "DES-SRE-01", "DES-UI-01", "DES-A11Y-01"],
    testIds := ["TST-01"],
    status := .done,
    reportSummary := "TST-01 passed under p95 <= {notify_p95_seconds}s after bounded {max_sms_retries}-retry amendment." },
  { id := "SLC-02",
    title := "Hold Expiry & Courier Notice",
    goal := "Expire unclaimed holds after {hold_window_hours}h and flag {expiry_flag_slo_pct} within {expiry_flag_minutes} minutes",
    reqIds := ["REQ-02"],
    designIds := ["DES-DATA-01", "DES-ARCH-01", "DES-SRE-01", "DES-OPS-01"],
    testIds := ["TST-02"],
    status := .done,
    reportSummary := "TST-02 passed; courier notices fired within {expiry_flag_minutes} minutes of {hold_window_hours}h deadline." },
  { id := "SLC-03",
    title := "Phone Redaction & Retention Purge",
    goal := "Redact logged phone numbers and purge expired rows after {retention_days} days",
    reqIds := ["REQ-03"],
    designIds := ["DES-DATA-01", "DES-SEC-01", "DES-PRIV-01"],
    testIds := ["TST-03"],
    status := .done,
    reportSummary := "TST-03 passed; log scan clean and rows past {retention_days} days removed." },
  { id := "SLC-04",
    title := "Pickup Code Resend",
    goal := "Expose resend capped at {resend_limit} per parcel per {resend_window_hours}h",
    reqIds := ["REQ-04"],
    designIds := ["DES-API-01"],
    testIds := ["TST-04"],
    status := .deferred,
    reportSummary := "Deferred to backlog as non-must scope to stay inside {budget_hours}h box." }
]

end Slices

/-! ## Scope 14: Approvals (Release Loop Gates) -/
namespace Approvals

def all : List Approval := [
  { id := "APP-proposal", gate := "Release Proposal", status := "APPROVED",
    timeBox := "{budget_hours}h",
    costBox := "${budget_usd}/month",
    note := "Approved shared foundations and slices SLC-01 to SLC-03 for must-scope REQ-01 to REQ-03; REQ-04 optional." },
  { id := "APP-release", gate := "Release Report", status := "PENDING",
    timeBox := "{actual_hours}h actual",
    costBox := "${projected_usd}/month projected",
    note := "All must slices SLC-01 to SLC-03 done; awaiting human acceptance of release report." }
]

end Approvals

/-! ## Scope 15: Results (measured by real tests, never invented) -/
namespace Results

def all : List TestResult := [
  { testId := "TST-01", status := .pass,   measured := "p95 = 11.4s over 200 synthetic deposits", evidence := "ci-run-1042" },
  { testId := "TST-02", status := .pass,   measured := "50/50 expired holds flagged in < 20s",    evidence := "ci-run-1042" },
  { testId := "TST-03", status := .pass,   measured := "0 raw phone numbers; 31d rows purged",    evidence := "ci-run-1042" },
  { testId := "TST-04", status := .notRun, measured := "Deferred (should-priority, out of box)",  evidence := "backlog-04" }
]

end Results

/-! ## Scope 16: Change History & Loop Control -/
namespace ChangeHistory

def all : List ChangeEntry := [
  { version := "0.1.0", summary := "Initial approved release proposal for LockerPing" },
  { version := "0.1.1", summary := "Amendment during SLC-01: add bounded {max_sms_retries}-retry cap to protect REQ-01 SLO" }
]

end ChangeHistory

namespace LoopControl

def maxAmendmentsPerRelease : Nat := 2
def initialOpenBlockingGaps : Nat := 1

def gaps : List Gap := [
  { id := "GAP-01", sliceId := "SLC-01", gapClass := .designGap, blocksMustOrSLO := true,
    summary := "SMS gateway upstream bursts drop notifications unless bounded {max_sms_retries}-retry backoff is designed",
    resolved := true },
  { id := "GAP-02", sliceId := "SLC-02", gapClass := .bug, blocksMustOrSLO := false,
    summary := "Off-by-one minute rounding on hold expiry banner (fixed directly in code)",
    resolved := true },
  { id := "GAP-03", sliceId := "SLC-01", gapClass := .niceToHave, blocksMustOrSLO := false,
    summary := "Add multilingual SMS templates (deferred to backlog)",
    resolved := false }
]

def amendments : List AmendmentRound := [
  { round := 1,
    sliceId := "SLC-01",
    reason := "Add bounded retry cap ({max_sms_retries} retries) to satisfy REQ-01 latency SLO",
    gapIds := ["GAP-01"],
    openBlockingGaps := 0 }
]

end LoopControl

/-! ## Placeholder Parser, Digit Guard & Prose Registry -/
namespace Prose

inductive Segment where
  | literal (text : String)
  | placeholder (key : String)
deriving Repr, BEq

private def parseAux : List Char -> Bool -> List Char -> List Segment -> Option (List Segment)
  | [], true, _, _ => none
  | [], false, buf, acc =>
    let acc' := if buf.isEmpty then acc else Segment.literal (String.ofList buf.reverse) :: acc
    some acc'.reverse
  | '{' :: rest, false, buf, acc =>
    let acc' := if buf.isEmpty then acc else Segment.literal (String.ofList buf.reverse) :: acc
    parseAux rest true [] acc'
  | '{' :: _, true, _, _ => none
  | '}' :: _, false, _, _ => none
  | '}' :: rest, true, buf, acc =>
    if buf.isEmpty then none
    else parseAux rest false [] (Segment.placeholder (String.ofList buf.reverse) :: acc)
  | c :: rest, inBrace, buf, acc =>
    parseAux rest inBrace (c :: buf) acc

def parse (s : String) : Option (List Segment) :=
  parseAux s.toList false [] []

def placeholdersIn (s : String) : List String :=
  match parse s with
  | none => []
  | some segs =>
    segs.filterMap fun
      | .placeholder k => some k
      | .literal _     => none

def render (facts : List Fact) (s : String) : String :=
  match parse s with
  | none => s!"<invalid-template:{s}>"
  | some segs =>
    String.join (segs.map fun
      | .literal t     => t
      | .placeholder k => (Facts.lookup facts k).getD s!"<missing:{k}>")

private def tokenizeAux : List Char -> List Char -> List String -> List String
  | [], cur, acc =>
    let acc' := if cur.isEmpty then acc else String.ofList cur.reverse :: acc
    acc'.reverse
  | c :: rest, cur, acc =>
    if c.isAlphanum || c == '-' then
      tokenizeAux rest (c :: cur) acc
    else
      let acc' := if cur.isEmpty then acc else String.ofList cur.reverse :: acc
      tokenizeAux rest [] acc'

def extractTokens (s : String) : List String :=
  tokenizeAux s.toList [] []

-- Small explicit allowlist for identifiers and fixed technical names containing digits.
def allowedLiteralTokens : List String :=
  ["p95", "p99", "v1", "SHA-256"]

def isAllDigits (s : String) : Bool :=
  !s.isEmpty && s.toList.all Char.isDigit

def isAllowedIdToken (tok : String) : Bool :=
  match tok.splitOn "-" with
  | [pfx, num] =>
    (["REQ", "ADR", "TST", "SLC", "GAP", "AMD"].contains pfx) && isAllDigits num
  | ["DES", scopeTag, num] =>
    !scopeTag.isEmpty &&
    scopeTag.toList.all (fun c => c.isUpper || c.isDigit) &&
    isAllDigits num
  | _ => false

def tokenAllowed (tok : String) : Bool :=
  if !(tok.toList.any Char.isDigit) then
    true
  else
    allowedLiteralTokens.contains tok || isAllowedIdToken tok

def literalHasNoDisallowedDigits (s : String) : Bool :=
  (extractTokens s).all tokenAllowed

def rawProseHasNoDisallowedDigits (s : String) : Bool :=
  match parse s with
  | none => false
  | some segs =>
    segs.all fun
      | .placeholder _ => true
      | .literal t     => literalHasNoDisallowedDigits t

end Prose

/-! ## Automated Checks (build fails if any guard evaluates to false) -/
namespace Checks

def allDesigns : List DesignItem :=
  UIUX.items ++ DataModel.items ++ API.items ++ Architecture.items ++
  Security.items ++ PrivacyLegal.items ++ Accessibility.items ++
  SRE.items ++ Operations.items ++ Risks.items ++ Cost.items

def allProse : List ProseEntry :=
  (Requirements.all.flatMap fun r => [
    { location := s!"{r.id}.summary", text := r.summary },
    { location := s!"{r.id}.metric",  text := r.metric }
  ]) ++
  (allDesigns.map fun d =>
    { location := s!"{d.id}.summary", text := d.summary }) ++
  (Architecture.decisions.flatMap fun d => [
    { location := s!"{d.id}.title",     text := d.title },
    { location := s!"{d.id}.chosen",    text := d.chosen },
    { location := s!"{d.id}.rationale", text := d.rationale }
  ] ++ d.alternatives.map fun alt =>
    { location := s!"{d.id}.alternative", text := alt }) ++
  (Slices.all.flatMap fun s => [
    { location := s!"{s.id}.title",         text := s.title },
    { location := s!"{s.id}.goal",          text := s.goal },
    { location := s!"{s.id}.reportSummary", text := s.reportSummary }
  ]) ++
  (Approvals.all.flatMap fun a => [
    { location := s!"{a.id}.timeBox", text := a.timeBox },
    { location := s!"{a.id}.costBox", text := a.costBox },
    { location := s!"{a.id}.note",    text := a.note }
  ]) ++
  (LoopControl.gaps.map fun g =>
    { location := s!"{g.id}.summary", text := g.summary }) ++
  (LoopControl.amendments.map fun a =>
    { location := s!"AMD-{a.round}.reason", text := a.reason }) ++
  (ChangeHistory.all.map fun c =>
    { location := s!"CHG-{c.version}.summary", text := c.summary })

def noDuplicates [BEq α] (xs : List α) : Bool :=
  match xs with
  | [] => true
  | x :: rest => !(rest.contains x) && noDuplicates rest

def trimString (s : String) : String :=
  let cs := s.toList.dropWhile Char.isWhitespace
  String.ofList (cs.reverse.dropWhile Char.isWhitespace).reverse

def normKey (s : String) : String :=
  (trimString s).toLower

def uniqueFactKeys (facts : List Fact) : Bool :=
  noDuplicates (facts.map fun f => normKey f.key)

def uniqueFactSubjectProperty (facts : List Fact) : Bool :=
  noDuplicates (facts.map fun f => (normKey f.subject, normKey f.property))

def allPlaceholdersValid (facts : List Fact) (entries : List ProseEntry) : Bool :=
  entries.all fun e =>
    match Prose.parse e.text with
    | none => false
    | some segs =>
      segs.all fun
        | .literal _     => true
        | .placeholder k => (Facts.lookup facts k).isSome

def locationsForFact (entries : List ProseEntry) (key : String) : List String :=
  entries.filterMap fun e =>
    if (Prose.placeholdersIn e.text).contains key then some e.location else none

def noUnusedFacts (facts : List Fact) (entries : List ProseEntry) : Bool :=
  facts.all fun f => !(locationsForFact entries f.key).isEmpty

def noRawDigitsInProse (entries : List ProseEntry) : Bool :=
  entries.all fun e => Prose.rawProseHasNoDisallowedDigits e.text

def sharedUpFrontScopes : List String :=
  ["Data Model", "API", "Security", "SRE"]

def sharedScopesDesignedUpFront (designs : List DesignItem) : Bool :=
  designs.all fun d =>
    if sharedUpFrontScopes.contains d.scope then
      d.layer == .shared
    else
      true

def uniqueSliceIds (slices : List Slice) : Bool :=
  noDuplicates (slices.map fun s => s.id)

def designSliceRefsValid (designs : List DesignItem) (slices : List Slice) : Bool :=
  let sliceIds := slices.map fun s => s.id
  designs.all fun d =>
    match d.layer with
    | .shared    => true
    | .slice sid => sliceIds.contains sid

def sliceRefsValid
    (slices : List Slice)
    (reqs : List Requirement)
    (designs : List DesignItem)
    (tests : List TestCase) : Bool :=
  let reqIds := reqs.map fun r => r.id
  let designIds := designs.map fun d => d.id
  let testIds := tests.map fun t => t.id
  slices.all fun s =>
    !s.reqIds.isEmpty &&
    !s.designIds.isEmpty &&
    !s.testIds.isEmpty &&
    s.reqIds.all (fun rid => reqIds.contains rid) &&
    s.designIds.all (fun did => designIds.contains did) &&
    s.testIds.all (fun tid => testIds.contains tid)

def everyReqHasDesign (reqs : List Requirement) (designs : List DesignItem) : Bool :=
  reqs.all fun r =>
    designs.any fun d => d.satisfies.contains r.id

def everyReqHasTest (reqs : List Requirement) (tests : List TestCase) : Bool :=
  reqs.all fun r =>
    tests.any fun t => t.covers.contains r.id

def everyTestHasResult (tests : List TestCase) (results : List TestResult) : Bool :=
  tests.all fun t =>
    results.any fun res => res.testId == t.id

def everyMustReqPasses
    (reqs : List Requirement)
    (tests : List TestCase)
    (results : List TestResult) : Bool :=
  reqs.all fun r =>
    if r.priority != .must then true
    else
      tests.any fun t =>
        t.covers.contains r.id &&
        results.any fun res => res.testId == t.id && res.status == .pass

def everyMustReqInDoneSlice (reqs : List Requirement) (slices : List Slice) : Bool :=
  reqs.all fun r =>
    if r.priority != .must then true
    else slices.any fun s => s.status == .done && s.reqIds.contains r.id

def doneSlicesHavePassingTests (slices : List Slice) (results : List TestResult) : Bool :=
  slices.all fun s =>
    if s.status != .done then true
    else
      s.testIds.all fun tid =>
        results.any fun res => res.testId == tid && res.status == .pass

def amendmentsWithinLimit (limit : Nat) (amendments : List AmendmentRound) : Bool :=
  amendments.length <= limit

def onlyBlockingDesignGapsAmend (gaps : List Gap) (amendments : List AmendmentRound) : Bool :=
  amendments.all fun a =>
    !a.gapIds.isEmpty &&
    a.gapIds.all fun gid =>
      match gaps.find? (fun g => g.id == gid) with
      | some g => g.gapClass == .designGap && g.blocksMustOrSLO
      | none => false

def strictlyDecreasing (prev : Nat) (rounds : List AmendmentRound) : Bool :=
  match rounds with
  | [] => true
  | r :: rest => r.openBlockingGaps < prev && strictlyDecreasing r.openBlockingGaps rest

def gapAndAmendmentSlicesValid
    (slices : List Slice)
    (gaps : List Gap)
    (amendments : List AmendmentRound) : Bool :=
  let sliceIds := slices.map fun s => s.id
  gaps.all (fun g => sliceIds.contains g.sliceId) &&
  amendments.all (fun a => sliceIds.contains a.sliceId)

-- 1. Canonical facts & claim-drift prevention (placeholders, no unused facts, no hand-typed digits)
#guard uniqueFactKeys Facts.all
#guard uniqueFactSubjectProperty Facts.all
#guard allPlaceholdersValid Facts.all allProse
#guard noUnusedFacts Facts.all allProse
#guard noRawDigitsInProse allProse

-- 2. Two loops: shared up-front foundations + vertical slices
#guard sharedScopesDesignedUpFront allDesigns
#guard uniqueSliceIds Slices.all
#guard designSliceRefsValid allDesigns Slices.all
#guard sliceRefsValid Slices.all Requirements.all allDesigns Tests.all
#guard everyMustReqInDoneSlice Requirements.all Slices.all
#guard doneSlicesHavePassingTests Slices.all Results.all

-- 3. Full traceability: requirement -> design -> test -> result, and every must passes
#guard everyReqHasDesign Requirements.all allDesigns
#guard everyReqHasTest Requirements.all Tests.all
#guard everyTestHasResult Tests.all Results.all
#guard everyMustReqPasses Requirements.all Tests.all Results.all

-- 4. Loop control: max 2 amendments, only blocking design gaps reopen, open gaps decrease
#guard amendmentsWithinLimit LoopControl.maxAmendmentsPerRelease LoopControl.amendments
#guard onlyBlockingDesignGapsAmend LoopControl.gaps LoopControl.amendments
#guard strictlyDecreasing LoopControl.initialOpenBlockingGaps LoopControl.amendments
#guard gapAndAmendmentSlicesValid Slices.all LoopControl.gaps LoopControl.amendments

end Checks

/-! ## Generated Markdown Report & Facts Usage View -/
namespace Render

def sub (s : String) : String :=
  Prose.render Facts.all s

def reqRow (r : Requirement) : String :=
  let ds := Checks.allDesigns.filter (fun d => d.satisfies.contains r.id)
  let ts := Tests.all.filter (fun t => t.covers.contains r.id)
  let designIds := String.intercalate ", " (ds.map (fun d => d.id))
  let testIds := String.intercalate ", " (ts.map (fun t => t.id))
  let statuses := ts.map fun t =>
    match Results.all.find? (fun res => res.testId == t.id) with
    | some res => res.status.label
    | none => "MISSING"
  let statusStr := String.intercalate ", " statuses
  s!"| {r.id} | {r.priority.label} | {sub r.summary} | {sub r.metric} | {designIds} | {testIds} | {statusStr} |"

def sliceRow (s : Slice) : String :=
  let reqStr := String.intercalate ", " s.reqIds
  let testStr := String.intercalate ", " s.testIds
  s!"| {s.id} | {sub s.title} | {s.status.label} | {reqStr} | {testStr} | {sub s.reportSummary} |"

def renderMarkdown : String :=
  let header := [
    "# LockerPing — System Specification & Release Report",
    "",
    "Generated from `template/Model.lean`. Do not edit generated output by hand.",
    "",
    "## Canonical Facts",
    "| Key | Subject | Property | Value | Source |",
    "|-----|---------|----------|-------|--------|"
  ]
  let factRows := Facts.all.map fun f =>
    s!"| `{f.key}` | {f.subject} | {f.property} | {f.value} | {f.source} |"
  let sharedHeader := [
    "",
    "## Shared Up-Front Design (Release Loop)",
    "| ID | Scope | Summary |",
    "|----|-------|---------|"
  ]
  let sharedRows := (Checks.allDesigns.filter (fun d => d.layer == .shared)).map fun d =>
    s!"| {d.id} | {d.scope} | {sub d.summary} |"
  let sliceDesignHeader := [
    "",
    "## Slice-Local Design (Slice Loop)",
    "| ID | Slice | Scope | Summary |",
    "|----|-------|-------|---------|"
  ]
  let sliceDesignRows := (Checks.allDesigns.filter (fun d => d.layer != .shared)).map fun d =>
    s!"| {d.id} | {d.layer.label} | {d.scope} | {sub d.summary} |"
  let decisionHeader := [
    "",
    "## Architecture Decisions"
  ]
  let decisionRows := Architecture.decisions.map fun d =>
    s!"- **{d.id} — {sub d.title}:** {sub d.chosen}. Rationale: {sub d.rationale}"
  let sliceHeader := [
    "",
    "## Slice Loop Plan & Reports (design -> build -> test -> slice report)",
    "| Slice | Title | Status | Reqs | Tests | Slice Report |",
    "|-------|-------|--------|------|-------|--------------|"
  ]
  let sliceRows := Slices.all.map sliceRow
  let traceHeader := [
    "",
    "## Traceability Matrix (Requirement -> Design -> Test -> Result)",
    "| Req | Priority | Summary | Metric | Design | Test | Status |",
    "|-----|----------|---------|--------|--------|------|--------|"
  ]
  let traceRows := Requirements.all.map reqRow
  let loopHeader := [
    "",
    "## Loop Control",
    s!"- Amendments used: {LoopControl.amendments.length} / {LoopControl.maxAmendmentsPerRelease}",
    s!"- Initial open blocking gaps: {LoopControl.initialOpenBlockingGaps}",
    s!"- Remaining open blocking gaps: {(LoopControl.amendments.getLast?.map (fun a => a.openBlockingGaps)).getD LoopControl.initialOpenBlockingGaps}"
  ]
  let approvalHeader := [
    "",
    "## Release Gates",
    "| Gate | Status | Time Box | Cost Box | Note |",
    "|------|--------|----------|----------|------|"
  ]
  let approvalRows := Approvals.all.map fun a =>
    s!"| {a.gate} | {a.status} | {sub a.timeBox} | {sub a.costBox} | {sub a.note} |"
  let deferred := Results.all.filter (fun r => r.status != .pass)
  let deferredSection := [
    "",
    "## Deferred / Non-Passing Items"
  ] ++ deferred.map (fun r => s!"- `{r.testId}` ({r.status.label}): {r.measured} [{r.evidence}]")
  String.intercalate "\n"
    (header ++ factRows ++ sharedHeader ++ sharedRows ++ sliceDesignHeader ++ sliceDesignRows ++
     decisionHeader ++ decisionRows ++
     sliceHeader ++ sliceRows ++ traceHeader ++ traceRows ++ loopHeader ++
     approvalHeader ++ approvalRows ++ deferredSection)

def renderFactsUsage : String :=
  let header := [
    "Canonical Facts & Usage",
    "=======================",
    ""
  ]
  let rows := Facts.all.flatMap fun f =>
    let locs := Checks.locationsForFact Checks.allProse f.key
    let locStr := String.intercalate ", " locs
    [
      s!"- {f.key} [{f.subject}.{f.property}] = {f.value} (source: {f.source})",
      s!"  used in: {locStr}"
    ]
  String.intercalate "\n" (header ++ rows)

end Render

def main (args : List String) : IO Unit := do
  match args with
  | [] | ["render"] => IO.println Render.renderMarkdown
  | ["facts"]       => IO.println Render.renderFactsUsage
  | other =>
    IO.eprintln s!"Unknown arguments: {String.intercalate " " other}"
    IO.eprintln "Usage: lean --run template/Model.lean [render | facts]"
    IO.Process.exit 1
