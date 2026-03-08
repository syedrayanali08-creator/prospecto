# Scholarship Universe Architecture

## 1. Data Layer Analysis
The current `Scholarship` model contains:
- `id`: UUID
- `title`: String
- `amount`: Int
- `deadline`: Date
- `difficulty`: String / Enum
- `category`: String
- `eligibility`: [String]
- `status` / `PriorityState`: Int (Available, Completed, Locked)

These existing properties provide the multidimensional data points needed for 3D visualization.

## 2. 3D Visualization Architecture
To bring the "Scholarship Universe" to life, we will utilize **SwiftUI** for the standard UI overlay and **RealityKit** for the 3D rendering engine.
- **RealityKit View**: Hosts the 3D scene (the universe) using a generic Entity component hierarchy.
- **Entities & Components**: Scholarships will be represented as `ModelEntity` objects (spheres) with custom components applied for interactivity and state mapping.
- **Materials**: Physically Based Rendering (PBR) materials to simulate planetary surfaces, glows, and atmospheric effects based on scholarship metrics.

## 3. Visual Mappings
Scholarship properties directly dictate 3D planetary characteristics:
- **Scholarship Amount → Planet Size**: Higher value scholarships are represented by scale multipliers yielding larger planetary bodies.
- **Difficulty → Orbit Distance**: 'Easy' applications orbit in the inner system (closer to the user/center pivot), while 'Hard' applications reside in the distant outer rims.
- **Category → Color**: STEM (Blue/Ice), Arts (Purple/Gas Giant), General (Green/Terrestrial).
- **Deadline Urgency → Glow/Pulse**: Scholarships approaching their deadline within 30 days emit a pulsating emissive bloom.
- **Status (PriorityState) → Position**: Completed scholarships collapse into the center "Success" star, while locked ones remain obscured in distant asteroid belts.

## 4. Interaction Model
User actions within the view:
- **Rotate & Pan**: Users can perform drag gestures to rotate the entire galaxy cluster dynamically.
- **Zoom**: Pinch-to-zoom magnifies specific star systems. 
- **Tap Selection**: Tapping a celestial body (planet) triggers a spatial focus animation and overlays a clean SwiftUI sheet displaying the scholarship details, criteria, and "Apply" flow.
- **Filter Categories**: Tapping an interaction toggle dims unselected planets out of the emissive bloom rendering loop, visually highlighting relevant opportunities.

## 5. Universe Data Schema
We will create a specific wrapper schema mapping standard structures into the spatial engine:
```swift
struct UniverseNode: Identifiable {
    let id: UUID
    let scholarshipId: UUID
    let title: String
    let amount: Int
    let deadline: Date
    let difficulty: String
    let category: String
    let status: Scholarship.PriorityState
    
    // Calculated 3D Properties
    var radius: Float
    var orbitDistance: Float
    var colorTheme: UIColor
    var pulseIntensity: Float
}
```

## 6. Rendering System
1. **Scene Generation**: A robust `UniverseRenderer` loops through the dataset and dynamically generates root `Entity` anchors representing central orbital paths.
2. **Planet Instantiation**: Map geometries mapping `radius` onto standard generated spheres overlaid with `SimpleMaterial(color: isMetallic:)`.
3. **Animations**: A custom `OrbitAnimationEngine` component processes the coordinate rotations persistently around the root origin.

## 7. Performance Constraints
- **Maximum Visible Entities**: Cap standard rendering at 50 to 100 planets simultaneously to conserve memory. Additional scholarships are grouped into nebulous "clusters".
- **Level of Detail (LOD)**: Simple colored spheres rendered from afar; high-resolution textures dynamically streamed only when zoomed in via frustum scaling.
- **Lazy Loading**: Only instantiate complex materials when nodes intersect the active frustum bounds.

## 8. UI Transition
We will preserve the Timeline Roadmap and provide a seamless transition bridge:
- The `RoadmapView` will feature an "Explore Universe" toggle atop the header.
- Upon activation, a visual `matchedGeometryEffect` shrinks the linear timeline into a singular dot which subsequently expands into the infinite black void of the `RealityView` background.
- This ensures users maintaining preferences for standard literal timelines aren't alienated from core navigation.
