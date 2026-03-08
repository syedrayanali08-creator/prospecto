# Scholarship App – Project Structure

## App Purpose

Help students discover and win scholarships while closing their tuition gap.

Example:

Tuition: $18,000  
OSAP: $11,000  

Remaining gap:

$7,000

The app helps students find scholarships to cover this gap.

---

## Main App Sections

1 Roadmap  
2 Inbox  
3 Homepage  
4 Personal Profile  
5 Settings

---

## Roadmap

Purpose:

Guide the student through a sequence of scholarships.

Structure:

Scholarship milestone 1  
↓  
Scholarship milestone 2  
↓  
Scholarship milestone 3

Each milestone shows:

• scholarship name
• award amount
• deadline
• completion state

States:

Locked  
Available  
Completed

Nodes expand when tapped to show details.

---

## Inbox

Shows notifications such as:

• new scholarships
• approaching deadlines
• missing application steps
• recommendation alerts

Example:

"Upload video for RBC Scholarship"

---

## Homepage

Displays scholarship discovery cards.

Each card contains:

• scholarship name
• amount
• deadline
• match score

Each card has a "More" button for details.

A floating element shows remaining tuition gap.

Example:

Remaining Gap: $6,200

---

## Personal Profile

User inputs personal information for matching:

• income bracket
• ethnicity
• program
• GPA
• location

Optional OSAP estimate.

The system calculates the tuition gap.

---

## Settings

Contains:

• theme mode
• account settings
• notification settings

---

## Scholarship Data Model

Scholarship fields:

name  
amount  
deadline  
description  
requirements  
matchScore

---

## Scholarship Engine

Ranks scholarships using:

• eligibility
• deadline urgency
• award value
• application difficulty

---

## Future Integrations

Possible future additions:

• scholarship APIs
• OSAP integration
• cloud database
• AI recommendation layer

These are not currently implemented.

---

## Hackathon Goal

The project should feel like a real startup product solving a real student problem.
