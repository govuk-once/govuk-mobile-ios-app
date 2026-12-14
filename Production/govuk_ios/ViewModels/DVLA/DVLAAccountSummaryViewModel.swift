import GovKit
import SwiftUI

enum DrivingSegment {
    case vehicles
    case drivingLicence
}

class DVLAAccountSummaryViewModel: ObservableObject {
    let vehiclesViewModel: VehiclesViewModel
    let licenceViewModel: DrivingLicenceViewModel
    let vehicleCheckSectionViewModel: VehicleCheckSectionViewModel
    @Published var selectedScreen: DrivingSegment = .vehicles
    let widgetTitle = String(localized: .DVLA.vehiclesTabTitle)
    let vehiclesTabTitle = String(localized: .DVLA.vehiclesTabTitle)
    let licenceTabTitle = String(localized: .DVLA.licenceTabTitle)

    init(vehiclesViewModel: VehiclesViewModel,
         licenceViewModel: DrivingLicenceViewModel,
         vehicleCheckSectionViewModel: VehicleCheckSectionViewModel) {
        self.vehiclesViewModel = vehiclesViewModel
        self.licenceViewModel = licenceViewModel
        self.vehicleCheckSectionViewModel = vehicleCheckSectionViewModel
    }

    @MainActor
    func viewDidAppear() async {
        async let fetchVehicles: () = vehiclesViewModel.viewDidAppear()
        async let fetchLicence: () = licenceViewModel.viewDidAppear()

        _ = await (fetchVehicles, fetchLicence)
    }
}
