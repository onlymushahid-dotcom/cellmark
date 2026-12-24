import Cocoa
import WebKit

class App: NSObject, NSApplicationDelegate, WKUIDelegate, WKScriptMessageHandler {
  var window: NSWindow!
  var web: WKWebView!

  func applicationDidFinishLaunching(_ n: Notification) {
    let cfg = WKWebViewConfiguration()
    let shim = "window.Android={save:(n,d)=>webkit.messageHandlers.app.postMessage({name:n,data:d}),full:on=>webkit.messageHandlers.app.postMessage({full:on})};"
    cfg.userContentController.addUserScript(WKUserScript(source: shim, injectionTime: .atDocumentStart, forMainFrameOnly: true))
    cfg.userContentController.add(self, name: "app")
    web = WKWebView(frame: .zero, configuration: cfg)
    web.uiDelegate = self
    window = NSWindow(contentRect: NSRect(x: 0, y: 0, width: 1100, height: 820), styleMask: [.titled, .closable, .miniaturizable, .resizable], backing: .buffered, defer: false)
    window.title = "Cell Mark"
    window.contentView = web
    window.center()
    window.makeKeyAndOrderFront(nil)
    let page = Bundle.main.url(forResource: "index", withExtension: "html")!
    web.loadFileURL(page, allowingReadAccessTo: page.deletingLastPathComponent())
    NSApp.activate(ignoringOtherApps: true)
  }

  func applicationShouldTerminateAfterLastWindowClosed(_ a: NSApplication) -> Bool { true }

  func userContentController(_ c: WKUserContentController, didReceive m: WKScriptMessage) {
    guard let body = m.body as? [String: Any] else { return }
    if let on = body["full"] as? Bool {
      if on != window.styleMask.contains(.fullScreen) { window.toggleFullScreen(nil) }
      return
    }
    guard let name = body["name"] as? String, let text = body["data"] as? String, let data = Data(base64Encoded: text) else { return }
    let panel = NSSavePanel()
    panel.nameFieldStringValue = (name as NSString).lastPathComponent
    if panel.runModal() == .OK, let url = panel.url {
      do { try data.write(to: url) } catch { NSAlert(error: error).runModal() }
    }
  }

  func webView(_ w: WKWebView, runOpenPanelWith p: WKOpenPanelParameters, initiatedByFrame f: WKFrameInfo, completionHandler done: @escaping ([URL]?) -> Void) {
    let panel = NSOpenPanel()
    panel.allowsMultipleSelection = p.allowsMultipleSelection
    done(panel.runModal() == .OK ? panel.urls : nil)
  }

  func webView(_ w: WKWebView, runJavaScriptAlertPanelWithMessage message: String, initiatedByFrame f: WKFrameInfo, completionHandler done: @escaping () -> Void) {
    let a = NSAlert()
    a.messageText = message
    a.runModal()
    done()
  }
}

let app = NSApplication.shared
app.setActivationPolicy(.regular)
let delegate = App()
app.delegate = delegate

let bar = NSMenu()
func addMenu(_ title: String, _ items: [(String, Selector, String)]) {
  let holder = NSMenuItem()
  let menu = NSMenu(title: title)
  for (t, a, k) in items { menu.addItem(withTitle: t, action: a, keyEquivalent: k) }
  holder.submenu = menu
  bar.addItem(holder)
}
addMenu("Cell Mark", [("Quit Cell Mark", #selector(NSApplication.terminate(_:)), "q")])
addMenu("Edit", [("Cut", #selector(NSText.cut(_:)), "x"), ("Copy", #selector(NSText.copy(_:)), "c"), ("Paste", #selector(NSText.paste(_:)), "v"), ("Select All", #selector(NSText.selectAll(_:)), "a")])
app.mainMenu = bar
app.run()
