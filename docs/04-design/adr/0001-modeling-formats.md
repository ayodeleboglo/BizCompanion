# ADR 0001: Modeling formats
Status: Proposed (revised)  Date: 2026-12-07

## Context
We need SysML v2, UML, VDML, BPMN and DFD artefacts that are reviewable in Git, usable in tools, and kept consistent with the code.

## Decision
1. **Source of truth is text**: SysML v2 textual (.sysml), PlantUML (.puml), Mermaid (.mmd), BPMN 2.0 XML (.bpmn).
2. **VDML** is kept as XMI (.xmi) because no practical text notation exists; it is the only binary-ish exception.
3. **XMI is generated, not hand-edited**, for exchange with other tools.
4. Diagrams in docs are rendered from the text sources in CI.
5. CI validates syntax: SysML v2 via an open-source parser/tool, PlantUML and Mermaid via CLIs, XML via schema validation.

## Consequences
+ Readable diffs, easy review, AI-friendly.
- VDML tooling is limited; spike it before committing (see risks).
- SysML v2 tooling is young; pin tool versions.
- Round-tripping between text and graphical tools may lose layout.

## Review notes / changes from the first draft
- Added CI validation, which the first draft lacked.
- Declared VDML as the explicit exception.
- Added a traceability rule: each requirement ID (BC-F*, BC-N*) must be referenced by at least one design element and one test.
- Open question: use the SysML v2 REST API as a model store later? Defer until needed.
