import SwiftUI
import GovKit

struct BenefitsDemoScenarioPickerView: View {
    let selectedScenario: BenefitsDemoScenario
    let selectAction: (BenefitsDemoScenario) -> Void

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            Label(
                String(localized: .BenefitsDemo.demoScenarioDevelopmentOnly),
                systemImage: "hammer.fill"
            )
                .font(Font.govUK.caption1)
                .foregroundColor(Color(UIColor.govUK.text.secondary))
            Text(String(localized: .BenefitsDemo.demoScenarioPickerTitle))
                .font(Font.govUK.bodySemibold)
                .foregroundColor(Color(UIColor.govUK.text.primary))
            Picker(
                String(localized: .BenefitsDemo.demoScenarioPickerTitle),
                selection: Binding(get: { selectedScenario }, set: selectAction)
            ) {
                ForEach(BenefitsDemoScenario.allCases) { scenario in
                    Text(scenario.title).tag(scenario)
                }
            }
            .pickerStyle(.menu)
            .tint(Color(UIColor.govUK.text.link))
        }
        .padding(16)
        .frame(maxWidth: .infinity, alignment: .leading)
        .overlay {
            RoundedRectangle(cornerRadius: 16, style: .continuous)
                .strokeBorder(
                    Color(UIColor.govUK.text.secondary),
                    style: StrokeStyle(lineWidth: 2, dash: [6, 4])
                )
        }
    }
}
