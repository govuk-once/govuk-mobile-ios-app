import SwiftUI
import GovKit

@testable import govuk_ios

class MockWidgetViewBuilder: WidgetViewBuilder {
    var _receivedDvlaAccountWidgetLinkAction: (() -> Void)?
    var _receivedVehicleDetailAction: ((Int) -> Void)?
    var _receivedCategoriesAction: (([Entitlement]) -> Void)?

    override func makeDVLAAccountWidget(
        analyticsService: AnalyticsServiceInterface,
        userService: UserServiceInterface,
        dvlaService: DVLAServiceInterface,
        configService: AppConfigServiceInterface,
        actions: DVLAAccountWidgetActions
    ) -> AnyView? {
        _receivedDvlaAccountWidgetLinkAction = actions.linkAction
        _receivedVehicleDetailAction = actions.vehicleDetailAction
        _receivedCategoriesAction = actions.categoriesAction
        return AnyView(EmptyView())
    }

    var _receivedTravelAlertDismissAction: (() -> Void)?
    var _receivedTravelAlertEditAction: (() -> Void)?
    var _receivedTravelAlertOpenURLAction: ((URL) -> Void)?

    override func makeTravelAlertWidget(
        analyticsService: AnalyticsServiceInterface,
        travelService: TravelServiceInterface,
        notificationService: NotificationServiceInterface,
        deviceInfo: DeviceInformationProviderInterface,
        versionProvider: AppVersionProvider,
        dismissAction: @escaping () -> Void,
        editAction: @escaping () -> Void,
        openURLAction: @escaping (URL) -> Void
    ) -> AnyView? {
        _receivedTravelAlertDismissAction = dismissAction
        _receivedTravelAlertEditAction = editAction
        _receivedTravelAlertOpenURLAction = openURLAction
        return AnyView(EmptyView())
    }

    var _receivedBenefitsWidgetLinkAction: (() -> Void)?

    override func makeBenefitsWidget(
        analyticsService: AnalyticsServiceInterface,
        linkAction: @escaping () -> Void
    ) -> AnyView? { // Change to `AnyView` (non-optional) if that matches WidgetViewBuilder's signature
        _receivedBenefitsWidgetLinkAction = linkAction
        return AnyView(EmptyView())
    }
}

