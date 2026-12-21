import Foundation

struct DWPResponseHandler: ResponseHandler {
    func handleStatusCode(_ statusCode: Int) -> Error {
        DWPServiceError.httpError(statusCode: statusCode)
    }
}
