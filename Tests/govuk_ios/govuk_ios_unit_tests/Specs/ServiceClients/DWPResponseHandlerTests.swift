import Foundation
import Testing

@testable import govuk_ios

@Suite
struct DWPResponseHandlerTests {
    @Test
    func handleStatusCode_returnsHTTPError() {
        let error = DWPResponseHandler().handleStatusCode(500)

        #expect(error as? DWPServiceError == .httpError(statusCode: 500))
    }
}
