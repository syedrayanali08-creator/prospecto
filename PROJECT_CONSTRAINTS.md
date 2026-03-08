# Project Constraints – Scholarship App

These rules MUST be followed when modifying the codebase.

## Core Rule

Never invent files, APIs, functions, or models that do not exist unless explicitly asked.

If something is missing:
STOP and ask instead of hallucinating code.

---

## Do Not Modify Without Permission

The following systems are stable and must not be changed:

• ScholarshipEngine
• ScholarshipCard layout
• Scholarship data model
• balance calculation logic

Allowed modifications:

• UI styling
• tab order
• fonts
• visual components
• animations
• roadmap UI

---

## Tab Order Constraint

Bottom tab bar must be exactly five tabs in this order:

1 Roadmap  
2 Inbox  
3 Homepage  
4 Personal Profile  
5 Settings

Do not change tab functionality.

Only change the order.

---

## File Safety Rules

Never:

• delete files  
• rename files  
• restructure folders  
• remove existing functions  

Allowed:

• add UI components  
• add styling  
• create helper files if necessary

---

## UI Design Constraints

Maintain the current color scheme.

Do not introduce random colors or gradients.

The design should feel:

• calm  
• supportive  
• modern  
• premium  

Target users are stressed students applying for scholarships.

---

## Font System

Primary font: Canela Text  
Secondary font: Gill Sans

Usage:

Titles → Canela Text  
Section headers → Canela Text  
Body text → Gill Sans  
Buttons → Gill Sans Medium  
Captions → Gill Sans Light

Do not use system fonts.

---

## Roadmap Screen Constraint

The roadmap must represent a visual scholarship journey.

It must not be a simple list.

It should contain:

• connected milestones
• animated path
• scholarship steps

---

## Hackathon Stability Rule

The application must always compile and run locally.

Avoid:

• experimental dependencies
• incomplete integrations
• backend requirements

Everything must work locally.

---

## Scholarship Data Source

Scholarships currently come from local data.

Use scholarships.json.

Do not implement a backend unless asked.

---

## AI Integration Constraint

AI is only allowed for the Scholarship Agent.

The only model allowed is:

Google Gemini API.

AI can be used for:

• scholarship explanation
• match reasoning
• application advice
• step guidance

AI cannot be used for:

• UI generation
• ranking logic
• roadmap generation
• navigation
• database queries

ScholarshipEngine remains the main matching logic.

Gemini only explains results.

If Gemini fails, the app must continue functioning normally.

The Gemini API key must never be hardcoded.

Load it from environment variables or a config file excluded from Git.
