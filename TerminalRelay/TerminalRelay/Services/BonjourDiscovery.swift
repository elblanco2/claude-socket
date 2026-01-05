import Foundation
import Network
import Combine

/// A service that discovers `_termrelay._tcp` services on the local network using Bonjour.
class BonjourDiscovery: ObservableObject {
    @Published var discoveredServices: [NWBrowser.Result] = []
    
    private var browser: NWBrowser?
    private let serviceType = "_termrelay._tcp"
    private let domain = "local."

    init() {}

    /// Starts browsing for services on the local network.
    func startDiscovery() {
        // Avoid starting multiple browsers
        if browser != nil {
            return
        }
        
        let parameters = NWParameters()
        parameters.includePeerToPeer = true // Allow discovery over Wi-Fi and P2P interfaces

        browser = NWBrowser(for: .bonjour(type: serviceType, domain: domain), using: parameters)
        
        browser?.stateUpdateHandler = { newState in
            switch newState {
            case .ready:
                print("Bonjour Discovery started.")
            case .failed(let error):
                print("Bonjour Discovery failed with error: \(error.localizedDescription)")
                self.stopDiscovery()
            default:
                break
            }
        }

        browser?.browseResultsChangedHandler = { results, changes in
            // This handler is called on a background queue, so we dispatch to the main queue for UI updates.
            DispatchQueue.main.async {
                self.discoveredServices = Array(results)
                print("Discovered services updated: \(self.discoveredServices.count) found.")
            }
        }
        
        // Start the browser on the main dispatch queue.
        browser?.start(queue: .main)
    }

    /// Stops browsing for services.
    func stopDiscovery() {
        browser?.cancel()
        browser = nil
        DispatchQueue.main.async {
            self.discoveredServices = []
            print("Bonjour Discovery stopped.")
        }
    }
    
    deinit {
        stopDiscovery()
    }
}
