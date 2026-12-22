import SwiftUI
import SceneKit
import Combine

final class FlightModel: ObservableObject {
    let scene = SCNScene()
    private let camera = SCNNode()
    private var timer: AnyCancellable?
    @Published var throttle: CGFloat = 0
    @Published var yaw: CGFloat = 0
    @Published var pitch: CGFloat = 0
    @Published var roll: CGFloat = 0
    @Published var speed: Double = 0
    @Published var altitude: Double = 2
    private var position = SCNVector3(0, 2, 0)
    private var heading: Float = 0
    private var velocity: Float = 0

    init() {
        buildWorld()
        camera.camera = SCNCamera()
        camera.camera?.fieldOfView = 82
        camera.position = position
        scene.rootNode.addChildNode(camera)
        timer = Timer.publish(every: 1.0/60.0, on: .main, in: .common).autoconnect().sink { [weak self] _ in self?.update() }
    }

    private func buildWorld() {
        scene.background.contents = UIColor(red: 0.48, green: 0.72, blue: 0.9, alpha: 1)
        let ground = SCNFloor(); ground.reflectivity = 0
        let groundNode = SCNNode(geometry: ground)
        groundNode.geometry?.firstMaterial?.diffuse.contents = UIColor(red: 0.20, green: 0.34, blue: 0.22, alpha: 1)
        scene.rootNode.addChildNode(groundNode)
        let ambient = SCNNode(); ambient.light = SCNLight(); ambient.light?.type = .ambient; ambient.light?.intensity = 650
        scene.rootNode.addChildNode(ambient)
        let sun = SCNNode(); sun.light = SCNLight(); sun.light?.type = .directional; sun.light?.intensity = 900; sun.eulerAngles = SCNVector3(-0.8, 0.5, 0)
        scene.rootNode.addChildNode(sun)
        // Training gates: fly through these in the free-flight course.
        for (i, p) in [SCNVector3(0,2,-18), SCNVector3(9,3,-38), SCNVector3(-8,2.5,-58), SCNVector3(0,4,-80)].enumerated() {
            let torus = SCNTorus(ringRadius: 2.2, pipeRadius: 0.12)
            torus.firstMaterial?.diffuse.contents = [UIColor.systemOrange, .systemCyan, .systemYellow, .systemPink][i]
            let gate = SCNNode(geometry: torus); gate.position = p; gate.eulerAngles.x = .pi/2
            scene.rootNode.addChildNode(gate)
            let post = SCNBox(width: 0.18, height: 2.2, length: 0.18, chamferRadius: 0)
            for x: Float in [-5,5] { let n = SCNNode(geometry: post); n.position = SCNVector3(p.x+x,1.1,p.z); n.geometry?.firstMaterial?.diffuse.contents = UIColor.darkGray; scene.rootNode.addChildNode(n) }
        }
        // Distant low-poly buildings make the course readable without clutter.
        for i in 0..<18 {
            let h = CGFloat(3 + (i % 5))
            let box = SCNBox(width: 4, height: h, length: 4, chamferRadius: 0.15)
            box.firstMaterial?.diffuse.contents = UIColor(red: 0.38, green: 0.43, blue: 0.49, alpha: 1)
            let n = SCNNode(geometry: box)
            let side: Float = i % 2 == 0 ? -1 : 1
            n.position = SCNVector3(side * Float(12 + (i % 3) * 4), Float(h/2), Float(-8 - i*7))
            scene.rootNode.addChildNode(n)
        }
    }

    private func update() {
        let dt: Float = 1.0/60.0
        heading += Float(yaw) * 1.25 * dt
        velocity += Float(throttle) * 5.0 * dt
        velocity = max(-5, min(18, velocity))
        let forward = SCNVector3(-sin(heading), 0, -cos(heading))
        position.x += forward.x * velocity * dt
        position.z += forward.z * velocity * dt
        position.y += Float(pitch) * 3.2 * dt + Float(throttle) * 1.5 * dt
        position.y = max(0.7, min(35, position.y))
        camera.position = position
        camera.eulerAngles = SCNVector3(Float(pitch) * 0.42, heading, -Float(roll) * 0.45)
        speed = Double(abs(velocity)); altitude = Double(position.y)
    }

    func reset() {
        position = SCNVector3(0,2,0); heading = 0; velocity = 0
        throttle = 0; yaw = 0; pitch = 0; roll = 0
    }
}

struct FPVView: UIViewRepresentable {
    @ObservedObject var model: FlightModel
    func makeUIView(context: Context) -> SCNView {
        let view = SCNView(); view.scene = model.scene; view.pointOfView = model.scene.rootNode.childNodes.first(where: { $0.camera != nil })
        view.allowsCameraControl = false; view.autoenablesDefaultLighting = false; view.antialiasingMode = .multisampling4X
        return view
    }
    func updateUIView(_ uiView: SCNView, context: Context) { uiView.scene = model.scene }
}
