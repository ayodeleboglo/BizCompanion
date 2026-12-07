# Market and competitors
_Status: researched draft, 2026-12-07. Mostly vendor and analyst web pages; prices change and some conflict. Verify before relying on them._

## 1. Problem and target user
Founders who run several companies juggle inboxes, calendars, finance, and the structure of each business. Existing assistants manage tasks; none found manage the business model itself.

## 2. Market size (analyst estimates; they disagree)
| Source | Scope | Figures |
|---|---|---|
| MarketsandMarkets (Oct 2026) | AI assistants | $7.11B in 2026 to $26.75B by 2031, 30.4% CAGR [web:63][web:73] |
| Technavio (Apr 2026) | Personal AI assistants | +$12.36B 2025-2030, 34.8% CAGR [web:66] |
| Research and Markets | Personal AI assistants | $3.4B (2025) to $4.84B (2026); $19.63B by 2030 [web:68] |
| Market.us (Apr 2025) | Personal AI assistants | $2.23B (2024) to $56.3B by 2034, 38.1% CAGR [web:67] |
Takeaway: all show 30-40% growth, but definitions differ widely. Do not use a single figure in a pitch without stating the source.

## 3. Competitor landscape
| Category | Product | What it does | Price seen |
|---|---|---|---|
| Calendar/time | Motion | Auto-schedules tasks, projects, docs | about $19-49/mo [web:5][web:11] |
| Calendar/time | Reclaim.ai | Focus time, habits, buffers | free to about $22/user/mo [web:6][web:11] |
| Email | Fyxer | Drafts replies in your voice, triage, meeting extraction | $22.50-$37 per user/mo (sources differ) [web:49][web:58] |
| Email | Superhuman Mail | Fast email client with AI | $25-$33 per member/mo annual [web:49] |
| Agents | Lindy | No-code agents for email, calendar, CRM, calls; credit-based; outside actions wait for approval | from $29.99 per user/mo (also shown as $49.99) [web:64][web:72][web:75] |
| Suite AI | Microsoft 365 Copilot | AI inside Microsoft 365 | Business add-on $18 promo to Dec 31, 2026, regular $21; enterprise $30 [web:48][web:52][web:55] |
| Suite AI | Gemini Enterprise (Google) | Workspace-centred agents, connectors | Business from $21, Standard/Plus from $30 per seat [web:55] |
| Automation | Zapier | 10,000+ app integrations, AI agents | tiered [web:7] |
| Workspace | Notion AI | Agents over docs and wiki | $20/seat Business [web:11] |
| Enterprise architecture | SAP LeanIX, Ardoq, Bizzdesign, Avolution | Architecture repositories, ArchiMate, BPMN, dependency analysis | $5-15K/yr pilots; $50-200K mid-size; $250-750K large; priced per application; no solo tier [web:62][web:69][web:71] |

## 4. Gap analysis
| Capability | Calendar tools | Email tools | Agent builders | Suite AI | EA tools | Biz Companion |
|---|---|---|---|---|---|---|
| Calendar/tasks | Yes | No | Partly | Partly | No | Yes |
| Inbox | No | Yes | Yes | Yes | No | Yes |
| Business architecture model | No | No | No | No | Yes | Yes |
| Live activity linked to the model | No | No | No | No | Limited | Yes (core idea) |
| Founder-priced, multi-company | Yes | Yes | Yes | Seat-based | No | Yes |
The EA tools are the closest on architecture but cost tens of thousands of dollars a year and target large organisations. The assistants are cheap but ignore the structure of the business. Biz Companion's proposed position is the gap between them. This is a hypothesis; I found no tool covering both, but my search was not exhaustive.

## 5. Pricing implications
Assistant tools cluster at $20-50 per user per month. A founder tier around that range would be competitive; LLM usage cost per tenant (credits model as in Lindy) must be modelled early.

## 6. Risks
- Microsoft and Google can bundle assistants and connectors into suites at about $18-30 per seat.
- Trust and compliance: deep access to email and finance data.
- Lindy-style agents already add approval gates; approval alone is not a differentiator.
- Demand risk: solo founders may not want to maintain an architecture model unless it is generated automatically.

## 7. Validation plan
1. 8-10 founder interviews on whether they would pay for the architecture layer.
2. Landing page and waitlist.
3. MVP: Gmail + Calendar + one company model with auto-generated context diagram.
4. Price test between $20 and $50.
