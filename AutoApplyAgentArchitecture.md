# AutoApplyAgent Architecture

## Goal
Establish a structured, AI-driven pipeline replacing manual scholarship application preparation with an interactive "Auto AI Apply" frontend workflow.

## 1. UI Requirements
*   **Trigger Button:** A prominent "Auto AI Apply" button positioned inside the Home screen header alongside existing primary interactions.
*   **Progress Modal:** Upon activation, render an overlay presenting a dynamic timer synchronized with a textual state machine tracking active workflow phases:
    1.  *Scanning scholarships...*
    2.  *Checking eligibility...*
    3.  *Drafting essays...*
    4.  *Preparing applications...*

## 2. AI Workflow Pipeline
The agent operates through five linear processing steps decoupled from the main UI thread:
1.  **Fetch Candidates:** Query the local `ScholarshipEngine` (backed by `scholarships.json`) for available and unlocked scholarships.
2.  **Match Profile:** Filter candidates against the `UserProfile` schema mapping `program`, `university`, and `demographics`.
3.  **Eligibility Verification:** Instantiate the `EligibilityChecker` validating localized constraints (e.g., citizenship matches).
4.  **Essay Generation:** Transmit the active `UserProfile` parameters (including `GPA`, `Major`, `Financial need`, `Activities`, and user `Essay drafts`) towards the LLM. The AI merges personal context natively into tailored application statements via prompt engineering.
5.  **Application Aggregation:** Generate structured JSON packet endpoints representing coherent, completed scholarship application materials.

## 3. AI Tools Integration & Constraints
According to `PROJECT_CONSTRAINTS.md`, we must strictly adhere to specific platform boundaries:
*   **Google Gemini API *(REQUIRED)*:** The *only* permitted intelligence model for application advice, essay structuring, and logic reasoning on this platform.
*   **OpenAI API *(PROHIBITED)*:** Forbidden per current project API guidelines.
*   **LangChain *(OPTIONAL/INCOMPATIBLE)*:** While a powerful abstraction framework, Prospecto prefers native Swift SDK architectures (`gemini-pro`) directly processing the `generateContent` payloads to preserve local iOS compilation limits and avoid complex Javascript/Python runtime bridges.

## 4. Architecture Blueprint
The native Swift architecture will be orchestrated under a primary controller class driving a sequence of specialized subsystems safely off the main thread:
```text
AutoApplyAgent
 ├── ScholarshipMatcher (filters scholarships based on Profile variables)
 ├── EligibilityChecker (enforces hard exclusions natively)
 ├── EssayGenerator (interfaces with GeminiFundingStrategist/gemini-pro)
 └── ApplicationPreparer (structurally formats final output packets)
```

## 5. Data Requirements
The `AutoApplyAgent` natively consumes the populated `UserProfile` schema capturing all financial and demographic variables. Specifically, the `EssayGenerator` depends on:
*   `gpa`
*   `program` / `major`
*   `financial_need` / proxy from `estimatedTuition` - `funding` gap analysis.
*   `extracurriculars` / `activities`
*   Locally drafted text variables (`personalStory`, `leadershipEssay`, etc.)

## 6. UX Output
Upon completion, the application shifts away from the timer modal into a summary dashboard view titled: **"Applications Ready for Review"**.
Each list item card will render:
1.  The specific **Scholarship Name**.
2.  A visual **Completion Status** ring.
3.  An interactive dropdown exposing an **Essay Preview** for human-in-the-loop review.
4.  A conclusive **Apply Button** routing final submission packets.
