import Flutter
import StoreKit
import UIKit
import UserNotifications

@main
@objc class AppDelegate: FlutterAppDelegate, FlutterImplicitEngineDelegate {
  override func application(
    _ application: UIApplication,
    didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey: Any]?
  ) -> Bool {
    // Offline vehicle records and document bytes must not enter device backups.
    for directory in [FileManager.SearchPathDirectory.applicationSupportDirectory, .documentDirectory] {
      if var url = FileManager.default.urls(for: directory, in: .userDomainMask).first {
        do {
          try FileManager.default.createDirectory(at: url, withIntermediateDirectories: true)
          var values = URLResourceValues()
          values.isExcludedFromBackup = true
          try url.setResourceValues(values)
          try FileManager.default.setAttributes([.protectionKey: FileProtectionType.completeUntilFirstUserAuthentication], ofItemAtPath: url.path)
        } catch {
          // Do not start the data layer when privacy protection could not be set.
          fatalError("Unable to protect local application data")
        }
      }
    }
    UNUserNotificationCenter.current().delegate = self
    return super.application(application, didFinishLaunchingWithOptions: launchOptions)
  }

  func didInitializeImplicitFlutterEngine(_ engineBridge: FlutterImplicitEngineBridge) {
    GeneratedPluginRegistrant.register(with: engineBridge.pluginRegistry)
    let registrar = engineBridge.pluginRegistry.registrar(forPlugin: "AutoXStoreKit")!
    let receipt = FlutterMethodChannel(name: "autox/receipt_ocr", binaryMessenger: registrar.messenger())
    receipt.setMethodCallHandler { call, result in
      if call.method == "pdfPage", let args = call.arguments as? [String: Any],
         let path = args["path"] as? String, let page = args["page"] as? Int {
        DispatchQueue.global(qos: .userInitiated).async {
          let preview = ReceiptRecognition.pdfPage(path: path, index: page)
          DispatchQueue.main.async {
            if let (count, bytes) = preview {
              result([count, FlutterStandardTypedData(bytes: bytes)])
            } else {
              result(FlutterError(code: "invalid_pdf", message: nil, details: nil))
            }
          }
        }
        return
      }
      guard call.method == "recognize", let path = call.arguments as? String else {
        result(FlutterMethodNotImplemented)
        return
      }
      DispatchQueue.global(qos: .userInitiated).async {
        let lines = try? ReceiptRecognition.lines(at: URL(fileURLWithPath: path))
        DispatchQueue.main.async {
          if let lines {
            result(lines)
          } else {
            result(FlutterError(code: "ocr_failed", message: nil, details: nil))
          }
        }
      }
    }
    let store = FlutterMethodChannel(name: "com.dco.dcoMobile/storekit", binaryMessenger: registrar.messenger())
    store.setMethodCallHandler { call, result in
      guard call.method == "entitlements" else {
        result(FlutterMethodNotImplemented)
        return
      }
      Task { @MainActor in
        do {
          if call.arguments as? Bool == true { try await AppStore.sync() }
          var purchases: [String: [String: String]] = [:]
          for await candidate in Transaction.currentEntitlements {
            guard case .verified(let transaction) = candidate else {
              throw StoreKitError.unknown
            }
            purchases[String(transaction.id)] = [
              "productId": transaction.productID, "jws": candidate.jwsRepresentation
            ]
          }
          for await candidate in Transaction.unfinished {
            guard case .verified(let transaction) = candidate else { continue }
            let id = String(transaction.id)
            purchases[id] = [
              "productId": transaction.productID, "jws": candidate.jwsRepresentation, "unfinishedId": id
            ]
          }
          result(Array(purchases.values))
        } catch {
          result(FlutterError(code: "store_unavailable", message: nil, details: nil))
        }
      }
    }
  }
}
