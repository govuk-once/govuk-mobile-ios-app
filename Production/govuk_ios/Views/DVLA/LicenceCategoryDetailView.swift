import SwiftUI
import GovKit

struct LicenceCategoryDetailView: View {
    @StateObject private var viewModel: LicenceCategoryDetailViewModel

    init(viewModel: LicenceCategoryDetailViewModel) {
        _viewModel = StateObject(wrappedValue: viewModel)
    }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 0) {
                Text(viewModel.categoryGroupTitle)
                    .font(.govUK.title1Bold)
                    .accessibilityAddTraits(.isHeader)
                if viewModel.isCategoryExpired {
                    expiredView
                }
                Text(.DVLA.categoryTitle)
                    .padding(.top, 48)
                HStack {
                    if let icon = viewModel.categoryIcon {
                        Spacer()
                        Image(icon)
                            .renderingMode(.template)
                            .resizable()
                            .scaledToFit()
                            .frame(height: 40)
                            .tint(Color(uiColor: .govUK.text.primary))
                            .padding(16)
                            .accessibilityHidden(true)
                        Spacer()
                        Divider()
                            .foregroundStyle(Color(uiColor: .govUK.strokes.listDivider))
                            .padding(16)
                    }
                    Spacer()
                    Text(viewModel.categoryCode)
                        .accessibilityLabel(viewModel.categoryCode.lowercased())
                        .font(.govUK.largeTitleBold)
                        .padding(.horizontal, 16)
                        .padding(.vertical, 34)
                    Spacer()
                }
                Divider()
                    .foregroundStyle(Color(uiColor: .govUK.strokes.listDivider))
                labeledRow(label: String(localized: .DVLA.validFrom), value: viewModel.validFrom)
                Divider()
                    .foregroundStyle(Color(uiColor: .govUK.strokes.listDivider))
                labeledRow(label: String(localized: .DVLA.validTo), value: viewModel.validTo)
                restrictionListView
                Text(viewModel.categoryDescriptionTitle)
                    .font(.govUK.title2Bold)
                    .accessibilityAddTraits(.isHeader)
                    .padding(.top, 48)
                    .padding(.bottom, 16)
                Text(viewModel.categoryDescription)
                    .font(.govUK.body)
                    .padding(.bottom, 16)
            }
            .padding(.horizontal, 16)
        }
        .background(Color(uiColor: .govUK.fills.surfaceFullscreen))
        .toolbar {
            ToolbarItem(placement: .topBarLeading) {
                Button {
                    viewModel.dismiss()
                } label: {
                    Image(systemName: "xmark")
                        .tint(Color(uiColor: .govUK.text.link))
                }
            }
        }
        .onAppear {
            viewModel.trackScreen(screen: self)
        }
    }

    private var expiredView: some View {
        HStack(spacing: 6) {
            Circle()
                .frame(width: 12, height: 12)
                .foregroundStyle(Color(uiColor: .accentPurple))
            Text(.DVLA.expired)
                .font(.govUK.bodySemibold)
                .foregroundStyle(Color(uiColor: .govUK.text.primary))
        }
        .padding(.top, 20)
    }

    @ViewBuilder
    private var restrictionListView: some View {
        if !viewModel.restrictionRows.isEmpty {
            Text(.DVLA.restrictionsTitle)
                .font(.govUK.title2Bold)
                .accessibilityAddTraits(.isHeader)
                .padding(.top, 48)
                .padding(.bottom, 16)
            VStack(alignment: .leading, spacing: 16) {
                ForEach(viewModel.restrictionRows) { row in
                    restrictionRow(
                        label: row.code,
                        value: row.description
                    )
                }
            }
        }
    }

    private func labeledRow(label: String, value: String) -> some View {
        HStack {
            Text(label)
                .font(.govUK.body)
            Spacer()
            Text(value)
                .font(.govUK.bodySemibold)
        }
        .accessibilityElement(children: .combine)
        .padding(.vertical, 16)
    }

    private func restrictionRow(label: String, value: String) -> Text {
        let code = Text(label)
            .font(.govUK.bodySemibold)
        let description = Text(value)
            .font(.govUK.body)
        return Text("\(code)  \(description)")
            .accessibilityLabel("\(label), \(value)")
    }
}

extension LicenceCategoryDetailView: TrackableScreen {
    var trackingTitle: String? { viewModel.categoryGroupTitle }
    var trackingName: String { viewModel.categoryGroupTitle }
}

#Preview {
    let entitlement = Entitlement(
        categoryCode: "C",
        categoryLegalLiteral: """
Vehicles weighing over 3,500 kg (with a trailer up to 750 kg), with no more than
8 passengers and driver
""",
        categoryType: .full,
        categoryStatus: .valid,
        fromDate: Date(),
        expiryDate: Date().addingTimeInterval(1800000),
        restrictions: [
            .init(restrictionCode: "101", restrictionLiteral: "Not for Hire or reward"),
            .init(restrictionCode: "119", restrictionLiteral: "Weight limit does not apply")
        ]
    )
    let viewModel = LicenceCategoryDetailViewModel(
        entitlement: entitlement,
        analyticsService: MockAnalyticsService(),
        dismissAction: {
            print("dismiss tapped")
        }
    )
    LicenceCategoryDetailView(viewModel: viewModel)
}
