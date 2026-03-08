import SwiftUI
import SceneKit

struct UniverseView: View {
    @EnvironmentObject var engine: ScholarshipEngine
    @State private var selectedScholarship: Scholarship?
    
    var body: some View {
        NavigationStack {
            ZStack(alignment: .top) {
                // 3D Scene Background
                UniverseSceneView(scholarships: engine.scholarships, selected: $selectedScholarship)
                    .ignoresSafeArea()
                
                // Header Overlay
                VStack(spacing: 0) {
                    HStack {
                        VStack(alignment: .leading, spacing: 4) {
                            Text("Scholarship Universe")
                                .font(Typography.largeTitle)
                                .foregroundColor(Color.white)
                            Text("Pinch to zoom, drag to explore.")
                                .font(Typography.captionText)
                                .foregroundColor(Color.white.opacity(0.8))
                        }
                        Spacer()
                    }
                    .padding(.horizontal, Theme.Layout.padding)
                    .padding(.top, 16)
                    
                    Spacer()
                }
                
                // Modal specific to tapped planet
                if let mappedScholarship = selectedScholarship {
                    VStack {
                        Spacer()
                        universeCardOverlay(for: mappedScholarship)
                            .transition(.move(edge: .bottom).combined(with: .opacity))
                    }
                    .padding(.bottom, 24)
                    .zIndex(10)
                }
            }
        }
    }
    
    @ViewBuilder
    private func universeCardOverlay(for scholarship: Scholarship) -> some View {
        VStack(spacing: 12) {
            HStack(alignment: .top) {
                VStack(alignment: .leading, spacing: 4) {
                    Text(scholarship.name)
                        .font(Typography.headline)
                        .foregroundColor(Theme.Colors.textPrimary)
                    
                    Text(scholarship.field)
                        .font(Typography.captionText)
                        .foregroundColor(Theme.Colors.accent)
                }
                Spacer()
                
                Button {
                    withAnimation(.spring(response: 0.4, dampingFraction: 0.8)) {
                        self.selectedScholarship = nil
                    }
                } label: {
                    Image(systemName: "xmark.circle.fill")
                        .foregroundColor(Theme.Colors.textSecondary)
                        .font(.title2)
                }
            }
            
            HStack {
                Text("$\(scholarship.amount.formatted())")
                    .font(Typography.largeTitle)
                    .foregroundColor(.green)
                Spacer()
                Text("Due: \(scholarship.deadline.formatted(date: .abbreviated, time: .omitted))")
                    .font(Typography.bodyText)
                    .foregroundColor(Theme.Colors.textSecondary)
            }
            
            Button {
                // Apply logic
            } label: {
                Text("Apply Now")
                    .font(Typography.buttonText)
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 12)
                    .background(LinearGradient(colors: [Theme.Colors.accent, Color.purple], startPoint: .leading, endPoint: .trailing))
                    .foregroundColor(.white)
                    .clipShape(Capsule())
            }
        }
        .padding(Theme.Layout.padding)
        .background(
            RoundedRectangle(cornerRadius: 24, style: .continuous)
                .fill(Theme.Colors.cardBackground)
                .shadow(color: Color.black.opacity(0.5), radius: 20, x: 0, y: 10)
        )
        .padding(.horizontal, Theme.Layout.padding)
    }
}

// MARK: - SceneKit UIKit Wrapper
struct UniverseSceneView: UIViewRepresentable {
    let scholarships: [Scholarship]
    @Binding var selected: Scholarship?
    
