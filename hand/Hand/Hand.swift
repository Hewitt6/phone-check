import XCTest

// A hand for the real Safari of the simulated phone. It asks http://localhost:8199/plan what to do, one step in each line, and posts its pictures to /shot
final class Hand: XCTestCase {
  let base = "http://localhost:8199"
  func get(_ p: String) -> String { let s = DispatchSemaphore(value: 0); var o = ""; URLSession.shared.dataTask(with: URL(string: base + p)!) { d, _, _ in o = d.flatMap { String(data: $0, encoding: .utf8) } ?? ""; s.signal() }.resume(); _ = s.wait(timeout: .now() + 20); return o }
  func post(_ p: String, _ d: Data) { let s = DispatchSemaphore(value: 0); var r = URLRequest(url: URL(string: base + p)!); r.httpMethod = "POST"; URLSession.shared.uploadTask(with: r, from: d) { _, _, _ in s.signal() }.resume(); _ = s.wait(timeout: .now() + 20) }
  func say(_ t: String) { post("/say", t.data(using: .utf8)!) }
  func testPlan() throws {
    continueAfterFailure = true
    let safari = XCUIApplication(bundleIdentifier: "com.apple.mobilesafari")
    let plan = get("/plan").split(separator: "\n").map(String.init)
    say("plan of \(plan.count) steps, screen \(XCUIScreen.main.screenshot().image.size)")
    for line in plan {
      let w = line.split(separator: " ").map(String.init), n = w.dropFirst().map { Double($0) ?? 0 }
      func at(_ x: Double, _ y: Double) -> XCUICoordinate { safari.coordinate(withNormalizedOffset: .zero).withOffset(CGVector(dx: x, dy: y)) }
      switch w[0] {
      case "start": safari.launch()
      case "stop": safari.terminate()
      case "open": XCUIDevice.shared.system.open(URL(string: w[1])!); _ = safari.wait(for: .runningForeground, timeout: 10)
      case "wait": Thread.sleep(forTimeInterval: n[0])
      case "tap": at(n[0], n[1]).tap()
      case "hold": at(n[0], n[1]).press(forDuration: n[2])
      case "drag": at(n[0], n[1]).press(forDuration: 0.05, thenDragTo: at(n[2], n[3]), withVelocity: XCUIGestureVelocity(n.count > 4 ? n[4] : 500), thenHoldForDuration: 0.05)
      case "shot": post("/shot?name=" + w[1], XCUIScreen.main.screenshot().image.jpegData(compressionQuality: 0.85)!)
      case "home": XCUIDevice.shared.press(.home)
      case "front": safari.activate()
      case "ready": let end = Date().addingTimeInterval(n[1]); while Date() < end { if get("/ready?name=" + w[1]) == "1" { break }; Thread.sleep(forTimeInterval: 0.4) }
      case "turn": XCUIDevice.shared.orientation = w[1] == "left" ? .landscapeLeft : .portrait
      case "press": let b = safari.buttons[w.dropFirst().joined(separator: " ")]; if b.waitForExistence(timeout: 3) { b.tap() } else { say("no button " + line) }
      case "tree": say(safari.debugDescription)
      default: say("unknown step " + line)
      }
      say("done: " + line)
    }
  }
}
