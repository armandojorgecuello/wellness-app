import Flutter
import UIKit
import FirebaseCore
import UserNotifications
import MessageUI
import CallKit
import CoreLocation

@main
@objc class AppDelegate: FlutterAppDelegate, CLLocationManagerDelegate {
  private var locationManager: CLLocationManager?
  private var locationResult: FlutterResult?
  override func application(
    _ application: UIApplication,
    didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey: Any]?
  ) -> Bool {
    if #available(iOS 10.0, *) {
      UNUserNotificationCenter.current().delegate = self as UNUserNotificationCenterDelegate
    }

    FirebaseApp.configure()
    
    // Configurar MethodChannel para emergencias
    let controller = window?.rootViewController as! FlutterViewController
    let emergencyChannel = FlutterMethodChannel(
      name: "com.wellnessapp.mobile/emergency",
      binaryMessenger: controller.binaryMessenger
    )
    
    emergencyChannel.setMethodCallHandler { [weak self] (call: FlutterMethodCall, result: @escaping FlutterResult) in
      guard let self = self else { return }
      
      switch call.method {
      case "makePhoneCall":
        if let args = call.arguments as? [String: Any],
           let phoneNumber = args["phoneNumber"] as? String {
          self.makePhoneCall(phoneNumber: phoneNumber, result: result)
        } else {
          result(FlutterError(code: "INVALID_ARGUMENT", message: "Phone number is required", details: nil))
        }
      case "sendSMS":
        if let args = call.arguments as? [String: Any],
           let phoneNumber = args["phoneNumber"] as? String,
           let message = args["message"] as? String {
          self.sendSMS(phoneNumber: phoneNumber, message: message, result: result)
        } else {
          result(FlutterError(code: "INVALID_ARGUMENT", message: "Phone number and message are required", details: nil))
        }
      case "getCurrentLocation":
        self.getCurrentLocation(result: result)
      default:
        result(FlutterMethodNotImplemented)
      }
    }
    
    GeneratedPluginRegistrant.register(with: self)
    return super.application(application, didFinishLaunchingWithOptions: launchOptions)
  }
  
  private func makePhoneCall(phoneNumber: String, result: @escaping FlutterResult) {
    guard let phoneURL = URL(string: "tel://\(phoneNumber)") else {
      result(FlutterError(code: "INVALID_NUMBER", message: "Invalid phone number format", details: nil))
      return
    }
    
    if UIApplication.shared.canOpenURL(phoneURL) {
      UIApplication.shared.open(phoneURL, options: [:]) { success in
        if success {
          result(true)
        } else {
          result(FlutterError(code: "CALL_FAILED", message: "Failed to initiate phone call", details: nil))
        }
      }
    } else {
      result(FlutterError(code: "NOT_AVAILABLE", message: "Phone calls are not available on this device", details: nil))
    }
  }
  
  private func sendSMS(phoneNumber: String, message: String, result: @escaping FlutterResult) {
    // En iOS, intentamos usar el URL scheme que es lo más automático posible
    // Nota: iOS no permite enviar SMS completamente silencioso por seguridad,
    // pero el URL scheme pre-llena el mensaje y solo requiere un toque para enviar
    
    // Formato correcto del URL scheme para SMS
    let encodedMessage = message.addingPercentEncoding(withAllowedCharacters: .urlQueryAllowed) ?? ""
    let smsURLString = "sms:\(phoneNumber)?body=\(encodedMessage)"
    
    guard let smsURL = URL(string: smsURLString) else {
      result(FlutterError(code: "INVALID_URL", message: "Invalid SMS URL format", details: nil))
      return
    }
    
    // Intentar abrir la app de mensajes con el mensaje pre-llenado
    if UIApplication.shared.canOpenURL(smsURL) {
      UIApplication.shared.open(smsURL, options: [:]) { success in
        if success {
          // El mensaje está pre-llenado y listo, solo necesita un toque para enviar
          result(true)
        } else {
          // Si falla el URL scheme, intentar con MessageUI como fallback
          self.sendSMSWithMessageUI(phoneNumber: phoneNumber, message: message, result: result)
        }
      }
    } else {
      // Fallback a MessageUI si el URL scheme no está disponible
      sendSMSWithMessageUI(phoneNumber: phoneNumber, message: message, result: result)
    }
  }
  
  private func sendSMSWithMessageUI(phoneNumber: String, message: String, result: @escaping FlutterResult) {
    guard MFMessageComposeViewController.canSendText() else {
      result(FlutterError(code: "NOT_AVAILABLE", message: "SMS is not available on this device", details: nil))
      return
    }
    
    let messageComposer = MFMessageComposeViewController()
    messageComposer.messageComposeDelegate = self
    messageComposer.recipients = [phoneNumber]
    messageComposer.body = message
    
    guard let rootViewController = window?.rootViewController else {
      result(FlutterError(code: "NO_ROOT_VIEW", message: "Root view controller not found", details: nil))
      return
    }
    
    DispatchQueue.main.async {
      rootViewController.present(messageComposer, animated: true) {
        result(true)
      }
    }
  }
  
  private func getCurrentLocation(result: @escaping FlutterResult) {
    // Guardar el resultado para usarlo en el delegate
    locationResult = result
    
    // Inicializar location manager si no existe
    if locationManager == nil {
      locationManager = CLLocationManager()
      locationManager?.delegate = self
      locationManager?.desiredAccuracy = kCLLocationAccuracyBest
    }
    
    guard let locationManager = locationManager else {
      result(FlutterError(code: "INIT_ERROR", message: "Failed to initialize location manager", details: nil))
      return
    }
    
    // Verificar autorización (compatible con iOS 13+)
    let status: CLAuthorizationStatus
    if #available(iOS 14.0, *) {
      status = locationManager.authorizationStatus
    } else {
      status = CLLocationManager.authorizationStatus()
    }
    
    switch status {
    case .notDetermined:
      locationManager.requestWhenInUseAuthorization()
    case .denied, .restricted:
      result(FlutterError(code: "PERMISSION_DENIED", message: "Location permission denied", details: nil))
    case .authorizedWhenInUse, .authorizedAlways:
      // Intentar obtener ubicación
      if CLLocationManager.locationServicesEnabled() {
        locationManager.requestLocation()
      } else {
        result(FlutterError(code: "SERVICES_DISABLED", message: "Location services are disabled", details: nil))
      }
    @unknown default:
      result(FlutterError(code: "UNKNOWN_STATUS", message: "Unknown location authorization status", details: nil))
    }
  }
  
  // MARK: - CLLocationManagerDelegate
  func locationManager(_ manager: CLLocationManager, didUpdateLocations locations: [CLLocation]) {
    guard let location = locations.last else { return }
    
    let locationData: [String: Any] = [
      "latitude": location.coordinate.latitude,
      "longitude": location.coordinate.longitude,
      "accuracy": location.horizontalAccuracy
    ]
    
    locationResult?(locationData)
    locationResult = nil
    locationManager?.stopUpdatingLocation()
  }
  
  func locationManager(_ manager: CLLocationManager, didFailWithError error: Error) {
    locationResult?(FlutterError(code: "LOCATION_ERROR", message: error.localizedDescription, details: nil))
    locationResult = nil
  }
  
  func locationManagerDidChangeAuthorization(_ manager: CLLocationManager) {
    // Compatible con iOS 13+
    let status: CLAuthorizationStatus
    if #available(iOS 14.0, *) {
      status = manager.authorizationStatus
    } else {
      status = CLLocationManager.authorizationStatus()
    }
    
    if status == .authorizedWhenInUse || status == .authorizedAlways {
      if CLLocationManager.locationServicesEnabled() {
        manager.requestLocation()
      }
    } else if status == .denied || status == .restricted {
      locationResult?(FlutterError(code: "PERMISSION_DENIED", message: "Location permission denied", details: nil))
      locationResult = nil
    }
  }
}

extension AppDelegate: MFMessageComposeViewControllerDelegate {
  func messageComposeViewController(_ controller: MFMessageComposeViewController, didFinishWith result: MessageComposeResult) {
    controller.dismiss(animated: true)
  }
}
