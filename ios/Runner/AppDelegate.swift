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
  private var locationTimeout: DispatchWorkItem?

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
      case "checkPermissions":
        self.checkPermissions(result: result)
      case "requestPermissions":
        self.requestAllPermissions(result: result)
      default:
        result(FlutterMethodNotImplemented)
      }
    }

    GeneratedPluginRegistrant.register(with: self)
    return super.application(application, didFinishLaunchingWithOptions: launchOptions)
  }

  // MARK: - Deep Link Handling
  
  override func application(
    _ app: UIApplication,
    open url: URL,
    options: [UIApplication.OpenURLOptionsKey: Any] = [:]
  ) -> Bool {
    // Manejar deep links del widget de emergencia
    if url.scheme == "wellnessapp" && url.host == "emergency" {
      // Extraer el número de teléfono del query parameter
      if let components = URLComponents(url: url, resolvingAgainstBaseURL: false),
         let queryItems = components.queryItems,
         let phoneNumber = queryItems.first(where: { $0.name == "call" })?.value {
        // Realizar la llamada de emergencia
        let controller = window?.rootViewController as! FlutterViewController
        let emergencyChannel = FlutterMethodChannel(
          name: "com.wellnessapp.mobile/emergency",
          binaryMessenger: controller.binaryMessenger
        )
        
        emergencyChannel.invokeMethod("makePhoneCall", arguments: ["phoneNumber": phoneNumber]) { result in
          if let error = result as? FlutterError {
            print("Error al realizar llamada desde widget: \(error.message ?? "Unknown error")")
          }
        }
        
        return true
      }
    }
    
    return super.application(app, open: url, options: options)
  }

  /// Verifica el estado de todos los permisos
  private func checkPermissions(result: @escaping FlutterResult) {
    var permissions: [String: Bool] = [:]

    // En iOS, las llamadas telefónicas no requieren permiso explícito
    // Solo verificamos si el dispositivo puede hacer llamadas
    if let phoneURL = URL(string: "tel://0") {
      permissions["call"] = UIApplication.shared.canOpenURL(phoneURL)
    } else {
      permissions["call"] = false
    }

    // SMS tampoco requiere permiso explícito en iOS
    permissions["sms"] = MFMessageComposeViewController.canSendText()

    // Verificar permisos de ubicación
    let status: CLAuthorizationStatus
    if #available(iOS 14.0, *) {
      status = locationManager?.authorizationStatus ?? CLLocationManager.authorizationStatus()
    } else {
      status = CLLocationManager.authorizationStatus()
    }

    permissions["locationFine"] = (status == .authorizedWhenInUse || status == .authorizedAlways)
    permissions["locationCoarse"] = (status == .authorizedWhenInUse || status == .authorizedAlways)

    result(permissions)
  }

  /// Solicita todos los permisos necesarios
  private func requestAllPermissions(result: @escaping FlutterResult) {
    // Inicializar location manager si no existe
    if locationManager == nil {
      locationManager = CLLocationManager()
      locationManager?.delegate = self
    }

    // Verificar estado actual de ubicación
    let status: CLAuthorizationStatus
    if #available(iOS 14.0, *) {
      status = locationManager?.authorizationStatus ?? CLLocationManager.authorizationStatus()
    } else {
      status = CLLocationManager.authorizationStatus()
    }

    if status == .notDetermined {
      // Solicitar permiso de ubicación
      locationManager?.requestWhenInUseAuthorization()
    }

    // En iOS, llamadas y SMS no necesitan permisos explícitos
    result(true)
  }

  /// Realiza una llamada telefónica
  private func makePhoneCall(phoneNumber: String, result: @escaping FlutterResult) {
    // Limpiar el número de teléfono
    let cleanNumber = phoneNumber.replacingOccurrences(of: "[^0-9+]", with: "", options: .regularExpression)

    guard !cleanNumber.isEmpty else {
      result(FlutterError(code: "INVALID_NUMBER", message: "Phone number is empty or invalid", details: nil))
      return
    }

    guard let phoneURL = URL(string: "tel://\(cleanNumber)") else {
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

  /// Envía un SMS
  private func sendSMS(phoneNumber: String, message: String, result: @escaping FlutterResult) {
    // Limpiar el número de teléfono
    let cleanNumber = phoneNumber.replacingOccurrences(of: "[^0-9+]", with: "", options: .regularExpression)

    guard !cleanNumber.isEmpty else {
      result(FlutterError(code: "INVALID_NUMBER", message: "Phone number is empty or invalid", details: nil))
      return
    }

    // En iOS, intentamos usar el URL scheme que es lo más automático posible
    // Nota: iOS no permite enviar SMS completamente silencioso por seguridad,
    // pero el URL scheme pre-llena el mensaje y solo requiere un toque para enviar

    // Formato correcto del URL scheme para SMS
    let encodedMessage = message.addingPercentEncoding(withAllowedCharacters: .urlQueryAllowed) ?? ""
    let smsURLString = "sms:\(cleanNumber)?body=\(encodedMessage)"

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
          self.sendSMSWithMessageUI(phoneNumber: cleanNumber, message: message, result: result)
        }
      }
    } else {
      // Fallback a MessageUI si el URL scheme no está disponible
      sendSMSWithMessageUI(phoneNumber: cleanNumber, message: message, result: result)
    }
  }

  /// Envía SMS usando MessageUI (fallback)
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

  /// Obtiene la ubicación actual
  private func getCurrentLocation(result: @escaping FlutterResult) {
    // Cancelar cualquier timeout anterior
    locationTimeout?.cancel()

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
      // Guardar el resultado y solicitar permiso
      // El delegate manejará la continuación cuando se otorgue el permiso
      locationManager.requestWhenInUseAuthorization()

      // Configurar timeout de 15 segundos para esperar la autorización
      let timeout = DispatchWorkItem { [weak self] in
        if self?.locationResult != nil {
          self?.locationResult?(FlutterError(code: "TIMEOUT", message: "Location permission request timed out", details: nil))
          self?.locationResult = nil
        }
      }
      locationTimeout = timeout
      DispatchQueue.main.asyncAfter(deadline: .now() + 15, execute: timeout)

    case .denied, .restricted:
      locationResult = nil
      result(FlutterError(code: "PERMISSION_DENIED", message: "Location permission denied. Please enable location in Settings.", details: nil))

    case .authorizedWhenInUse, .authorizedAlways:
      // Intentar obtener ubicación
      if CLLocationManager.locationServicesEnabled() {
        // Configurar timeout de 10 segundos
        let timeout = DispatchWorkItem { [weak self] in
          if self?.locationResult != nil {
            self?.locationManager?.stopUpdatingLocation()
            self?.locationResult?(FlutterError(code: "TIMEOUT", message: "Location request timed out", details: nil))
            self?.locationResult = nil
          }
        }
        locationTimeout = timeout
        DispatchQueue.main.asyncAfter(deadline: .now() + 10, execute: timeout)

        locationManager.requestLocation()
      } else {
        locationResult = nil
        result(FlutterError(code: "SERVICES_DISABLED", message: "Location services are disabled. Please enable in Settings.", details: nil))
      }

    @unknown default:
      locationResult = nil
      result(FlutterError(code: "UNKNOWN_STATUS", message: "Unknown location authorization status", details: nil))
    }
  }

  // MARK: - CLLocationManagerDelegate

  func locationManager(_ manager: CLLocationManager, didUpdateLocations locations: [CLLocation]) {
    // Cancelar timeout
    locationTimeout?.cancel()
    locationTimeout = nil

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
    // Cancelar timeout
    locationTimeout?.cancel()
    locationTimeout = nil

    // Proporcionar mensaje más descriptivo según el error
    var errorMessage = error.localizedDescription
    if let clError = error as? CLError {
      switch clError.code {
      case .denied:
        errorMessage = "Location permission was denied"
      case .locationUnknown:
        errorMessage = "Location is currently unknown, please try again"
      case .network:
        errorMessage = "Network error while getting location"
      default:
        errorMessage = "Location error: \(clError.localizedDescription)"
      }
    }

    locationResult?(FlutterError(code: "LOCATION_ERROR", message: errorMessage, details: nil))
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

    // Solo procesar si hay una solicitud pendiente
    guard locationResult != nil else { return }

    switch status {
    case .authorizedWhenInUse, .authorizedAlways:
      // Cancelar el timeout de autorización
      locationTimeout?.cancel()

      // Permiso concedido, solicitar ubicación
      if CLLocationManager.locationServicesEnabled() {
        // Configurar nuevo timeout para la solicitud de ubicación
        let timeout = DispatchWorkItem { [weak self] in
          if self?.locationResult != nil {
            self?.locationManager?.stopUpdatingLocation()
            self?.locationResult?(FlutterError(code: "TIMEOUT", message: "Location request timed out", details: nil))
            self?.locationResult = nil
          }
        }
        locationTimeout = timeout
        DispatchQueue.main.asyncAfter(deadline: .now() + 10, execute: timeout)

        manager.requestLocation()
      } else {
        locationResult?(FlutterError(code: "SERVICES_DISABLED", message: "Location services are disabled", details: nil))
        locationResult = nil
      }

    case .denied, .restricted:
      // Cancelar timeout
      locationTimeout?.cancel()
      locationTimeout = nil

      locationResult?(FlutterError(code: "PERMISSION_DENIED", message: "Location permission was denied by user", details: nil))
      locationResult = nil

    case .notDetermined:
      // Aún esperando decisión del usuario
      break

    @unknown default:
      locationTimeout?.cancel()
      locationTimeout = nil
      locationResult?(FlutterError(code: "UNKNOWN_STATUS", message: "Unknown authorization status", details: nil))
      locationResult = nil
    }
  }
}

extension AppDelegate: MFMessageComposeViewControllerDelegate {
  func messageComposeViewController(_ controller: MFMessageComposeViewController, didFinishWith result: MessageComposeResult) {
    controller.dismiss(animated: true)
  }
}
