# Prospecto: Find Scholarships. Eliminate Student Debt.

## Inspiration
Student debt is reaching crisis levels, and the scholarship application process often feels fragmented, overwhelming, and outdated. Millions of dollars in scholarship funding go unclaimed simply because students don't know they exist or miss their deadlines. We wanted to build a modern, intuitive, and "startup-grade" experience that not only connects students with scholarships but actively helps them manage their application journey to achieve a debt-free education.

## What it does
**Prospecto** is a comprehensive iOS application tailored for students. It acts as a personal scholarship planner and assistant.

*   **Intelligent Matching:** Prospecto evaluates a student's profile (GPA, income, field of study, major) and dynamically calculates a "Match Percentage" for various scholarships.
*   **"Why You Match":** Prospecto breaks down exactly *why* a scholarship is a good fit, examining whether it was your GPA, your income requirements, or your major that triggered the match.
*   **Actionable Scholarship Agent:** Our integrated `ScholarshipAgentView` curates your top priorities, flags upcoming deadlines, and generates an immediate action checklist.
*   **Tuition Gap Analysis:** Prospecto visualizes how the matched scholarships can eliminate the financial gap between tuition costs and OSAP (or other) loans. 
*   **Visual Roadmap Journey:** Replaces clunky lists with a scrolling, continuous visual timeline track tracking your scholarship deadlines.

## How we built it & System Architecture
We built Prospecto entirely in Swift using SwiftUI for a highly responsive, natively compiled interface.

### System Architecture
1.  **SwiftUI Frontend (`HomeView`, `RoadmapView`, `OSAPView`, `SettingsView`, `InboxView`)**
    *   The frontend uses a global `DesignSystem.swift` to enforce strict spacing, soft card dropshadows, and a consistent color palette (White, Red, Yellow) that mimics high-end modern SaaS applications (like Stripe or Linear).
    *   The views are highly modular, leveraging `ScholarshipCard` and `AppHeader` to keep code DRY.
2.  **State Management (`ScholarshipEngine`)**
    *   `ScholarshipEngine` acts as an `@ObservableObject` global truth store. It maintains the loaded `UserProfile` and the array of available `[Scholarship]`.
    *   It contains the business logic to calculate the `MatchScore` (0-100) and the `generateMatchExplanation` string based on user properties.
3.  **Data Layer (`ScholarshipAPIService` & Local Fallback)**
    *   The `loadScholarships()` function initiates an asynchronous `async/await` fetch.
    *   `ScholarshipAPIService` attempts to hit a REST API endpoint using `URLSession`.
    *   If the network is unavailable or the endpoint fails, the app seamlessly catches the error and falls back to securely decoding a shipped `scholarships.json` bundle, allowing full offline functionality.

## Challenges we ran into
One of our core challenges was developing the `generateMatchExplanation` feature. We had to ensure that the logic dynamically and accurately reflected the math going into the MatchScore calculation. Ensuring that the asynchronous API service properly updated the main UI thread via `@MainActor` without causing layout jumps during fetching also required careful structuring. Re-structuring the standard lists into the highly-customized `RoadmapView` timeline required tricky `ZStack` and `VStack` layout mathematics to ensure the timeline nodes connected perfectly across different screen sizes.

## Accomplishments that we're proud of
*   **Flawless Startup Aesthetic:** Achieving a beautiful, soft-cornered, shadow-driven interface natively within SwiftUI that feels premium and light.
*   **Offline Fallback:** Implementing a robust network layer that doesn't break when an API goes down, preserving the demo experience.
*   **Match Explanation:** Delivering a transparent reasoning engine so students don't just see a match score, but actually understand *why* they qualify.

## What we learned
We deepened our understanding of SwiftUI's asynchronous capabilities (`Task`, `await`, `@MainActor`). We also learned how to leverage custom shape drawing and complex `transition` animations to create a more engaging, gamified interface (like our visual Roadmap). Creating our custom `DesignSystem.swift` early on proved invaluable for maintaining visual consistency across heavily nested components.

## What's next for Prospecto
*   **Real Account Integration:** Connecting the `UserProfile` to a secure backend (e.g., Firebase or Supabase) for cross-device syncing.
*   **Push Notifications:** Utilizing APNs to send native alerts as scholarship deadlines edge into the "Urgent" threshold.
*   **Generative AI Essays:** In the future, the "Ask Prospecto" agent could utilize LLMs to help draft initial outlines for scholarship essay prompts based on the student's listed interests and profile.