    func makeUIView(context: Context) -> SCNView {
        let view = SCNView()
        // Natively allows zooming and panning rotations
        view.allowsCameraControl = true
        view.autoenablesDefaultLighting = true
        view.backgroundColor = UIColor(white: 0.05, alpha: 1.0)
        view.scene = context.coordinator.makeScene(from: scholarships)
        
        let tapGesture = UITapGestureRecognizer(target: context.coordinator, action: #selector(Coordinator.handleTap(_:)))
        view.addGestureRecognizer(tapGesture)
        
        return view
    }
    
    func updateUIView(_ uiView: SCNView, context: Context) {
        // Safe binding updates could be passed down to the localized scenes
    }
    
    func makeCoordinator() -> Coordinator {
        Coordinator(parent: self)
    }
    
    class Coordinator: NSObject {
        var parent: UniverseSceneView
        var scene: SCNScene?
        
        init(parent: UniverseSceneView) {
            self.parent = parent
        }
        
        func makeScene(from scholarships: [Scholarship]) -> SCNScene {
            let scn = SCNScene()
            self.scene = scn
            
            // Construct ambient void colors
            scn.background.contents = [
                UIColor(red: 0.05, green: 0.02, blue: 0.1, alpha: 1.0),
                UIColor.black
            ]
            
            let cameraNode = SCNNode()
            cameraNode.camera = SCNCamera()
            cameraNode.position = SCNVector3(x: 0, y: 30, z: 60)
            cameraNode.look(at: SCNVector3(0, 0, 0))
            scn.rootNode.addChildNode(cameraNode)
            
            // Add a soft planetary ambient light
            let ambient = SCNLight()
            ambient.type = .ambient
            ambient.color = UIColor.darkGray
            let ambientNode = SCNNode()
            ambientNode.light = ambient
            scn.rootNode.addChildNode(ambientNode)
            
            // Layout logic defining spherical cluster mappings
            for (index, opp) in scholarships.enumerated() {
                let node = generatePlanet(for: opp, index: index, total: scholarships.count)
                scn.rootNode.addChildNode(node)
            }
            
            return scn
        }
        
        @objc func handleTap(_ gesture: UITapGestureRecognizer) {
            guard let view = gesture.view as? SCNView else { return }
            let location = gesture.location(in: view)
            let hits = view.hitTest(location, options: [.boundingBoxOnly: true])
            
            if let firstNode = hits.first?.node,
               let name = firstNode.name,
               let uuid = UUID(uuidString: name),
               let match = parent.scholarships.first(where: { $0.id == uuid }) {
                
                // Animate bounce
                firstNode.runAction(SCNAction.sequence([
                    SCNAction.scale(to: 1.2, duration: 0.1),
                    SCNAction.scale(to: 1.0, duration: 0.1)
                ]))
                
                DispatchQueue.main.async {
                    withAnimation(.spring(response: 0.4, dampingFraction: 0.8)) {
                        self.parent.selected = match
                    }
                }
            } else {
                DispatchQueue.main.async {
                    withAnimation { self.parent.selected = nil }
                }
            }
        }
        
        // Mappings:
        // Size <- Amount
        // Color <- Field Category
        // Orbit Distance <- Difficulty
        private func generatePlanet(for scholarship: Scholarship, index: Int, total: Int) -> SCNNode {
            // Cap scale variables
            let baseRadius: CGFloat = 1.0
            let scalingFactor = max(0.5, min(Double(scholarship.amount) / 10000.0, 3.0))
            let radius = baseRadius * scalingFactor
            
            let sphere = SCNSphere(radius: radius)
            let material = SCNMaterial()
            
            // Resolve Category Colors
            let field = scholarship.field.lowercased()
            if field.contains("tech") || field.contains("computer") || field.contains("engineering") {
                material.diffuse.contents = UIColor.systemBlue
            } else if field.contains("art") || field.contains("music") || field.contains("design") {
                material.diffuse.contents = UIColor.systemPurple
            } else if field.contains("health") || field.contains("medical") {
                material.diffuse.contents = UIColor.systemGreen
            } else {
                material.diffuse.contents = UIColor.systemOrange
            }
            
            // Priority Modifications (Completed fade, Locked grey)
            if scholarship.statusPriority.rawValue == 1 { // Completed
                material.transparency = 0.4
                material.diffuse.contents = UIColor.systemGray
            } else if scholarship.statusPriority.rawValue == 2 { // Locked
                material.diffuse.contents = UIColor.darkGray
            } else {
                // Available glow
                material.emission.contents = material.diffuse.contents
                material.emission.intensity = 0.5
            }
            
            sphere.materials = [material]
            let node = SCNNode(geometry: sphere)
            node.name = scholarship.id.uuidString // Tag node uniquely
            
            // Distance (Difficulty)
            // Hard -> Further away. We mock difficulty by mapping the index randomly across orbital layers if actual difficulty enum is missing
            let orbitalBand = Float.random(in: 10...40)
            let angle = Float(index) * (Float.pi * 2 / Float(min(total, 50))) // Space out planets radially
            
            let x = orbitalBand * cos(angle)
            let z = orbitalBand * sin(angle)
            let y = Float.random(in: -5...5) // Add vertical variance locally forming mini-belts
            
            node.position = SCNVector3(x, y, z)
            
            // Subtle rotation animation
            let spin = SCNAction.rotateBy(x: 0, y: CGFloat(Float.pi * 2), z: 0, duration: TimeInterval(Float.random(in: 10...30)))
            node.runAction(SCNAction.repeatForever(spin))
            
            return node
        }
    }
}
